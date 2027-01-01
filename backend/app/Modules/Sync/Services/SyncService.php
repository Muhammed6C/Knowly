<?php

namespace App\Modules\Sync\Services;

use App\Models\User;
use App\Modules\Shared\Models\SyncableModel;
use Carbon\Carbon;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Validator;
use Throwable;

class SyncService
{
    /**
     * Process a batch of offline-first operations for the authenticated user.
     *
     * @param  array<int, array<string, mixed>>  $operations
     * @return array<string, mixed>
     */
    public function push(User $user, array $operations): array
    {
        $results = [];

        foreach ($operations as $op) {
            $results[] = $this->processOperation($user, $op);
        }

        return [
            'results' => $results,
            'server_time' => now()->toIso8601String(),
        ];
    }

    /**
     * Pull all records (including soft-deleted tombstones) changed since a timestamp.
     *
     * @return array<string, mixed>
     */
    public function pull(User $user, ?string $since): array
    {
        $sinceDate = $since ? Carbon::parse($since)->utc() : null;
        $changes = [];

        foreach (EntityRegistry::all() as $type => $modelClass) {
            $query = $modelClass::withTrashed()->where('user_id', $user->id);

            if ($sinceDate !== null) {
                $query->where('updated_at', '>', $sinceDate);
            }

            $changes[$type] = $query->orderBy('updated_at')->get()->toArray();
        }

        return [
            'changes' => $changes,
            'server_time' => now()->toIso8601String(),
        ];
    }

    /**
     * @param  array<string, mixed>  $op
     * @return array<string, mixed>
     */
    private function processOperation(User $user, array $op): array
    {
        $operationId = $op['id'] ?? null;
        $entityType = (string) ($op['entity_type'] ?? '');
        $entityId = (string) ($op['entity_id'] ?? '');
        $action = (string) ($op['operation'] ?? '');
        $payload = is_array($op['payload'] ?? null) ? $op['payload'] : [];
        $baseVersion = isset($op['base_version']) ? (int) $op['base_version'] : null;

        try {
            $modelClass = EntityRegistry::resolve($entityType);

            return DB::transaction(function () use (
                $user,
                $modelClass,
                $operationId,
                $entityType,
                $entityId,
                $action,
                $payload,
                $baseVersion
            ) {
                return match ($action) {
                    'create' => $this->applyCreate($user, $modelClass, $operationId, $entityType, $entityId, $payload),
                    'update' => $this->applyUpdate($user, $modelClass, $operationId, $entityType, $entityId, $payload, $baseVersion),
                    'delete' => $this->applyDelete($user, $modelClass, $operationId, $entityType, $entityId, $baseVersion),
                    default => $this->errorResult($operationId, $entityType, $entityId, 'invalid_operation', "Unsupported operation: {$action}"),
                };
            });
        } catch (Throwable $e) {
            return $this->errorResult($operationId, $entityType, $entityId, 'error', $e->getMessage());
        }
    }

    /**
     * @param  class-string<SyncableModel>  $modelClass
     * @param  array<string, mixed>  $payload
     * @return array<string, mixed>
     */
    private function applyCreate(
        User $user,
        string $modelClass,
        mixed $operationId,
        string $entityType,
        string $entityId,
        array $payload
    ): array {
        $existing = $modelClass::withTrashed()->find($entityId);
        if ($existing !== null) {
            if ((int) $existing->user_id !== (int) $user->id) {
                return $this->errorResult($operationId, $entityType, $entityId, 'forbidden', 'Resource belongs to another user.');
            }

            // Idempotent create if already synced
            return [
                'id' => $operationId,
                'entity_type' => $entityType,
                'entity_id' => $entityId,
                'status' => 'applied',
                'record' => $existing->toArray(),
            ];
        }

        $validator = Validator::make($payload, $modelClass::syncValidationRules(false, $user->id));
        if ($validator->fails()) {
            return $this->errorResult($operationId, $entityType, $entityId, 'validation_error', $validator->errors()->first());
        }

        $data = $validator->validated();
        $data['id'] = $entityId;
        $data['user_id'] = $user->id;
        $data['version'] = 1;

        $record = $modelClass::create($data);

        return [
            'id' => $operationId,
            'entity_type' => $entityType,
            'entity_id' => $entityId,
            'status' => 'applied',
            'record' => $record->fresh()->toArray(),
        ];
    }

    /**
     * @param  class-string<SyncableModel>  $modelClass
     * @param  array<string, mixed>  $payload
     * @return array<string, mixed>
     */
    private function applyUpdate(
        User $user,
        string $modelClass,
        mixed $operationId,
        string $entityType,
        string $entityId,
        array $payload,
        ?int $baseVersion
    ): array {
        $record = $modelClass::withTrashed()
            ->where('id', $entityId)
            ->where('user_id', $user->id)
            ->first();

        if ($record === null) {
            return $this->errorResult($operationId, $entityType, $entityId, 'not_found', 'Record not found.');
        }

        if ($baseVersion !== null && (int) $record->version > $baseVersion) {
            return [
                'id' => $operationId,
                'entity_type' => $entityType,
                'entity_id' => $entityId,
                'status' => 'conflict',
                'server_record' => $record->toArray(),
            ];
        }

        $validator = Validator::make($payload, $modelClass::syncValidationRules(true, $user->id));
        if ($validator->fails()) {
            return $this->errorResult($operationId, $entityType, $entityId, 'validation_error', $validator->errors()->first());
        }

        $record->fill($validator->validated());
        $record->version = (int) $record->version + 1;
        $record->save();

        return [
            'id' => $operationId,
            'entity_type' => $entityType,
            'entity_id' => $entityId,
            'status' => 'applied',
            'record' => $record->fresh()->toArray(),
        ];
    }

    /**
     * @param  class-string<SyncableModel>  $modelClass
     * @return array<string, mixed>
     */
    private function applyDelete(
        User $user,
        string $modelClass,
        mixed $operationId,
        string $entityType,
        string $entityId,
        ?int $baseVersion
    ): array {
        $record = $modelClass::withTrashed()
            ->where('id', $entityId)
            ->where('user_id', $user->id)
            ->first();

        if ($record === null) {
            return [
                'id' => $operationId,
                'entity_type' => $entityType,
                'entity_id' => $entityId,
                'status' => 'applied',
                'record' => null,
            ];
        }

        if ($baseVersion !== null && (int) $record->version > $baseVersion) {
            return [
                'id' => $operationId,
                'entity_type' => $entityType,
                'entity_id' => $entityId,
                'status' => 'conflict',
                'server_record' => $record->toArray(),
            ];
        }

        if (! $record->trashed()) {
            $record->version = (int) $record->version + 1;
            $record->save();
            $record->delete();
        }

        return [
            'id' => $operationId,
            'entity_type' => $entityType,
            'entity_id' => $entityId,
            'status' => 'applied',
            'record' => $record->fresh()->toArray(),
        ];
    }

    /**
     * @return array<string, mixed>
     */
    private function errorResult(
        mixed $operationId,
        string $entityType,
        string $entityId,
        string $status,
        string $message
    ): array {
        return [
            'id' => $operationId,
            'entity_type' => $entityType,
            'entity_id' => $entityId,
            'status' => $status,
            'message' => $message,
        ];
    }
}
