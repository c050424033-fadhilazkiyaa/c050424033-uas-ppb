<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\StoreKelasRequest;
use App\Http\Resources\KelasResource;
use App\Models\Kelas;
use App\Traits\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class KelasController extends Controller
{
    use ApiResponse;

    /** GET /api/kelas */
    public function index(Request $request): JsonResponse
    {
        $user  = $request->user();
        $query = Kelas::with(['mataKuliah', 'dosen', 'mahasiswas']);

        if ($user->hasRole('dosen')) {
            $query->where('dosen_id', $user->id);
        } elseif ($user->hasRole('mahasiswa')) {
            $query->whereHas('mahasiswas', fn($q) => $q->where('users.id', $user->id));
        }
        // admin: semua kelas

        $kelas = $query->paginate(20);

        return $this->paginatedResponse(
            KelasResource::collection($kelas->items()),
            $kelas,
            'Data kelas berhasil diambil.'
        );
    }

    /** POST /api/kelas */
    public function store(StoreKelasRequest $request): JsonResponse
    {
        $kelas = Kelas::create($request->safe()->except('mahasiswa_ids'));

        if ($request->filled('mahasiswa_ids')) {
            $kelas->mahasiswas()->sync($request->mahasiswa_ids);
        }

        return $this->successResponse(
            new KelasResource($kelas->load(['mataKuliah', 'dosen', 'mahasiswas'])),
            'Kelas berhasil dibuat.',
            201
        );
    }

    /** GET /api/kelas/{kelas} */
    public function show(Kelas $kelas): JsonResponse
    {
        return $this->successResponse(
            new KelasResource($kelas->load(['mataKuliah', 'dosen', 'mahasiswas'])),
            'Detail kelas berhasil diambil.'
        );
    }

    /** PUT /api/kelas/{kelas} */
    public function update(StoreKelasRequest $request, Kelas $kelas): JsonResponse
    {
        $kelas->update($request->safe()->except('mahasiswa_ids'));

        if ($request->filled('mahasiswa_ids')) {
            $kelas->mahasiswas()->sync($request->mahasiswa_ids);
        }

        return $this->successResponse(
            new KelasResource($kelas->fresh()->load(['mataKuliah', 'dosen', 'mahasiswas'])),
            'Kelas berhasil diperbarui.'
        );
    }

    /** DELETE /api/kelas/{kelas} */
    public function destroy(Kelas $kelas): JsonResponse
    {
        $kelas->delete();

        return $this->successResponse(null, 'Kelas berhasil dihapus.');
    }
}
