# WATCHLIST

Aplikasi mobile berbasis Flutter untuk melihat rekomendasi film dan mengelola daftar tontonan pribadi. Pengguna dapat menambahkan film ke watchlist, mengatur status tontonan, memberikan rating, dan menambahkan catatan pribadi.

## Identitas Pengembang

- **Nama:** Firda Aqila Dzikra
- **NIM:** 701240056
- **Program Studi:** Sistem Informasi
- **Mata Kuliah:** Pemrograman Mobile

## Fitur Aplikasi

### Admin
- Melihat daftar rekomendasi film.
- Menambahkan rekomendasi film.
- Mengubah informasi rekomendasi film.
- Menghapus rekomendasi film dengan konfirmasi.

### User
- Melihat rekomendasi film.
- Menambahkan film ke watchlist pribadi.
- Mengubah status tontonan (Planned, Watching, Completed).
- Memberikan rating film.
- Menambahkan catatan pribadi.
- Menghapus film dari watchlist.

## Teknologi yang Digunakan

- Flutter 3.50.1
- Dart 3.14.0
- SQLite (sqflite)
- Provider (State Management)
- Android Studio
- Visual Studio Code

## Struktur Folder

```text
lib/
├── models/
│   └── movie_model.dart
├── providers/
│   └── watchlist_provider.dart
├── screens/
│   ├── add_movie_screen.dart
│   ├── admin_dashboard_screen.dart
│   ├── role_selection_screen.dart
│   └── user_dashboard_screen.dart
├── services/
│   └── database_helper.dart
└── main.dart

assets/
└── app_icon.png

screenshots/
├── 01-role-selection.png
├── 02-admin-dashboard.png
├── 03-add-movie.png
├── 04-user-dashboard.png
└── 05-my-watchlist.png
```

## Cara Menjalankan Aplikasi

1. Clone repository:
   ```bash
   git clone https://github.com/firdaaqiladzikra-design/uas-mobile-701240056-watchlist.git
   ```

2. Masuk ke folder project:
   ```bash
   cd watchlist_app
   ```

3. Install dependencies:
   ```bash
   flutter pub get
   ```

4. Jalankan aplikasi:
   ```bash
   flutter run
   ```

## Screenshot Aplikasi

### 1. Halaman Pemilihan Role
![Role Selection](screenshots/01-role-selection.jpeg)

### 2. Dashboard Admin
![Admin Dashboard](screenshots/02-admin-dashboard.jpeg)

### 3. Form Tambah Rekomendasi Film
![Add Movie](screenshots/03-add-movie.jpeg)

### 4. Dashboard User
![User Dashboard](screenshots/04-user-dashboard.jpeg)

### 5. Watchlist Pribadi
![My Watchlist](screenshots/05-my-watchlist.jpeg)

## Pengujian

- `flutter analyze`
- `flutter test`
- Pengujian fitur tambah, lihat, ubah, dan hapus data.
- Pengujian penyimpanan data menggunakan SQLite.

## Download APK

Akan ditambahkan setelah APK release selesai dibuat.

## Video Demonstrasi

Akan ditambahkan setelah video demonstrasi aplikasi selesai dibuat.