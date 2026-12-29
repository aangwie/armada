<?php

use App\Http\Controllers\KendaraanController;
use Illuminate\Support\Facades\Route;

use App\Http\Controllers\LoginController;

Route::get('captcha', [LoginController::class, 'captcha'])->middleware('throttle:30,1');
Route::post('login', [LoginController::class, 'login'])->middleware('throttle:6,1');
Route::middleware('auth:sanctum')->group(function () {
    Route::apiResource('kendaraan', KendaraanController::class)->parameters(['kendaraan' => 'kendaraan'])->names('api.kendaraan');
    Route::post('logout', [LoginController::class, 'logout']);
});
