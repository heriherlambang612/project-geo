## Pendahuluan

Modul ini membahas integrasi layanan lokasi (GPS) dan peta digital dalam aplikasi Flutter. Mahasiswa akan membuat aplikasi sederhana bernama "Geo-Catatan" yang memungkinkan pengguna menandai lokasi pada peta dan menyimpan catatan terkait lokasi tersebut.

## Tujuan Pembelajaran

- Mengimplementasikan flutter_map untuk menampilkan peta (OpenStreetMap).
- Menggunakan geolocator untuk mendapatkan koordinat GPS pengguna.
- Menggunakan geocoding untuk mengubah koordinat menjadi alamat (Reverse Geocoding).
- Menangani interaksi pengguna (Gesture) pada peta

## Alat dan bahan

1. Software

- Flutter SDK (minimal versi 3)
- VS Code atau Android Studio
- Emulator Android / Smartphone Android

2. Library / Package
   Tambahkan pada pubspec.yaml:

- flutter_map: ^6.1.0
- latlong2: ^0.9.0
- geolocator: ^11.0.0
- geocoding: ^3.0.0
- shared_preferences: ^2.2.2

3. Permissions (Android)
   Tambahkan pada AndroidManifest.xml:

- <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
- <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
- <uses-permission android:name="android.permission.INTERNET" />

## Langkah Kerja

1. membuat project baru dengan perintah : flutter create geo_catatan
2. menambahkan depedensi di pubspec.ymel lalu jalankan perintah : flutter pub get
3. mebambahkan permission android untuk izin gps dan internet di AndroidManifest.xml
4. membuat model data yang berisikan koordinat, catatan, kategori, alamat hasil geocoding
5. membangun UI % Peta dengan menggunakan flutter_map untuk menampilkan tile OpenStreetMap, menyimpan posisi peta, dan menangkap gesture long-press
6. lalu implementasi gps dengan membuat fungsi :request permission, mengambil posisi pengguna, dan menggeser kamera peta
7. mengubah koordinat hasil long-press menjadi alamat
8. menambahkan meker untuk menampilkan dialog, input catatan dan kategori, serta menyimpan ke list meker
9. menyimpan data untuk menyimpan semua meker dalam SharedPreferences dan Memuat ulang saat aplikasi dibuka kembali
10. hapus meker

## penjelasan program

1. (flutter_map) nah library ini itu digunakan untuk menampilkan peta dari OpenStreetMap. nah disini pengguna itu bisa melihat peta, menggeser, zoom, dan juga menekan lama untuk menambahkan maker
2. (geolocator) nah geolocator digunakan untuk memeriksa izin GPS, kemudian mengambil koordinat pengguna dan menggeser kamera peta ke posisi tersebut
3. lalu ada reverse geocoding, disini koorinat digunakan untuk menghasilkan alamat seperti, namajalan, dusun dan lain lain
4. marker dan catatan, marker yang ditambahkan itu berisi posisi, catatan, alamat, kategori, dan juga waktu
5. lalu disini juga ada SharedPreferences ini digunakan untuk menyimpan marker agar tidak hilang saat aplikasi ditutup
6. penghapusan marker disini marker dapat ditekan untuk menampilkan informasi dan tombol delete
