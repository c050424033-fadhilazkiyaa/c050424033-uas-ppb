<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class SubmitFeedbackRequest extends FormRequest
{
    public function authorize(): bool
    {
        return $this->user()?->hasRole('mahasiswa') ?? false;
    }

    public function rules(): array
    {
        return [
            'kelas_id'             => ['required', 'integer', 'exists:kelas,id'],
            'periode_id'           => ['required', 'integer', 'exists:periode_feedback,id'],
            'is_anonim'            => ['nullable', 'boolean'],
            'jawaban'              => ['required', 'array', 'min:1'],
            'jawaban.*.pertanyaan_id' => ['required', 'integer', 'exists:pertanyaan,id'],
            'jawaban.*.jawaban'    => ['required', 'string'],
        ];
    }

    public function messages(): array
    {
        return [
            'jawaban.required'                   => 'Jawaban tidak boleh kosong.',
            'jawaban.*.pertanyaan_id.required'   => 'ID pertanyaan wajib ada.',
            'jawaban.*.jawaban.required'         => 'Setiap pertanyaan harus dijawab.',
        ];
    }
}
