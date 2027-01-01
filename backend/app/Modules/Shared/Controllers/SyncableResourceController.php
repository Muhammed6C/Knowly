<?php

namespace App\Modules\Shared\Controllers;

use App\Http\Controllers\Controller;
use App\Modules\Shared\Models\SyncableModel;
use App\Modules\Sync\Services\EntityRegistry;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Str;

/**
 * Generic REST CRUD controller for syncable Knowly entities.
 */
class SyncableResourceController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $entityType = (string) $request->route('entityType');
        $modelClass = EntityRegistry::resolve($entityType);
        $records = $modelClass::where('user_id', $request->user()->id)
            ->orderByDesc('updated_at')
            ->get();

        return response()->json(['data' => $records]);
    }

    public function store(Request $request): JsonResponse
    {
        $entityType = (string) $request->route('entityType');
        $modelClass = EntityRegistry::resolve($entityType);
        $rules = array_merge(
            ['id' => ['sometimes', 'uuid']],
            $modelClass::syncValidationRules(false, $request->user()->id)
        );

        $validated = $request->validate($rules);
        $validated['id'] = $validated['id'] ?? (string) Str::uuid();
        $validated['user_id'] = $request->user()->id;
        $validated['version'] = 1;

        $record = $modelClass::create($validated);

        return response()->json(['data' => $record->fresh()], 201);
    }

    public function show(Request $request, string $id): JsonResponse
    {
        $entityType = (string) $request->route('entityType');
        $record = $this->findUserRecord($request, $entityType, $id);

        return response()->json(['data' => $record]);
    }

    public function update(Request $request, string $id): JsonResponse
    {
        $entityType = (string) $request->route('entityType');
        $modelClass = EntityRegistry::resolve($entityType);
        $record = $this->findUserRecord($request, $entityType, $id);

        $baseVersion = $request->input('version');
        if ($baseVersion !== null && (int) $record->version > (int) $baseVersion) {
            return response()->json([
                'message' => 'Conflict detected.',
                'server_record' => $record,
            ], 409);
        }

        $validated = $request->validate($modelClass::syncValidationRules(true, $request->user()->id));
        $record->fill($validated);
        $record->version = (int) $record->version + 1;
        $record->save();

        return response()->json(['data' => $record->fresh()]);
    }

    public function destroy(Request $request, string $id): JsonResponse
    {
        $entityType = (string) $request->route('entityType');
        $record = $this->findUserRecord($request, $entityType, $id);

        $record->version = (int) $record->version + 1;
        $record->save();
        $record->delete();

        return response()->json(['message' => 'Supprimé avec succès.']);
    }

    private function findUserRecord(Request $request, string $entityType, string $id): SyncableModel
    {
        $modelClass = EntityRegistry::resolve($entityType);

        return $modelClass::where('id', $id)
            ->where('user_id', $request->user()->id)
            ->firstOrFail();
    }
}
