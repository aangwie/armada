<?php

namespace App\Support;

use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Http;
use Throwable;

/**
 * Sumber informasi rilis aplikasi Android Armada.
 *
 * Data rilis terbaru diambil dari GitHub Releases (di-cache) dan bila gagal
 * akan memakai nilai fallback pada config/armada.php.
 */
class AppVersion
{
    public const ANDROID_ABIS = ['arm64-v8a', 'armeabi-v7a'];

    public static function normalizeVersion(?string $version): ?string
    {
        if ($version === null) {
            return null;
        }

        $version = ltrim(trim($version), 'vV');

        return preg_match('/^\d+(\.\d+){1,3}$/', $version) ? $version : null;
    }

    /**
     * Ubah versi (mis. 26.12.3) menjadi versionCode (261203).
     */
    public static function versionCode(string $version): ?int
    {
        $normalized = self::normalizeVersion($version);
        if ($normalized === null) {
            return null;
        }

        $parts = array_map('intval', explode('.', $normalized));
        $major = $parts[0] ?? 0;
        $minor = $parts[1] ?? 0;
        $patch = $parts[2] ?? 0;

        return ($major * 10000) + ($minor * 100) + $patch;
    }

    /**
     * Apakah versi klien lebih lama dari versi minimum yang diizinkan?
     */
    public static function isOutdated(?string $version, ?int $versionCode = null): bool
    {
        $current = self::normalizeVersion($version);
        if ($current === null) {
            return true;
        }

        $min = (string) config('armada.android.min_version', '26.12.3');
        $minCode = (int) config('armada.android.min_version_code', 261203);

        if (version_compare($current, $min, '<')) {
            return true;
        }

        if ($versionCode !== null && $versionCode > 0 && $versionCode < $minCode) {
            return true;
        }

        return false;
    }

    /**
     * Informasi rilis terbaru aplikasi Android.
     */
    public static function info(): array
    {
        $config = config('armada.android');
        $cacheKey = 'armada:latest-android-release:'.$config['github_repo'];
        $cached = Cache::get($cacheKey);

        if (is_array($cached)) {
            $release = $cached;
        } else {
            [$release, $ttl] = self::fetchLatest($config);
            Cache::put($cacheKey, $release, $ttl);
        }

        $minVersion = (string) $config['min_version'];
        $minVersionCode = (int) $config['min_version_code'];

        // Pastikan versi terbaru yang ditawarkan minimal sama dengan versi
        // minimum yang diwajibkan (mis. saat rilis GitHub belum sempat dibuat).
        if (version_compare((string) $release['latest_version'], $minVersion, '<')) {
            $release['latest_version'] = $minVersion;
            $release['latest_version_code'] = $minVersionCode;
            $release['release_tag'] = 'v'.$minVersion;
            $release['release_name'] = 'Armada v'.$minVersion;
            $release['apk'] = self::fallbackApk($config, 'v'.$minVersion);
        }

        return array_merge($release, [
            'min_version' => $minVersion,
            'min_version_code' => $minVersionCode,
            'release_url' => $release['release_url'] ?: 'https://github.com/'.$config['github_repo'].'/releases/latest',
        ]);
    }

    /**
     * @return array{0: array, 1: int}
     */
    private static function fetchLatest(array $config): array
    {
        $repo = $config['github_repo'];
        $tag = $config['release_tag'];
        $ttl = max(30, (int) $config['cache_ttl']);

        try {
            $request = Http::withHeaders([
                'Accept' => 'application/vnd.github+json',
                'User-Agent' => 'Armada-Backend',
            ])->timeout(5);

            if (! empty($config['github_token'])) {
                $request = $request->withToken((string) $config['github_token']);
            }

            $response = $request->get("https://api.github.com/repos/{$repo}/releases/latest");

            if ($response->successful()) {
                $data = $response->json();
                if (is_array($data) && ! empty($data['tag_name'])) {
                    return [self::fromGithubRelease($data, $config), $ttl];
                }
            }
        } catch (Throwable $e) {
            report($e);
        }

        // Gagal mengambil dari GitHub: pakai fallback config, cache singkat
        // agar bisa pulih lebih cepat saat GitHub kembali dapat diakses.
        return [self::fallback($config), min(60, $ttl)];
    }

    private static function fromGithubRelease(array $data, array $config): array
    {
        $tag = trim((string) $data['tag_name']);
        $version = self::normalizeVersion($tag) ?? (string) $config['latest_version'];
        $versionCode = self::versionCode($version) ?? (int) $config['latest_version_code'];

        $apk = [];
        foreach ((array) ($data['assets'] ?? []) as $asset) {
            if (! is_array($asset) || empty($asset['browser_download_url'])) {
                continue;
            }
            $abi = self::abiFromFilename((string) ($asset['name'] ?? ''));
            if ($abi === null || isset($apk[$abi])) {
                continue;
            }
            $apk[$abi] = [
                'name' => (string) ($asset['name'] ?? 'app-'.$abi.'-release.apk'),
                'url' => (string) $asset['browser_download_url'],
                'size' => isset($asset['size']) ? (int) $asset['size'] : null,
            ];
        }

        if ($apk === []) {
            $apk = self::fallbackApk($config, $tag);
        }

        return [
            'latest_version' => $version,
            'latest_version_code' => $versionCode,
            'release_name' => (string) ($data['name'] ?? $tag),
            'release_notes' => trim((string) ($data['body'] ?? '')),
            'published_at' => $data['published_at'] ?? null,
            'release_tag' => $tag,
            'release_url' => (string) ($data['html_url'] ?? ''),
            'apk' => $apk,
        ];
    }

    private static function fallback(array $config): array
    {
        $version = (string) $config['latest_version'];
        $versionCode = (int) $config['latest_version_code'] ?: (self::versionCode($version) ?? 0);
        $tag = (string) $config['release_tag'];

        return [
            'latest_version' => $version,
            'latest_version_code' => $versionCode,
            'release_name' => 'Armada v'.$version,
            'release_notes' => '',
            'published_at' => null,
            'release_tag' => $tag,
            'release_url' => 'https://github.com/'.$config['github_repo'].'/releases/tag/'.$tag,
            'apk' => self::fallbackApk($config, $tag),
        ];
    }

    private static function fallbackApk(array $config, string $tag): array
    {
        $base = 'https://github.com/'.$config['github_repo'].'/releases/download/'.$tag;
        $apk = [];
        foreach (self::ANDROID_ABIS as $abi) {
            $name = 'app-'.$abi.'-release.apk';
            $apk[$abi] = [
                'name' => $name,
                'url' => $base.'/'.$name,
                'size' => null,
            ];
        }

        return $apk;
    }

    private static function abiFromFilename(string $name): ?string
    {
        $lower = strtolower($name);
        if (! str_ends_with($lower, '.apk')) {
            return null;
        }
        if (str_contains($lower, 'arm64-v8a')) {
            return 'arm64-v8a';
        }
        if (str_contains($lower, 'armeabi-v7a')) {
            return 'armeabi-v7a';
        }

        return null;
    }
}
