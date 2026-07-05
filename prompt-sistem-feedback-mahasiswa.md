# Prompt: Sistem Feedback Mahasiswa terhadap Pembelajaran

## 1. Prompt Backend (Laravel 13)

Buatkan backend untuk sistem feedback mahasiswa terhadap pembelajaran menggunakan **Laravel 13** dengan spesifikasi berikut:

### Entitas Utama
- **User** (admin, dosen, mahasiswa) — role-based access menggunakan Spatie Laravel Permission
- **MataKuliah** (kode_mk, nama_mk, sks, semester)
- **Kelas** (relasi mata kuliah, dosen, mahasiswa, tahun ajaran)
- **Pertanyaan** (kategori: materi, penyampaian, fasilitas, dll; tipe: skala 1-5, pilihan ganda, esai)
- **Feedback** (mahasiswa mengisi feedback per kelas per periode, anonim opsional)
- **JawabanFeedback** (relasi feedback - pertanyaan - jawaban)
- **PeriodeFeedback** (jadwal buka/tutup pengisian feedback per semester)

### Fitur API (RESTful, response JSON terstandar)
- Autentikasi (register, login, logout) menggunakan Laravel Sanctum
- CRUD MataKuliah, Kelas, Pertanyaan, PeriodeFeedback (khusus admin)
- Endpoint mahasiswa: lihat kelas yang diikuti, isi feedback, riwayat feedback yang sudah diisi
- Endpoint dosen: lihat rekap feedback per kelas yang diajar (rata-rata skala, distribusi jawaban, daftar esai)
- Endpoint admin: rekap feedback keseluruhan, export ke Excel/PDF
- Validasi: mahasiswa hanya bisa mengisi feedback sekali per kelas per periode, dan hanya saat periode aktif
- Notifikasi (opsional) saat periode feedback dibuka/akan ditutup

### Ketentuan Teknis
- Gunakan Eloquent ORM dengan migration, model, factory, dan seeder lengkap
- Gunakan Form Request untuk validasi
- Gunakan API Resource untuk format response
- Gunakan Policy/Middleware untuk otorisasi per role
- Sertakan dokumentasi API (bisa berupa file Postman collection atau OpenAPI/Swagger)
- Struktur folder mengikuti best practice Laravel 13 (gunakan service/repository pattern jika kompleksitas tinggi)
- Sertakan unit/feature test untuk endpoint utama (autentikasi, submit feedback, rekap)

---

## 2. Prompt Mobile App (Dart/Flutter)

Buatkan aplikasi mobile menggunakan **Dart (Flutter)** sebagai client dari backend Laravel di atas, dengan spesifikasi berikut:

### Fitur
- **Login/Register** dengan token-based auth (Sanctum), simpan token menggunakan secure storage
- **Halaman Mahasiswa**: daftar kelas aktif, form pengisian feedback (mendukung tipe skala bintang/slider, pilihan ganda, dan esai), riwayat feedback
- **Halaman Dosen**: daftar kelas yang diajar, rekap feedback (grafik rata-rata skala menggunakan chart library, daftar komentar esai)
- **Halaman Admin**: kelola mata kuliah/kelas/pertanyaan/periode feedback, rekap keseluruhan
- **Notifikasi periode feedback** (push notification atau in-app banner)

### Ketentuan Teknis
- State management menggunakan Provider, Riverpod, atau Bloc (pilih salah satu dan konsisten)
- HTTP client menggunakan package `dio` atau `http` dengan interceptor untuk token
- Arsitektur folder rapi: `models`, `services`, `providers`/`controllers`, `screens`, `widgets`
- Gunakan `flutter_secure_storage` untuk menyimpan token
- Tampilan responsif untuk berbagai ukuran layar
- Gunakan package chart (misal `fl_chart`) untuk visualisasi rekap feedback
- Sertakan handling error API (unauthorized, validasi gagal, server error) dengan tampilan yang jelas ke pengguna
- Sertakan loading state dan empty state pada setiap halaman list/data

### Output yang Diharapkan
- Struktur project Flutter lengkap
- Model Dart yang sesuai dengan response API Laravel
- Contoh implementasi service untuk konsumsi API (auth, feedback, rekap)
- Minimal 1 contoh screen lengkap dengan UI dan logic terhubung ke API
