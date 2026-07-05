<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\StoreMataKuliahRequest;
use App\Http\Requests\UpdateMataKuliahRequest;
use App\Http\Resources\MataKuliahResource;
use App\Models\MataKuliah;
use App\Traits\ApiResponse;
use Illuminate\Http\JsonResponse;

class MataKuliahController extends Controller
{
    use ApiResponse;

    /** GET /api/mata-kuliah */
    public function index(): JsonResponse
    {
        $mataKuliah = MataKuliah::orderBy('semester')->orderBy('nama_mk')->paginate(20);

        return $this->paginatedResponse(
            MataKuliahResource::collection($mataKuliah->items()),
            $mataKuliah,
            'Data mata kuliah berhasil diambil.'
        );
    }

    /** POST /api/mata-kuliah */
    public function store(StoreMataKuliahRequest $request): JsonResponse
    {
        $mk = MataKuliah::create($request->validated());

        return $this->successResponse(
            new MataKuliahResource($mk),
            'Mata kuliah berhasil ditambahkan.',
            201
        );
    }

    /** GET /api/mata-kuliah/{mata_kuliah} */
    public function show(MataKuliah $mataKuliah): JsonResponse
    {
        return $this->successResponse(
            new MataKuliahResource($mataKuliah),
            'Detail mata kuliah berhasil diambil.'
        );
    }

    /** PUT /api/mata-kuliah/{mata_kuliah} */
    public function update(UpdateMataKuliahRequest $request, MataKuliah $mataKuliah): JsonResponse
    {
        $mataKuliah->update($request->validated());

        return $this->successResponse(
            new MataKuliahResource($mataKuliah->fresh()),
            'Mata kuliah berhasil diperbarui.'
        );
    }

    /** DELETE /api/mata-kuliah/{mata_kuliah} */
    public function destroy(MataKuliah $mataKuliah): JsonResponse
    {
        $mataKuliah->delete();

        return $this->successResponse(null, 'Mata kuliah berhasil dihapus.');
    }
}
