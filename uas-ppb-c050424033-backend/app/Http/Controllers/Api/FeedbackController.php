<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\SubmitFeedbackRequest;
use App\Http\Resources\FeedbackResource;
use App\Models\Feedback;
use App\Models\Kelas;
use App\Models\PeriodeFeedback;
use App\Traits\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class FeedbackController extends Controller
{
    use ApiResponse;

    /**
     * GET /api/feedback/riwayat
     * Mahasiswa melihat riwayat feedback miliknya sendiri.
     */
    public function riwayat(Request $request): JsonResponse
    {
        $feedbacks = Feedback::with(['kelas.mataKuliah', 'kelas.dosen', 'periode', 'jawabanFeedbacks.pertanyaan'])
            ->where('mahasiswa_id', $request->user()->id)
            ->orderByDesc('created_at')
            ->paginate(10);

        return $this->paginatedResponse(
            FeedbackResource::collection($feedbacks->items()),
            $feedbacks,
            'Riwayat feedback berhasil diambil.'
        );
    }

    /**
     * POST /api/feedback
     * Mahasiswa submit feedback untuk suatu kelas pada periode aktif.
     */
    public function submit(SubmitFeedbackRequest $request): JsonResponse
    {
        $user    = $request->user();
        $kelas   = Kelas::findOrFail($request->kelas_id);
        $periode = PeriodeFeedback::findOrFail($request->periode_id);

        // Cek mahasiswa terdaftar di kelas secara eksplisit dari tabel pivot
        $terdaftar = DB::table('kelas_mahasiswa')
            ->where('kelas_id', $kelas->id)
            ->where('mahasiswa_id', $user->id)
            ->exists();

        if (!$terdaftar) {
            return $this->errorResponse(
                "Anda tidak terdaftar di kelas ini.",
                null,
                403
            );
        }

        // Cek periode sedang aktif dan berjalan
        if (!$periode->sedang_berjalan) {
            return $this->errorResponse(
                'Periode feedback tidak aktif atau sudah berakhir.',
                null,
                422
            );
        }

        // Cek double submit
        $sudahSubmit = Feedback::where('mahasiswa_id', $user->id)
            ->where('kelas_id', $kelas->id)
            ->where('periode_id', $periode->id)
            ->exists();

        if ($sudahSubmit) {
            return $this->errorResponse(
                'Anda sudah mengisi feedback untuk kelas ini pada periode ini.',
                null,
                422
            );
        }

        DB::transaction(function () use ($request, $user, $kelas, $periode) {
            $feedback = Feedback::create([
                'mahasiswa_id' => $user->id,
                'kelas_id'     => $kelas->id,
                'periode_id'   => $periode->id,
                'is_anonim'    => $request->boolean('is_anonim', false),
            ]);

            $jawabanData = collect($request->jawaban)->map(fn($item) => [
                'feedback_id'   => $feedback->id,
                'pertanyaan_id' => $item['pertanyaan_id'],
                'jawaban'       => $item['jawaban'],
                'created_at'    => now(),
                'updated_at'    => now(),
            ])->toArray();

            $feedback->jawabanFeedbacks()->insert($jawabanData);
        });

        return $this->successResponse(null, 'Feedback berhasil dikirim. Terima kasih!', 201);
    }
}
