<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\SinhVien\SinhVienController;
use App\Http\Controllers\Authenication\AuthController;

// Route for Auth
Route::middleware('auth:sanctum')->get('user', [AuthController::class, 'user']); 
Route::post('register', [AuthController::class, 'register']);
Route::post('login', [AuthController::class, 'login']);

// Route for Student Info
Route::middleware('auth:sanctum')->get('/sinhvien', [SinhVienController::class, 'getInfoStudent']);
Route::middleware('auth:sanctum')->post('/themsinhvien', [SinhVienController::class, 'addStudent']);
