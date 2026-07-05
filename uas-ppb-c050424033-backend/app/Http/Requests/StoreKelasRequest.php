<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class StoreKelasRequest extends FormRequest
{
    public function authorize(): bool
    {
        return $this->user()?->hasRole('admin') ?? false;
    }

    public function rules(): array
    {
        return [
            'mata_kuliah_id'  => ['required', 'integer', 'exists:mata_kuliah,id'],
            'dosen_id'        => ['required', 'integer', 'exists:users,id'],
            'tahun_ajaran'    => ['required', 'string', 'max:20'],
            'mahasiswa_ids'   => ['nullable', 'array'],
            'mahasiswa_ids.*' => ['integer', 'exists:users,id'],
        ];
    }
}
