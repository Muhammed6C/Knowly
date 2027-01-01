<?php

use App\Modules\AiService\Controllers\FeynmanController;
use App\Modules\Auth\Controllers\AuthController;
use App\Modules\Shared\Controllers\SyncableResourceController;
use App\Modules\Sync\Controllers\SyncController;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Route;

Route::prefix('v1')->group(function () {
    Route::get('/health', function () {
        DB::connection()->getPdo();

        return response()->json([
            'status' => 'ok',
            'database' => DB::connection()->getDriverName(),
        ]);
    });

    Route::prefix('auth')->group(function () {
        Route::post('/register', [AuthController::class, 'register']);
        Route::post('/login', [AuthController::class, 'login']);
    });

    Route::middleware('auth:sanctum')->group(function () {
        Route::prefix('auth')->group(function () {
            Route::post('/logout', [AuthController::class, 'logout']);
            Route::get('/me', [AuthController::class, 'me']);
        });

        Route::prefix('sync')->group(function () {
            Route::post('/push', [SyncController::class, 'push']);
            Route::get('/pull', [SyncController::class, 'pull']);
        });

        Route::post('/notions/{id}/medias', [FeynmanController::class, 'uploadMedia']);
        Route::post('/notions/{id}/verification', [FeynmanController::class, 'verify'])
            ->middleware('throttle:ai-verification');

        $resources = [
            'matieres' => 'matiere',
            'dossiers' => 'dossier',
            'notions' => 'notion',
            'flashcards' => 'flashcard',
            'focus-sessions' => 'focus_session',
        ];

        foreach ($resources as $uri => $entityType) {
            Route::prefix($uri)->group(function () use ($entityType) {
                Route::get('/', [SyncableResourceController::class, 'index'])->defaults('entityType', $entityType);
                Route::post('/', [SyncableResourceController::class, 'store'])->defaults('entityType', $entityType);
                Route::get('/{id}', [SyncableResourceController::class, 'show'])->defaults('entityType', $entityType);
                Route::put('/{id}', [SyncableResourceController::class, 'update'])->defaults('entityType', $entityType);
                Route::patch('/{id}', [SyncableResourceController::class, 'update'])->defaults('entityType', $entityType);
                Route::delete('/{id}', [SyncableResourceController::class, 'destroy'])->defaults('entityType', $entityType);
            });
        }
    });
});
