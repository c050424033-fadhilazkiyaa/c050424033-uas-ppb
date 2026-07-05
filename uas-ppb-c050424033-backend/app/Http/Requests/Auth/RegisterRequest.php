<?php

namespace App\Http\Requests\Auth;

use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rules\Password;

class RegisterRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'name'     => ['required', 'string', 'max:100'],
            'email'    => ['required', 'string', 'email', 'max:255', 'unique:users,email'],
            'password' => ['required', 'confirmed', Password::min(6)],
            'nim_nidn' => ['required', 'string', 'max:20', 'unique:users,nim_nidn'],
            'role'     => ['required', 'string', 'in:mahasiswa,dosen'],
            'angkatan' => ['nullable', 'integer', 'between:2000,2099'],
            'jurusan'  => ['nullable', 'string', 'max:100'],
        ];
    }

    public function messages(): array
    {
        return [
            'name.required'      => 'Nama wajib diisi.',
            'email.required'     => 'Email wajib diisi.',
            'email.unique'       => 'Email sudah terdaftar.',
            'password.required'  => 'Password wajib diisi.',
            'password.confirmed' => 'Konfirmasi password tidak cocok.',
            'nim_nidn.required'  => 'NIM/NIDN wajib diisi.',
            'nim_nidn.unique'    => 'NIM/NIDN sudah terdaftar.',
            'role.required'      => 'Role wajib dipilih.',
            'role.in'            => 'Role hanya boleh mahasiswa atau dosen.',
        ];
    }
}
