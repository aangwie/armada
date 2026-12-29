<?php

namespace App\Http\Controllers;

use App\Models\Kendaraan;

class DashboardController extends Controller
{
    public function index()
    {
        return view('dashboard', [
            'totalKendaraan' => Kendaraan::count(),
            'totalNilaiJual' => (int) Kendaraan::sum('harga_jual'),
            'totalNilaiBeli' => (int) Kendaraan::sum('harga_beli'),
            'totalMerek' => Kendaraan::distinct()->count('merk'),
            'terbaru' => Kendaraan::latest('id')->limit(5)->get(),
        ]);
    }
}
