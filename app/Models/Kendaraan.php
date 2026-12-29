<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Kendaraan extends Model
{
    protected $table = 'kendaraan';
    protected $fillable = ['nomor_polisi', 'pabrikan', 'merk', 'seri', 'cc', 'no_stnk', 'no_mesin', 'no_rangka', 'foto', 'harga_beli', 'harga_perbaiki', 'harga_jual'];
    protected $hidden = ['foto'];
    protected $appends = ['foto_url'];

    public function getFotoUrlAttribute(): ?string
    {
        return $this->foto ? asset('storage/'.$this->foto) : null;
    }
}
