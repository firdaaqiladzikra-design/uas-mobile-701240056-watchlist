# WATCHLIST 🎬

Aplikasi rekomendasi film dan pengelola watchlist pribadi berbasis Flutter. WATCHLIST dibuat untuk membantu pengguna menemukan rekomendasi film dan mengatur daftar film yang ingin ditonton, sedang ditonton, maupun sudah selesai ditonton.

## 👩‍💻 Identitas Pengembang

- **Nama:** Firda Aqila Dzikra
- **NIM:** 701240056
- **Program Studi:** Sistem Informasi
- **Mata Kuliah:** Pemrograman Mobile

## ✨ Fitur Aplikasi

### Admin
- Login admin.
- Melihat daftar rekomendasi film.
- Menambahkan rekomendasi film baru.
- Mengedit informasi film.
- Menghapus film dengan konfirmasi.
- Menambahkan poster film.
- Mengatur informasi seperti judul, genre, tahun, rating, dan sinopsis.

### User
- Registrasi akun dan login.
- Melihat rekomendasi film.
- Melihat detail film.
- Mencari film berdasarkan judul atau genre.
- Menambahkan film ke watchlist pribadi.
- Mengatur status tontonan (Planned, Watching, dan Completed).
- Memberikan rating dan catatan pada film.
- Mengelola profil pengguna.

## 📱 Tampilan Aplikasi

### 1. Role Selection
Halaman awal untuk memilih masuk sebagai Admin atau User.

![Role Selection](screenshots/01-role-selection.jpeg)

### 2. Admin Dashboard
Halaman utama admin untuk melihat dan mengelola daftar rekomendasi film.

![Admin Dashboard](screenshots/02-admin-dashboard.jpeg)

### 3. Add Movie
Halaman untuk menambahkan rekomendasi film beserta informasi dan poster film.

![Add Movie](screenshots/03-add-movie.jpeg)

### 4. Movie Details
Halaman yang menampilkan informasi lebih lengkap mengenai film, seperti poster, judul, genre, rating, dan sinopsis.

![Movie Details](screenshots/04-movie-details.jpeg)

### 5. My Watchlist
Halaman yang menampilkan daftar film yang sudah ditambahkan oleh pengguna ke watchlist pribadinya.

![My Watchlist](screenshots/05-my-watchlist.jpeg)

## 🛠️ Teknologi yang Digunakan

- **Flutter** – Framework untuk membangun aplikasi.
- **Dart** – Bahasa pemrograman.
- **SQLite (sqflite)** – Penyimpanan data lokal.
- **Provider** – State management.
- **Image Picker** – Memilih gambar poster dari perangkat.
- **Path Provider** – Mengakses lokasi penyimpanan aplikasi.
- **Shared Preferences** – Menyimpan preferensi dan informasi profil pengguna.

## 📂 Struktur Folder

```text
lib/
├── main.dart
├── models/
│   └── movie_model.dart
├── providers/
│   └── watchlist_provider.dart
├── screens/
│   ├── add_movie_screen.dart
│   ├── admin_dashboard_screen.dart
│   ├── admin_login_screen.dart
│   ├── role_selection_screen.dart
│   ├── user_dashboard_screen.dart
│   ├── user_login_screen.dart
│   └── user_register_screen.dart
└── services/
    └── database_helper.dart

assets/
└── app_icon.png

screenshots/
├── 01-role-selection.jpeg
├── 02-admin-dashboard.jpeg
├── 03-add-movie.jpeg
├── 04-movie-details.jpeg
└── 05-my-watchlist.jpeg
```

## 🚀 Cara Menjalankan Aplikasi

1. Clone repository:

```bash
git clone https://github.com/firdaaqiladzikra-design/uas-mobile-701240056-watchlist.git
```

2. Masuk ke folder project:

```bash
cd uas-mobile-701240056-watchlist
```

3. Install dependencies:

```bash
flutter pub get
```

4. Jalankan aplikasi:

```bash
flutter run
```

## 🧪 Pengujian

Pengujian dilakukan untuk memastikan aplikasi dapat berjalan dan fitur-fitur utamanya berfungsi dengan baik.

Perintah untuk menjalankan pengujian:

```bash
flutter test
```

## 📦 Download APK

