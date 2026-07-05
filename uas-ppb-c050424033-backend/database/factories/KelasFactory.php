<?php

namespace Database\Factories;

use App\Models\Kelas;
use App\Models\MataKuliah;
use App\Models\User;
use Illuminate\Database\Eloquent\Factories\Factory;

class KelasFactory extends Factory
{
    protected $model = Kelas::class;

    public function definition(): array
    {
        return [
            'mata_kuliah_id' => MataKuliah::inRandomOrder()->first()?->id ?? MataKuliah::factory(),
            'dosen_id'       => User::role('dosen')->inRandomOrder()->first()?->id,
            'tahun_ajaran'   => fake()->randomElement([
                '2023/2024 Ganjil',
                '2023/2024 Genap',
                '2024/2025 Ganjil',
                '2024/2025 Genap',
            ]),
        ];
    }
}
