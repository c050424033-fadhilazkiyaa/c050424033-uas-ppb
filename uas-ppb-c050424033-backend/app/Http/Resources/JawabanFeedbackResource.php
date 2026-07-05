<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class JawabanFeedbackResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'pertanyaan_id'  => $this->pertanyaan_id,
            'isi_pertanyaan' => $this->whenLoaded('pertanyaan', fn() => $this->pertanyaan->isi_pertanyaan),
            'tipe'           => $this->whenLoaded('pertanyaan', fn() => $this->pertanyaan->tipe),
            'jawaban'        => $this->jawaban,
        ];
    }
}
