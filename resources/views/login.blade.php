@extends('layout')
@section('title', 'Masuk')
@section('content')
<form class="panel mx-auto max-w-md" method="post" action="{{ route('login') }}">
    @csrf
    <h1>Masuk ke Armada</h1>
    <p class="mb-6">Gunakan akun Anda untuk membuka inventaris.</p>
    @if($errors->any())<p class="error mb-4" role="alert">{{ $errors->first() }}</p>@endif
    <fieldset class="space-y-4">
        <label>Nama pengguna, email, atau nomor HP<input name="identifier" value="{{ old('identifier') }}" autocomplete="username" required autofocus></label>
        <div>
            <label for="password">Kata sandi</label>
            <div class="relative">
                <input id="password" class="pe-32!" type="password" name="password" autocomplete="current-password" required>
                <button hidden id="password-toggle" type="button" aria-controls="password" class="absolute inset-y-0 right-3 cursor-pointer text-sm font-semibold text-teal-900">Tampilkan</button>
            </div>
        </div>
        <div class="flex items-center gap-3"><img src="{{ $image }}" alt="Gambar kode verifikasi"><a href="{{ route('login') }}">Ganti kode</a></div>
        <input type="hidden" name="captcha_id" value="{{ $captcha_id }}">
        <label>Kode pada gambar<input name="captcha" maxlength="6" autocomplete="off" spellcheck="false" required></label>
    </fieldset>
    <button class="button w-full justify-center">Masuk</button>
</form>
@endsection
