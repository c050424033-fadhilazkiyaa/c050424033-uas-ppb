<?php

namespace Database\Seeders;

use App\Models\Kelas;
use App\Models\MataKuliah;
use App\Models\PeriodeFeedback;
use App\Models\Pertanyaan;
use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;
use Spatie\Permission\Models\Role;

class DatabaseSeeder extends Seeder
{
    public function run(): void
    {
        // ── 1. Buat roles ─────────────────────────────────────────────────────
        foreach (['admin', 'dosen', 'mahasiswa'] as $roleName) {
            Role::firstOrCreate(['name' => $roleName, 'guard_name' => 'sanctum']);
        }

        // ── 2. Buat Admin ─────────────────────────────────────────────────────
        $admin = User::create([
            'name'     => 'Administrator',
            'email'    => 'admin@feedback.id',
            'password' => Hash::make('password'),
            'nim_nidn' => 'ADMIN001',
            'jurusan'  => 'Sistem Informasi Kota Cerdas',
        ]);
        $admin->assignRole('admin');

        // ── 3. Buat 8 Dosen (sesuai kelas nyata) ─────────────────────────────
        $dosenData = [
            [
                'name'     => 'Frista Rizky Rinandi, S.Kom., M.Kom.',
                'email'    => 'frista.rinandi@feedback.id',
                'nim_nidn' => 'DSN001',
                'jurusan'  => 'Sistem Informasi Kota Cerdas',
            ],
            [
                'name'     => 'Dr. Kun Nursyaiful Priyo Pamungkas, S.Kom., M.Kom.',
                'email'    => 'kun.pamungkas@feedback.id',
                'nim_nidn' => 'DSN002',
                'jurusan'  => 'Sistem Informasi Kota Cerdas',
            ],
            [
                'name'     => 'Koes Wiyatmoko',
                'email'    => 'koes.wiyatmoko@feedback.id',
                'nim_nidn' => 'DSN003',
                'jurusan'  => 'Sistem Informasi Kota Cerdas',
            ],
            [
                'name'     => 'Arifin Noor Asyikin, ST, MT',
                'email'    => 'arifin.asyikin@feedback.id',
                'nim_nidn' => 'DSN004',
                'jurusan'  => 'Sistem Informasi Kota Cerdas',
            ],
            [
                'name'     => 'Nitami Lestari Putri, S.Kom., M.Kom',
                'email'    => 'nitami.putri@feedback.id',
                'nim_nidn' => 'DSN005',
                'jurusan'  => 'Sistem Informasi Kota Cerdas',
            ],
            [
                'name'     => 'Agus Setiyo Budi Nugroho',
                'email'    => 'agus.nugroho@feedback.id',
                'nim_nidn' => 'DSN006',
                'jurusan'  => 'Sistem Informasi Kota Cerdas',
            ],
            [
                'name'     => 'Ahmad Yusuf, M.Kom.',
                'email'    => 'ahmad.yusuf@feedback.id',
                'nim_nidn' => 'DSN007',
                'jurusan'  => 'Sistem Informasi Kota Cerdas',
            ],
            [
                'name'     => 'Reza Fauzan',
                'email'    => 'reza.fauzan@feedback.id',
                'nim_nidn' => 'DSN008',
                'jurusan'  => 'Sistem Informasi Kota Cerdas',
            ],
        ];

        $dosens = collect();
        foreach ($dosenData as $data) {
            $dosen = User::create(array_merge($data, [
                'password' => Hash::make('password'),
            ]));
            $dosen->assignRole('dosen');
            $dosens->push($dosen);
        }

        // ── 4. Buat Mahasiswa Utama: Muhammad Fadhil Azkiya ───────────────────
        $fadhil = User::create([
            'name'     => 'Muhammad Fadhil Azkiya',
            'email'    => 'fadhil@feedback.id',
            'password' => Hash::make('password'),
            'nim_nidn' => 'C050424033',
            'angkatan' => 2024,
            'jurusan'  => 'Sistem Informasi Kota Cerdas',
        ]);
        $fadhil->assignRole('mahasiswa');

        // Buat beberapa mahasiswa tambahan sebagai teman sekelas
        $temanData = [
            ['name' => 'Ahmad Rizki Pratama',    'email' => 'rizki.pratama@feedback.id',   'nim_nidn' => 'C050424001'],
            ['name' => 'Siti Nurhaliza',          'email' => 'siti.nurhaliza@feedback.id',  'nim_nidn' => 'C050424002'],
            ['name' => 'Budi Santoso',            'email' => 'budi.santoso@feedback.id',    'nim_nidn' => 'C050424003'],
            ['name' => 'Dewi Anggraini',          'email' => 'dewi.anggraini@feedback.id',  'nim_nidn' => 'C050424004'],
            ['name' => 'Eko Prasetyo',            'email' => 'eko.prasetyo@feedback.id',    'nim_nidn' => 'C050424005'],
            ['name' => 'Fitri Ramadhani',         'email' => 'fitri.ramadhani@feedback.id', 'nim_nidn' => 'C050424006'],
            ['name' => 'Galih Permana',           'email' => 'galih.permana@feedback.id',   'nim_nidn' => 'C050424007'],
            ['name' => 'Hana Safitri',            'email' => 'hana.safitri@feedback.id',    'nim_nidn' => 'C050424008'],
            ['name' => 'Irfan Maulana',           'email' => 'irfan.maulana@feedback.id',   'nim_nidn' => 'C050424009'],
            ['name' => 'Joko Widodo Putra',       'email' => 'joko.putra@feedback.id',      'nim_nidn' => 'C050424010'],
            ['name' => 'Kartika Sari',            'email' => 'kartika.sari@feedback.id',    'nim_nidn' => 'C050424011'],
            ['name' => 'Lukman Hakim',            'email' => 'lukman.hakim@feedback.id',    'nim_nidn' => 'C050424012'],
            ['name' => 'Mega Puspita',            'email' => 'mega.puspita@feedback.id',    'nim_nidn' => 'C050424013'],
            ['name' => 'Nanda Kurniawan',         'email' => 'nanda.kurniawan@feedback.id', 'nim_nidn' => 'C050424014'],
            ['name' => 'Oktavia Putri',           'email' => 'oktavia.putri@feedback.id',   'nim_nidn' => 'C050424015'],
            ['name' => 'Putra Ramadhan',          'email' => 'putra.ramadhan@feedback.id',  'nim_nidn' => 'C050424016'],
            ['name' => 'Qori Aisyah',             'email' => 'qori.aisyah@feedback.id',     'nim_nidn' => 'C050424017'],
            ['name' => 'Rina Wulandari',          'email' => 'rina.wulandari@feedback.id',  'nim_nidn' => 'C050424018'],
            ['name' => 'Surya Dharma',            'email' => 'surya.dharma@feedback.id',    'nim_nidn' => 'C050424019'],
            ['name' => 'Taufik Hidayat',          'email' => 'taufik.hidayat@feedback.id',  'nim_nidn' => 'C050424020'],
            ['name' => 'Ulfa Maharani',            'email' => 'ulfa.maharani@feedback.id',   'nim_nidn' => 'C050424021'],
            ['name' => 'Vina Oktaviani',           'email' => 'vina.oktaviani@feedback.id',  'nim_nidn' => 'C050424022'],
            ['name' => 'Wahyu Firmansyah',         'email' => 'wahyu.firmansyah@feedback.id','nim_nidn' => 'C050424023'],
            ['name' => 'Xena Putri Maharani',      'email' => 'xena.maharani@feedback.id',   'nim_nidn' => 'C050424024'],
            ['name' => 'Yoga Aditya Pratama',      'email' => 'yoga.aditya@feedback.id',     'nim_nidn' => 'C050424025'],
            ['name' => 'Zahra Aulia Rahman',       'email' => 'zahra.aulia@feedback.id',     'nim_nidn' => 'C050424026'],
            ['name' => 'Arif Budiman',             'email' => 'arif.budiman@feedback.id',    'nim_nidn' => 'C050424027'],
            ['name' => 'Bella Kusuma Dewi',        'email' => 'bella.kusuma@feedback.id',    'nim_nidn' => 'C050424028'],
        ];

        $mahasiswas = collect([$fadhil]);
        foreach ($temanData as $data) {
            $mhs = User::create(array_merge($data, [
                'password' => Hash::make('password'),
                'angkatan' => 2024,
                'jurusan'  => 'Sistem Informasi Kota Cerdas',
            ]));
            $mhs->assignRole('mahasiswa');
            $mahasiswas->push($mhs);
        }

        // ── 5. Buat 8 Mata Kuliah (sesuai jadwal semester 4) ──────────────────
        $mataKuliahData = [
            ['kode_mk' => 'SI401', 'nama_mk' => 'Sistem Enterprise',                                   'sks' => 3, 'semester' => 4],
            ['kode_mk' => 'SI402', 'nama_mk' => 'Keamanan Jaringan',                                    'sks' => 3, 'semester' => 4],
            ['kode_mk' => 'SI403', 'nama_mk' => 'Mobile Cloud Computing',                               'sks' => 3, 'semester' => 4],
            ['kode_mk' => 'SI404', 'nama_mk' => 'Pemrograman Aplikasi Perangkat Bergerak',              'sks' => 3, 'semester' => 4],
            ['kode_mk' => 'SI405', 'nama_mk' => 'Data Mining',                                          'sks' => 3, 'semester' => 4],
            ['kode_mk' => 'SI406', 'nama_mk' => 'Kartografi dan Informasi Geospasial',                  'sks' => 3, 'semester' => 4],
            ['kode_mk' => 'SI407', 'nama_mk' => 'Desain Interaksi dan Antarmuka Pengguna',              'sks' => 3, 'semester' => 4],
            ['kode_mk' => 'SI408', 'nama_mk' => 'Analisis dan Desain Sistem Informasi Kota Cerdas',     'sks' => 3, 'semester' => 4],
        ];

        $mataKuliahs = collect($mataKuliahData)->map(fn($mk) => MataKuliah::create($mk));

        // ── 6. Buat 8 Kelas (setiap MK dipasangkan dengan dosen sesuai) ──────
        // Urutan dosen sesuai urutan mata kuliah di screenshot:
        // SI401 -> Frista Rizky Rinandi       (dosens[0])
        // SI402 -> Kun Nursyaiful Priyo       (dosens[1])
        // SI403 -> Koes Wiyatmoko             (dosens[2])
        // SI404 -> Arifin Noor Asyikin        (dosens[3])
        // SI405 -> Nitami Lestari Putri       (dosens[4])
        // SI406 -> Agus Setiyo Budi Nugroho   (dosens[5])
        // SI407 -> Ahmad Yusuf                (dosens[6])
        // SI408 -> Reza Fauzan                (dosens[7])

        $kelasList = collect();
        for ($i = 0; $i < 8; $i++) {
            $k = Kelas::create([
                'mata_kuliah_id' => $mataKuliahs[$i]->id,
                'dosen_id'       => $dosens[$i]->id,
                'tahun_ajaran'   => '2025 Genap',
            ]);

            // Assign Fadhil + 14 teman sekelas acak ke setiap kelas
            $temanAcak = $mahasiswas->where('id', '!=', $fadhil->id)->random(14)->pluck('id')->toArray();
            $k->mahasiswas()->sync(array_merge([$fadhil->id], $temanAcak));

            $kelasList->push($k);
        }

        // ── 7. Buat 15 Pertanyaan Campuran ────────────────────────────────────
        $pertanyaanData = [
            // Skala
            ['kategori' => 'Penyampaian Materi',   'tipe' => 'skala_1_5',      'isi_pertanyaan' => 'Bagaimana kejelasan penyampaian materi oleh dosen?',               'opsi_jawaban' => null, 'urutan' => 1],
            ['kategori' => 'Penyampaian Materi',   'tipe' => 'skala_1_5',      'isi_pertanyaan' => 'Apakah materi yang disampaikan mudah dipahami?',                   'opsi_jawaban' => null, 'urutan' => 2],
            ['kategori' => 'Interaksi',             'tipe' => 'skala_1_5',      'isi_pertanyaan' => 'Bagaimana tingkat interaktivitas kelas?',                          'opsi_jawaban' => null, 'urutan' => 3],
            ['kategori' => 'Interaksi',             'tipe' => 'skala_1_5',      'isi_pertanyaan' => 'Apakah dosen responsif terhadap pertanyaan mahasiswa?',            'opsi_jawaban' => null, 'urutan' => 4],
            ['kategori' => 'Fasilitas',             'tipe' => 'skala_1_5',      'isi_pertanyaan' => 'Bagaimana penilaian Anda terhadap fasilitas kelas/lab?',           'opsi_jawaban' => null, 'urutan' => 5],
            ['kategori' => 'Kepuasan',              'tipe' => 'skala_1_5',      'isi_pertanyaan' => 'Secara keseluruhan, seberapa puas Anda dengan mata kuliah ini?',   'opsi_jawaban' => null, 'urutan' => 6],
            // Pilihan Ganda
            ['kategori' => 'Metode Pembelajaran',  'tipe' => 'pilihan_ganda',  'isi_pertanyaan' => 'Metode pembelajaran yang paling sering digunakan dosen adalah?',   'opsi_jawaban' => ['Ceramah', 'Diskusi Kelompok', 'Project-Based', 'Studi Kasus'], 'urutan' => 7],
            ['kategori' => 'Metode Pembelajaran',  'tipe' => 'pilihan_ganda',  'isi_pertanyaan' => 'Media pembelajaran yang paling sering digunakan?',                 'opsi_jawaban' => ['Slide PowerPoint', 'Video', 'Whiteboard', 'Modul Digital'], 'urutan' => 8],
            ['kategori' => 'Tugas',                'tipe' => 'pilihan_ganda',  'isi_pertanyaan' => 'Jenis tugas yang paling sering diberikan?',                        'opsi_jawaban' => ['Individu', 'Kelompok', 'Keduanya', 'Tidak ada tugas'], 'urutan' => 9],
            ['kategori' => 'Jadwal',               'tipe' => 'pilihan_ganda',  'isi_pertanyaan' => 'Bagaimana ketepatan waktu dosen dalam mengajar?',                  'opsi_jawaban' => ['Selalu tepat waktu', 'Kadang terlambat', 'Sering terlambat', 'Tidak tentu'], 'urutan' => 10],
            ['kategori' => 'Referensi',            'tipe' => 'pilihan_ganda',  'isi_pertanyaan' => 'Sumber belajar utama yang digunakan selama kuliah?',               'opsi_jawaban' => ['Buku teks', 'Slide dosen', 'Internet', 'Modul dari dosen'], 'urutan' => 11],
            // Esai
            ['kategori' => 'Saran',                'tipe' => 'esai',           'isi_pertanyaan' => 'Apa saran Anda untuk meningkatkan kualitas pengajaran dosen?',     'opsi_jawaban' => null, 'urutan' => 12],
            ['kategori' => 'Saran',                'tipe' => 'esai',           'isi_pertanyaan' => 'Materi apa yang menurut Anda perlu diperdalam atau ditambahkan?',  'opsi_jawaban' => null, 'urutan' => 13],
            ['kategori' => 'Kendala',              'tipe' => 'esai',           'isi_pertanyaan' => 'Apa kendala terbesar yang Anda alami selama mengikuti mata kuliah ini?', 'opsi_jawaban' => null, 'urutan' => 14],
            ['kategori' => 'Harapan',              'tipe' => 'esai',           'isi_pertanyaan' => 'Apa harapan Anda untuk perkuliahan semester depan?',               'opsi_jawaban' => null, 'urutan' => 15],
        ];

        foreach ($pertanyaanData as $data) {
            Pertanyaan::create($data);
        }

        // ── 8. Buat 1 Periode Aktif ───────────────────────────────────────────
        PeriodeFeedback::create([
            'nama_periode'    => 'Periode UAS 2025 Genap',
            'tanggal_mulai'   => now()->subDays(5)->toDateString(),
            'tanggal_selesai' => now()->addDays(10)->toDateString(),
            'is_aktif'        => true,
        ]);
    }
}
