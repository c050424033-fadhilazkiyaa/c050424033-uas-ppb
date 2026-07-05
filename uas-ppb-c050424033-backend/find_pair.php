<?php
require 'vendor/autoload.php';
$app = require_once 'bootstrap/app.php';
$app->make(Illuminate\Contracts\Console\Kernel::class)->bootstrap();

$kelas = App\Models\Kelas::has('mahasiswas')->with(['dosen', 'mahasiswas'])->first();

if ($kelas) {
    echo "Dosen: " . $kelas->dosen->email . "\n";
    echo "Mahasiswa: " . $kelas->mahasiswas->first()->email . "\n";
} else {
    echo "No class with students found\n";
}
