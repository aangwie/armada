<?php

namespace Database\Seeders;

use App\Models\Kendaraan;
use Illuminate\Database\Seeder;

class KendaraanSeeder extends Seeder
{
    /**
     * Seed the application's database with kendaraan data.
     */
    public function run(): void
    {
        $kendaraan = [
            [
                'nomor_polisi' => 'B 1234 ABC',
                'pabrikan' => 'Toyota',
                'merk' => 'Toyota',
                'seri' => 'Avanza 1.3 G M/T',
                'cc' => 1329,
                'no_stnk' => 'S1234567',
                'no_mesin' => '1NRF123456',
                'no_rangka' => 'MHFBA1234567890',
                'harga_beli' => 120000000,
                'harga_perbaiki' => 5000000,
                'harga_jual' => 145000000,
            ],
            [
                'nomor_polisi' => 'D 5678 EFG',
                'pabrikan' => 'Honda',
                'merk' => 'Honda',
                'seri' => 'Brio Satya E CVT',
                'cc' => 1199,
                'no_stnk' => 'S2345678',
                'no_mesin' => 'L15B234567',
                'no_rangka' => 'MHRGM2345678901',
                'harga_beli' => 95000000,
                'harga_perbaiki' => 3000000,
                'harga_jual' => 115000000,
            ],
            [
                'nomor_polisi' => 'F 9101 HJK',
                'pabrikan' => 'Suzuki',
                'merk' => 'Suzuki',
                'seri' => 'Ertiga GX M/T',
                'cc' => 1462,
                'no_stnk' => 'S3456789',
                'no_mesin' => 'K15B345678',
                'no_rangka' => 'MHYNC3456789012',
                'harga_beli' => 130000000,
                'harga_perbaiki' => 4000000,
                'harga_jual' => 152000000,
            ],
            [
                'nomor_polisi' => 'L 2345 MNO',
                'pabrikan' => 'Mitsubishi',
                'merk' => 'Mitsubishi',
                'seri' => 'Xpander Ultimate A/T',
                'cc' => 1499,
                'no_stnk' => 'S4567890',
                'no_mesin' => '4A91456789',
                'no_rangka' => 'MHRU14567890123',
                'harga_beli' => 165000000,
                'harga_perbaiki' => 6000000,
                'harga_jual' => 195000000,
            ],
            [
                'nomor_polisi' => 'N 6789 PQR',
                'pabrikan' => 'Daihatsu',
                'merk' => 'Daihatsu',
                'seri' => 'Terios R M/T',
                'cc' => 1495,
                'no_stnk' => 'S5678901',
                'no_mesin' => '2NR567890',
                'no_rangka' => 'MHKC15678901234',
                'harga_beli' => 135000000,
                'harga_perbaiki' => 5500000,
                'harga_jual' => 160000000,
            ],
            [
                'nomor_polisi' => 'AB 3456 CD',
                'pabrikan' => 'Toyota',
                'merk' => 'Toyota',
                'seri' => 'Innova 2.0 G M/T',
                'cc' => 1998,
                'no_stnk' => 'S6789012',
                'no_mesin' => '1TR678901',
                'no_rangka' => 'MHFXW6789012345',
                'harga_beli' => 180000000,
                'harga_perbaiki' => 7000000,
                'harga_jual' => 215000000,
            ],
            [
                'nomor_polisi' => 'AD 7890 EF',
                'pabrikan' => 'Honda',
                'merk' => 'Honda',
                'seri' => 'HR-V 1.5 E CVT',
                'cc' => 1498,
                'no_stnk' => 'S7890123',
                'no_mesin' => 'L15Z789012',
                'no_rangka' => 'MHRV17890123456',
                'harga_beli' => 200000000,
                'harga_perbaiki' => 5000000,
                'harga_jual' => 238000000,
            ],
            [
                'nomor_polisi' => 'B 1122 STR',
                'pabrikan' => 'Hyundai',
                'merk' => 'Hyundai',
                'seri' => 'Creta Prime',
                'cc' => 1497,
                'no_stnk' => 'S8901234',
                'no_mesin' => 'G4FL890123',
                'no_rangka' => 'MHKCR18901234567',
                'harga_beli' => 210000000,
                'harga_perbaiki' => 4000000,
                'harga_jual' => 245000000,
            ],
            [
                'nomor_polisi' => 'DK 3344 XYZ',
                'pabrikan' => 'Toyota',
                'merk' => 'Toyota',
                'seri' => 'Hilux 2.4 G M/T',
                'cc' => 2393,
                'no_stnk' => 'S9012345',
                'no_mesin' => '2GD901234',
                'no_rangka' => 'MHFXW9012345678',
                'harga_beli' => 190000000,
                'harga_perbaiki' => 8000000,
                'harga_jual' => 230000000,
            ],
            [
                'nomor_polisi' => 'W 5566 UVW',
                'pabrikan' => 'Wuling',
                'merk' => 'Wuling',
                'seri' => 'Cortez D M/T',
                'cc' => 1498,
                'no_stnk' => 'S0123456',
                'no_mesin' => 'L2B012345',
                'no_rangka' => 'MHHW10123456789',
                'harga_beli' => 110000000,
                'harga_perbaiki' => 3500000,
                'harga_jual' => 132000000,
            ],
        ];

        foreach ($kendaraan as $data) {
            Kendaraan::updateOrCreate(
                ['nomor_polisi' => $data['nomor_polisi']],
                $data,
            );
        }
    }
}
