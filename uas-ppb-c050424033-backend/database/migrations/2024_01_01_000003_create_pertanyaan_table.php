<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('pertanyaan', function (Blueprint $table) {
            $table->id();
            $table->string('kategori', 100);
            $table->enum('tipe', ['skala_1_5', 'pilihan_ganda', 'esai']);
            $table->text('isi_pertanyaan');
            $table->json('opsi_jawaban')->nullable()->comment('Diisi jika tipe = pilihan_ganda');
            $table->unsignedSmallInteger('urutan')->default(0);
            $table->boolean('is_aktif')->default(true);
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('pertanyaan');
    }
};
