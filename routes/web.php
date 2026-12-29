<?php

use App\Http\Controllers\DashboardController;
use App\Http\Controllers\KendaraanController;
use Illuminate\Support\Facades\Route;

use App\Http\Controllers\LoginController;
use App\Http\Controllers\PengaturanController;

Route::middleware('guest')->group(function () {
    Route::get('/login', [LoginController::class, 'form'])->middleware('throttle:30,1')->name('login');
    Route::post('/login', [LoginController::class, 'login'])->middleware('throttle:6,1');
});
Route::middleware('auth')->group(function () {
    Route::get('/', [DashboardController::class, 'index'])->name('home');
    Route::get('/dashboard', [DashboardController::class, 'index'])->name('dashboard');
    Route::get('/pengaturan', [PengaturanController::class, 'edit'])->name('pengaturan');
    Route::put('/pengaturan', [PengaturanController::class, 'update'])->name('pengaturan.update');
    Route::resource('kendaraan', KendaraanController::class)->except('show')->parameters(['kendaraan' => 'kendaraan']);
    Route::post('/logout', [LoginController::class, 'logout'])->name('logout');
});
