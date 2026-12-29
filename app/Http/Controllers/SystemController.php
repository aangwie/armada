<?php

namespace App\Http\Controllers;

use App\Models\Setting;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Artisan;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Process;
use Illuminate\Support\Facades\Validator;

class SystemController extends Controller
{
    private const STEP_TIMEOUT = 180;

    /**
     * Jalankan proses dan kumpulkan output (stdout + stderr) sebagai terminal log.
     */
    private function runTask(string $label, array|string $command, ?int $timeout = null): array
    {
        $result = Process::path(base_path())
            ->timeout($timeout ?? self::STEP_TIMEOUT)
            ->run($command);

        return [
            'label' => $label,
            'command' => is_array($command) ? implode(' ', $command) : $command,
            'output' => trim($result->output()."\n".$result->errorOutput()),
            'exit_code' => $result->exitCode() ?? 1,
        ];
    }

    private function jsonFromSteps(array $steps, string $successMessage, string $failedMessage): JsonResponse
    {
        $failed = collect($steps)->first(fn (array $step) => $step['exit_code'] !== 0);

        $log = collect($steps)->map(function (array $step) {
            $line = '=== '.$step['label'].' ===';
            if (($step['command'] ?? '') !== '') {
                $line .= "\n$ ".$step['command'];
            }
            $line .= "\n".($step['output'] !== '' ? $step['output'] : '(tidak ada output)');

            return $line;
        })->implode("\n\n");

        return response()->json([
            'ok' => $failed === null,
            'message' => $failed === null ? $successMessage : $failedMessage.$failed['label'],
            'exit_code' => $failed['exit_code'] ?? 0,
            'output' => $log,
            'steps' => $steps,
        ], $failed === null ? 200 : 500);
    }

    public function symlink(): JsonResponse
    {
        $link = public_path('storage');
        $target = storage_path('app/public');

        if (is_link($link)) {
            $current = realpath($link);

            if ($current === realpath($target)) {
                return response()->json([
                    'ok' => true,
                    'message' => 'Symlink storage sudah aktif dan mengarah ke folder yang benar.',
                    'exit_code' => 0,
                    'output' => "public/storage -> {$current}",
                ]);
            }

            unlink($link);
        } elseif (file_exists($link)) {
            return response()->json([
                'ok' => false,
                'message' => 'Folder public/storage sudah ada tetapi bukan symlink. Hapus manual terlebih dahulu.',
                'exit_code' => 1,
                'output' => '',
            ], 422);
        }

        if (! is_dir($target)) {
            @mkdir($target, 0775, true);
        }

        $steps = [];
        $result = Process::path(base_path())->timeout(60)->run(['php', 'artisan', 'storage:link', '--force']);

        if (is_link($link) && realpath($link) === realpath($target)) {
            $steps[] = [
                'label' => 'Membuat symlink storage',
                'command' => 'php artisan storage:link --force',
                'output' => trim($result->output()."\n".$result->errorOutput()) ?: "public/storage -> {$target}",
                'exit_code' => 0,
            ];
        } else {
            $steps[] = [
                'label' => 'Membuat symlink storage',
                'command' => 'php artisan storage:link --force',
                'output' => trim($result->output()."\n".$result->errorOutput()) ?: 'Symlink tidak terbentuk.',
                'exit_code' => $result->exitCode() ?? 1,
            ];
        }

        return $this->jsonFromSteps($steps, 'Symlink storage berhasil dibuat.', 'Gagal membuat symlink: ');
    }

    public function migrate(): JsonResponse
    {
        try {
            Artisan::call('migrate', ['--force' => true]);
            $output = trim(Artisan::output());
            $exitCode = 0;
        } catch (\Throwable $e) {
            $output = $e->getMessage();
            $exitCode = 1;
        }

        $step = [
            'label' => 'Migrasi database',
            'command' => 'php artisan migrate --force',
            'output' => $output,
            'exit_code' => $exitCode,
        ];

        return $this->jsonFromSteps([$step], 'Migrasi database selesai.', 'Migrasi database gagal: ');
    }

    public function seed(): JsonResponse
    {
        $steps = [$this->runTask('Menjalankan seeder database', ['php', 'artisan', 'db:seed', '--force'])];

        return $this->jsonFromSteps(
            $steps,
            'Seeder database selesai dijalankan.',
            'Seeder database gagal: '
        );
    }

    public function clearCache(): JsonResponse
    {
        $steps = [];
        $failed = false;

        foreach (['cache:clear', 'config:clear', 'route:clear', 'view:clear', 'event:clear'] as $command) {
            try {
                Artisan::call($command);
                $output = trim(Artisan::output());
                $exitCode = 0;
            } catch (\Throwable $e) {
                $output = $e->getMessage();
                $exitCode = 1;
                $failed = true;
            }

            $steps[] = [
                'label' => 'Membersihkan cache: '.$command,
                'command' => 'php artisan '.$command,
                'output' => $output !== '' ? $output : 'OK',
                'exit_code' => $exitCode,
            ];
        }

        try {
            Cache::flush();
            $steps[] = [
                'label' => 'Mengosongkan cache store',
                'command' => 'Cache::flush()',
                'output' => 'Cache store ('.config('cache.default').') berhasil dikosongkan.',
                'exit_code' => 0,
            ];
        } catch (\Throwable $e) {
            $failed = true;
            $steps[] = [
                'label' => 'Mengosongkan cache store',
                'command' => 'Cache::flush()',
                'output' => $e->getMessage(),
                'exit_code' => 1,
            ];
        }

        return $this->jsonFromSteps(
            $steps,
            'Semua cache berhasil dibersihkan.',
            'Sebagian cache gagal dibersihkan: '
        );
    }

    public function update(Request $request): JsonResponse
    {
        $git = ['git', '-c', 'safe.directory='.base_path(), '-C', base_path()];
        $steps = [];

        $steps[] = $this->runTask('Mengambil informasi terbaru dari GitHub', [...$git, 'fetch', 'origin']);

        if (end($steps)['exit_code'] === 0) {
            $steps[] = $this->runTask('Commit lokal', [...$git, 'rev-parse', '--short', 'HEAD']);
            $steps[] = $this->runTask('Commit remote', [...$git, 'rev-parse', '--short', 'origin/main']);
            $pull = $this->runTask('Menarik pembaruan (git pull --ff-only)', [...$git, 'pull', '--ff-only', 'origin', 'main']);
            $steps[] = $pull;

            $upToDate = $pull['exit_code'] === 0
                && (str_contains(strtolower($pull['output']), 'already up to date')
                    || str_contains(strtolower($pull['output']), 'sudah terbaru')
                    || trim($pull['output']) === '');

            if ($pull['exit_code'] === 0 && ! $upToDate) {
                $steps[] = $this->runTask(
                    'Memperbarui dependensi Composer',
                    ['composer', 'install', '--no-dev', '--no-interaction', '--optimize-autoloader'],
                );
            } elseif ($upToDate) {
                $steps[] = [
                    'label' => 'Status pembaruan',
                    'command' => '',
                    'output' => 'Kode sudah versi terbaru, tidak ada perubahan yang perlu ditarik.',
                    'exit_code' => 0,
                ];
            }
        }

        $hasFailure = collect($steps)->contains(fn (array $step) => $step['exit_code'] !== 0);

        if (! $hasFailure && $request->boolean('migrate', true)) {
            $steps[] = $this->runTask('Menjalankan migrasi database', ['php', 'artisan', 'migrate', '--force']);
        }

        if (! collect($steps)->contains(fn (array $step) => $step['exit_code'] !== 0)) {
            $steps[] = $this->runTask('Membersihkan cache', ['php', 'artisan', 'optimize:clear']);
        }

        return $this->jsonFromSteps(
            $steps,
            'Pembaruan dari GitHub selesai.',
            'Pembaruan berhenti pada langkah: '
        );
    }

    public function uploadFavicon(Request $request): JsonResponse
    {
        $validator = Validator::make($request->all(), [
            'favicon' => ['required', 'file', 'mimes:ico,png,jpg,jpeg,webp,svg', 'max:1024'],
        ], [
            'favicon.required' => 'Pilih file favicon terlebih dahulu.',
            'favicon.file' => 'Favicon tidak valid.',
            'favicon.mimes' => 'Favicon harus berupa .ico, .png, .jpg, .webp, atau .svg.',
            'favicon.max' => 'Ukuran favicon maksimal 1 MB.',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'ok' => false,
                'message' => $validator->errors()->first(),
                'exit_code' => 1,
                'output' => $validator->errors()->first(),
            ], 422);
        }

        $file = $request->file('favicon');
        $mimes = [
            'ico' => 'image/x-icon',
            'png' => 'image/png',
            'jpg' => 'image/jpeg',
            'jpeg' => 'image/jpeg',
            'webp' => 'image/webp',
            'svg' => 'image/svg+xml',
        ];
        $ext = strtolower($file->getClientOriginalExtension() ?: ($file->guessExtension() ?: 'png'));
        $mime = $mimes[$ext] ?? ($file->getMimeType() ?: 'image/png');

        $base64 = 'data:'.$mime.';base64,'.base64_encode(file_get_contents($file->getRealPath()));

        try {
            Setting::putValue('favicon', $base64);
        } catch (\Throwable $e) {
            return response()->json([
                'ok' => false,
                'message' => 'Gagal menyimpan favicon ke database: '.$e->getMessage(),
                'exit_code' => 1,
                'output' => $e->getMessage(),
            ], 500);
        }

        return response()->json([
            'ok' => true,
            'message' => 'Favicon berhasil disimpan ke database ('.number_format(strlen($base64) / 1024, 1).' KB base64).',
            'exit_code' => 0,
            'favicon' => $base64,
            'output' => 'Setting [favicon] tersimpan. Ukuran: '.strlen($base64).' byte (base64).',
        ]);
    }

    public function deleteFavicon(): JsonResponse
    {
        Setting::putValue('favicon', null);

        return response()->json([
            'ok' => true,
            'message' => 'Favicon berhasil dihapus dari database.',
            'exit_code' => 0,
            'output' => 'Setting [favicon] dikosongkan.',
        ]);
    }
}
