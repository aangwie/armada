<?php

namespace App\Http\Controllers;

use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\Rule;

class PengaturanController extends Controller
{
    public function edit(Request $request)
    {
        return view('pengaturan', [
            'user' => $request->user(),
            'favicon' => \App\Models\Setting::favicon(),
        ]);
    }

    public function update(Request $request)
    {
        $user = $request->user();

        $data = $request->validate([
            'name' => ['required', 'string', 'max:255'],
            'username' => ['nullable', 'string', 'max:255', Rule::unique('users')->ignore($user->id)],
            'email' => ['required', 'email', 'max:255', Rule::unique('users')->ignore($user->id)],
            'phone' => ['nullable', 'string', 'max:16'],
            'password' => ['nullable', 'string', 'min:8', 'max:1024', 'confirmed'],
        ], [
            'required' => ':attribute wajib diisi.',
            'username.unique' => 'Nama pengguna sudah dipakai.',
            'email.unique' => 'Email sudah dipakai.',
            'password.min' => 'Kata sandi minimal :min karakter.',
            'password.confirmed' => 'Konfirmasi kata sandi tidak cocok.',
        ]);

        if (!empty($data['phone'])) {
            $data['phone'] = User::normalizePhone($data['phone']);
            validator(['phone' => $data['phone']], [
                'phone' => [Rule::unique('users')->ignore($user->id)],
            ], ['phone.unique' => 'Nomor HP sudah dipakai.'])->validate();
        }

        if (empty($data['password'])) {
            unset($data['password']);
        }

        $user->fill($data)->save();

        return redirect()->route('pengaturan')->with('status', 'Pengaturan berhasil disimpan.');
    }
}
