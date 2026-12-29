@extends('layout')
@section('title', $kendaraan->exists ? 'Edit kendaraan' : 'Tambah kendaraan')
@section('content')
<a href="/">← Inventaris</a><h1>@yield('title')</h1>
<form class="panel" method="post" enctype="multipart/form-data" action="{{ $kendaraan->exists ? route('kendaraan.update',$kendaraan) : route('kendaraan.store') }}">@csrf
@if($kendaraan->exists) @method('PUT') @endif
@foreach(['Identitas kendaraan'=>['nomor_polisi'=>'Nomor polisi','pabrikan'=>'Pabrikan','merk'=>'Merk','seri'=>'Seri','cc'=>'Kapasitas mesin (cc)'], 'Dokumen kendaraan'=>['no_stnk'=>'Nomor STNK','no_mesin'=>'Nomor mesin','no_rangka'=>'Nomor rangka'], 'Harga kendaraan'=>['harga_beli'=>'Harga beli (Rp)','harga_perbaiki'=>'Harga perbaikan (Rp)','harga_jual'=>'Harga jual (Rp)']] as $section=>$fields)
<fieldset><legend>{{ $section }}</legend><div class="grid">@foreach($fields as $name=>$label)
<label>{{ $label }}<input name="{{ $name }}" @if($name==='cc' || str_starts_with($name,'harga_')) type="number" min="0" step="1" @else maxlength="{{ $name==='nomor_polisi' ? 20 : 100 }}" @endif value="{{ old($name,$kendaraan->$name) }}" required>@error($name)<small class="error">{{ $message }}</small>@enderror</label>
@endforeach</div></fieldset>@endforeach
<fieldset><legend>Foto kendaraan</legend>@if($kendaraan->foto_url)<img class="preview" src="{{ $kendaraan->foto_url }}" alt="Foto saat ini">@endif<label>JPG, PNG, atau WebP · maksimal 500 KB<input type="file" name="foto" accept="image/jpeg,image/png,image/webp">@error('foto')<small class="error">{{ $message }}</small>@enderror</label></fieldset>
<div class="actions"><button class="button">Simpan kendaraan</button><a href="/">Batal</a></div></form>
@endsection
