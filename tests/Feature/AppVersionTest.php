<?php

namespace Tests\Feature;

use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Http;
use Tests\TestCase;

class AppVersionTest extends TestCase
{
    private function githubRelease(): array
    {
        return [
            'tag_name' => 'v26.12.3',
            'name' => 'Armada v26.12.3',
            'body' => 'Perbaikan force close dan auto-update.',
            'html_url' => 'https://github.com/aangwie/armada/releases/tag/v26.12.3',
            'published_at' => '2026-12-29T12:00:00Z',
            'assets' => [
                [
                    'name' => 'app-arm64-v8a-release.apk',
                    'browser_download_url' => 'https://github.com/aangwie/armada/releases/download/v26.12.3/app-arm64-v8a-release.apk',
                    'size' => 12345678,
                ],
                [
                    'name' => 'app-armeabi-v7a-release.apk',
                    'browser_download_url' => 'https://github.com/aangwie/armada/releases/download/v26.12.3/app-armeabi-v7a-release.apk',
                    'size' => 8765432,
                ],
            ],
        ];
    }

    public function test_endpoint_versi_publik_mengembalikan_info_rilis_dari_github(): void
    {
        Http::fake([
            'api.github.com/repos/aangwie/armada/releases/latest' => Http::response($this->githubRelease()),
        ]);

        $response = $this->getJson('/api/app/version?version=26.12.2&version_code=261202');

        $response->assertOk()
            ->assertJsonPath('latest_version', '26.12.3')
            ->assertJsonPath('latest_version_code', 261203)
            ->assertJsonPath('min_version', '26.12.3')
            ->assertJsonPath('update_available', true)
            ->assertJsonPath('update_required', true)
            ->assertJsonPath('current_version', '26.12.2')
            ->assertJsonPath('release_notes', 'Perbaikan force close dan auto-update.')
            ->assertJsonPath('apk.arm64-v8a.name', 'app-arm64-v8a-release.apk')
            ->assertJsonPath('apk.arm64-v8a.url', 'https://github.com/aangwie/armada/releases/download/v26.12.3/app-arm64-v8a-release.apk')
            ->assertJsonPath('apk.arm64-v8a.size', 12345678)
            ->assertJsonPath('apk.armeabi-v7a.name', 'app-armeabi-v7a-release.apk');
    }

    public function test_endpoint_versi_untuk_versi_terbaru_tidak_menandai_update_wajib(): void
    {
        Http::fake([
            'api.github.com/repos/aangwie/armada/releases/latest' => Http::response($this->githubRelease()),
        ]);

        $this->getJson('/api/app/version?version=26.12.3&version_code=261203')
            ->assertOk()
            ->assertJsonPath('update_available', false)
            ->assertJsonPath('update_required', false);
    }

    public function test_endpoint_versi_memakai_fallback_config_saat_github_gagal(): void
    {
        Http::fake([
            'api.github.com/repos/aangwie/armada/releases/latest' => Http::response(['message' => 'rate limit'], 500),
        ]);

        $this->getJson('/api/app/version')
            ->assertOk()
            ->assertJsonPath('latest_version', config('armada.android.latest_version'))
            ->assertJsonPath('latest_version_code', (int) config('armada.android.latest_version_code'))
            ->assertJsonPath('apk.arm64-v8a.url', 'https://github.com/aangwie/armada/releases/download/v26.12.3/app-arm64-v8a-release.apk')
            ->assertJsonPath('apk.armeabi-v7a.url', 'https://github.com/aangwie/armada/releases/download/v26.12.3/app-armeabi-v7a-release.apk');
    }

    public function test_endpoint_versi_tidak_menawarkan_rilis_github_di_bawah_versi_minimum(): void
    {
        Http::fake([
            'api.github.com/repos/aangwie/armada/releases/latest' => Http::response(array_merge($this->githubRelease(), [
                'tag_name' => 'v26.12.2',
                'assets' => [],
            ])),
        ]);

        $this->getJson('/api/app/version?version=26.12.2&version_code=261202')
            ->assertOk()
            ->assertJsonPath('latest_version', '26.12.3')
            ->assertJsonPath('latest_version_code', 261203)
            ->assertJsonPath('min_version', '26.12.3')
            ->assertJsonPath('update_available', true)
            ->assertJsonPath('update_required', true)
            ->assertJsonPath('apk.arm64-v8a.url', 'https://github.com/aangwie/armada/releases/download/v26.12.3/app-arm64-v8a-release.apk');
    }

    public function test_api_menolak_versi_lama_dengan_http_426(): void
    {
        Http::fake([
            'api.github.com/repos/aangwie/armada/releases/latest' => Http::response($this->githubRelease()),
        ]);

        $response = $this->withHeaders([
            'X-App-Version' => '26.12.2',
            'X-App-Version-Code' => '261202',
        ])->getJson('/api/captcha');

        $response->assertStatus(426)
            ->assertJsonPath('error', 'upgrade_required')
            ->assertJsonPath('update_required', true)
            ->assertJsonPath('current_version', '26.12.2')
            ->assertJsonPath('latest_version', '26.12.3')
            ->assertJsonPath('min_version', '26.12.3')
            ->assertJsonPath('apk.arm64-v8a.url', 'https://github.com/aangwie/armada/releases/download/v26.12.3/app-arm64-v8a-release.apk');
        $this->assertStringContainsString('26.12.3', (string) $response->json('message'));
    }

    public function test_api_menolak_klien_tanpa_header_versi(): void
    {
        Http::fake();

        $this->getJson('/api/captcha')
            ->assertStatus(426)
            ->assertJsonPath('error', 'upgrade_required');

        $this->getJson('/api/kendaraan')
            ->assertStatus(426)
            ->assertJsonPath('update_required', true);
    }

    public function test_api_menolak_bila_version_code_di_bawah_minimum(): void
    {
        Http::fake();

        $this->withHeaders([
            'X-App-Version' => '26.12.3',
            'X-App-Version-Code' => '261202',
        ])->getJson('/api/captcha')->assertStatus(426);
    }

    public function test_api_mengizinkan_versi_baru_atau_lebih_tinggi(): void
    {
        Cache::flush();

        $this->withHeaders([
            'X-App-Version' => '26.12.3',
            'X-App-Version-Code' => '261203',
        ])->getJson('/api/captcha')->assertOk()->assertJsonStructure(['captcha_id', 'image']);

        $this->withHeaders([
            'X-App-Version' => 'v26.12.4',
            'X-App-Version-Code' => '261204',
        ])->getJson('/api/captcha')->assertOk();

        $this->withHeaders([
            'X-App-Version' => '27.1.0',
            'X-App-Version-Code' => '270100',
        ])->getJson('/api/captcha')->assertOk();

        $this->withHeaders([
            'X-App-Version' => '26.12.3',
        ])->getJson('/api/captcha')->assertOk();
    }
}
