<?php

namespace App\Modules\Sync\Controllers;

use App\Http\Controllers\Controller;
use App\Modules\Sync\Services\SyncService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class SyncController extends Controller
{
    public function __construct(private readonly SyncService $syncService) {}

    public function push(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'operations' => ['required', 'array', 'max:200'],
            'operations.*.id' => ['required', 'string', 'max:100'],
            'operations.*.entity_type' => ['required', 'string', 'in:matiere,dossier,notion,flashcard,focus_session,notion_media,ai_verification,review_log'],
            'operations.*.entity_id' => ['required', 'uuid'],
            'operations.*.operation' => ['required', 'string', 'in:create,update,delete'],
            'operations.*.payload' => ['nullable', 'array'],
            'operations.*.base_version' => ['nullable', 'integer', 'min:1'],
        ]);

        $response = $this->syncService->push($request->user(), $validated['operations']);

        return response()->json($response);
    }

    public function pull(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'since' => ['nullable', 'date'],
        ]);

        $response = $this->syncService->pull($request->user(), $validated['since'] ?? null);

        return response()->json($response);
    }
}
