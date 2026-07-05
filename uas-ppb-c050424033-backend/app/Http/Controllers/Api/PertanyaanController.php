<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\StorePertanyaanRequest;
use App\Http\Resources\PertanyaanResource;
use App\Models\Pertanyaan;
use App\Traits\ApiResponse;
use Illuminate\Http\JsonResponse;

class PertanyaanController extends Controller
{
    use ApiResponse;

    /** GET /api/pertanyaan */
    public function index(): JsonResponse
    {
        $pertanyaan = Pertanyaan::aktif()->paginate(50);

        return $this->paginatedResponse(
            PertanyaanResource::collection($pertanyaan->items()),
            $pertanyaan,
            'Data pertanyaan berhasil diambil.'
        );
    }

    /** POST /api/pertanyaan */
    public function store(StorePertanyaanRequest $request): JsonResponse
    {
        $pertanyaan = Pertanyaan::create($request->validated());

        return $this->successResponse(
            new PertanyaanResource($pertanyaan),
            'Pertanyaan berhasil ditambahkan.',
            201
        );
    }

    /** GET /api/pertanyaan/{pertanyaan} */
    public function show(Pertanyaan $pertanyaan): JsonResponse
    {
        return $this->successResponse(
            new PertanyaanResource($pertanyaan),
            'Detail pertanyaan berhasil diambil.'
        );
    }

    /** PUT /api/pertanyaan/{pertanyaan} */
    public function update(StorePertanyaanRequest $request, Pertanyaan $pertanyaan): JsonResponse
    {
        $pertanyaan->update($request->validated());

        return $this->successResponse(
            new PertanyaanResource($pertanyaan->fresh()),
            'Pertanyaan berhasil diperbarui.'
        );
    }

    /** DELETE /api/pertanyaan/{pertanyaan} */
    public function destroy(Pertanyaan $pertanyaan): JsonResponse
    {
        $pertanyaan->delete();

        return $this->successResponse(null, 'Pertanyaan berhasil dihapus.');
    }
}
