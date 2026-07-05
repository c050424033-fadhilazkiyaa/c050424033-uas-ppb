<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Feedback extends Model
{
    use HasFactory;

    protected $table = 'feedbacks';

    protected $fillable = [
        'mahasiswa_id',
        'kelas_id',
        'periode_id',
        'is_anonim',
    ];

    protected function casts(): array
    {
        return [
            'is_anonim' => 'boolean',
        ];
    }

    // ─── Relasi ───────────────────────────────────────────────

    public function mahasiswa()
    {
        return $this->belongsTo(User::class, 'mahasiswa_id');
    }

    public function kelas()
    {
        return $this->belongsTo(Kelas::class);
    }

    public function periode()
    {
        return $this->belongsTo(PeriodeFeedback::class, 'periode_id');
    }

    public function jawabanFeedbacks()
    {
        return $this->hasMany(JawabanFeedback::class);
    }
}
