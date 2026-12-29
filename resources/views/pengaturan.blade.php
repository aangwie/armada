@extends('layout')
@section('title', 'Pengaturan')
@section('content')
<div class="mb-7">
    <h1>Pengaturan</h1>
    <p>Perbarui profil akun Anda.</p>
</div>
<form class="panel max-w-2xl" method="post" action="{{ route('pengaturan.update') }}">
    @csrf
    @method('PUT')
    <fieldset>
        <legend>Profil</legend>
        <div class="grid">
            <label>Nama<input name="name" value="{{ old('name', $user->name) }}" maxlength="255" required>@error('name')<small class="error">{{ $message }}</small>@enderror</label>
            <label>Nama pengguna<input name="username" value="{{ old('username', $user->username) }}" maxlength="255">@error('username')<small class="error">{{ $message }}</small>@enderror</label>
            <label>Email<input type="email" name="email" value="{{ old('email', $user->email) }}" maxlength="255" required>@error('email')<small class="error">{{ $message }}</small>@enderror</label>
            <label>Nomor HP<input name="phone" value="{{ old('phone', $user->phone) }}" maxlength="16">@error('phone')<small class="error">{{ $message }}</small>@enderror</label>
        </div>
    </fieldset>
    <fieldset>
        <legend>Ganti kata sandi</legend>
        <div class="grid">
            <label>Kata sandi baru<input type="password" name="password" autocomplete="new-password" minlength="8">@error('password')<small class="error">{{ $message }}</small>@enderror</label>
            <label>Konfirmasi kata sandi baru<input type="password" name="password_confirmation" autocomplete="new-password" minlength="8"></label>
        </div>
        <p class="mt-2 text-sm text-slate-600">Kosongkan jika tidak ingin mengganti kata sandi.</p>
    </fieldset>
    <div class="actions"><button class="button">Simpan pengaturan</button></div>
</form>
@endsection
