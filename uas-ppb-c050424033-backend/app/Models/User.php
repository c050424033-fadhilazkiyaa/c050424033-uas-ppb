<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Laravel\Sanctum\HasApiTokens;
use Spatie\Permission\Traits\HasRoles;

class User extends Authenticatable
{
    /** @use HasFactory<\Database\Factories\UserFactory> */
    use HasFactory, Notifiable, HasApiTokens, HasRoles;

    protected $guard_name = 'sanctum';

    protected $fillable = [
        'name',
        'email',
        'password',
        'nim_nidn',
        'angkatan',
        'jurusan',
    ];

    protected $hidden = [
        'password',
        'remember_token',
    ];

    protected function casts(): array
    {
        return [
            'email_verified_at' => 'datetime',
            'password'          => 'hashed',
        ];
    }

    // ─── Relasi ───────────────────────────────────────────────

    /** Kelas yang diajar dosen ini */
    public function kelasDiajar()
    {
        return $this->hasMany(Kelas::class, 'dosen_id');
    }

    /** Kelas yang diikuti mahasiswa ini */
    public function kelasDiikuti()
    {
        return $this->belongsToMany(Kelas::class, 'kelas_mahasiswa', 'mahasiswa_id', 'kelas_id')
                    ->withTimestamps();
    }

    /** Feedback yang sudah dikirim mahasiswa */
    public function feedbacks()
    {
        return $this->hasMany(Feedback::class, 'mahasiswa_id');
    }

    // ─── Accessors ────────────────────────────────────────────

    /** Kembalikan role pertama sebagai string (misal: "admin") */
    public function getRoleNameAttribute(): string
    {
        return $this->getRoleNames()->first() ?? 'unknown';
    }
}
