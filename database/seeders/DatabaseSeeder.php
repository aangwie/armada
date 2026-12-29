<?php

namespace Database\Seeders;

use App\Models\User;
// use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Schema;

class DatabaseSeeder extends Seeder
{
    /**
     * Seed the application's database.
     */
    public function run(): void
    {
        // Di hosting, db:seed bisa dijalankan sebelum migrasi pernah jalan.
        // Pastikan seluruh tabel sudah dibuat lebih dulu agar seed tidak gagal
        // dengan error "Base table or view not found".
        $this->command?->warn('Menjalankan migrasi database terlebih dahulu...');
        $this->call(MigrateSeeder::class);

        if (! Schema::hasTable('users')) {
            $this->command?->error('Tabel users tetap tidak ditemukan setelah migrasi. Periksa koneksi database di .env.');

            return;
        }

        User::updateOrCreate(
            ['email' => 'admin@armada.test'],
            [
                'name' => 'admin',
                'username' => 'admin',
                'phone' => User::normalizePhone('08123456789'),
                'password' => 'admin123',
            ],
        );

        $this->call(KendaraanSeeder::class);
    }
}
