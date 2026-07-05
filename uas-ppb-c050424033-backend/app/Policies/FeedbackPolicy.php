<?php

namespace App\Policies;

use App\Models\Feedback;
use App\Models\User;

class FeedbackPolicy
{
    /** Mahasiswa hanya bisa melihat feedback miliknya */
    public function view(User $user, Feedback $feedback): bool
    {
        if ($user->hasRole('admin')) return true;
        if ($user->hasRole('dosen')) {
            return $feedback->kelas->dosen_id === $user->id;
        }
        return $feedback->mahasiswa_id === $user->id;
    }

    /** Hanya mahasiswa yang bisa submit */
    public function create(User $user): bool
    {
        return $user->hasRole('mahasiswa');
    }
}
