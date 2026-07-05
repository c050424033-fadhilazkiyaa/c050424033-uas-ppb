# Sistem Feedback Mahasiswa — Backend API

Laravel 13 + MySQL + Sanctum + Spatie Laravel Permission

---

## Cara Instalasi

```bash
# 1. Clone & masuk ke folder backend
cd sistem-feedback-backend

# 2. Install dependencies
composer install

# 3. Salin .env
cp .env.example .env

# 4. Generate key
php artisan key:generate

# 5. Atur koneksi database di .env
DB_DATABASE=db-uas-ppb-c050424033
DB_USERNAME=root
DB_PASSWORD=

# 6. Jalankan migrasi + seeder
php artisan migrate --seed

# 7. Jalankan server
php artisan serve
```

### Generate API Token untuk Testing (Postman/Insomnia)

```bash
# Login via API
POST http://localhost:8000/api/auth/login
{
  "email": "admin@feedback.id",
  "password": "password"
}
# Salin "token" dari response, gunakan sebagai Bearer Token
```

---

## Endpoint API

### Auth

| Method | Path | Body / Param | Keterangan |
|--------|------|-------------|------------|
| POST | `/api/auth/register` | name, email, password, password_confirmation, nim_nidn, role, angkatan?, jurusan? | Daftar sebagai mahasiswa/dosen |
| POST | `/api/auth/login` | email, password | Login, return token |
| POST | `/api/auth/logout` | — | Hapus token aktif |
| GET | `/api/auth/me` | — | Data user yang login |

**Contoh Response Login:**
```json
{
  "message": "Login berhasil.",
  "data": {
    "id": 1,
    "name": "Administrator",
    "email": "admin@feedback.id",
    "nim_nidn": "ADMIN001",
    "role": "admin"
  },
  "token": "1|abc123..."
}
```

---

### Mata Kuliah *(Admin only untuk POST/PUT/DELETE)*

| Method | Path | Body | Keterangan |
|--------|------|------|------------|
| GET | `/api/mata-kuliah` | — | Daftar mata kuliah (paginasi) |
| POST | `/api/mata-kuliah` | kode_mk, nama_mk, sks, semester | Tambah |
| GET | `/api/mata-kuliah/{id}` | — | Detail |
| PUT | `/api/mata-kuliah/{id}` | kode_mk?, nama_mk?, sks?, semester? | Edit |
| DELETE | `/api/mata-kuliah/{id}` | — | Hapus (soft delete) |

---

### Kelas *(CRUD admin, list/show semua role)*

| Method | Path | Body | Keterangan |
|--------|------|------|------------|
| GET | `/api/kelas` | — | Daftar kelas (filter otomatis per role) |
| POST | `/api/kelas` | mata_kuliah_id, dosen_id, tahun_ajaran, mahasiswa_ids[]? | Tambah |
| GET | `/api/kelas/{id}` | — | Detail |
| PUT | `/api/kelas/{id}` | ... | Edit |
| DELETE | `/api/kelas/{id}` | — | Hapus |

**Contoh Response Kelas (mahasiswa):**
```json
{
  "data": [{
    "id": 1,
    "tahun_ajaran": "2024/2025 Ganjil",
    "mata_kuliah": { "nama_mk": "Pemrograman Web", "sks": 3 },
    "dosen": { "name": "Dr. Budi" },
    "jumlah_mahasiswa": 10,
    "sudah_feedback": false
  }]
}
```

---

### Pertanyaan *(CRUD admin, list/show semua role)*

| Method | Path | Body | Keterangan |
|--------|------|------|------------|
| GET | `/api/pertanyaan` | — | Daftar pertanyaan aktif |
| POST | `/api/pertanyaan` | kategori, tipe, isi_pertanyaan, opsi_jawaban[]?, urutan?, is_aktif? | Tambah |
| GET | `/api/pertanyaan/{id}` | — | Detail |
| PUT | `/api/pertanyaan/{id}` | ... | Edit |
| DELETE | `/api/pertanyaan/{id}` | — | Hapus |

---

### Periode Feedback *(CRUD admin)*

| Method | Path | Body | Keterangan |
|--------|------|------|------------|
| GET | `/api/periode-feedback` | — | Daftar semua periode |
| GET | `/api/periode-feedback/aktif` | — | Periode yang sedang berjalan |
| POST | `/api/periode-feedback` | nama_periode, tanggal_mulai, tanggal_selesai, is_aktif? | Tambah |
| GET | `/api/periode-feedback/{id}` | — | Detail |
| PUT | `/api/periode-feedback/{id}` | ... | Edit |
| DELETE | `/api/periode-feedback/{id}` | — | Hapus |

---

### Feedback *(Mahasiswa only)*

| Method | Path | Body | Keterangan |
|--------|------|------|------------|
| POST | `/api/feedback` | kelas_id, periode_id, is_anonim?, jawaban[{pertanyaan_id, jawaban}] | Submit feedback |
| GET | `/api/feedback/riwayat` | — | Riwayat feedback mahasiswa yang login |

**Contoh Request Submit:**
```json
{
  "kelas_id": 1,
  "periode_id": 1,
  "is_anonim": false,
  "jawaban": [
    { "pertanyaan_id": 1, "jawaban": "4" },
    { "pertanyaan_id": 7, "jawaban": "Diskusi Kelompok" },
    { "pertanyaan_id": 12, "jawaban": "Tolong perbanyak studi kasus nyata." }
  ]
}
```

---

### Rekap

| Method | Path | Params | Role | Keterangan |
|--------|------|--------|------|------------|
| GET | `/api/rekap/kelas/{kelas_id}` | ?periode_id={id} | Dosen, Admin | Rekap per kelas |
| GET | `/api/rekap/semua` | ?periode_id={id} | Admin | Rekap semua kelas |

**Contoh Response Rekap Kelas:**
```json
{
  "data": {
    "kelas": { "id": 1, "tahun_ajaran": "..." },
    "periode": { "nama_periode": "Periode UAS 2024/2025" },
    "total_responden": 15,
    "rekap_skala": [
      { "pertanyaan": "Kejelasan penyampaian?", "rata_rata": 4.2, "jumlah": 15 }
    ],
    "rekap_pilihan_ganda": [
      {
        "pertanyaan": "Metode pembelajaran?",
        "opsi": ["Ceramah","Diskusi Kelompok","Project-Based","Studi Kasus"],
        "distribusi": { "Ceramah": 5, "Diskusi Kelompok": 8, "Project-Based": 2 }
      }
    ],
    "rekap_esai": [
      { "pertanyaan": "Saran untuk dosen?", "jawaban": ["Lebih banyak praktik", "..."] }
    ]
  }
}
```

---

## Akun Seeder Default

| Role | Email | Password |
|------|-------|----------|
| Admin | admin@feedback.id | password |
| Dosen (5) | dosen1@... | password |
| Mahasiswa (30) | mhs1@... | password |

> Cek database setelah seeder untuk mendapatkan email yang ter-generate.

---

## Menjalankan Test

```bash
php artisan test
# atau spesifik:
php artisan test tests/Feature/AuthTest.php
php artisan test tests/Feature/FeedbackTest.php
php artisan test tests/Feature/RekapTest.php
```
