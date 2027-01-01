<?php

namespace App\Modules\Shared\Models;

use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\SoftDeletes;

/**
 * Base model for all offline-first syncable Knowly entities.
 *
 * Uses client-compatible UUID primary keys, soft-delete tombstones,
 * and optimistic concurrency versioning.
 */
abstract class SyncableModel extends Model
{
    use HasUuids, SoftDeletes;

    public $incrementing = false;

    protected $keyType = 'string';

    protected $casts = [
        'version' => 'integer',
    ];

    /**
     * Validation rules for creating or updating this entity via REST or Sync.
     *
     * @return array<string, mixed>
     */
    abstract public static function syncValidationRules(bool $isUpdate = false): array;
}
