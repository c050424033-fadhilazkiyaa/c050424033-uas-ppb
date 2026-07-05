<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class StoreMataKuliahRequest extends FormRequest
{
    public function authorize(): bool
    {
        return $this->user()?->hasRole('admin') ?? false;
    }

    public function rules(): array
    {
        return [
            'kode_mk'  => ['required', 'string', 'max:20', 'unique:mata_kuliah,kode_mk'],
            'nama_mk'  => ['required', 'string', 'max:100'],
            'sks'      => ['required', 'integer', 'between:1,6'],
            'semester' => ['required', 'integer', 'between:1,8'],
        ];
    }
}
