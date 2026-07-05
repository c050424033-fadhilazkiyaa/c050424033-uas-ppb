<?php

namespace Tests\Feature;

use App\Models\Feedback;
use App\Models\Kelas;
use App\Models\MataKuliah;
use App\Models\PeriodeFeedback;
use App\Models\Pertanyaan;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Spatie\Permission\Models\Role;
use Tests\TestCase;

class FeedbackTest extends TestCase
{
    use RefreshDatabase;

    private User $mahasiswa;
    private User $dosen;
    private Kelas $kelas;
    private PeriodeFeedback $periode;
    private Pertanyaan $pertanyaan;

    protected function setUp(): void
    {
        parent::setUp();

        foreach (['admin', 'dosen', 'mahasiswa'] as $role) {
            Role::firstOrCreate(['name' => $role, 'guard_name' => 'sanctum']);
        }

        $this->dosen = User::factory()->create();
        $this->dosen->assignRole('dosen');

        $this->mahasiswa = User::factory()->create();
        $this->mahasiswa->assignRole('mahasiswa');

        $mk = MataKuliah::create([
            'kode_mk' => 'TI001', 'nama_mk' => 'Pemrograman', 'sks' => 3, 'semester' => 3,
        ]);

        $this->kelas = Kelas::create([
            'mata_kuliah_id' => $mk->id,
            'dosen_id'       => $this->dosen->id,
            'tahun_ajaran'   => '2024/2025 Ganjil',
        ]);
        $this->kelas->mahasiswas()->attach($this->mahasiswa->id);

        $this->periode = PeriodeFeedback::create([
            'nama_periode'    => 'Periode Test',
            'tanggal_mulai'   => now()->subDay()->toDateString(),
            'tanggal_selesai' => now()->addDays(7)->toDateString(),
            'is_aktif'        => true,
        ]);

        $this->pertanyaan = Pertanyaan::create([
            'kategori'       => 'Test',
            'tipe'           => 'skala_1_5',
            'isi_pertanyaan' => 'Pertanyaan test?',
            'urutan'         => 1,
        ]);
    }

    /** @test */
    public function test_mahasiswa_can_submit_feedback(): void
    {
        $response = $this->actingAs($this->mahasiswa, 'sanctum')
            ->postJson('/api/feedback', [
                'kelas_id'  => $this->kelas->id,
                'periode_id'=> $this->periode->id,
                'is_anonim' => false,
                'jawaban'   => [
                    ['pertanyaan_id' => $this->pertanyaan->id, 'jawaban' => '4'],
                ],
            ]);

        $response->assertStatus(201)
                 ->assertJson([
                     'success' => true,
                     'message' => 'Feedback berhasil dikirim. Terima kasih!',
                 ]);

        $this->assertDatabaseHas('feedbacks', [
            'mahasiswa_id' => $this->mahasiswa->id,
            'kelas_id'     => $this->kelas->id,
            'periode_id'   => $this->periode->id,
        ]);
    }

    /** @test */
    public function test_mahasiswa_cannot_submit_feedback_twice(): void
    {
        // Submit pertama
        Feedback::create([
            'mahasiswa_id' => $this->mahasiswa->id,
            'kelas_id'     => $this->kelas->id,
            'periode_id'   => $this->periode->id,
            'is_anonim'    => false,
        ]);

        // Submit kedua
        $response = $this->actingAs($this->mahasiswa, 'sanctum')
            ->postJson('/api/feedback', [
                'kelas_id'  => $this->kelas->id,
                'periode_id'=> $this->periode->id,
                'is_anonim' => false,
                'jawaban'   => [
                    ['pertanyaan_id' => $this->pertanyaan->id, 'jawaban' => '3'],
                ],
            ]);

        $response->assertStatus(422)
                 ->assertJson([
                     'success' => false,
                     'message' => 'Anda sudah mengisi feedback untuk kelas ini pada periode ini.',
                 ]);
    }

    /** @test */
    public function test_mahasiswa_cannot_submit_when_periode_closed(): void
    {
        // Buat periode yang sudah tutup
        $periodeKlosed = PeriodeFeedback::create([
            'nama_periode'    => 'Periode Lama',
            'tanggal_mulai'   => now()->subDays(30)->toDateString(),
            'tanggal_selesai' => now()->subDays(1)->toDateString(),
            'is_aktif'        => false,
        ]);

        $response = $this->actingAs($this->mahasiswa, 'sanctum')
            ->postJson('/api/feedback', [
                'kelas_id'  => $this->kelas->id,
                'periode_id'=> $periodeKlosed->id,
                'is_anonim' => false,
                'jawaban'   => [
                    ['pertanyaan_id' => $this->pertanyaan->id, 'jawaban' => '3'],
                ],
            ]);

        $response->assertStatus(422)
                 ->assertJson([
                     'success' => false,
                     'message' => 'Periode feedback tidak aktif atau sudah berakhir.',
                 ]);
    }

    /** @test */
    public function test_dosen_cannot_submit_feedback(): void
    {
        $response = $this->actingAs($this->dosen, 'sanctum')
            ->postJson('/api/feedback', [
                'kelas_id'  => $this->kelas->id,
                'periode_id'=> $this->periode->id,
                'is_anonim' => false,
                'jawaban'   => [
                    ['pertanyaan_id' => $this->pertanyaan->id, 'jawaban' => '3'],
                ],
            ]);

        $response->assertStatus(403);
    }

    /** @test */
    public function test_login_success(): void
    {
        $user = User::factory()->create([
            'email'    => 'test@feedback.id',
            'password' => bcrypt('password'),
        ]);
        $user->assignRole('mahasiswa');

        $response = $this->postJson('/api/auth/login', [
            'email'    => 'test@feedback.id',
            'password' => 'password',
        ]);

        $response->assertStatus(200)
                 ->assertJson([
                     'success' => true,
                     'message' => 'Login berhasil.',
                 ])
                 ->assertJsonStructure([
                     'success',
                     'message',
                     'data' => ['user', 'token'],
                 ]);
    }

    /** @test */
    public function test_login_fail_wrong_password(): void
    {
        $user = User::factory()->create([
            'email'    => 'test2@feedback.id',
            'password' => bcrypt('password'),
        ]);

        $response = $this->postJson('/api/auth/login', [
            'email'    => 'test2@feedback.id',
            'password' => 'wrong_password',
        ]);

        $response->assertStatus(401)
                 ->assertJson([
                     'success' => false,
                     'message' => 'Email atau password salah.',
                 ]);
    }

    /** @test */
    public function test_unauthenticated_access_returns_401(): void
    {
        $response = $this->getJson('/api/kelas');

        $response->assertStatus(401)
                 ->assertJson([
                     'success' => false,
                 ]);
    }
}
