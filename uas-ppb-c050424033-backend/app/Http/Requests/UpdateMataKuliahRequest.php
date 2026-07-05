<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class UpdateMataKuliahRequest extends FormRequest
{
    public function authorize(): bool
    {
        return $this->user()?->hasRole('admin') ?? false;
    }

    public function rules(): array
    {
        $id = $this->route('mata_kuliah')?->id ?? $this->route('mata_kuliah');

        return [
            'kode_mk'  => ['sometimes', 'required', 'string', 'max:20', "unique:mata_kuliah,kode_mk,{$id}"],
            'nama_mk'  => ['sometimes', 'required', 'string', 'max:100'],
            'sks'      => ['sometimes', 'required', 'integer', 'between:1,6'],
            'semester' => ['sometimes', 'required', 'integer', 'between:1,8'],
        ];
    }
}
