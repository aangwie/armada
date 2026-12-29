@extends('layout')
@section('title', 'Inventaris kendaraan')
@section('content')
<div class="mb-7 flex flex-wrap items-center justify-between gap-4">
    <div><h1>Inventaris kendaraan</h1><p>{{ number_format($list->count(), 0, ',', '.') }} kendaraan terdaftar</p></div>
    <a class="button" href="{{ route('kendaraan.create') }}">+ Tambah kendaraan</a>
</div>
<section class="panel overflow-x-auto" aria-label="Daftar kendaraan">
    <table id="inventaris" class="display w-full text-sm">
        <thead><tr><th>Nomor polisi</th><th>Kendaraan</th><th>CC</th><th>Harga jual</th><th>Aksi</th></tr></thead>
        <tbody>
        @foreach($list as $item)
            <tr>
                <td class="whitespace-nowrap font-mono font-bold">{{ $item->nomor_polisi }}</td>
                <td><div class="flex items-center gap-3">
                    @if($item->foto_url)<img class="size-12 rounded-lg object-cover" src="{{ $item->foto_url }}" alt="" loading="lazy">@endif
                    <div><strong>{{ $item->merk }} {{ $item->seri }}</strong><div>{{ $item->pabrikan }}</div></div>
                </div></td>
                <td>{{ $item->cc }}</td>
                <td class="whitespace-nowrap" data-order="{{ $item->harga_jual }}">Rp {{ number_format($item->harga_jual,0,',','.') }}</td>
                <td><div class="actions whitespace-nowrap">
                    <a href="{{ route('kendaraan.edit', $item) }}">Lihat / edit</a>
                    <form method="post" action="{{ route('kendaraan.destroy', $item) }}" data-confirm="Kendaraan {{ $item->nomor_polisi }} akan dihapus permanen." data-confirm-title="Hapus kendaraan?" data-confirm-button="Ya, hapus">
                        @csrf @method('DELETE')<button class="cursor-pointer text-red-800 hover:underline">Hapus</button>
                    </form>
                </div></td>
            </tr>
        @endforeach
        </tbody>
    </table>
</section>
@endsection
