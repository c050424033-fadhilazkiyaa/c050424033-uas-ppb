<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\SoftDeletes;

class MataKuliah extends Model
{
    use HasFactory, SoftDeletes;

    protected $table = 'mata_kuliah';

    protected $fillable = [
        'kode_mk',
        'nama_mk',
        'sks',
        'semester',
    ];

    protected function casts(): array
    {
        return [
            'sks'      => 'integer',
            'semester' => 'integer',
        ];
    }

    // ─── Relasi ───────────────────────────────────────────────

    public function kelas()
    {
        return $this->hasMany(Kelas::class);
    }
}
