<?php

use Illuminate\Foundation\Inspiring;
use Illuminate\Support\Facades\Artisan;

Artisan::command('inspire', function () {
    $this->comment(Inspiring::quote());
})->purpose('Display an inspiring quote');

Artisan::command('armada:buat-pengguna', function () {
    $data = [
        'name' => trim((string) $this->ask('Nama')),
        'email' => strtolower(trim((string) $this->ask('Email'))),
        'phone' => \App\Models\User::normalizePhone((string) $this->ask('Nomor HP (08... atau +62...)')),
        'password' => $this->secret('Kata sandi (minimal 12 karakter)'),
    ];
    $validator = validator($data, [
        'name' => 'required|string|max:255', 'email' => 'required|email|max:255|unique:users',
        'phone' => ['required','regex:/^[1-9][0-9]{7,14}$/','unique:users'],
        'password' => 'required|string|min:12|max:72',
    ]);
    if ($validator->fails()) {
        foreach ($validator->errors()->all() as $message) $this->error($message);
        return 1;
    }
    \App\Models\User::create($validator->validated());
    $this->info('Pengguna berhasil dibuat.');
})->purpose('Buat akun Armada untuk panel web dan aplikasi Android');
