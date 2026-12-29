<?php

namespace App\Support;

use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Str;

class LoginCaptcha
{
    public static function issue(): array
    {
        $id = (string) Str::uuid();
        $image = imagecreatetruecolor(160, 48);
        imagefill($image, 0, 0, imagecolorallocate($image, 232, 248, 244));
        $ink = imagecolorallocate($image, 16, 67, 60);
        $accent = imagecolorallocate($image, 164, 205, 200);
        for ($i = 0; $i < 7; $i++) {
            imageline($image, random_int(0,159), random_int(0,47), random_int(0,159), random_int(0,47), $accent);
        }
        $answer = '';
        $alphabet = '23456789ABCDEFGHJKLMNPQRSTUVWXYZ';
        for ($i = 0; $i < 6; $i++) {
            $letter = $alphabet[random_int(0, strlen($alphabet) - 1)];
            $answer .= $letter;
            imagestring($image, 5, 12 + $i * 24, random_int(9,22), $letter, $ink);
        }
        ob_start();
        imagepng($image);
        $png = ob_get_clean();
        Cache::put('captcha:'.$id, $answer, now()->addMinutes(5));
        return ['captcha_id' => $id, 'image' => 'data:image/png;base64,'.base64_encode($png)];
    }

    public static function verify(string $id, string $answer): bool
    {
        return (bool) Cache::lock('captcha-lock:'.$id, 5)->get(function () use ($id, $answer) {
            $expected = Cache::pull('captcha:'.$id);
            return $expected !== null && hash_equals($expected, strtoupper(trim($answer)));
        });
    }
}
