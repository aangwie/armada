<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration {
    public function up(): void
    {
        Schema::create('kendaraan', function (Blueprint $table) {
            $table->id();
            $table->string('nomor_polisi', 20)->unique();
            foreach (['pabrikan', 'merk', 'seri', 'no_stnk', 'no_mesin', 'no_rangka'] as $field) {
                $table->string($field, 100);
            }
            $table->unsignedInteger('cc');
            $table->string('foto')->nullable();
            foreach (['harga_beli', 'harga_perbaiki', 'harga_jual'] as $field) {
                $table->unsignedBigInteger($field);
            }
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('kendaraan');
    }
};
