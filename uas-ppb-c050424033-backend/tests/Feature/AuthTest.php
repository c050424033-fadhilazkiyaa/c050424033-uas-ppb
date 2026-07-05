<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Spatie\Permission\Models\Role;
use Tests\TestCase;

class AuthTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();

        // Buat roles yang diperlukan
        foreach (['admin', 'dosen', 'mahasiswa'] as $role) {
            Role::firstOrCreate(['name' => $role, 'guard_name' => 'sanctum']);
        }
    }

    /** @test */
    public function test_mahasiswa_can_register(): void
    {
        $response = $this->postJson('/api/auth/register', [
            'name'                  => 'Budi Santoso',
            'email'                 => 'budi@example.com',
            'password'              => 'password123',
            'password_confirmation' => 'password123',
            'nim_nidn'              => '2021001',
            'role'                  => 'mahasiswa',
            'angkatan'              => 2021,
            'jurusan'               => 'Teknik Informatika',
        ]);

        $response->assertStatus(201)
                 ->assertJsonStructure([
                     'success',
                     'message',
                     'data' => [
                         'user' => ['id', 'name', 'email', 'role'],
                         'token',
                     ],
                 ]);

        $this->assertDatabaseHas('users', ['email' => 'budi@example.com']);
    }

    /** @test */
    public function test_user_can_login(): void
    {
        $user = User::factory()->create([
            'email'    => 'dosen@example.com',
            'password' => bcrypt('password123'),
        ]);
        $user->assignRole('dosen');

        $response = $this->postJson('/api/auth/login', [
            'email'    => 'dosen@example.com',
            'password' => 'password123',
        ]);

        $response->assertOk()
                 ->assertJsonStructure([
                     'success',
                     'message',
                     'data' => ['user', 'token']
                 ]);
    }

    /** @test */
    public function test_login_fails_with_wrong_credentials(): void
    {
        User::factory()->create(['email' => 'test@example.com']);

        $response = $this->postJson('/api/auth/login', [
            'email'    => 'test@example.com',
            'password' => 'wrong-password',
        ]);

        $response->assertStatus(401)
                 ->assertJson(['success' => false, 'message' => 'Email atau password salah.']);
    }

    /** @test */
    public function test_user_can_logout(): void
    {
        $user = User::factory()->create();
        $user->assignRole('mahasiswa');

        $token = $user->createToken('test')->plainTextToken;

        $response = $this->withHeader('Authorization', "Bearer {$token}")
                         ->postJson('/api/auth/logout');

        $response->assertOk()->assertJson(['success' => true, 'message' => 'Logout berhasil.']);
    }

    /** @test */
    public function test_me_returns_authenticated_user(): void
    {
        $user = User::factory()->create();
        $user->assignRole('mahasiswa');

        $response = $this->actingAs($user, 'sanctum')
                         ->getJson('/api/auth/me');

        $response->assertOk()
                 ->assertJsonPath('data.email', $user->email);
    }
}
