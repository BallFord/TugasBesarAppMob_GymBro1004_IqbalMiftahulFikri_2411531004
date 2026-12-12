# GymBro1004 — Aplikasi Katalog & Manajemen Jadwal Latihan Kebugaran

**Tugas Besar Praktikum Aplikasi Mobile**  
* **Nama:** Iqbal Miftahul Fikri  
* **NIM:** 2411531004  
* **Program Studi:** Informatika — Fakultas Teknologi Informasi, Universitas Andalas  
* **Application ID:** `dev.appmob.iqbal.gymbro_1004`

---

## Deskripsi Aplikasi
**GymBro1004** adalah aplikasi mobile berbasis Flutter yang membantu pengguna mencari referensi gerakan latihan kebugaran berdasarkan kelompok otot serta menyusun jadwal latihan pribadi secara terstruktur. Aplikasi mengombinasikan autentikasi cloud, konsumsi REST API untuk katalog gerakan, serta penyimpanan lokal agar jadwal dan profil tetap dapat diakses dalam kondisi offline.

---

## Fitur Utama
* **Autentikasi Pengguna (Firebase Authentication):** Registrasi akun baru, login dengan validasi form, manajemen sesi otomatis, dan logout.
* **Katalog Latihan Interaktif (REST API):** Mengambil data gerakan latihan dari `free-exercise-db`, dilengkapi pencarian real-time, filter kategori otot, tampilan detail gerakan dengan transisi animasi `Hero`, serta penanganan loading, empty, dan error state lengkap dengan tombol **Coba Lagi**.
* **Jadwal Latihan Pribadi (SQLite CRUD):** Menambah gerakan dari katalog ke jadwal latihan harian (set, repetisi, beban, hari), menandai latihan selesai (Update dengan `AnimatedContainer`), memperbarui daftar dengan Pull-to-Refresh, dan menghapus jadwal dengan Swipe-to-Delete (`Dismissible`).
* **Profil & Preferensi Pengguna (`SharedPreferences`):** Menyimpan nama panggilan, target latihan, dan informasi profil secara lokal dan permanen.
* **Pengujian Otomatis (`flutter_test`):** Dilengkapi unit test dan widget test pada `test/gymbro_test.dart` menggunakan fake API service untuk memverifikasi logika model, filter pencarian, dan antarmuka tanpa bergantung pada jaringan internet.

---

## Teknologi & Paket yang Digunakan
* **Framework & Bahasa:** Flutter & Dart
* **Autentikasi:** `firebase_core`, `firebase_auth`
* **Jaringan & REST API:** `http` (Sumber data: `yuhonas/free-exercise-db`)
* **Penyimpanan Lokal:** `sqflite`, `path`, `shared_preferences`
* **Aset & UI:** `flutter_launcher_icons`, Font kustom `Poppins`, animasi `Hero` & `AnimatedContainer`
* **Testing:** `flutter_test`

---

## Struktur Proyek
```text
gymbro_1004/
├── android/                  # Konfigurasi Android & release signing
├── assets/
│   ├── fonts/                # Font kustom Poppins (Regular & Bold)
│   └── images/               # Aset logo lokal GymBro1004
├── lib/
│   ├── models/               # Model data (Exercise, WorkoutPlan)
│   ├── screens/              # Halaman UI (Login, Register, Katalog, Detail, Jadwal, Profil)
│   ├── services/             # Layanan Firebase Auth, REST API, SQLite, SharedPreferences
│   └── main.dart             # Entry point, tema aplikasi, dan manajemen sesi
├── test/
│   └── gymbro_test.dart      # Unit test & widget test
└── pubspec.yaml              # Konfigurasi dependensi dan aset