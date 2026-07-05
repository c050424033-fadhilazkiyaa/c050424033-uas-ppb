<?php

namespace Tests\Feature;

use App\Models\Feedback;
use App\Models\JawabanFeedback;
use App\Models\Kelas;
use App\Models\MataKuliah;
use App\Models\PeriodeFeedback;
use App\Models\Pertanyaan;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Spatie\Permission\Models\Role;
use Tests\TestCase;

class RekapTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();

        foreach (['admin', 'dosen', 'mahasiswa'] as $role) {
            Role::firstOrCreate(['name' => $role, 'guard_name' => 'sanctum']);
        }
    }

    /** @test */
    public function test_dosen_can_view_rekap_for_own_kelas(): void
    {
        $dosen = User::factory()->create(); $dosen->assignRole('dosen');
        $mahasiswa = User::factory()->create(); $mahasiswa->assignRole('mahasiswa');

        $mk     = MataKuliah::create(['kode_mk' => 'T01', 'nama_mk' => 'Test MK', 'sks' => 3, 'semester' => 3]);
        $kelas  = Kelas::create(['mata_kuliah_id' => $mk->id, 'dosen_id' => $dosen->id, 'tahun_ajaran' => '2024/2025 Ganjil']);
        $kelas->mahasiswas()->attach($mahasiswa->id);

        $periode = PeriodeFeedback::create([
            'nama_periode'    => 'Test Periode',
            'tanggal_mulai'   => now()->subDay()->toDateString(),
            'tanggal_selesai' => now()->addDays(7)->toDateString(),
            'is_aktif'        => true,
        ]);

        $pertanyaan = Pertanyaan::create([
            'kategori' => 'Test', 'tipe' => 'skala_1_5',
            'isi_pertanyaan' => 'Pertanyaan test?', 'urutan' => 1,
        ]);

        $feedback = Feedback::create([
            'mahasiswa_id' => $mahasiswa->id,
            'kelas_id'     => $kelas->id,
            'periode_id'   => $periode->id,
            'is_anonim'    => false,
        ]);

        JawabanFeedback::create([
            'feedback_id'   => $feedback->id,
            'pertanyaan_id' => $pertanyaan->id,
            'jawaban'       => '4',
        ]);

        $response = $this->actingAs($dosen, 'sanctum')
            ->getJson("/api/rekap/kelas/{$kelas->id}?periode_id={$periode->id}");

        $response->assertOk()
                 ->assertJsonPath('data.total_responden', 1)
                 ->assertJsonStructure(['data' => ['kelas', 'periode', 'total_responden', 'rekap_skala', 'rekap_pilihan_ganda', 'rekap_esai']]);
    }

    /** @test */
    public function test_dosen_cannot_view_rekap_for_other_kelas(): void
    {
        $dosen1 = User::factory()->create(); $dosen1->assignRole('dosen');
        $dosen2 = User::factory()->create(); $dosen2->assignRole('dosen');

        $mk    = MataKuliah::create(['kode_mk' => 'T02', 'nama_mk' => 'Test MK 2', 'sks' => 3, 'semester' => 3]);
        $kelas = Kelas::create(['mata_kuliah_id' => $mk->id, 'dosen_id' => $dosen1->id, 'tahun_ajaran' => '2024/2025 Ganjil']);

        $response = $this->actingAs($dosen2, 'sanctum')
            ->getJson("/api/rekap/kelas/{$kelas->id}");

        $response->assertStatus(403);
    }
}
