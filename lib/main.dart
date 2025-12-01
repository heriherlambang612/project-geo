import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' as latlng;
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'catatan_model.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Geo-Catatan',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const MapScreen(),
    );
  }
}

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});
  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();
  final List<CatatanModel> _savedNotes = [];

  latlng.LatLng _currentCenter = latlng.LatLng(-6.2, 106.8);
  bool _loading = true;

  static const storageKey = 'catatan_list';

  @override
  void initState() {
    super.initState();
    _loadSavedNotes();
  }

  Future<void> _loadSavedNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final rawList = prefs.getStringList(storageKey) ?? [];
    _savedNotes.clear();

    for (var item in rawList) {
      _savedNotes.add(CatatanModel.fromJson(jsonDecode(item)));
    }

    setState(() => _loading = false);
  }

  Future<void> _saveAllNotes() async {
    final prefs = await SharedPreferences.getInstance();
    final list = _savedNotes.map((e) => jsonEncode(e.toJson())).toList();
    prefs.setStringList(storageKey, list);
  }

  Future<void> _findMyLocation() async {
    bool enabled = await Geolocator.isLocationServiceEnabled();
    if (!enabled) return;

    LocationPermission perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      perm = await Geolocator.requestPermission();
      if (perm == LocationPermission.denied) return;
    }

    final pos = await Geolocator.getCurrentPosition();
    _mapController.move(latlng.LatLng(pos.latitude, pos.longitude), 17);
  }

  Future<void> _handleLongPress(TapPosition tap, latlng.LatLng point) async {
    showDialog(
      context: context,
      builder: (context) => _AddNoteDialog(
        point: point,
        onSave: (note, category) async {
          Navigator.pop(context);

          String address = "Alamat tidak dikenal";
          try {
            final place = await placemarkFromCoordinates(
              point.latitude,
              point.longitude,
            );
            if (place.isNotEmpty) {
              final p = place.first;
              address = [
                p.street,
                p.subLocality,
                p.locality,
                p.name,
              ].where((e) => e != null && e!.isNotEmpty).join(", ");
            }
          } catch (_) {}

          final newNote = CatatanModel(
            position: point,
            note: note.isEmpty ? "Catatan Baru" : note,
            address: address,
            category: category,
            createdAt: DateTime.now(),
          );

          setState(() => _savedNotes.add(newNote));
          _saveAllNotes();
        },
      ),
    );
  }

  Color _color(String cat) {
    switch (cat) {
      case "Toko":
        return Colors.orange;
      case "Kantor":
        return Colors.green;
      default:
        return Colors.red;
    }
  }

  IconData _icon(String cat) {
    switch (cat) {
      case "Toko":
        return Icons.store;
      case "Kantor":
        return Icons.business;
      default:
        return Icons.home;
    }
  }

  void _onMarkerTap(CatatanModel item) {
    showModalBottomSheet(
      context: context,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              item.note,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(item.address),
            const SizedBox(height: 10),
            Row(
              children: [
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    _mapController.move(item.position, 17);
                  },
                  child: const Icon(Icons.location_on),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: () {
                    setState(() => _savedNotes.remove(item));
                    _saveAllNotes();
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                  child: const Icon(Icons.delete),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final markers = _savedNotes.map((n) {
      return Marker(
        point: n.position,
        child: GestureDetector(
          onTap: () => _onMarkerTap(n),
          child: Icon(_icon(n.category), color: _color(n.category), size: 36),
        ),
      );
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text("Geo-Catatan")),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                center: _currentCenter,
                zoom: 13,
                onPositionChanged: (pos, _) {
                  if (pos.center != null) _currentCenter = pos.center!;
                },
                onLongPress: _handleLongPress,
              ),
              children: [
                TileLayer(
                  urlTemplate: "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                ),
                MarkerLayer(markers: markers),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _findMyLocation,
        child: const Icon(Icons.my_location),
      ),
    );
  }
}

class _AddNoteDialog extends StatefulWidget {
  final latlng.LatLng point;
  final void Function(String, String) onSave;
  const _AddNoteDialog({required this.point, required this.onSave});

  @override
  State<_AddNoteDialog> createState() => _AddNoteDialogState();
}

class _AddNoteDialogState extends State<_AddNoteDialog> {
  final TextEditingController _controller = TextEditingController();
  String _category = "Rumah";

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Tambah Catatan"),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text("Lat: ${widget.point.latitude}, Lng: ${widget.point.longitude}"),
          TextField(
            controller: _controller,
            decoration: const InputDecoration(labelText: "Catatan"),
          ),
          DropdownButtonFormField(
            items: const [
              DropdownMenuItem(value: "Rumah", child: Text("Rumah")),
              DropdownMenuItem(value: "Toko", child: Text("Toko")),
              DropdownMenuItem(value: "Kantor", child: Text("Kantor")),
            ],
            value: _category,
            onChanged: (v) => setState(() => _category = v!),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Batal"),
        ),
        ElevatedButton(
          onPressed: () => widget.onSave(_controller.text.trim(), _category),
          child: const Text("Simpan"),
        ),
      ],
    );
  }
}
