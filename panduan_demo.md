# 📢 Panduan Demonstrasi Sistem Feedback Mahasiswa

Dokumen ini adalah skenario (naskah) panduan yang dirancang untuk membantu Anda mendemonstrasikan aplikasi kepada dosen penilai atau klien secara profesional dan terstruktur.

---

## 🛠️ Persiapan Sebelum Demo
1. Pastikan **Backend (Laravel)** sudah berjalan:
   ```bash
   php artisan serve
   ```
2. Pastikan **Frontend (Flutter)** sudah berjalan (di Chrome atau Emulator):
   ```bash
   flutter run -d chrome
   ```
3. **Akun Uji Coba (Semua Password: `password`)**

   | Role | Nama | NIM/NIDN | Email |
   |------|------|----------|-------|
   | **Mahasiswa** | Muhammad Fadhil Azkiya | `C050424033` | `fadhil@feedback.id` |
   | **Mahasiswa** | Ahmad Rizki Pratama | `C050424001` | `rizki.pratama@feedback.id` |
   | **Mahasiswa** | Siti Nurhaliza | `C050424002` | `siti.nurhaliza@feedback.id` |
   | **Mahasiswa** | Budi Santoso | `C050424003` | `budi.santoso@feedback.id` |
   | **Mahasiswa** | Dewi Anggraini | `C050424004` | `dewi.anggraini@feedback.id` |
   | **Mahasiswa** | Eko Prasetyo | `C050424005` | `eko.prasetyo@feedback.id` |
   | **Mahasiswa** | Fitri Ramadhani | `C050424006` | `fitri.ramadhani@feedback.id` |
   | **Mahasiswa** | Galih Permana | `C050424007` | `galih.permana@feedback.id` |
   | **Mahasiswa** | Hana Safitri | `C050424008` | `hana.safitri@feedback.id` |
   | **Mahasiswa** | Irfan Maulana | `C050424009` | `irfan.maulana@feedback.id` |
   | **Mahasiswa** | Joko Widodo Putra | `C050424010` | `joko.putra@feedback.id` |
   | **Mahasiswa** | Kartika Sari | `C050424011` | `kartika.sari@feedback.id` |
   | **Mahasiswa** | Lukman Hakim | `C050424012` | `lukman.hakim@feedback.id` |
   | **Mahasiswa** | Mega Puspita | `C050424013` | `mega.puspita@feedback.id` |
   | **Mahasiswa** | Nanda Kurniawan | `C050424014` | `nanda.kurniawan@feedback.id` |
   | **Mahasiswa** | Oktavia Putri | `C050424015` | `oktavia.putri@feedback.id` |
   | **Mahasiswa** | Putra Ramadhan | `C050424016` | `putra.ramadhan@feedback.id` |
   | **Mahasiswa** | Qori Aisyah | `C050424017` | `qori.aisyah@feedback.id` |
   | **Mahasiswa** | Rina Wulandari | `C050424018` | `rina.wulandari@feedback.id` |
   | **Mahasiswa** | Surya Dharma | `C050424019` | `surya.dharma@feedback.id` |
   | **Mahasiswa** | Taufik Hidayat | `C050424020` | `taufik.hidayat@feedback.id` |
   | **Mahasiswa** | Ulfa Maharani | `C050424021` | `ulfa.maharani@feedback.id` |
   | **Mahasiswa** | Vina Oktaviani | `C050424022` | `vina.oktaviani@feedback.id` |
   | **Mahasiswa** | Wahyu Firmansyah | `C050424023` | `wahyu.firmansyah@feedback.id` |
   | **Mahasiswa** | Xena Putri Maharani | `C050424024` | `xena.maharani@feedback.id` |
   | **Mahasiswa** | Yoga Aditya Pratama | `C050424025` | `yoga.aditya@feedback.id` |
   | **Mahasiswa** | Zahra Aulia Rahman | `C050424026` | `zahra.aulia@feedback.id` |
   | **Mahasiswa** | Arif Budiman | `C050424027` | `arif.budiman@feedback.id` |
   | **Mahasiswa** | Bella Kusuma Dewi | `C050424028` | `bella.kusuma@feedback.id` |
   | **Dosen** (Sistem Enterprise) | Frista Rizky Rinandi, S.Kom., M.Kom. | — | `frista.rinandi@feedback.id` |
   | **Dosen** (Keamanan Jaringan) | Dr. Kun Nursyaiful Priyo Pamungkas, S.Kom., M.Kom. | — | `kun.pamungkas@feedback.id` |
   | **Dosen** (Mobile Cloud Computing) | Koes Wiyatmoko | — | `koes.wiyatmoko@feedback.id` |
   | **Dosen** (PAPB) | Arifin Noor Asyikin, ST, MT | — | `arifin.asyikin@feedback.id` |
   | **Dosen** (Data Mining) | Nitami Lestari Putri, S.Kom., M.Kom | — | `nitami.putri@feedback.id` |
   | **Dosen** (Kartografi) | Agus Setiyo Budi Nugroho | — | `agus.nugroho@feedback.id` |
   | **Dosen** (Desain Interaksi) | Ahmad Yusuf, M.Kom. | — | `ahmad.yusuf@feedback.id` |
   | **Dosen** (ADSI Kota Cerdas) | Reza Fauzan | — | `reza.fauzan@feedback.id` |
   | **Admin** | Administrator | — | `admin@feedback.id` |

---

## 🎬 Skenario Demonstrasi

### Sesi 1: Menunjukkan Aplikasi dari Sisi Mahasiswa
*Tujuan: Memperlihatkan bahwa mahasiswa hanya bisa melihat kelasnya, mengisi kuesioner dinamis, dan melihat riwayat.*

1. **Buka Aplikasi dan Login**
   - Masukkan Email: `fadhil@feedback.id`
   - Masukkan Password: `password`
   - Klik **Login**.

2. **Beranda Mahasiswa**
   - *Jelaskan*: "Sistem langsung mengenali bahwa pengguna ini adalah mahasiswa dan menampilkannya di *dashboard* Mahasiswa. Di sini, mahasiswa hanya bisa melihat **kelas yang mereka ikuti saja**."
   - *Tunjukkan*: Daftar 8 kelas semester 4 (Sistem Enterprise, Keamanan Jaringan, Mobile Cloud Computing, PAPB, Data Mining, Kartografi, Desain Interaksi, ADSI Kota Cerdas). Pilih salah satu kelas yang tombolnya berwarna ungu (**"Isi Feedback"**).

3. **Mengisi Form Feedback**
   - *Jelaskan*: "Pertanyaan yang muncul ini **dinamis** dan diambil langsung dari *database* (API). Terdapat berbagai jenis pertanyaan: Skala 1-5, Pilihan Ganda, dan Jawaban Esai panjang."
   - *Tunjukkan*: Isi semua pertanyaan secara acak.
   - *Highlight Fitur Anonim*: "Sistem kami juga memfasilitasi mahasiswa yang ingin memberikan kritik tanpa takut identitasnya diketahui, cukup dengan mengaktifkan fitur *toggle* **Kirim sebagai Anonim** di bagian bawah."
   - Klik **Kirim Feedback**.

4. **Validasi & Riwayat**
   - *Tunjukkan*: Setelah berhasil dikirim, tombol pada kelas tersebut di *dashboard* akan berubah menjadi abu-abu (**Selesai**), mencegah *double-submit* pada periode yang sama.
   - *Tunjukkan*: Buka tab menu bawah ➔ **Riwayat**. Perlihatkan bahwa *feedback* yang baru saja dibuat sudah terekam di sistem.
   - Tekan tombol **Logout**.

---

### Sesi 2: Menunjukkan Aplikasi dari Sisi Dosen
*Tujuan: Memperlihatkan agregasi dan visualisasi data yang mempermudah dosen membaca hasil evaluasi secara ringkas.*

1. **Login sebagai Dosen**
   - Masukkan Email: `arifin.asyikin@feedback.id` *(Dosen PAPB)*
   - Masukkan Password: `password`
   - Klik **Login**.

2. **Beranda Dosen**
   - *Jelaskan*: "Aplikasi otomatis memisahkan *interface* berdasarkan role. Dosen hanya melihat kelas-kelas yang menjadi tanggung jawabnya."
   - *Tunjukkan*: Klik tombol **"Lihat Rekap"** pada kelas Pemrograman Aplikasi Perangkat Bergerak (4A).

3. **Membaca Hasil Visualisasi (Dashboard Rekapitulasi)**
   - *Highlight Visualisasi*: "Untuk mempermudah dosen membaca evaluasi, sistem tidak menampilkan data mentah, melainkan visualisasi interaktif."
   - *Tunjukkan*:
     - **Bar Chart (Grafik Batang)**: "Ini menunjukkan rata-rata nilai skala 1-5 untuk indikator seperti kepuasan, fasilitas, dll."
     - **Pie Chart (Grafik Lingkaran)**: "Di-generate otomatis dari pertanyaan pilihan ganda, sehingga dosen tahu mayoritas metode pembelajaran mana yang disukai mahasiswa."
     - **Daftar Esai/Kritik**: "Di bagian paling bawah, dosen bisa membaca saran dan keluhan secara spesifik. Jika mahasiswa tadi menekan fitur Anonim, maka namanya akan disamarkan di sini."
   - Tekan tombol **Logout**.

---

### Sesi 3 (Opsional): Validasi API & Backend (Postman)
*Tujuan: Meyakinkan audiens bahwa aplikasi didukung oleh API terpusat yang aman.*

1. **Keamanan Data (Token Based)**
   - *Jelaskan*: "Sistem ini menggunakan Laravel Sanctum. Setiap request dilindungi, artinya mahasiswa A tidak bisa mengirim feedback untuk kelas milik mahasiswa B melalui trik bypass URL, karena dicegah di level Controller backend."
2. **Fleksibilitas Database**
   - *Jelaskan*: "Tabel pertanyaan dan jawaban dibuat terpisah (polymorphic design). Artinya, admin fakultas bisa sewaktu-waktu menambah indikator kuesioner baru tanpa harus membongkar ulang struktur kode Flutter."

---

### 🎊 Penutup Demo
"Dengan sistem ini, evaluasi pembelajaran menjadi sangat mudah diakses lewat genggaman (*mobile*), aman (bisa anonim), dan datanya otomatis menjadi visualisasi grafik yang siap dibaca oleh dosen untuk peningkatan mutu semester berikutnya."
