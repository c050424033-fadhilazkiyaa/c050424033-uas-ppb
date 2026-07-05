<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class UserResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id'        => $this->id,
            'name'      => $this->name,
            'email'     => $this->email,
            'nim_nidn'  => $this->nim_nidn,
            'angkatan'  => $this->angkatan,
            'jurusan'   => $this->jurusan,
            'role'      => $this->getRoleNames()->first(),
            'created_at'=> $this->created_at?->toDateTimeString(),
        ];
    }
}
