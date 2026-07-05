<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class KelasResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        $periodeAktif = \App\Models\PeriodeFeedback::aktif()->first();
        $user         = $request->user();

        return [
            'id'           => $this->id,
            'tahun_ajaran' => $this->tahun_ajaran,
            'mata_kuliah'  => new MataKuliahResource($this->whenLoaded('mataKuliah')),
            'dosen'        => new UserResource($this->whenLoaded('dosen')),
            'jumlah_mahasiswa' => $this->whenLoaded('mahasiswas', fn() => $this->mahasiswas->count()),
            'sudah_feedback' => $this->when(
                $user?->hasRole('mahasiswa') && $periodeAktif,
                fn() => $this->sudahFeedback($user->id, $periodeAktif->id)
            ),
            'created_at'   => $this->created_at?->toDateTimeString(),
        ];
    }
}
