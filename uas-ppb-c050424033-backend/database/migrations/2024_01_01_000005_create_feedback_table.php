<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('feedbacks', function (Blueprint $table) {
            $table->id();
            $table->foreignId('mahasiswa_id')->nullable()->constrained('users')->nullOnDelete();
            $table->foreignId('kelas_id')->constrained('kelas')->cascadeOnDelete();
            $table->foreignId('periode_id')->constrained('periode_feedback')->cascadeOnDelete();
            $table->boolean('is_anonim')->default(false);
            $table->timestamps();

            // Mencegah double submit
            $table->unique(['mahasiswa_id', 'kelas_id', 'periode_id']);
        });

        Schema::create('jawaban_feedbacks', function (Blueprint $table) {
            $table->id();
            $table->foreignId('feedback_id')->constrained('feedbacks')->cascadeOnDelete();
            $table->foreignId('pertanyaan_id')->constrained('pertanyaan')->cascadeOnDelete();
            $table->text('jawaban');
            $table->timestamps();

            $table->unique(['feedback_id', 'pertanyaan_id']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('jawaban_feedbacks');
        Schema::dropIfExists('feedbacks');
    }
};
