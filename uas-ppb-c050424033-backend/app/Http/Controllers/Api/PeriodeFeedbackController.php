<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\StorePeriodeFeedbackRequest;
use App\Http\Resources\PeriodeFeedbackResource;
use App\Models\PeriodeFeedback;
use App\Traits\ApiResponse;
use Illuminate\Http\JsonResponse;

class PeriodeFeedbackController extends Controller
{
    use ApiResponse;

    /** GET /api/periode-feedback */
    public function index(): JsonResponse
    {
        $periode = PeriodeFeedback::orderByDesc('tanggal_mulai')->paginate(20);

        return $this->paginatedResponse(
            PeriodeFeedbackResource::collection($periode->items()),
            $periode,
            'Data periode feedback berhasil diambil.'
        );
    }

    /** GET /api/periode-feedback/aktif */
    public function aktif(): JsonResponse
    {
        $periode = PeriodeFeedback::aktif()->first();

        if (!$periode) {
            return $this->errorResponse('Tidak ada periode feedback yang aktif saat ini.', null, 404);
        }

        return $this->successResponse(
            new PeriodeFeedbackResource($periode),
            'Periode feedback aktif berhasil diambil.'
        );
    }

    /** POST /api/periode-feedback */
    public function store(StorePeriodeFeedbackRequest $request): JsonResponse
    {
        // Jika is_aktif = true, nonaktifkan periode lain terlebih dahulu
        if ($request->boolean('is_aktif')) {
            PeriodeFeedback::where('is_aktif', true)->update(['is_aktif' => false]);
        }

        $periode = PeriodeFeedback::create($request->validated());

        return $this->successResponse(
            new PeriodeFeedbackResource($periode),
            'Periode feedback berhasil dibuat.',
            201
        );
    }

    /** GET /api/periode-feedback/{periode} */
    public function show(PeriodeFeedback $periodeFeedback): JsonResponse
    {
        return $this->successResponse(
            new PeriodeFeedbackResource($periodeFeedback),
            'Detail periode feedback berhasil diambil.'
        );
    }

    /** PUT /api/periode-feedback/{periode} */
    public function update(StorePeriodeFeedbackRequest $request, PeriodeFeedback $periodeFeedback): JsonResponse
    {
        if ($request->boolean('is_aktif')) {
            PeriodeFeedback::where('is_aktif', true)
                ->where('id', '!=', $periodeFeedback->id)
                ->update(['is_aktif' => false]);
        }

        $periodeFeedback->update($request->validated());

        return $this->successResponse(
            new PeriodeFeedbackResource($periodeFeedback->fresh()),
            'Periode feedback berhasil diperbarui.'
        );
    }

    /** DELETE /api/periode-feedback/{periode} */
    public function destroy(PeriodeFeedback $periodeFeedback): JsonResponse
    {
        $periodeFeedback->delete();

        return $this->successResponse(null, 'Periode feedback berhasil dihapus.');
    }
}
