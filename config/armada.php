<?php

return [
    /*
    |--------------------------------------------------------------------------
    | Aplikasi Android Armada
    |--------------------------------------------------------------------------
    |
    | Versi minimum yang diizinkan mengakses endpoint /api/*. Klien Android
    | yang mengirim X-App-Version lebih lama dari nilai ini akan ditolak
    | dengan HTTP 426 (Upgrade Required).
    |
    */
    'android' => [
        'min_version' => env('ARMADA_ANDROID_MIN_VERSION', '26.12.3'),
        'min_version_code' => (int) env('ARMADA_ANDROID_MIN_VERSION_CODE', 261203),

        // Fallback bila GitHub API tidak dapat diakses dari server hosting.
        'latest_version' => env('ARMADA_ANDROID_LATEST_VERSION', '26.12.3'),
        'latest_version_code' => (int) env('ARMADA_ANDROID_LATEST_VERSION_CODE', 261203),
        'release_tag' => env('ARMADA_ANDROID_RELEASE_TAG', 'v26.12.3'),

        'github_repo' => env('ARMADA_GITHUB_REPO', 'aangwie/armada'),
        'github_token' => env('ARMADA_GITHUB_TOKEN'),
        'cache_ttl' => (int) env('ARMADA_UPDATE_CACHE_TTL', 600),
    ],
];
