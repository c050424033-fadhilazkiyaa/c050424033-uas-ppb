# 📘 Panduan Lengkap Web Service — Sistem Feedback Mahasiswa

> **Laravel 13 · PHP 8.3+ · MySQL · Sanctum Authentication**

---

## 📋 Daftar Isi

1. [Instalasi & Setup](#1-instalasi--setup)
2. [Struktur Database](#2-struktur-database)
3. [Autentikasi (Sanctum)](#3-autentikasi-sanctum)
4. [Daftar Endpoint API](#4-daftar-endpoint-api)
5. [Format Response JSON](#5-format-response-json)
6. [Detail Endpoint & Contoh Request/Response](#6-detail-endpoint--contoh-requestresponse)
7. [Panduan Testing dengan Postman](#7-panduan-testing-dengan-postman)
8. [Contoh Kode Flutter (package http)](#8-contoh-kode-flutter-package-http)
9. [Akun Uji Coba (Seeder)](#9-akun-uji-coba-seeder)
10. [Error Handling](#10-error-handling)

---

## 1. Instalasi & Setup

### Prasyarat
- PHP 8.3+
- Composer
- MySQL
- Node.js & NPM (untuk asset frontend)

### Langkah Instalasi

```bash
# 1. Clone repository
git clone <url-repo>
cd uas-ppb-c050424033-backend

# 2. Install dependensi PHP
composer install

# 3. Salin file environment
cp .env.example .env

# 4. Generate application key
php artisan key:generate

# 5. Konfigurasi database di file .env
# Edit baris berikut sesuai konfigurasi MySQL Anda:
# DB_CONNECTION=mysql
# DB_HOST=127.0.0.1
# DB_PORT=3306
# DB_DATABASE=db-uas-ppb-c050424033
# DB_USERNAME=root
# DB_PASSWORD=

# 6. Buat database di MySQL
mysql -u root -e "CREATE DATABASE IF NOT EXISTS \`db-uas-ppb-c050424033\`"

# 7. Jalankan migrasi
php artisan migrate

# 8. Jalankan seeder (mengisi data demo)
php artisan db:seed

# 9. Jalankan server
php artisan serve
```

Server akan berjalan di `http://127.0.0.1:8000`

Base URL API: `http://127.0.0.1:8000/api`

---

## 2. Struktur Database

### Entity Relationship Diagram

```
┌──────────────┐       ┌──────────────┐       ┌──────────────────┐
│    users     │       │  mata_kuliah │       │ periode_feedback │
│──────────────│       │──────────────│       │──────────────────│
│ id           │       │ id           │       │ id               │
│ name         │       │ kode_mk      │       │ nama_periode     │
│ email        │       │ nama_mk      │       │ tanggal_mulai    │
│ password     │       │ sks          │       │ tanggal_selesai   │
│ nim_nidn     │       │ semester     │       │ is_aktif         │
│ angkatan     │       │ timestamps   │       │ timestamps       │
│ jurusan      │       │ soft_deletes │       └────────┬─────────┘
│ timestamps   │       └──────┬───────┘                │
└──┬───┬───────┘              │                        │
   │   │                      │                        │
   │   │    ┌─────────────────┴──────┐                 │
   │   │    │        kelas           │                 │
   │   │    │────────────────────────│                 │
   │   │    │ id                     │                 │
   │   ├────│ dosen_id (FK→users)    │                 │
   │   │    │ mata_kuliah_id (FK)    │                 │
   │   │    │ tahun_ajaran           │                 │
   │   │    │ timestamps             │                 │
   │   │    │ soft_deletes           │                 │
   │   │    └──┬──────────┬──────────┘                 │
   │   │       │          │                            │
   │   │       │    ┌─────┴──────────┐                 │
   │   │       │    │kelas_mahasiswa │                 │
   │   │       │    │────────────────│                 │
   │   └───────│────│ mahasiswa_id   │                 │
   │           │    │ kelas_id       │                 │
   │           │    │ timestamps     │                 │
   │           │    └────────────────┘                 │
   │           │                                       │
   │     ┌─────┴──────────────────────┐                │
   │     │       feedbacks            │                │
   │     │────────────────────────────│                │
   │     │ id                         │                │
   ├─────│ mahasiswa_id (FK→users)    │                │
   │     │ kelas_id (FK→kelas)        │                │
   │     │ periode_id (FK→periode)    │────────────────┘
   │     │ is_anonim                  │
   │     │ timestamps                 │
   │     └──────────┬─────────────────┘
   │                │
   │     ┌──────────┴─────────────────┐    ┌────────────────┐
   │     │   jawaban_feedbacks        │    │   pertanyaan   │
   │     │────────────────────────────│    │────────────────│
   │     │ id                         │    │ id             │
   │     │ feedback_id (FK)           │    │ kategori       │
   │     │ pertanyaan_id (FK)─────────│────│ tipe           │
   │     │ jawaban                    │    │ isi_pertanyaan │
   │     │ timestamps                 │    │ opsi_jawaban   │
   │     └────────────────────────────┘    │ urutan         │
   │                                       │ is_aktif       │
   │     ┌────────────────────────────┐    │ timestamps     │
   │     │ personal_access_tokens     │    └────────────────┘
   │     │────────────────────────────│
   │     │ id                         │
   └─────│ tokenable (morph→users)    │
         │ name                       │
         │ token                      │
         │ abilities                  │
         │ last_used_at               │
         │ expires_at                 │
         │ timestamps                 │
         └────────────────────────────┘
```

### Tabel Utama

| Tabel | Deskripsi |
|-------|-----------|
| `users` | Menyimpan data admin, dosen, dan mahasiswa |
| `mata_kuliah` | Master data mata kuliah |
| `kelas` | Kelas yang menghubungkan mata kuliah dengan dosen |
| `kelas_mahasiswa` | Pivot: mahasiswa yang terdaftar di kelas |
| `pertanyaan` | Daftar pertanyaan feedback (skala 1-5, pilihan ganda, esai) |
| `periode_feedback` | Periode waktu pengisian feedback |
| `feedbacks` | Header feedback yang dikirim mahasiswa |
| `jawaban_feedbacks` | Detail jawaban per pertanyaan |
| `personal_access_tokens` | Token autentikasi Sanctum |

### Relasi Eloquent

| Model | Relasi | Target |
|-------|--------|--------|
| `User` | `hasMany` | `Kelas` (sebagai dosen) |
| `User` | `belongsToMany` | `Kelas` (sebagai mahasiswa, via `kelas_mahasiswa`) |
| `User` | `hasMany` | `Feedback` |
| `Kelas` | `belongsTo` | `MataKuliah`, `User` (dosen) |
| `Kelas` | `belongsToMany` | `User` (mahasiswa) |
| `Kelas` | `hasMany` | `Feedback` |
| `Feedback` | `belongsTo` | `User`, `Kelas`, `PeriodeFeedback` |
| `Feedback` | `hasMany` | `JawabanFeedback` |
| `JawabanFeedback` | `belongsTo` | `Feedback`, `Pertanyaan` |

---

## 3. Autentikasi (Sanctum)

Sistem menggunakan **Laravel Sanctum** dengan **Bearer Token**.

### Alur Autentikasi

1. **Register** → `POST /api/auth/register` → mendapat `token`
2. **Login** → `POST /api/auth/login` → mendapat `token`
3. **Akses endpoint terproteksi** → sertakan header `Authorization: Bearer {token}`
4. **Logout** → `POST /api/auth/logout` → token dihapus

### Header yang Dibutuhkan

```
Accept: application/json
Content-Type: application/json
Authorization: Bearer {token}
```

### Role & Hak Akses

| Role | Hak Akses |
|------|-----------|
| `admin` | Semua endpoint, kelola master data |
| `dosen` | Lihat kelas yang diajar, lihat rekap feedback kelas sendiri |
| `mahasiswa` | Lihat kelas yang diikuti, submit feedback, lihat riwayat |

---

## 4. Daftar Endpoint API

### Auth (Publik — Tanpa Token)

| Method | Endpoint | Deskripsi |
|--------|----------|-----------|
| `POST` | `/api/auth/register` | Registrasi user baru |
| `POST` | `/api/auth/login` | Login dan dapatkan token |

### Auth (Butuh Token)

| Method | Endpoint | Deskripsi |
|--------|----------|-----------|
| `POST` | `/api/auth/logout` | Logout (hapus token) |
| `GET` | `/api/auth/me` | Lihat profil user yang login |

### Mata Kuliah (Admin Only — CRUD)

| Method | Endpoint | Deskripsi |
|--------|----------|-----------|
| `GET` | `/api/mata-kuliah` | Lihat semua mata kuliah |
| `POST` | `/api/mata-kuliah` | Tambah mata kuliah baru |
| `GET` | `/api/mata-kuliah/{id}` | Detail mata kuliah |
| `PUT` | `/api/mata-kuliah/{id}` | Update mata kuliah |
| `DELETE` | `/api/mata-kuliah/{id}` | Hapus mata kuliah |

### Kelas (Admin: CRUD, Semua Role: Read)

| Method | Endpoint | Deskripsi |
|--------|----------|-----------|
| `GET` | `/api/kelas` | Lihat kelas (sesuai role) |
| `POST` | `/api/kelas` | Tambah kelas (Admin) |
| `GET` | `/api/kelas/{id}` | Detail kelas |
| `PUT` | `/api/kelas/{id}` | Update kelas (Admin) |
| `DELETE` | `/api/kelas/{id}` | Hapus kelas (Admin) |

### Pertanyaan (Admin: CRUD, Semua Role: Read)

| Method | Endpoint | Deskripsi |
|--------|----------|-----------|
| `GET` | `/api/pertanyaan` | Lihat pertanyaan aktif |
| `POST` | `/api/pertanyaan` | Tambah pertanyaan (Admin) |
| `GET` | `/api/pertanyaan/{id}` | Detail pertanyaan |
| `PUT` | `/api/pertanyaan/{id}` | Update pertanyaan (Admin) |
| `DELETE` | `/api/pertanyaan/{id}` | Hapus pertanyaan (Admin) |

### Periode Feedback (Admin: CRUD, Semua Role: Read)

| Method | Endpoint | Deskripsi |
|--------|----------|-----------|
| `GET` | `/api/periode-feedback` | Lihat semua periode |
| `GET` | `/api/periode-feedback/aktif` | Lihat periode aktif saat ini |
| `POST` | `/api/periode-feedback` | Tambah periode (Admin) |
| `GET` | `/api/periode-feedback/{id}` | Detail periode |
| `PUT` | `/api/periode-feedback/{id}` | Update periode (Admin) |
| `DELETE` | `/api/periode-feedback/{id}` | Hapus periode (Admin) |

### Feedback (Mahasiswa)

| Method | Endpoint | Deskripsi |
|--------|----------|-----------|
| `POST` | `/api/feedback` | Submit feedback |
| `GET` | `/api/feedback/riwayat` | Lihat riwayat feedback sendiri |

### Rekap (Dosen & Admin)

| Method | Endpoint | Deskripsi |
|--------|----------|-----------|
| `GET` | `/api/rekap/kelas/{kelas_id}?periode_id={id}` | Rekap per kelas |
| `GET` | `/api/rekap/semua?periode_id={id}` | Rekap semua kelas (Admin) |

---

## 5. Format Response JSON

### Response Sukses

```json
{
    "success": true,
    "message": "Berhasil.",
    "data": { ... }
}
```

### Response Sukses dengan Pagination

```json
{
    "success": true,
    "message": "Data berhasil diambil.",
    "data": [ ... ],
    "meta": {
        "current_page": 1,
        "last_page": 5,
        "per_page": 20,
        "total": 100
    }
}
```

### Response Error

```json
{
    "success": false,
    "message": "Terjadi kesalahan.",
    "errors": { ... }
}
```

### Response Validasi Gagal (422)

```json
{
    "success": false,
    "message": "Validasi gagal.",
    "errors": {
        "email": ["Email wajib diisi."],
        "password": ["Password minimal 6 karakter."]
    }
}
```

---

## 6. Detail Endpoint & Contoh Request/Response

### 6.1 Register

**POST** `/api/auth/register`

**Request Body:**
```json
{
    "name": "Muhammad Fadhil Azkiya",
    "email": "fadhil@feedback.id",
    "password": "password",
    "password_confirmation": "password",
    "nim_nidn": "C050424033",
    "role": "mahasiswa",
    "angkatan": 2024,
    "jurusan": "Sistem Informasi Kota Cerdas"
}
```

**Response (201):**
```json
{
    "success": true,
    "message": "Registrasi berhasil.",
    "data": {
        "user": {
            "id": 1,
            "name": "Muhammad Fadhil Azkiya",
            "email": "fadhil@feedback.id",
            "nim_nidn": "C050424033",
            "angkatan": 2024,
            "jurusan": "Sistem Informasi Kota Cerdas",
            "role": "mahasiswa",
            "created_at": "2025-07-04 12:00:00"
        },
        "token": "1|abc123def456..."
    }
}
```

---

### 6.2 Login

**POST** `/api/auth/login`

**Request Body:**
```json
{
    "email": "fadhil@feedback.id",
    "password": "password"
}
```

**Response Sukses (200):**
```json
{
    "success": true,
    "message": "Login berhasil.",
    "data": {
        "user": {
            "id": 1,
            "name": "Muhammad Fadhil Azkiya",
            "email": "fadhil@feedback.id",
            "nim_nidn": "C050424033",
            "angkatan": 2024,
            "jurusan": "Sistem Informasi Kota Cerdas",
            "role": "mahasiswa",
            "created_at": "2025-07-04 12:00:00"
        },
        "token": "2|xyz789abc012..."
    }
}
```

**Response Gagal (401):**
```json
{
    "success": false,
    "message": "Email atau password salah."
}
```

---

### 6.3 Logout

**POST** `/api/auth/logout`

**Header:** `Authorization: Bearer {token}`

**Response (200):**
```json
{
    "success": true,
    "message": "Logout berhasil."
}
```

---

### 6.4 Profil (Me)

**GET** `/api/auth/me`

**Header:** `Authorization: Bearer {token}`

**Response (200):**
```json
{
    "success": true,
    "message": "Profil berhasil diambil.",
    "data": {
        "id": 1,
        "name": "Muhammad Fadhil Azkiya",
        "email": "fadhil@feedback.id",
        "nim_nidn": "C050424033",
        "angkatan": 2024,
        "jurusan": "Sistem Informasi Kota Cerdas",
        "role": "mahasiswa",
        "created_at": "2025-07-04 12:00:00"
    }
}
```

---

### 6.5 Kelas — GET All

**GET** `/api/kelas`

**Header:** `Authorization: Bearer {token}`

**Response (200):**
```json
{
    "success": true,
    "message": "Data kelas berhasil diambil.",
    "data": [
        {
            "id": 1,
            "tahun_ajaran": "2025 Genap",
            "mata_kuliah": {
                "id": 1,
                "kode_mk": "SI401",
                "nama_mk": "Sistem Enterprise",
                "sks": 3,
                "semester": 4,
                "created_at": "2025-07-04 12:00:00"
            },
            "dosen": {
                "id": 2,
                "name": "Frista Rizky Rinandi, S.Kom., M.Kom.",
                "email": "frista.rinandi@feedback.id",
                "nim_nidn": "DSN001",
                "angkatan": null,
                "jurusan": "Sistem Informasi Kota Cerdas",
                "role": "dosen",
                "created_at": "2025-07-04 12:00:00"
            },
            "jumlah_mahasiswa": 15,
            "sudah_feedback": false,
            "created_at": "2025-07-04 12:00:00"
        }
    ],
    "meta": {
        "current_page": 1,
        "last_page": 1,
        "per_page": 20,
        "total": 8
    }
}
```

---

### 6.6 Kelas — POST (Admin)

**POST** `/api/kelas`

**Header:** `Authorization: Bearer {token_admin}`

**Request Body:**
```json
{
    "mata_kuliah_id": 1,
    "dosen_id": 2,
    "tahun_ajaran": "2025 Genap",
    "mahasiswa_ids": [10, 11, 12, 13]
}
```

**Response (201):**
```json
{
    "success": true,
    "message": "Kelas berhasil dibuat.",
    "data": {
        "id": 9,
        "tahun_ajaran": "2025 Genap",
        "mata_kuliah": { ... },
        "dosen": { ... },
        "jumlah_mahasiswa": 4,
        "created_at": "2025-07-04 12:00:00"
    }
}
```

---

### 6.7 Kelas — PUT (Admin)

**PUT** `/api/kelas/9`

**Header:** `Authorization: Bearer {token_admin}`

**Request Body:**
```json
{
    "mata_kuliah_id": 1,
    "dosen_id": 3,
    "tahun_ajaran": "2025 Genap",
    "mahasiswa_ids": [10, 11, 12]
}
```

**Response (200):**
```json
{
    "success": true,
    "message": "Kelas berhasil diperbarui.",
    "data": { ... }
}
```

---

### 6.8 Kelas — DELETE (Admin)

**DELETE** `/api/kelas/9`

**Header:** `Authorization: Bearer {token_admin}`

**Response (200):**
```json
{
    "success": true,
    "message": "Kelas berhasil dihapus."
}
```

---

### 6.9 Pertanyaan — GET All

**GET** `/api/pertanyaan`

**Header:** `Authorization: Bearer {token}`

**Response (200):**
```json
{
    "success": true,
    "message": "Data pertanyaan berhasil diambil.",
    "data": [
        {
            "id": 1,
            "kategori": "Penyampaian Materi",
            "tipe": "skala_1_5",
            "isi_pertanyaan": "Bagaimana kejelasan penyampaian materi oleh dosen?",
            "opsi_jawaban": null,
            "urutan": 1,
            "is_aktif": true
        },
        {
            "id": 7,
            "kategori": "Metode Pembelajaran",
            "tipe": "pilihan_ganda",
            "isi_pertanyaan": "Metode pembelajaran yang paling sering digunakan dosen adalah?",
            "opsi_jawaban": ["Ceramah", "Diskusi Kelompok", "Project-Based", "Studi Kasus"],
            "urutan": 7,
            "is_aktif": true
        },
        {
            "id": 12,
            "kategori": "Saran",
            "tipe": "esai",
            "isi_pertanyaan": "Apa saran Anda untuk meningkatkan kualitas pengajaran dosen?",
            "opsi_jawaban": null,
            "urutan": 12,
            "is_aktif": true
        }
    ],
    "meta": { ... }
}
```

---

### 6.10 Submit Feedback

**POST** `/api/feedback`

**Header:** `Authorization: Bearer {token_mahasiswa}`

**Request Body:**
```json
{
    "kelas_id": 1,
    "periode_id": 1,
    "is_anonim": false,
    "jawaban": [
        { "pertanyaan_id": 1, "jawaban": "4" },
        { "pertanyaan_id": 2, "jawaban": "5" },
        { "pertanyaan_id": 3, "jawaban": "4" },
        { "pertanyaan_id": 4, "jawaban": "5" },
        { "pertanyaan_id": 5, "jawaban": "3" },
        { "pertanyaan_id": 6, "jawaban": "4" },
        { "pertanyaan_id": 7, "jawaban": "Diskusi Kelompok" },
        { "pertanyaan_id": 8, "jawaban": "Slide PowerPoint" },
        { "pertanyaan_id": 9, "jawaban": "Keduanya" },
        { "pertanyaan_id": 10, "jawaban": "Selalu tepat waktu" },
        { "pertanyaan_id": 11, "jawaban": "Slide dosen" },
        { "pertanyaan_id": 12, "jawaban": "Dosen sangat komunikatif" },
        { "pertanyaan_id": 13, "jawaban": "Materi tentang Flutter perlu diperdalam" },
        { "pertanyaan_id": 14, "jawaban": "Tidak ada kendala berarti" },
        { "pertanyaan_id": 15, "jawaban": "Semoga ada project nyata" }
    ]
}
```

**Response Sukses (201):**
```json
{
    "success": true,
    "message": "Feedback berhasil dikirim. Terima kasih!"
}
```

**Response Gagal — Double Submit (422):**
```json
{
    "success": false,
    "message": "Anda sudah mengisi feedback untuk kelas ini pada periode ini."
}
```

**Response Gagal — Periode Tidak Aktif (422):**
```json
{
    "success": false,
    "message": "Periode feedback tidak aktif atau sudah berakhir."
}
```

---

### 6.11 Riwayat Feedback

**GET** `/api/feedback/riwayat`

**Header:** `Authorization: Bearer {token_mahasiswa}`

**Response (200):**
```json
{
    "success": true,
    "message": "Riwayat feedback berhasil diambil.",
    "data": [
        {
            "id": 1,
            "is_anonim": false,
            "mahasiswa": {
                "id": 10,
                "name": "Muhammad Fadhil Azkiya",
                "email": "fadhil@feedback.id"
            },
            "kelas": {
                "id": 1,
                "tahun_ajaran": "2025 Genap",
                "mata_kuliah": { "nama_mk": "Sistem Enterprise" },
                "dosen": { "name": "Frista Rizky Rinandi, S.Kom., M.Kom." }
            },
            "periode": {
                "id": 1,
                "nama_periode": "Periode UAS 2025 Genap"
            },
            "jawaban": [
                {
                    "pertanyaan_id": 1,
                    "isi_pertanyaan": "Bagaimana kejelasan penyampaian materi?",
                    "tipe": "skala_1_5",
                    "jawaban": "4"
                }
            ],
            "created_at": "2025-07-04 12:00:00"
        }
    ],
    "meta": {
        "current_page": 1,
        "last_page": 1,
        "per_page": 10,
        "total": 1
    }
}
```

---

### 6.12 Rekap Kelas

**GET** `/api/rekap/kelas/4?periode_id=1`

**Header:** `Authorization: Bearer {token_dosen_atau_admin}`

**Response (200):**
```json
{
    "success": true,
    "message": "Rekap feedback kelas berhasil diambil.",
    "data": {
        "kelas": {
            "id": 4,
            "tahun_ajaran": "2025 Genap",
            "mata_kuliah": { "nama_mk": "Pemrograman Aplikasi Perangkat Bergerak" },
            "dosen": { "name": "Arifin Noor Asyikin, ST, MT" }
        },
        "periode": {
            "id": 1,
            "nama_periode": "Periode UAS 2025 Genap"
        },
        "total_responden": 12,
        "rekap_skala": [
            {
                "pertanyaan": "Bagaimana kejelasan penyampaian materi oleh dosen?",
                "rata_rata": 4.25,
                "jumlah": 12
            }
        ],
        "rekap_pilihan_ganda": [
            {
                "pertanyaan": "Metode pembelajaran yang paling sering digunakan?",
                "opsi": ["Ceramah", "Diskusi Kelompok", "Project-Based", "Studi Kasus"],
                "distribusi": {
                    "Project-Based": 7,
                    "Diskusi Kelompok": 3,
                    "Ceramah": 2
                }
            }
        ],
        "rekap_esai": [
            {
                "pertanyaan": "Apa saran Anda?",
                "jawaban": [
                    "Sangat menyenangkan, lanjutkan!",
                    "Perlu lebih banyak praktik",
                    "Sudah bagus"
                ]
            }
        ]
    }
}
```

---

### 6.13 Mata Kuliah — CRUD (Admin)

**POST** `/api/mata-kuliah`
```json
{
    "kode_mk": "SI409",
    "nama_mk": "Kecerdasan Buatan",
    "sks": 3,
    "semester": 5
}
```

**PUT** `/api/mata-kuliah/9`
```json
{
    "nama_mk": "Kecerdasan Buatan Lanjut",
    "sks": 4
}
```

**DELETE** `/api/mata-kuliah/9`

---

### 6.14 Periode Feedback — CRUD (Admin)

**POST** `/api/periode-feedback`
```json
{
    "nama_periode": "Periode UTS 2025 Genap",
    "tanggal_mulai": "2025-04-01",
    "tanggal_selesai": "2025-04-14",
    "is_aktif": true
}
```

---

## 7. Panduan Testing dengan Postman

### Step-by-Step

#### 1. Setup Environment Postman

Buat variable di Postman:
- `base_url` = `http://127.0.0.1:8000/api`
- `token` = _(kosong, akan diisi setelah login)_

#### 2. Login

```
POST {{base_url}}/auth/login
Body (raw JSON):
{
    "email": "fadhil@feedback.id",
    "password": "password"
}
```

Salin nilai `data.token` dari response → simpan ke variable `token`.

#### 3. Set Authorization Header

Di tab **Authorization** pilih **Bearer Token**, isi dengan `{{token}}`.

#### 4. Test GET — Lihat Kelas

```
GET {{base_url}}/kelas
Headers:
  Authorization: Bearer {{token}}
  Accept: application/json
```

#### 5. Test GET — Lihat Pertanyaan

```
GET {{base_url}}/pertanyaan
```

#### 6. Test GET — Lihat Periode Aktif

```
GET {{base_url}}/periode-feedback/aktif
```

#### 7. Test POST — Submit Feedback

```
POST {{base_url}}/feedback
Body (raw JSON):
{
    "kelas_id": 1,
    "periode_id": 1,
    "is_anonim": false,
    "jawaban": [
        {"pertanyaan_id": 1, "jawaban": "5"},
        {"pertanyaan_id": 2, "jawaban": "4"},
        ...
    ]
}
```

#### 8. Test GET — Riwayat Feedback

```
GET {{base_url}}/feedback/riwayat
```

#### 9. Login sebagai Admin

```
POST {{base_url}}/auth/login
Body:
{
    "email": "admin@feedback.id",
    "password": "password"
}
```

#### 10. Test POST — Tambah Mata Kuliah (Admin)

```
POST {{base_url}}/mata-kuliah
Body:
{
    "kode_mk": "SI409",
    "nama_mk": "Kecerdasan Buatan",
    "sks": 3,
    "semester": 5
}
```

#### 11. Test PUT — Update Mata Kuliah (Admin)

```
PUT {{base_url}}/mata-kuliah/9
Body:
{
    "nama_mk": "Kecerdasan Buatan Lanjut"
}
```

#### 12. Test DELETE — Hapus Mata Kuliah (Admin)

```
DELETE {{base_url}}/mata-kuliah/9
```

#### 13. Test Logout

```
POST {{base_url}}/auth/logout
```

#### 14. Test Unauthorized (Tanpa Token)

```
GET {{base_url}}/kelas
```

Response yang diharapkan:
```json
{
    "success": false,
    "message": "Unauthorized. Silakan login terlebih dahulu."
}
```

---

## 8. Contoh Kode Flutter (package http)

Berikut contoh lengkap menggunakan package `http` (bukan Dio) sesuai permintaan:

### 8.1 Tambahkan Dependency

Di `pubspec.yaml`:
```yaml
dependencies:
  http: ^1.2.0
```

### 8.2 API Helper Class

```dart
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class ApiHelper {
  // Gunakan 10.0.2.2 untuk Android Emulator, 127.0.0.1 untuk iOS/Web
  static const String baseUrl = 'http://10.0.2.2:8000/api';
  static String? _token;

  // ─── Set/Get Token ──────────────────────────────────────────

  static void setToken(String token) => _token = token;
  static void clearToken() => _token = null;

  static Map<String, String> get _headers => {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
    if (_token != null) 'Authorization': 'Bearer $_token',
  };

  // ─── REGISTER ───────────────────────────────────────────────

  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
    required String nimNidn,
    required String role,
    int? angkatan,
    String? jurusan,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: _headers,
      body: jsonEncode({
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': passwordConfirmation,
        'nim_nidn': nimNidn,
        'role': role,
        if (angkatan != null) 'angkatan': angkatan,
        if (jurusan != null) 'jurusan': jurusan,
      }),
    );

    final data = jsonDecode(response.body);

    if (data['success'] == true) {
      _token = data['data']['token'];
    }

    return data;
  }

  // ─── LOGIN ──────────────────────────────────────────────────

  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: _headers,
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    final data = jsonDecode(response.body);

    if (data['success'] == true) {
      _token = data['data']['token'];
    }

    return data;
  }

  // ─── LOGOUT ─────────────────────────────────────────────────

  static Future<Map<String, dynamic>> logout() async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/logout'),
      headers: _headers,
    );

    final data = jsonDecode(response.body);

    if (data['success'] == true) {
      _token = null;
    }

    return data;
  }

  // ─── GET PROFILE ────────────────────────────────────────────

  static Future<Map<String, dynamic>> getProfile() async {
    final response = await http.get(
      Uri.parse('$baseUrl/auth/me'),
      headers: _headers,
    );

    return jsonDecode(response.body);
  }

  // ─── GET DATA (generic) ─────────────────────────────────────

  static Future<Map<String, dynamic>> getData(String endpoint, {Map<String, String>? queryParams}) async {
    final uri = Uri.parse('$baseUrl/$endpoint').replace(queryParameters: queryParams);

    final response = await http.get(uri, headers: _headers);

    return jsonDecode(response.body);
  }

  // ─── POST DATA (generic) ────────────────────────────────────

  static Future<Map<String, dynamic>> postData(String endpoint, Map<String, dynamic> body) async {
    final response = await http.post(
      Uri.parse('$baseUrl/$endpoint'),
      headers: _headers,
      body: jsonEncode(body),
    );

    return jsonDecode(response.body);
  }

  // ─── PUT DATA (generic) ─────────────────────────────────────

  static Future<Map<String, dynamic>> putData(String endpoint, Map<String, dynamic> body) async {
    final response = await http.put(
      Uri.parse('$baseUrl/$endpoint'),
      headers: _headers,
      body: jsonEncode(body),
    );

    return jsonDecode(response.body);
  }

  // ─── DELETE DATA (generic) ──────────────────────────────────

  static Future<Map<String, dynamic>> deleteData(String endpoint) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/$endpoint'),
      headers: _headers,
    );

    return jsonDecode(response.body);
  }
}
```

### 8.3 Contoh Penggunaan di Flutter

```dart
import 'api_helper.dart';

// ─── LOGIN ──────────────────────────────────────────────────────
Future<void> contohLogin() async {
  final result = await ApiHelper.login(
    email: 'fadhil@feedback.id',
    password: 'password',
  );

  if (result['success'] == true) {
    print('Login berhasil!');
    print('Token: ${result['data']['token']}');
    print('User: ${result['data']['user']['name']}');
  } else {
    print('Login gagal: ${result['message']}');
  }
}

// ─── REGISTER ───────────────────────────────────────────────────
Future<void> contohRegister() async {
  final result = await ApiHelper.register(
    name: 'User Baru',
    email: 'user.baru@feedback.id',
    password: 'password',
    passwordConfirmation: 'password',
    nimNidn: 'C050424099',
    role: 'mahasiswa',
    angkatan: 2024,
    jurusan: 'Sistem Informasi Kota Cerdas',
  );

  if (result['success'] == true) {
    print('Registrasi berhasil!');
  } else {
    print('Registrasi gagal: ${result['message']}');
    if (result['errors'] != null) {
      print('Errors: ${result['errors']}');
    }
  }
}

// ─── GET DATA ───────────────────────────────────────────────────
Future<void> contohGetKelas() async {
  final result = await ApiHelper.getData('kelas');

  if (result['success'] == true) {
    final List kelas = result['data'];
    for (var k in kelas) {
      print('${k['mata_kuliah']['nama_mk']} - ${k['dosen']['name']}');
    }
  }
}

Future<void> contohGetPertanyaan() async {
  final result = await ApiHelper.getData('pertanyaan');

  if (result['success'] == true) {
    final List pertanyaan = result['data'];
    for (var p in pertanyaan) {
      print('[${p['tipe']}] ${p['isi_pertanyaan']}');
    }
  }
}

// ─── POST DATA (Submit Feedback) ────────────────────────────────
Future<void> contohSubmitFeedback() async {
  final result = await ApiHelper.postData('feedback', {
    'kelas_id': 1,
    'periode_id': 1,
    'is_anonim': false,
    'jawaban': [
      {'pertanyaan_id': 1, 'jawaban': '5'},
      {'pertanyaan_id': 2, 'jawaban': '4'},
      {'pertanyaan_id': 3, 'jawaban': '4'},
      {'pertanyaan_id': 4, 'jawaban': '5'},
      {'pertanyaan_id': 5, 'jawaban': '3'},
      {'pertanyaan_id': 6, 'jawaban': '4'},
      {'pertanyaan_id': 7, 'jawaban': 'Diskusi Kelompok'},
      {'pertanyaan_id': 8, 'jawaban': 'Slide PowerPoint'},
      {'pertanyaan_id': 9, 'jawaban': 'Keduanya'},
      {'pertanyaan_id': 10, 'jawaban': 'Selalu tepat waktu'},
      {'pertanyaan_id': 11, 'jawaban': 'Internet'},
      {'pertanyaan_id': 12, 'jawaban': 'Dosen sangat komunikatif'},
      {'pertanyaan_id': 13, 'jawaban': 'Materi Flutter perlu diperdalam'},
      {'pertanyaan_id': 14, 'jawaban': 'Tidak ada kendala berarti'},
      {'pertanyaan_id': 15, 'jawaban': 'Semoga ada project nyata'},
    ],
  });

  if (result['success'] == true) {
    print(result['message']); // "Feedback berhasil dikirim. Terima kasih!"
  } else {
    print('Gagal: ${result['message']}');
  }
}

// ─── PUT DATA (Update Mata Kuliah — Admin) ──────────────────────
Future<void> contohUpdateMataKuliah() async {
  final result = await ApiHelper.putData('mata-kuliah/1', {
    'nama_mk': 'Sistem Enterprise Lanjut',
    'sks': 4,
  });

  if (result['success'] == true) {
    print('Berhasil diperbarui!');
    print('Data: ${result['data']}');
  }
}

// ─── DELETE DATA (Hapus Mata Kuliah — Admin) ────────────────────
Future<void> contohDeleteMataKuliah() async {
  final result = await ApiHelper.deleteData('mata-kuliah/9');

  if (result['success'] == true) {
    print(result['message']); // "Mata kuliah berhasil dihapus."
  }
}

// ─── LOGOUT ─────────────────────────────────────────────────────
Future<void> contohLogout() async {
  final result = await ApiHelper.logout();
  print(result['message']); // "Logout berhasil."
}
```

---

## 9. Akun Uji Coba (Seeder)

Semua akun menggunakan password: **`password`**

### Admin

| Email | Role |
|-------|------|
| `admin@feedback.id` | admin |

### Dosen

| Email | Mata Kuliah | NIM/NIDN |
|-------|-------------|----------|
| `frista.rinandi@feedback.id` | Sistem Enterprise | DSN001 |
| `kun.pamungkas@feedback.id` | Keamanan Jaringan | DSN002 |
| `koes.wiyatmoko@feedback.id` | Mobile Cloud Computing | DSN003 |
| `arifin.asyikin@feedback.id` | PAPB | DSN004 |
| `nitami.putri@feedback.id` | Data Mining | DSN005 |
| `agus.nugroho@feedback.id` | Kartografi & Info Geospasial | DSN006 |
| `ahmad.yusuf@feedback.id` | Desain Interaksi & Antarmuka | DSN007 |
| `reza.fauzan@feedback.id` | ADSI Kota Cerdas | DSN008 |

### Mahasiswa (29 akun)

| Email | NIM |
|-------|-----|
| `fadhil@feedback.id` | C050424033 |
| `rizki.pratama@feedback.id` | C050424001 |
| `siti.nurhaliza@feedback.id` | C050424002 |
| `budi.santoso@feedback.id` | C050424003 |
| `dewi.anggraini@feedback.id` | C050424004 |
| `eko.prasetyo@feedback.id` | C050424005 |
| `fitri.ramadhani@feedback.id` | C050424006 |
| `galih.permana@feedback.id` | C050424007 |
| `hana.safitri@feedback.id` | C050424008 |
| `irfan.maulana@feedback.id` | C050424009 |
| `joko.putra@feedback.id` | C050424010 |
| `kartika.sari@feedback.id` | C050424011 |
| `lukman.hakim@feedback.id` | C050424012 |
| `mega.puspita@feedback.id` | C050424013 |
| `nanda.kurniawan@feedback.id` | C050424014 |
| `oktavia.putri@feedback.id` | C050424015 |
| `putra.ramadhan@feedback.id` | C050424016 |
| `qori.aisyah@feedback.id` | C050424017 |
| `rina.wulandari@feedback.id` | C050424018 |
| `surya.dharma@feedback.id` | C050424019 |
| `taufik.hidayat@feedback.id` | C050424020 |
| `ulfa.maharani@feedback.id` | C050424021 |
| `vina.oktaviani@feedback.id` | C050424022 |
| `wahyu.firmansyah@feedback.id` | C050424023 |
| `xena.maharani@feedback.id` | C050424024 |
| `yoga.aditya@feedback.id` | C050424025 |
| `zahra.aulia@feedback.id` | C050424026 |
| `arif.budiman@feedback.id` | C050424027 |
| `bella.kusuma@feedback.id` | C050424028 |

---

## 10. Error Handling

Semua error dikembalikan dalam format JSON yang konsisten:

### 401 — Unauthorized
```json
{
    "success": false,
    "message": "Unauthorized. Silakan login terlebih dahulu."
}
```

### 403 — Forbidden (Role tidak sesuai)
```json
{
    "success": false,
    "message": "Anda tidak memiliki hak akses untuk melakukan aksi ini."
}
```

### 404 — Data Tidak Ditemukan
```json
{
    "success": false,
    "message": "Data Kelas tidak ditemukan."
}
```

### 404 — Endpoint Tidak Ada
```json
{
    "success": false,
    "message": "Endpoint tidak ditemukan."
}
```

### 422 — Validasi Gagal
```json
{
    "success": false,
    "message": "Validasi gagal.",
    "errors": {
        "email": ["Email wajib diisi."],
        "password": ["Password minimal 6 karakter."]
    }
}
```

### 500 — Server Error
```json
{
    "success": false,
    "message": "Terjadi kesalahan pada server."
}
```

---

## Struktur File Backend

```
uas-ppb-c050424033-backend/
├── app/
│   ├── Http/
│   │   ├── Controllers/
│   │   │   ├── Controller.php
│   │   │   └── Api/
│   │   │       ├── AuthController.php
│   │   │       ├── FeedbackController.php
│   │   │       ├── KelasController.php
│   │   │       ├── MataKuliahController.php
│   │   │       ├── PeriodeFeedbackController.php
│   │   │       ├── PertanyaanController.php
│   │   │       └── RekapController.php
│   │   ├── Middleware/
│   │   │   └── CheckPeriodeFeedbackAktif.php
│   │   ├── Requests/
│   │   │   ├── Auth/
│   │   │   │   ├── LoginRequest.php
│   │   │   │   └── RegisterRequest.php
│   │   │   ├── StoreKelasRequest.php
│   │   │   ├── StoreMataKuliahRequest.php
│   │   │   ├── StorePeriodeFeedbackRequest.php
│   │   │   ├── StorePertanyaanRequest.php
│   │   │   ├── SubmitFeedbackRequest.php
│   │   │   └── UpdateMataKuliahRequest.php
│   │   └── Resources/
│   │       ├── FeedbackResource.php
│   │       ├── JawabanFeedbackResource.php
│   │       ├── KelasResource.php
│   │       ├── MataKuliahResource.php
│   │       ├── PeriodeFeedbackResource.php
│   │       ├── PertanyaanResource.php
│   │       ├── RekapFeedbackResource.php
│   │       └── UserResource.php
│   ├── Models/
│   │   ├── Feedback.php
│   │   ├── JawabanFeedback.php
│   │   ├── Kelas.php
│   │   ├── MataKuliah.php
│   │   ├── PeriodeFeedback.php
│   │   ├── Pertanyaan.php
│   │   └── User.php
│   └── Traits/
│       └── ApiResponse.php
├── bootstrap/
│   └── app.php
├── config/
│   ├── sanctum.php
│   └── ...
├── database/
│   ├── factories/
│   │   ├── KelasFactory.php
│   │   └── UserFactory.php
│   ├── migrations/
│   │   ├── 0001_01_01_000000_create_users_table.php
│   │   ├── 2024_01_01_000001_create_mata_kuliah_table.php
│   │   ├── 2024_01_01_000002_create_kelas_table.php
│   │   ├── 2024_01_01_000003_create_pertanyaan_table.php
│   │   ├── 2024_01_01_000004_create_periode_feedback_table.php
│   │   ├── 2024_01_01_000005_create_feedback_table.php
│   │   └── 2026_06_16_080042_create_personal_access_tokens_table.php
│   └── seeders/
│       └── DatabaseSeeder.php
├── routes/
│   └── api.php
├── tests/
│   └── Feature/
│       └── FeedbackTest.php
└── PANDUAN_WEBSERVICE.md
```
