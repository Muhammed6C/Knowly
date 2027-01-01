<?php

namespace App\Modules\Notions\Models;

use App\Modules\Shared\Models\SyncableModel;

class ReviewLog extends SyncableModel
{
    protected $table = 'review_logs';

    protected $fillable = [
        'id',
        'user_id',
        'notion_id',
        'reviewed_at',
        'version',
    ];

    protected $casts = [
        'reviewed_at' => 'datetime',
        'version' => 'integer',
    ];

    public static function syncValidationRules(bool $isUpdate = false): array
    {
        $req = $isUpdate ? 'sometimes' : 'required';

        return [
            'notion_id' => [$req, 'uuid', 'exists:notions,id'],
            'reviewed_at' => [$req, 'date'],
        ];
    }
}
