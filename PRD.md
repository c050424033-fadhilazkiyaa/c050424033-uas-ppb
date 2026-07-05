# Product Requirements Document (PRD): Sistem Feedback Mahasiswa (FeedbackKu)

## 1. Pendahuluan
### 1.1 Latar Belakang
Evaluasi pembelajaran merupakan komponen krusial dalam meningkatkan kualitas pendidikan di perguruan tinggi. Sistem Feedback Mahasiswa dibangun untuk menjembatani komunikasi antara mahasiswa dan dosen melalui evaluasi terstruktur, objektif, dan dapat dilakukan secara anonim, guna memastikan perbaikan mutu akademik secara berkelanjutan.

### 1.2 Tujuan
* Menyediakan platform mobile yang mudah digunakan oleh mahasiswa untuk memberikan penilaian dan saran terhadap mata kuliah secara efisien.
* Memberikan laporan hasil evaluasi (rekapitulasi) kepada dosen secara terpusat, cepat, dan akurat.
* Membantu pihak admin mengelola periode evaluasi dan data referensi dengan efisien.

## 2. Target Pengguna (User Persona)
Aplikasi ini memiliki 3 tipe pengguna utama dengan hak akses yang berbeda:
1. **Admin**: Bertanggung jawab atas pengelolaan sistem secara keseluruhan, termasuk master data (user, mata kuliah, pertanyaan) dan pengaturan periode evaluasi.
2. **Dosen**: Bertindak sebagai penerima feedback. Membutuhkan akses untuk melihat hasil rekapitulasi dan detail feedback dari mahasiswa.
3. **Mahasiswa**: Pengguna utama yang memberikan evaluasi. Membutuhkan antarmuka yang cepat dan intuitif untuk mengisi kuesioner pada kelas yang diikuti.

## 3. Ruang Lingkup & Fitur Utama

### 3.1 Modul Mahasiswa (Mobile App)
* **Autentikasi**: Login dengan NIM/Email.
* **Dashboard**: Melihat ringkasan statistik (kelas aktif, perlu diisi, sudah terkirim).
* **Isi Feedback**:
  * Sistem multi-step (Penilaian, Komentar, Konfirmasi).
  * Pertanyaan tipe Skala Bintang (1-5).
  * Pertanyaan tipe Pilihan Ganda.
  * Pertanyaan tipe Esai (Komentar/Saran).
  * Dukungan opsi *Kirim sebagai Anonim* untuk melindungi identitas pelapor.
* **Riwayat**: Melihat histori feedback yang pernah disubmit pada periode sebelumnya.

### 3.2 Modul Dosen 
* **Dashboard Dosen**: Melihat daftar kelas yang diampu pada periode berjalan.
* **Rekapitulasi Feedback**:
  * Menampilkan skor rata-rata untuk parameter kuesioner berskala.
  * Menampilkan distribusi persentase untuk pertanyaan pilihan ganda.
  * Menampilkan daftar komentar/esai dari mahasiswa (menghormati privasi *anonim*).

### 3.3 Modul Admin (Backend/CMS)
* **Manajemen Pengguna**: CRUD data Mahasiswa, Dosen, dan Admin.
* **Manajemen Akademik**: CRUD data Mata Kuliah dan Kelas (mapping dosen & mahasiswa).
* **Manajemen Kuesioner (Bank Soal)**: Membuat dan mengatur daftar pertanyaan dinamis berdasarkan tipe (skala, pilihan ganda, esai).
* **Manajemen Periode**: Membuka, menutup, dan mengatur tanggal periode aktif untuk pengisian feedback.

## 4. Kebutuhan Non-Fungsional (Non-Functional Requirements)
* **Kinerja (Performance)**:
  * Waktu respon API (backend) harus cepat (< 1 detik per permintaan).
  * Interaksi UI di aplikasi mobile (terutama saat *cold start* dan form) harus terasa instan menggunakan implementasi caching (memory & local storage).
* **Keamanan (Security)**:
  * Komunikasi API wajib dilindungi dengan *Bearer Token* menggunakan standar Laravel Sanctum.
  * Integritas data anonim harus dijaga; jika opsi anonim dicentang, backend/frontend tidak boleh membocorkan NIM/Nama ke antarmuka dosen.
* **Skalabilitas**: Sistem menggunakan arsitektur RESTful murni yang memisahkan antara frontend dan backend, sehingga mendukung skalabilitas ke berbagai platform (iOS, Android, Web) di masa depan.
* **Ketersediaan (Availability)**: Mengurangi *downtime* selama periode krusial pengisian feedback dengan menggunakan driver caching yang efisien.

## 5. Arsitektur & Teknologi
* **Backend**: Laravel (PHP) dengan database MySQL/MariaDB.
* **Autentikasi**: Laravel Sanctum (Token-based).
* **Frontend Mobile**: Flutter (Dart).
* **State Management**: Riverpod (Flutter).
* **Routing**: GoRouter (Flutter).
* **Networking API**: Dio (Flutter) terintegrasi dengan Interceptors untuk token handling.

## 6. Alur Kerja Utama (Main User Flow)
1. **Persiapan**: Admin menetapkan Pertanyaan, menyiapkan Kelas, dan membuka Periode Feedback.
2. **Pengisian**: Mahasiswa login, sistem menampilkan daftar kelas yang wajib dinilai, mahasiswa mengisi kuesioner dan mensubmit (bisa dengan nama atau anonim).
3. **Pelaporan**: Dosen login, membuka kelas yang diampu, dan melihat hasil olahan (rekapitulasi) serta saran yang dikirimkan oleh mahasiswa.
