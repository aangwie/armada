<?php

namespace Database\Seeders;

use App\Models\User;
// use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Database\Seeder;

class DatabaseSeeder extends Seeder
{
    /**
     * Seed the application's database.
     */
    public function run(): void
    {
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
