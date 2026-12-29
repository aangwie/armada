<?php

namespace Tests\Feature;

use App\Models\Kendaraan;
use App\Models\User;
use Database\Seeders\DatabaseSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;
use Tests\TestCase;

class SeederTest extends TestCase
{
    use RefreshDatabase;

    public function test_db_seed_aman_dijalankan_saat_tabel_belum_ada(): void
    {
        // Simulasikan kondisi hosting baru: database kosong, belum ada tabel.
        Schema::disableForeignKeyConstraints();
        foreach (DB::select("select name from sqlite_master where type = 'table' and name not like 'sqlite_%'") as $table) {
            Schema::dropIfExists($table->name);
        }
        Schema::enableForeignKeyConstraints();
        $this->assertFalse(Schema::hasTable('users'));

        $this->seed(DatabaseSeeder::class);

        $this->assertTrue(Schema::hasTable('users'));
        $this->assertTrue(Schema::hasTable('kendaraan'));
        $this->assertTrue(Schema::hasTable('settings'));
        $this->assertSame('admin@armada.test', User::where('email', 'admin@armada.test')->value('email'));
        $this->assertSame(10, Kendaraan::count());
    }

    public function test_db_seed_idempotent_dijalankan_dua_kali(): void
    {
        $this->seed(DatabaseSeeder::class);
        $this->seed(DatabaseSeeder::class);

        $this->assertSame(1, User::where('email', 'admin@armada.test')->count());
        $this->assertSame(10, Kendaraan::count());
    }
}
