<?php

namespace App\Http\Middleware;

use App\Support\AppVersion;
use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

/**
 * Tolak aplikasi Android versi lama agar tidak dapat mengakses API.
 */
class EnsureAndroidAppVersion
{
    public function handle(Request $request, Closure $next): Response
    {
        $current = AppVersion::normalizeVersion($request->header('X-App-Version'));
        $rawCode = $request->header('X-App-Version-Code');
        $versionCode = is_numeric($rawCode) ? (int) $rawCode : null;

        if (! AppVersion::isOutdated($current, $versionCode)) {
            return $next($request);
        }

        $info = AppVersion::info();
        $latest = (string) ($info['latest_version'] ?? config('armada.android.latest_version'));

        $message = $current === null
            ? 'Aplikasi Armada Anda wajib diperbarui sebelum dapat terhubung ke server. Silakan perbarui ke versi '.$latest.' atau lebih baru.'
            : 'Versi aplikasi Armada Anda ('.$current.') sudah tidak didukung. Silakan perbarui ke versi '.$latest.' atau lebih baru.';

        return response()->json(array_merge($info, [
            'message' => $message,
            'error' => 'upgrade_required',
            'update_required' => true,
            'current_version' => $current,
        ]), 426)->header('Cache-Control', 'no-store');
    }
}
