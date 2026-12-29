<?php

namespace App\Http\Controllers;

use App\Models\User;
use App\Support\LoginCaptcha;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Validation\ValidationException;

class LoginController extends Controller
{
    public function form()
    {
        return response()->view('login', LoginCaptcha::issue())->header('Cache-Control', 'no-store');
    }

    public function captcha()
    {
        return response()->json(LoginCaptcha::issue())->header('Cache-Control', 'no-store');
    }

    public function login(Request $request)
    {
        $data = $request->validate([
            'identifier' => 'required|string|max:255', 'password' => 'required|string|max:1024',
            'captcha_id' => 'required|uuid', 'captcha' => 'required|string|max:16',
        ]);
        if (!LoginCaptcha::verify($data['captcha_id'], $data['captcha'])) {
            throw ValidationException::withMessages(['captcha' => 'Kode salah atau sudah kedaluwarsa. Gunakan kode baru.']);
        }
        $identifier = $data['identifier'];
        $phone = User::normalizePhone($identifier);
        $credentials = match (true) {
            str_contains($identifier, '@') => ['email' => strtolower($identifier)],
            ctype_digit($phone) => ['phone' => $phone],
            default => ['username' => $identifier],
        };
        $credentials['password'] = $data['password'];
        $guard = Auth::guard('web');
        if ($request->is('api/*')) {
            if ($guard->once($credentials)) {
                $token = $guard->user()->createToken('android', ['*'], now()->addDays(30));
                return response()->json(['token_type' => 'Bearer', 'access_token' => $token->plainTextToken])->header('Cache-Control', 'no-store');
            }
        } elseif ($guard->attempt($credentials)) {
            $request->session()->regenerate();
            return redirect()->intended('/');
        }
        throw ValidationException::withMessages(['identifier' => 'Identitas pengguna atau kata sandi salah.']);
    }

    public function logout(Request $request)
    {
        if ($request->is('api/*')) {
            $request->user()->currentAccessToken()->delete();
            return response()->noContent();
        }
        Auth::guard('web')->logout();
        $request->session()->invalidate();
        $request->session()->regenerateToken();
        return redirect()->route('login');
    }
}
