<?php

namespace App\Http\Controllers;

use App\Support\AppVersion;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class AppVersionController extends Controller
{
    /**
     * Informasi versi terbaru & tautan unduhan APK (publik, tanpa autentikasi).
     */
    public function show(Request $request): JsonResponse
    {
        $info = AppVersion::info();

        $current = AppVersion::normalizeVersion(
            $request->query('version') ?? $request->header('X-App-Version')
        );
        $rawCode = $request->query('version_code') ?? $request->header('X-App-Version-Code');
        $versionCode = is_numeric($rawCode) ? (int) $rawCode : null;

        if ($current !== null) {
            $latest = (string) $info['latest_version'];
            $latestCode = (int) $info['latest_version_code'];

            $updateAvailable = version_compare($current, $latest, '<')
                || ($versionCode !== null && $versionCode > 0 && $versionCode < $latestCode);

            $info['current_version'] = $current;
            $info['update_available'] = $updateAvailable;
            $info['update_required'] = AppVersion::isOutdated($current, $versionCode);
        } else {
            $info['current_version'] = null;
            $info['update_available'] = null;
            $info['update_required'] = null;
        }

        return response()->json($info)->header('Cache-Control', 'no-store');
    }
}
