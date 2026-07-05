<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\KelasResource;
use App\Models\Feedback;
use App\Models\Kelas;
use App\Models\PeriodeFeedback;
use App\Traits\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class RekapController extends Controller
{
    use ApiResponse;

    /**
     * GET /api/rekap/kelas/{kelas}?periode_id={id}
     * Rekap feedback per kelas. Dosen hanya bisa lihat kelas miliknya.
     */
    public function kelas(Request $request, Kelas $kelas): JsonResponse
    {
        $user = $request->user();

        // Otorisasi: dosen hanya boleh lihat kelas yang diajar
        if ($user->hasRole('dosen') && $kelas->dosen_id !== $user->id) {
            return $this->errorResponse('Anda tidak berhak melihat rekap kelas ini.', null, 403);
        }

        $periodeId = $request->query('periode_id');
        $periode   = $periodeId
            ? PeriodeFeedback::findOrFail($periodeId)
            : PeriodeFeedback::aktif()->firstOrFail();

        $feedbacks = Feedback::with('jawabanFeedbacks.pertanyaan')
            ->where('kelas_id', $kelas->id)
            ->where('periode_id', $periode->id)
            ->get();

        $totalResponden = $feedbacks->count();
        $rekapSkala     = [];
        $rekapPG        = [];
        $rekapEsai      = [];

        foreach ($feedbacks as $feedback) {
            foreach ($feedback->jawabanFeedbacks as $jawaban) {
                $pertanyaan = $jawaban->pertanyaan;
                $pid        = $pertanyaan->id;

                if ($pertanyaan->tipe === 'skala_1_5') {
                    $rekapSkala[$pid]['pertanyaan'] = $pertanyaan->isi_pertanyaan;
                    $rekapSkala[$pid]['nilai'][]    = (int) $jawaban->jawaban;

                } elseif ($pertanyaan->tipe === 'pilihan_ganda') {
                    $rekapPG[$pid]['pertanyaan'] = $pertanyaan->isi_pertanyaan;
                    $rekapPG[$pid]['opsi']       = $pertanyaan->opsi_jawaban;
                    $rekapPG[$pid]['distribusi'][$jawaban->jawaban] =
                        ($rekapPG[$pid]['distribusi'][$jawaban->jawaban] ?? 0) + 1;

                } elseif ($pertanyaan->tipe === 'esai') {
                    $rekapEsai[$pid]['pertanyaan'] = $pertanyaan->isi_pertanyaan;
                    $rekapEsai[$pid]['jawaban'][]  = $jawaban->jawaban;
                }
            }
        }

        // Hitung rata-rata skala
        foreach ($rekapSkala as $pid => $data) {
            $rekapSkala[$pid]['rata_rata'] = round(array_sum($data['nilai']) / count($data['nilai']), 2);
            $rekapSkala[$pid]['jumlah']    = count($data['nilai']);
            unset($rekapSkala[$pid]['nilai']);
        }

        return $this->successResponse([
            'kelas'               => new KelasResource($kelas->load(['mataKuliah', 'dosen'])),
            'periode'             => [
                'id'           => $periode->id,
                'nama_periode' => $periode->nama_periode,
            ],
            'total_responden'     => $totalResponden,
            'rekap_skala'         => array_values($rekapSkala),
            'rekap_pilihan_ganda' => array_values($rekapPG),
            'rekap_esai'          => array_values($rekapEsai),
        ], 'Rekap feedback kelas berhasil diambil.');
    }

    /**
     * GET /api/rekap/semua?periode_id={id}
     * Admin: rekap semua kelas dalam satu periode.
     */
    public function semua(Request $request): JsonResponse
    {
        $periodeId = $request->query('periode_id');
        $periode   = $periodeId
            ? PeriodeFeedback::findOrFail($periodeId)
            : PeriodeFeedback::aktif()->firstOrFail();

        $kelas = Kelas::with(['mataKuliah', 'dosen'])->get();

        $rekap = $kelas->map(function (Kelas $k) use ($periode) {
            $total = Feedback::where('kelas_id', $k->id)
                             ->where('periode_id', $periode->id)
                             ->count();

            return [
                'kelas_id'       => $k->id,
                'nama_mk'        => $k->mataKuliah->nama_mk ?? '-',
                'dosen'          => $k->dosen->name ?? '-',
                'tahun_ajaran'   => $k->tahun_ajaran,
                'total_responden'=> $total,
            ];
        });

        return $this->successResponse([
            'periode' => [
                'id'           => $periode->id,
                'nama_periode' => $periode->nama_periode,
            ],
            'kelas' => $rekap,
        ], 'Rekap semua kelas berhasil diambil.');
    }
}
