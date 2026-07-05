<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Pertanyaan extends Model
{
    use HasFactory;

    protected $table = 'pertanyaan';

    protected $fillable = [
        'kategori',
        'tipe',
        'isi_pertanyaan',
        'opsi_jawaban',
        'urutan',
        'is_aktif',
    ];

    protected function casts(): array
    {
        return [
            'opsi_jawaban' => 'array',
            'is_aktif'     => 'boolean',
            'urutan'       => 'integer',
        ];
    }

    // ─── Relasi ───────────────────────────────────────────────

    public function jawabanFeedbacks()
    {
        return $this->hasMany(JawabanFeedback::class);
    }

    // ─── Scope ────────────────────────────────────────────────

    public function scopeAktif($query)
    {
        return $query->where('is_aktif', true)->orderBy('urutan');
    }
}
