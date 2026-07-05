<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class FeedbackResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id'         => $this->id,
            'is_anonim'  => $this->is_anonim,
            'mahasiswa'  => $this->when(
                !$this->is_anonim,
                new UserResource($this->whenLoaded('mahasiswa'))
            ),
            'kelas'      => new KelasResource($this->whenLoaded('kelas')),
            'periode'    => new PeriodeFeedbackResource($this->whenLoaded('periode')),
            'jawaban'    => JawabanFeedbackResource::collection($this->whenLoaded('jawabanFeedbacks')),
            'created_at' => $this->created_at?->toDateTimeString(),
        ];
    }
}
