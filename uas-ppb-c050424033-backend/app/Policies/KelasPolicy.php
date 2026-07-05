<?php

namespace App\Policies;

use App\Models\Kelas;
use App\Models\User;

class KelasPolicy
{
    /** Admin bisa melihat semua kelas */
    public function viewAny(User $user): bool
    {
        return $user->hasAnyRole(['admin', 'dosen', 'mahasiswa']);
    }

    /** Lihat detail: admin, dosen pemilik, atau mahasiswa yang terdaftar */
    public function view(User $user, Kelas $kelas): bool
    {
        if ($user->hasRole('admin')) return true;
        if ($user->hasRole('dosen') && $kelas->dosen_id === $user->id) return true;
        if ($user->hasRole('mahasiswa')) {
            return $kelas->mahasiswas()->where('users.id', $user->id)->exists();
        }
        return false;
    }

    /** Hanya admin */
    public function create(User $user): bool
    {
        return $user->hasRole('admin');
    }

    public function update(User $user, Kelas $kelas): bool
    {
        return $user->hasRole('admin');
    }

    public function delete(User $user, Kelas $kelas): bool
    {
        return $user->hasRole('admin');
    }
}
