
# Integrasi Flutter sebagai Front End dan Laravel sebagai Back End

| | |
|---|---|
| **Nama** | Bianka Rosa |
| **Program Studi** | S1 Informatika |
| **Universitas** | Telkom University |
| **Mata Kuliah** | Arsitektur dan Implementasi Flutter |

---

## Deskripsi

Repository ini berisi implementasi Tugas Praktikum 8 yang membangun aplikasi mobile menggunakan Flutter sebagai front end yang terintegrasi dengan Laravel sebagai back end melalui RESTful API. Sistem yang dibangun merupakan aplikasi manajemen data mahasiswa dengan autentikasi berbasis token menggunakan Laravel Sanctum.

---

## Spesifikasi Tugas yang Diimplementasikan

### 1. Implementasi Autentikasi (Sanctum/Token Base)
- Antarmuka Login pada Flutter dengan validasi input
- Request POST ke endpoint login Laravel
- Penyimpanan token menggunakan SharedPreferences
- Menampilkan SnackBar jika login gagal

### 2. Proteksi Rute CRUD dengan Bearer Token
- Bearer Token disisipkan pada header Authorization setiap request
- API Laravel menolak request tanpa token yang valid
- Penanganan UnauthorizedException untuk logout otomatis

### 3. Implementasi Full CRUD dan Search
- Create — Menambah data mahasiswa baru (HTTP POST)
- Read — Menampilkan daftar data mahasiswa (HTTP GET)
- Update — Mengedit data mahasiswa (HTTP PUT)
- Delete — Menghapus data dengan confirmation dialog (HTTP DELETE)
- Search — Pencarian real-time lokal dan melalui endpoint API

### 4. Pull-to-Refresh dan Loading State Handling
- RefreshIndicator untuk memuat ulang data
- Loading indicator saat proses pengambilan data
- ErrorStateWidget yang informatif saat server mati atau koneksi terputus
- Exception handling menggunakan try-catch yang terstruktur

---

## Teknologi yang Digunakan

| Komponen | Teknologi |
|----------|-----------|
| Front End | Flutter (Dart) |
| Back End | Laravel 12 |
| Autentikasi | Laravel Sanctum |
| HTTP Client | package:http ^1.1.0 |
| State Management | Provider ^6.1.1 |
| Penyimpanan Lokal | SharedPreferences ^2.2.2 |
| Database | SQLite |

---

## Cara Menjalankan Aplikasi

### Prasyarat
- Flutter SDK
- PHP 8.2
- Composer

### Back End (Laravel)
```bash
cd mahasiswa-api
composer install
php artisan migrate
php artisan db:seed
php artisan serve
```

### Front End (Flutter)
```bash
flutter pub get
flutter run
```

### Akun Default
| Email | Password |
|-------|----------|
| admin@example.com | password123 |

---
