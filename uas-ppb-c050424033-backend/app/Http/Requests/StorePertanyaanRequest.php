<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class StorePertanyaanRequest extends FormRequest
{
    public function authorize(): bool
    {
        return $this->user()?->hasRole('admin') ?? false;
    }

    public function rules(): array
    {
        return [
            'kategori'       => ['required', 'string', 'max:100'],
            'tipe'           => ['required', 'string', 'in:skala_1_5,pilihan_ganda,esai'],
            'isi_pertanyaan' => ['required', 'string'],
            'opsi_jawaban'   => ['nullable', 'array', 'required_if:tipe,pilihan_ganda'],
            'opsi_jawaban.*' => ['string', 'max:255'],
            'urutan'         => ['nullable', 'integer', 'min:0'],
            'is_aktif'       => ['nullable', 'boolean'],
        ];
    }

    public function messages(): array
    {
        return [
            'opsi_jawaban.required_if' => 'Opsi jawaban wajib diisi untuk tipe pilihan ganda.',
        ];
    }
}
