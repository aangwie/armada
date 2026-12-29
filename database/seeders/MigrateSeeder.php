<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Artisan;

class MigrateSeeder extends Seeder
{
    /**
     * Jalankan migrasi yang belum pernah dieksekusi (idempotent).
     * Dipanggil dari DatabaseSeeder agar `php artisan db:seed` aman di hosting
     * walaupun tabel belum pernah dibuat, mis. error
     * "Base table or view not found: Table 'xxx.users' doesn't exist".
     */
    public function run(): void
    {
        Artisan::call('migrate', ['--force' => true]);
        $output = trim(str_replace("\r\n", "\n", Artisan::output()));

        // Ringkas output: hanya baris migrasi yang benar-benar dijalankan (DONE/RUNNING),
        // baris kosong, dan header "INFO Running migrations".
        $lines = collect(explode("\n", $output))
            ->map(fn (string $line) => rtrim($line))
            ->filter(fn (string $line) => trim($line) !== '')
            ->reject(fn (string $line) => str_contains($line, 'Nothing to migrate'))
            ->values();

        if ($lines->isNotEmpty()) {
            $this->command?->line($lines->implode("\n"));
        } else {
            $this->command?->line('Tidak ada migrasi baru yang perlu dijalankan.');
        }
    }
}
