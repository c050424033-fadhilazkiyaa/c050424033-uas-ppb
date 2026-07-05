# Prompt All-in-One: Generate Project Sistem Feedback Mahasiswa terhadap Pembelajaran

Buatkan **project lengkap** (backend + mobile) untuk **Sistem Feedback Mahasiswa terhadap Pembelajaran**, langsung dalam bentuk kode jadi (bukan sekadar rancangan), dengan rincian sebagai berikut:

## Stack
- **Backend**: Laravel 13 + MySQL/PostgreSQL + Sanctum
- **Mobile**: Flutter (Dart) dengan Riverpod/Provider + Dio

## Entitas & Relasi
- `User` (role: admin, dosen, mahasiswa) — gunakan Spatie Laravel Permission
- `MataKuliah` (kode_mk, nama_mk, sks, semester)
- `Kelas` (mata_kuliah_id, dosen_id, tahun_ajaran, daftar mahasiswa via pivot `kelas_mahasiswa`)
- `Pertanyaan` (kategori, tipe: skala_1_5 | pilihan_ganda | esai, opsi_jawaban jika pilihan ganda)
- `PeriodeFeedback` (nama_periode, tanggal_mulai, tanggal_selesai, status aktif/tidak)
- `Feedback` (mahasiswa_id nullable jika anonim, kelas_id, periode_id, is_anonim)
- `JawabanFeedback` (feedback_id, pertanyaan_id, jawaban — polymorphic/text sesuai tipe pertanyaan)

## Tugas yang Harus Diselesaikan

### A. Backend Laravel 13
1. Generate seluruh **migration** untuk semua entitas di atas beserta foreign key dan constraint.
2. Generate **model Eloquent** lengkap dengan relasi (`hasMany`, `belongsTo`, `belongsToMany`), `$fillable`/`$casts`, dan accessor yang relevan.
3. Generate **factory & seeder** untuk data dummy (1 admin, 5 dosen, 30 mahasiswa, 5 mata kuliah, 10 kelas, 15 pertanyaan campuran tipe, 1 periode aktif).
4. Generate **Form Request** untuk validasi setiap endpoint (register, login, submit feedback, CRUD pertanyaan, dll).
5. Generate **API Resource** untuk format response JSON konsisten (`UserResource`, `KelasResource`, `FeedbackResource`, `RekapFeedbackResource`, dll).
6. Generate **Controller** (API) untuk:
   - `AuthController`: register, login, logout, me
   - `MataKuliahController`, `KelasController`, `PertanyaanController`, `PeriodeFeedbackController` (CRUD, admin only)
   - `FeedbackController`: mahasiswa submit feedback, lihat riwayat
   - `RekapController`: dosen lihat rekap kelas yang diajar (rata-rata skala, distribusi pilihan ganda, list esai), admin lihat rekap keseluruhan
7. Generate **Policy** untuk otorisasi per role (mahasiswa hanya akses kelasnya sendiri, dosen hanya akses kelas yang diajar, admin akses semua).
8. Generate **Middleware** pengecekan role dan pengecekan periode feedback aktif.
9. Generate **routes/api.php** lengkap dengan grouping dan middleware `auth:sanctum` + role.
10. Generate **Feature Test** minimal untuk: login, submit feedback (sukses & gagal karena double submit/periode tutup), rekap dosen.
11. Sertakan file `.env.example`, instruksi `composer install`, `php artisan migrate --seed`, dan cara generate API token testing.
12. Sertakan dokumentasi singkat seluruh endpoint (method, path, request body, response contoh) dalam format tabel/markdown di `README.md`.

### B. Mobile Flutter (Dart)
1. Generate struktur folder: `lib/models`, `lib/services`, `lib/providers`, `lib/screens`, `lib/widgets`, `lib/utils`.
2. Generate **model Dart** (`fromJson`/`toJson`) sesuai response API Laravel: `UserModel`, `KelasModel`, `PertanyaanModel`, `FeedbackModel`, `RekapModel`.
3. Generate **ApiService** menggunakan `dio` dengan interceptor token (ambil dari `flutter_secure_storage`), base URL configurable.
4. Generate **state management** (pilih Riverpod) untuk: auth, daftar kelas, form feedback, rekap.
5. Generate **screen**:
   - `LoginScreen`, `RegisterScreen`
   - `MahasiswaHomeScreen` (daftar kelas + status sudah/belum isi feedback)
   - `FormFeedbackScreen` (render dinamis sesuai tipe pertanyaan: slider/star untuk skala, radio untuk pilihan ganda, textarea untuk esai)
   - `RiwayatFeedbackScreen`
   - `DosenHomeScreen` (daftar kelas yang diajar)
   - `RekapKelasScreen` (chart bar/pie menggunakan `fl_chart` untuk skala & pilihan ganda, list untuk esai)
   - `AdminDashboardScreen` (ringkas, dengan navigasi ke CRUD master data)
6. Sertakan **error handling** terpusat (interceptor Dio menangani 401 → logout otomatis, 422 → tampilkan pesan validasi, 500 → tampilkan pesan generik).
7. Sertakan **loading & empty state widget** reusable.
8. Sertakan file `pubspec.yaml` dengan dependency lengkap (`dio`, `flutter_riverpod`, `flutter_secure_storage`, `fl_chart`, `go_router` untuk navigasi).

## Format Output yang Diminta
- Tampilkan struktur folder lengkap project (tree) untuk backend dan mobile secara terpisah.
- Tampilkan isi **setiap file kode** secara lengkap (bukan potongan/snippet), dimulai dari migration → model → request → resource → controller → route untuk backend, lalu model → service → provider → screen untuk mobile.
- Jika project terlalu besar untuk satu respons, kerjakan **bertahap per modul** (mulai dari modul Auth, lalu MataKuliah & Kelas, lalu Pertanyaan & Periode, lalu Feedback & Rekap) dan tanyakan konfirmasi lanjut ke modul berikutnya.
- Gunakan penamaan file dan konvensi Laravel 13 serta Flutter terbaru (null safety, tanpa kode deprecated).
