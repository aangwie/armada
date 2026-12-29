<?php

use App\Http\Controllers\AppVersionController;
use App\Http\Controllers\KendaraanController;
use App\Http\Controllers\LoginController;
use Illuminate\Support\Facades\Route;

// Publik: klien lama tetap dapat mengambil informasi pembaruan dari sini.
Route::get('app/version', [AppVersionController::class, 'show'])->name('api.app.version');

Route::middleware('app.version')->group(function () {
    Route::get('captcha', [LoginController::class, 'captcha'])->middleware('throttle:30,1');
    Route::post('login', [LoginController::class, 'login'])->middleware('throttle:6,1');
    Route::middleware('auth:sanctum')->group(function () {
        Route::apiResource('kendaraan', KendaraanController::class)->parameters(['kendaraan' => 'kendaraan'])->names('api.kendaraan');
        Route::post('logout', [LoginController::class, 'logout']);
    });
});
