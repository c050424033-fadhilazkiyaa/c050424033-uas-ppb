<?php

use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\FeedbackController;
use App\Http\Controllers\Api\KelasController;
use App\Http\Controllers\Api\MataKuliahController;
use App\Http\Controllers\Api\PeriodeFeedbackController;
use App\Http\Controllers\Api\PertanyaanController;
use App\Http\Controllers\Api\RekapController;
use Illuminate\Support\Facades\Route;

// ─── Auth (Publik) ────────────────────────────────────────────────────────────
Route::prefix('auth')->group(function () {
    Route::post('/register', [AuthController::class, 'register'])->name('auth.register');
    Route::post('/login',    [AuthController::class, 'login'])->name('auth.login');
});

// ─── Auth (Butuh Token) ───────────────────────────────────────────────────────
Route::middleware('auth:sanctum')->prefix('auth')->group(function () {
    Route::post('/logout', [AuthController::class, 'logout'])->name('auth.logout');
    Route::get('/me',      [AuthController::class, 'me'])->name('auth.me');
});

// ─── Endpoint Terproteksi ─────────────────────────────────────────────────────
Route::middleware('auth:sanctum')->group(function () {

    // Master Data (Admin Only)
    Route::middleware('role:admin')->group(function () {
        Route::apiResource('mata-kuliah',    MataKuliahController::class);
        Route::apiResource('kelas',          KelasController::class)->except(['index', 'show']);
        Route::apiResource('pertanyaan',     PertanyaanController::class)->except(['index', 'show']);
        Route::apiResource('periode-feedback', PeriodeFeedbackController::class)->except(['index', 'show']);
    });

    // Kelas, Pertanyaan, Periode (Dapat dilihat semua role)
    Route::get('kelas',                [KelasController::class,      'index'])->name('kelas.index');
    Route::get('kelas/{kelas}',        [KelasController::class,      'show'])->name('kelas.show');
    Route::get('pertanyaan',           [PertanyaanController::class, 'index'])->name('pertanyaan.index');
    Route::get('pertanyaan/{pertanyaan}', [PertanyaanController::class, 'show'])->name('pertanyaan.show');
    Route::get('periode-feedback',     [PeriodeFeedbackController::class, 'index'])->name('periode-feedback.index');
    Route::get('periode-feedback/aktif', [PeriodeFeedbackController::class, 'aktif'])->name('periode-feedback.aktif');
    Route::get('periode-feedback/{periodeFeedback}', [PeriodeFeedbackController::class, 'show'])->name('periode-feedback.show');

    // Feedback (Mahasiswa)
    Route::middleware('role:mahasiswa')->group(function () {
        Route::post('feedback',           [FeedbackController::class, 'submit'])->name('feedback.submit');
        Route::get('feedback/riwayat',    [FeedbackController::class, 'riwayat'])->name('feedback.riwayat');
    });

    // Rekap (Dosen & Admin)
    Route::middleware('role:dosen|admin')->group(function () {
        Route::get('rekap/kelas/{kelas}', [RekapController::class, 'kelas'])->name('rekap.kelas');
    });

    // Rekap Semua (Admin Only)
    Route::middleware('role:admin')->group(function () {
        Route::get('rekap/semua',         [RekapController::class, 'semua'])->name('rekap.semua');
    });
});
