<?php

namespace App\Http\Controllers;

use App\Models\Kendaraan;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;
use Illuminate\Validation\Rule;

class KendaraanController extends Controller
{
    public function index(Request $request)
    {
        $query = Kendaraan::latest('id');
        return $request->is('api/*')
            ? response()->json($query->paginate(20))
            : view('armada', ['list' => $query->get()]);
    }

    public function show(Kendaraan $kendaraan)
    {
        return response()->json($kendaraan);
    }

    public function create()
    {
        return view('form', ['kendaraan' => new Kendaraan]);
    }

    public function edit(Kendaraan $kendaraan)
    {
        return view('form', compact('kendaraan'));
    }

    public function store(Request $request)
    {
        return $this->persist($request, new Kendaraan);
    }

    public function update(Request $request, Kendaraan $kendaraan)
    {
        return $this->persist($request, $kendaraan);
    }

    private function persist(Request $request, Kendaraan $kendaraan)
    {
        $rules = [
            'nomor_polisi' => ['required', 'string', 'max:20', Rule::unique('kendaraan')->ignore($kendaraan)],
            'cc' => 'required|integer|min:0|max:4294967295',
            'foto' => 'nullable|image|mimes:jpg,jpeg,png,webp|max:500',
        ];
        foreach (['pabrikan','merk','seri','no_stnk','no_mesin','no_rangka'] as $field) {
            $rules[$field] = 'required|string|max:100';
        }
        foreach (['harga_beli','harga_perbaiki','harga_jual'] as $field) {
            $rules[$field] = 'required|integer|min:0|max:999999999999999';
        }
        $data = $request->validate($rules, ['required' => ':attribute wajib diisi.', 'foto.max' => 'Ukuran foto maksimal 500 KB.', 'nomor_polisi.unique' => 'Nomor polisi sudah terdaftar.']);
        unset($data['foto']);
        $created = !$kendaraan->exists;
        $old = $kendaraan->foto;
        $disk = Storage::disk('public');
        if ($request->hasFile('foto')) {
            $data['foto'] = $request->file('foto')->store('kendaraan', 'public');
            abort_unless($data['foto'], 500, 'Foto gagal disimpan.');
        }
        try {
            $kendaraan->fill($data)->save();
        } catch (\Throwable $error) {
            if (isset($data['foto'])) $disk->delete($data['foto']);
            throw $error;
        }
        if ($old && isset($data['foto'])) $disk->delete($old);
        return $request->is('api/*') ? response()->json($kendaraan->refresh(), $created ? 201 : 200) : redirect('/')->with('status', 'Data kendaraan tersimpan.');
    }

    public function destroy(Request $request, Kendaraan $kendaraan)
    {
        $kendaraan->delete();
        if ($kendaraan->foto) Storage::disk('public')->delete($kendaraan->foto);
        return $request->is('api/*') ? response()->noContent() : redirect('/')->with('status', 'Kendaraan dihapus.');
    }
}
