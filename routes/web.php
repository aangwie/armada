<?php

use App\Http\Controllers\DashboardController;
use App\Http\Controllers\KendaraanController;
use Illuminate\Support\Facades\Route;

use App\Http\Controllers\LoginController;
use App\Http\Controllers\PengaturanController;
use App\Http\Controllers\SystemController;

Route::middleware('guest')->group(function () {
    Route::get('/login', [LoginController::class, 'form'])->middleware('throttle:30,1')->name('login');
    Route::post('/login', [LoginController::class, 'login'])->middleware('throttle:6,1');
});
Route::middleware('auth')->group(function () {
    Route::get('/', [DashboardController::class, 'index'])->name('home');
    Route::get('/dashboard', [DashboardController::class, 'index'])->name('dashboard');
    Route::get('/pengaturan', [PengaturanController::class, 'edit'])->name('pengaturan');
    Route::put('/pengaturan', [PengaturanController::class, 'update'])->name('pengaturan.update');

    Route::prefix('pengaturan/sistem')->name('sistem.')->group(function () {
        Route::post('/symlink', [SystemController::class, 'symlink'])->name('symlink');
        Route::post('/migrate', [SystemController::class, 'migrate'])->name('migrate');
        Route::post('/seed', [SystemController::class, 'seed'])->name('seed');
        Route::post('/clear-cache', [SystemController::class, 'clearCache'])->name('clear-cache');
        Route::post('/update', [SystemController::class, 'update'])->name('update');
        Route::post('/favicon', [SystemController::class, 'uploadFavicon'])->name('favicon.upload');
        Route::delete('/favicon', [SystemController::class, 'deleteFavicon'])->name('favicon.delete');
    });

    Route::resource('kendaraan', KendaraanController::class)->except('show')->parameters(['kendaraan' => 'kendaraan']);
    Route::post('/logout', [LoginController::class, 'logout'])->name('logout');
});
