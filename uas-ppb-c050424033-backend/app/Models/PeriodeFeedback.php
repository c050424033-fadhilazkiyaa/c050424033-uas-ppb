<?php

namespace App\Models;

use Carbon\Carbon;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class PeriodeFeedback extends Model
{
    use HasFactory;

    protected $table = 'periode_feedback';

    protected $fillable = [
        'nama_periode',
        'tanggal_mulai',
        'tanggal_selesai',
        'is_aktif',
    ];

    protected function casts(): array
    {
        return [
            'tanggal_mulai'   => 'date',
            'tanggal_selesai' => 'date',
            'is_aktif'        => 'boolean',
        ];
    }

    // ─── Relasi ───────────────────────────────────────────────

    public function feedbacks()
    {
        return $this->hasMany(Feedback::class, 'periode_id');
    }

    // ─── Accessors ────────────────────────────────────────────

    /** Cek apakah periode ini sedang berjalan */
    public function getSedangBerjalanAttribute(): bool
    {
        $now = Carbon::today();
        return $this->is_aktif
            && $now->between($this->tanggal_mulai, $this->tanggal_selesai);
    }

    // ─── Scope ────────────────────────────────────────────────

    public function scopeAktif($query)
    {
        return $query->where('is_aktif', true)
                     ->whereDate('tanggal_mulai', '<=', Carbon::today())
                     ->whereDate('tanggal_selesai', '>=', Carbon::today());
    }
}
