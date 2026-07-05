<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * RekapFeedbackResource
 *
 * Format response rekap per kelas, berisi:
 * - rata-rata per pertanyaan skala
 * - distribusi pilihan per pertanyaan pilihan ganda
 * - list esai
 */
class RekapFeedbackResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'kelas'              => new KelasResource($this->whenLoaded('kelas')),
            'periode'            => new PeriodeFeedbackResource($this->whenLoaded('periode')),
            'total_responden'    => $this['total_responden'] ?? 0,
            'rekap_skala'        => $this['rekap_skala'] ?? [],
            'rekap_pilihan_ganda'=> $this['rekap_pilihan_ganda'] ?? [],
            'rekap_esai'         => $this['rekap_esai'] ?? [],
        ];
    }
}
