@extends('layout')
@section('title', 'Pengaturan')
@section('content')
<div class="mb-7">
    <h1>Pengaturan</h1>
    <p>Perbarui profil akun Anda dan kelola sistem Armada.</p>
</div>

@if($errors->any())
    <div class="mb-5 rounded-xl border border-red-300 bg-red-50 p-4 text-sm text-red-900">{{ $errors->first() }}</div>
@endif

<div class="grid gap-6 xl:grid-cols-[minmax(0,1fr)_minmax(0,26rem)]">
    <form class="panel" method="post" action="{{ route('pengaturan.update') }}">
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

    <div class="space-y-6">
        <section class="panel" data-system-panel>
            <h2 class="mb-1 text-lg font-bold">Favicon aplikasi</h2>
            <p class="mb-4 text-sm text-slate-600">Favicon disimpan di database dalam bentuk base64 sehingga tetap tampil setelah hosting dipindah.</p>
            <div class="mb-4 flex items-center gap-4">
                <div class="flex size-16 shrink-0 items-center justify-center overflow-hidden rounded-xl border border-white/70 bg-white/60">
                    @if($favicon)
                        <img id="favicon-preview" src="{{ $favicon }}" alt="Favicon saat ini" class="size-full object-contain">
                    @else
                        <img id="favicon-preview" src="" alt="Pratinjau favicon" class="hidden size-full object-contain">
                        <svg id="favicon-placeholder" class="size-8 text-slate-400" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" aria-hidden="true"><path stroke-linecap="round" stroke-linejoin="round" d="M2.25 15.75l5.159-5.159a2.25 2.25 0 0 1 3.182 0l5.159 5.159m-1.5-1.5l1.409-1.409a2.25 2.25 0 0 1 3.182 0l2.909 2.909M3.75 21h16.5A2.25 2.25 0 0 0 22.5 18.75V5.25A2.25 2.25 0 0 0 20.25 3H3.75A2.25 2.25 0 0 0 1.5 5.25v13.5A2.25 2.25 0 0 0 3.75 21z"/></svg>
                    @endif
                </div>
                <div class="text-sm text-slate-600">
                    @if($favicon)
                        <p class="font-semibold text-slate-800">Favicon aktif</p>
                        <p>Ukuran: {{ number_format(strlen($favicon) / 1024, 1) }} KB (base64)</p>
                    @else
                        <p>Belum ada favicon tersimpan.</p>
                    @endif
                </div>
            </div>
            <form id="favicon-form" class="space-y-3" enctype="multipart/form-data" data-upload-url="{{ route('sistem.favicon.upload') }}">
                <label class="block text-sm font-semibold">Pilih file favicon (.ico, .png, .jpg, .webp, .svg · maks 1 MB)
                    <input id="favicon-input" type="file" name="favicon" accept=".ico,.png,.jpg,.jpeg,.webp,.svg,image/*" required>
                </label>
                <div class="flex flex-wrap gap-3">
                    <button type="submit" class="button">Upload favicon</button>
                    @if($favicon)
                        <button type="button" class="cursor-pointer rounded-xl border border-red-300 bg-red-50 px-5 py-3 font-semibold text-red-800 hover:bg-red-100" data-system-action="{{ route('sistem.favicon.delete') }}" data-method="DELETE" data-reload="1" data-title="Hapus favicon?" data-confirm="Favicon akan dihapus dari database." data-button="Ya, hapus">Hapus favicon</button>
                    @endif
                </div>
            </form>
        </section>

        <section class="panel" data-system-panel>
            <h2 class="mb-1 text-lg font-bold">Pemeliharaan sistem</h2>
            <p class="mb-4 text-sm text-slate-600">Jalankan perintah pemeliharaan langsung dari panel ini. Output perintah ditampilkan pada log terminal di bawah.</p>
            <div class="grid gap-3">
                <button type="button" class="cursor-pointer rounded-xl border border-teal-900/20 bg-white/70 px-4 py-3 text-left font-semibold hover:bg-white disabled:cursor-not-allowed disabled:opacity-50" data-system-action="{{ route('sistem.symlink') }}" data-title="Buat symlink storage?" data-confirm="Perintah php artisan storage:link akan dijalankan agar gambar di storage/app/public dapat diakses dari public/storage." data-button="Ya, buat symlink" data-terminal="1">
                    <span class="flex items-center gap-2">
                        <svg class="size-5 text-teal-700" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" aria-hidden="true"><path stroke-linecap="round" stroke-linejoin="round" d="M13.19 8.688a4.5 4.5 0 0 1 1.242 7.244l-4.5 4.5a4.5 4.5 0 0 1-6.364-6.364l1.757-1.757m13.35-.622 1.757-1.757a4.5 4.5 0 0 0-6.364-6.364l-4.5 4.5a4.5 4.5 0 0 0 1.242 7.244"/></svg>
                        Buat symlink storage
                    </span>
                    <span class="mt-1 block text-xs font-normal text-slate-600">Tautkan public/storage ke storage/app/public untuk path gambar di hosting.</span>
                </button>
                <button type="button" class="cursor-pointer rounded-xl border border-teal-900/20 bg-white/70 px-4 py-3 text-left font-semibold hover:bg-white disabled:cursor-not-allowed disabled:opacity-50" data-system-action="{{ route('sistem.update') }}" data-title="Update dari GitHub?" data-confirm="Kode akan diperbarui dari branch main GitHub (git pull), dependensi composer diperbarui bila ada perubahan, lalu migrasi database dijalankan. Lanjutkan?" data-button="Ya, update sekarang" data-terminal="1">
                    <span class="flex items-center gap-2">
                        <svg class="size-5 text-teal-700" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" aria-hidden="true"><path stroke-linecap="round" stroke-linejoin="round" d="M12 16.5V9.75m0 0 3 3m-3-3-3 3M6.75 19.5a4.5 4.5 0 0 1-1.41-8.775 5.25 5.25 0 0 1 10.233-2.33 3 3 0 0 1 3.758 3.848A3.752 3.752 0 0 1 18 19.5H6.75z"/></svg>
                        Update dari GitHub
                    </span>
                    <span class="mt-1 block text-xs font-normal text-slate-600">Menjalankan git fetch/pull dari origin main, composer install bila ada perubahan, migrasi, dan pembersihan cache.</span>
                </button>
                <button type="button" class="cursor-pointer rounded-xl border border-teal-900/20 bg-white/70 px-4 py-3 text-left font-semibold hover:bg-white disabled:cursor-not-allowed disabled:opacity-50" data-system-action="{{ route('sistem.seed') }}" data-title="Jalankan seeder database?" data-confirm="Perintah php artisan db:seed --force akan dijalankan (migrasi otomatis bila tabel belum ada, lalu mengisi akun admin dan data kendaraan contoh)." data-button="Ya, jalankan seeder" data-terminal="1">
                    <span class="flex items-center gap-2">
                        <svg class="size-5 text-teal-700" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" aria-hidden="true"><path stroke-linecap="round" stroke-linejoin="round" d="M12 4.5v15m7.5-7.5h-15"/></svg>
                        Seed database
                    </span>
                    <span class="mt-1 block text-xs font-normal text-slate-600">Menjalankan php artisan db:seed --force. Aman dijalankan berulang; migrasi dijalankan otomatis bila tabel belum ada.</span>
                </button>
                <button type="button" class="cursor-pointer rounded-xl border border-teal-900/20 bg-white/70 px-4 py-3 text-left font-semibold hover:bg-white disabled:cursor-not-allowed disabled:opacity-50" data-system-action="{{ route('sistem.migrate') }}" data-title="Jalankan migrasi database?" data-confirm="Perintah php artisan migrate --force akan dijalankan." data-button="Ya, migrasi" data-terminal="1">
                    <span class="flex items-center gap-2">
                        <svg class="size-5 text-teal-700" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" aria-hidden="true"><path stroke-linecap="round" stroke-linejoin="round" d="M20.25 6.375c0 2.278-3.694 4.125-8.25 4.125S3.75 8.653 3.75 6.375m16.5 0c0-2.278-3.694-4.125-8.25-4.125S3.75 4.097 3.75 6.375m16.5 0v11.25c0 2.278-3.694 4.125-8.25 4.125s-8.25-1.847-8.25-4.125V6.375m16.5 5.625c0 2.278-3.694 4.125-8.25 4.125s-8.25-1.847-8.25-4.125"/></svg>
                        Migrasi database
                    </span>
                    <span class="mt-1 block text-xs font-normal text-slate-600">Menjalankan php artisan migrate --force untuk tabel yang belum terbentuk.</span>
                </button>
                <button type="button" class="cursor-pointer rounded-xl border border-teal-900/20 bg-white/70 px-4 py-3 text-left font-semibold hover:bg-white disabled:cursor-not-allowed disabled:opacity-50" data-system-action="{{ route('sistem.clear-cache') }}" data-title="Bersihkan cache?" data-confirm="Cache aplikasi, konfigurasi, route, dan view akan dibersihkan." data-button="Ya, bersihkan" data-terminal="1">
                    <span class="flex items-center gap-2">
                        <svg class="size-5 text-teal-700" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" aria-hidden="true"><path stroke-linecap="round" stroke-linejoin="round" d="M14.74 9l-.346 9m-4.788 0L9.26 9m9.968-3.21c.342.052.682.107 1.022.166m-1.022-.165L18.16 19.673a2.25 2.25 0 0 1-2.244 2.077H8.084a2.25 2.25 0 0 1-2.244-2.077L4.772 5.79m14.456 0a48.108 48.108 0 0 0-3.478-.397m-12 .562c.34-.059.68-.114 1.022-.165m0 0a48.11 48.11 0 0 1 3.478-.397m7.5 0v-.916c0-1.18-.91-2.164-2.09-2.201a51.964 51.964 0 0 0-3.32 0c-1.18.037-2.09 1.022-2.09 2.201v.916m7.5 0a48.667 48.667 0 0 0-7.5 0"/></svg>
                        Clear cache
                    </span>
                    <span class="mt-1 block text-xs font-normal text-slate-600">Menjalankan cache:clear, config:clear, route:clear, view:clear, dan event:clear.</span>
                </button>
            </div>
        </section>

        <section class="panel" id="terminal-panel" data-terminal-panel hidden>
            <div class="mb-3 flex items-center justify-between gap-3">
                <h2 class="text-lg font-bold">Log terminal</h2>
                <button type="button" class="cursor-pointer rounded-lg border border-slate-300 px-3 py-1 text-xs font-semibold text-slate-600 hover:bg-white" data-terminal-clear>Bersihkan log</button>
            </div>
            <pre id="terminal-output" class="max-h-96 overflow-auto rounded-xl bg-slate-950 p-4 font-mono text-xs leading-relaxed whitespace-pre-wrap text-emerald-200" aria-live="polite"></pre>
        </section>
    </div>
</div>
@endsection
