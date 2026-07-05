<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class PertanyaanResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id'             => $this->id,
            'kategori'       => $this->kategori,
            'tipe'           => $this->tipe,
            'isi_pertanyaan' => $this->isi_pertanyaan,
            'opsi_jawaban'   => $this->opsi_jawaban,
            'urutan'         => $this->urutan,
            'is_aktif'       => $this->is_aktif,
        ];
    }
}
