<?php

namespace App\Modules\Focus\Models;

use App\Modules\Shared\Models\SyncableModel;

class FocusSession extends SyncableModel
{
    protected $table = 'focus_sessions';

    protected $fillable = [
        'id',
        'user_id',
        'notion_id',
        'duration_minutes',
        'mode',
        'status',
        'started_at',
        'ended_at',
        'version',
    ];

    protected $casts = [
        'duration_minutes' => 'integer',
        'started_at' => 'datetime',
        'ended_at' => 'datetime',
        'version' => 'integer',
    ];

    public static function syncValidationRules(bool $isUpdate = false): array
    {
        $req = $isUpdate ? 'sometimes' : 'required';

        return [
            'notion_id' => ['nullable', 'uuid', 'exists:notions,id'],
            'duration_minutes' => [$req, 'integer', 'min:1', 'max:240'],
            'mode' => ['sometimes', 'string', 'in:pomodoro,short_break,long_break'],
            'status' => ['sometimes', 'string', 'in:completed,interrupted'],
            'started_at' => [$req, 'date'],
            'ended_at' => ['nullable', 'date'],
        ];
    }
}
