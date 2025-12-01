import 'package:latlong2/latlong.dart';

class CatatanModel {
  final LatLng position;
  final String note;
  final String address;
  final String category;
  final DateTime createdAt;

  CatatanModel({
    required this.position,
    required this.note,
    required this.address,
    required this.category,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
    'lat': position.latitude,
    'lng': position.longitude,
    'note': note,
    'address': address,
    'category': category,
    'createdAt': createdAt.toIso8601String(),
  };

  factory CatatanModel.fromJson(Map<String, dynamic> json) => CatatanModel(
    position: LatLng(
      (json['lat'] as num).toDouble(),
      (json['lng'] as num).toDouble(),
    ),
    note: json['note'] as String,
    address: json['address'] as String,
    category: json['category'] as String,
    createdAt: DateTime.parse(json['createdAt'] as String),
  );
}
