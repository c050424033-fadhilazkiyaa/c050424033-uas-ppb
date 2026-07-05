<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class JawabanFeedback extends Model
{
    use HasFactory;

    protected $table = 'jawaban_feedbacks';

    protected $fillable = [
        'feedback_id',
        'pertanyaan_id',
        'jawaban',
    ];

    // ─── Relasi ───────────────────────────────────────────────

    public function feedback()
    {
        return $this->belongsTo(Feedback::class);
    }

    public function pertanyaan()
    {
        return $this->belongsTo(Pertanyaan::class);
    }
}
