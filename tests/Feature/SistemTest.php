<?php

namespace Tests\Feature;

use App\Models\Setting;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Tests\TestCase;

class SistemTest extends TestCase
{
    use RefreshDatabase;

    private function admin(): User
    {
        return User::factory()->create(['username' => 'admin']);
    }

    public function test_pengaturan_menampilkan_panel_favicon_dan_pemeliharaan(): void
    {
        $this->actingAs($this->admin())
            ->get('/pengaturan')
            ->assertOk()
            ->assertSee('Favicon aplikasi')
            ->assertSee('Upload favicon')
            ->assertSee('Buat symlink storage')
            ->assertSee('Update dari GitHub')
            ->assertSee('Migrasi database')
            ->assertSee('Clear cache')
            ->assertSee('Log terminal');
    }

    public function test_tamu_tidak_bisa_mengakses_aksi_sistem(): void
    {
        $this->postJson('/pengaturan/sistem/migrate')->assertUnauthorized();
        $this->postJson('/pengaturan/sistem/clear-cache')->assertUnauthorized();
        $this->postJson('/pengaturan/sistem/symlink')->assertUnauthorized();
        $this->postJson('/pengaturan/sistem/update')->assertUnauthorized();
        $this->postJson('/pengaturan/sistem/favicon')->assertUnauthorized();
        $this->deleteJson('/pengaturan/sistem/favicon')->assertUnauthorized();
    }

    public function test_upload_favicon_disimpan_sebagai_base64_di_database(): void
    {
        $admin = $this->admin();
        $file = UploadedFile::fake()->image('favicon.png', 32, 32);

        $response = $this->actingAs($admin)->post('/pengaturan/sistem/favicon', ['favicon' => $file]);

        $response->assertOk()->assertJsonPath('ok', true);
        $saved = Setting::valueOf('favicon');
        $this->assertNotNull($saved);
        $this->assertStringStartsWith('data:image/png;base64,', $saved);
        $this->assertNotFalse(base64_decode(substr($saved, strlen('data:image/png;base64,')), true));

        $this->actingAs($admin)->get('/pengaturan')
            ->assertOk()
            ->assertSee('data:image/png;base64,', false)
            ->assertSee('<link rel="icon"', false);
    }

    public function test_upload_favicon_menolak_file_tidak_valid(): void
    {
        $admin = $this->admin();
        $file = UploadedFile::fake()->create('script.php', 10, 'text/x-php');

        $this->actingAs($admin)->postJson('/pengaturan/sistem/favicon', ['favicon' => $file])
            ->assertUnprocessable()
            ->assertJsonPath('ok', false);
    }

    public function test_hapus_favicon(): void
    {
        $admin = $this->admin();
        Setting::putValue('favicon', 'data:image/png;base64,AAAA');

        $this->actingAs($admin)->deleteJson('/pengaturan/sistem/favicon')
            ->assertOk()
            ->assertJsonPath('ok', true);
        $this->assertNull(Setting::valueOf('favicon'));
    }

    public function test_seed_database_mengembalikan_log_terminal(): void
    {
        $admin = $this->admin();

        $this->actingAs($admin)->postJson('/pengaturan/sistem/seed')
            ->assertOk()
            ->assertJsonPath('ok', true)
            ->assertJsonStructure(['message', 'output', 'steps']);
    }

    public function test_migrasi_dan_clear_cache_mengembalikan_log_terminal(): void
    {
        $admin = $this->admin();

        $this->actingAs($admin)->postJson('/pengaturan/sistem/migrate')
            ->assertOk()
            ->assertJsonPath('ok', true)
            ->assertJsonStructure(['message', 'output', 'steps']);

        $this->actingAs($admin)->postJson('/pengaturan/sistem/clear-cache')
            ->assertOk()
            ->assertJsonPath('ok', true)
            ->assertJsonStructure(['message', 'output', 'steps']);
    }

    public function test_symlink_storage(): void
    {
        $admin = $this->admin();

        $this->actingAs($admin)->postJson('/pengaturan/sistem/symlink')
            ->assertOk()
            ->assertJsonPath('ok', true)
            ->assertJsonStructure(['message', 'output']);
    }
}
