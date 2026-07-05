<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\SoftDeletes;

class Kelas extends Model
{
    use HasFactory, SoftDeletes;

    protected $fillable = [
        'mata_kuliah_id',
        'dosen_id',
        'tahun_ajaran',
    ];

    // ─── Relasi ───────────────────────────────────────────────

    public function mataKuliah()
    {
        return $this->belongsTo(MataKuliah::class);
    }

    public function dosen()
    {
        return $this->belongsTo(User::class, 'dosen_id');
    }

    public function mahasiswas()
    {
        return $this->belongsToMany(User::class, 'kelas_mahasiswa', 'kelas_id', 'mahasiswa_id')
                    ->withTimestamps();
    }

    public function feedbacks()
    {
        return $this->hasMany(Feedback::class);
    }

    // ─── Accessors ────────────────────────────────────────────

    /** Cek apakah mahasiswa tertentu sudah submit feedback di periode ini */
    public function sudahFeedback(int $mahasiswaId, int $periodeId): bool
    {
        return $this->feedbacks()
                    ->where('mahasiswa_id', $mahasiswaId)
                    ->where('periode_id', $periodeId)
                    ->exists();
    }
}
