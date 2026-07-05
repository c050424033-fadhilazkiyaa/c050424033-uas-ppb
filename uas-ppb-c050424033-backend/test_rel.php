<?php
require 'vendor/autoload.php';
$app = require_once 'bootstrap/app.php';
$app->make(Illuminate\Contracts\Console\Kernel::class)->bootstrap();

$user = App\Models\User::role('mahasiswa')->first();
$kelas = $user->kelasDiikuti()->first();

var_dump($kelas->mahasiswas()->where('users.id', $user->id)->exists());
var_dump($kelas->mahasiswas()->where('mahasiswa_id', $user->id)->exists());

// Oh wait, in User model, what is the relationship name? 
// Let's check User model first.
