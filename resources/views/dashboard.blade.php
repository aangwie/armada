@extends('layout')
@section('title', 'Dashboard')
@section('content')
<div class="mb-7">
    <h1>Dashboard</h1>
    <p>Ringkasan inventaris kendaraan Armada.</p>
</div>
<div class="mb-8 grid gap-4 sm:grid-cols-2 lg:grid-cols-4">
    <div class="stat-card bg-linear-to-br from-teal-600 to-cyan-600">
        <div class="stat-card-icon">
            <svg class="size-6" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" aria-hidden="true"><path stroke-linecap="round" stroke-linejoin="round" d="M8.25 18.75a1.5 1.5 0 0 1-3 0m3 0a1.5 1.5 0 0 0-3 0m3 0h6m-9 0H3.375a1.125 1.125 0 0 1-1.125-1.125V14.25m17.25 4.5a1.5 1.5 0 0 1-3 0m3 0a1.5 1.5 0 0 0-3 0m3 0h1.125c.621 0 1.129-.504 1.09-1.124a17.902 17.902 0 0 0-3.213-9.193 2.056 2.056 0 0 0-1.58-.86H14.25M16.5 18.75h-2.25m0-11.177v-.958c0-.568-.422-1.048-.987-1.106a48.554 48.554 0 0 0-10.026 0 1.106 1.106 0 0 0-.987 1.106v7.635m12-6.677v6.677m0 4.5v-4.5m0 0h-12"/></svg>
        </div>
        <p class="stat-card-label">Total kendaraan</p>
        <p class="stat-card-value">{{ number_format($totalKendaraan, 0, ',', '.') }}</p>
    </div>
    <div class="stat-card bg-linear-to-br from-emerald-600 to-green-600">
        <div class="stat-card-icon">
            <svg class="size-6" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" aria-hidden="true"><path stroke-linecap="round" stroke-linejoin="round" d="M12 6v12m-3-2.818.879.659c1.171.879 3.07.879 4.242 0 1.172-.879 1.172-2.303 0-3.182C13.536 12.219 12.768 12 12 12c-.725 0-1.45-.22-2.003-.659-1.106-.879-1.106-2.303 0-3.182s2.9-.879 4.006 0l.415.33M21 12a9 9 0 1 1-18 0 9 9 0 0 1 18 0Z"/></svg>
        </div>
        <p class="stat-card-label">Total nilai jual</p>
        <p class="stat-card-value text-xl sm:text-2xl">Rp {{ number_format($totalNilaiJual, 0, ',', '.') }}</p>
    </div>
    <div class="stat-card bg-linear-to-br from-blue-600 to-indigo-600">
        <div class="stat-card-icon">
            <svg class="size-6" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" aria-hidden="true"><path stroke-linecap="round" stroke-linejoin="round" d="M2.25 18.75a60.07 60.07 0 0 1 15.797 2.101c.727.198 1.453-.342 1.453-1.096V18.75M3.75 4.5v.75A.75.75 0 0 1 3 6h-.75m0 0v-.375c0-.621.504-1.125 1.125-1.125H20.25M2.25 6v9m18-10.5v.75c0 .414.336.75.75.75h.75m-1.5-1.5h.375c.621 0 1.125.504 1.125 1.125v9.75c0 .621-.504 1.125-1.125 1.125h-.375m1.5-1.5H21a.75.75 0 0 0-.75.75v.75m0 0H3.75m0 0h-.375a1.125 1.125 0 0 1-1.125-1.125V15m1.5 1.5v-.75A.75.75 0 0 0 3 15h-.75M15 10.5a3 3 0 1 1-6 0 3 3 0 0 1 6 0Zm3 0h.008v.008H18V10.5Zm-12 0h.008v.008H6V10.5Z"/></svg>
        </div>
        <p class="stat-card-label">Total nilai beli</p>
        <p class="stat-card-value text-xl sm:text-2xl">Rp {{ number_format($totalNilaiBeli, 0, ',', '.') }}</p>
    </div>
    <div class="stat-card bg-linear-to-br from-amber-500 to-orange-600">
        <div class="stat-card-icon">
            <svg class="size-6" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" aria-hidden="true"><path stroke-linecap="round" stroke-linejoin="round" d="M9.568 3H5.25A2.25 2.25 0 0 0 3 5.25v4.318c0 .597.237 1.17.659 1.591l9.581 9.581c.699.699 1.78.872 2.607.33a18.095 18.095 0 0 0 5.223-5.223c.542-.827.369-1.908-.33-2.607L11.16 3.66A2.25 2.25 0 0 0 9.568 3Z"/><path stroke-linecap="round" stroke-linejoin="round" d="M6 6h.008v.008H6V6Z"/></svg>
        </div>
        <p class="stat-card-label">Merek terdaftar</p>
        <p class="stat-card-value">{{ number_format($totalMerek, 0, ',', '.') }}</p>
    </div>
</div>
<section class="panel overflow-x-auto" aria-label="Kendaraan terbaru">
    <div class="mb-4 flex flex-wrap items-center justify-between gap-3">
        <h2 class="text-lg font-bold">Kendaraan terbaru</h2>
        <a class="button" href="{{ route('kendaraan.create') }}">+ Tambah kendaraan</a>
    </div>
    <table class="w-full text-sm">
        <thead><tr><th class="text-left">Nomor polisi</th><th class="text-left">Kendaraan</th><th class="text-left">CC</th><th class="text-left">Harga jual</th></tr></thead>
        <tbody>
        @forelse($terbaru as $item)
            <tr>
                <td class="whitespace-nowrap py-2 font-mono font-bold">{{ $item->nomor_polisi }}</td>
                <td class="py-2"><strong>{{ $item->merk }} {{ $item->seri }}</strong><div class="text-slate-600">{{ $item->pabrikan }}</div></td>
                <td class="py-2">{{ $item->cc }}</td>
                <td class="whitespace-nowrap py-2">Rp {{ number_format($item->harga_jual, 0, ',', '.') }}</td>
            </tr>
        @empty
            <tr><td colspan="4" class="py-4 text-slate-600">Belum ada kendaraan terdaftar.</td></tr>
        @endforelse
        </tbody>
    </table>
</section>
@endsection
