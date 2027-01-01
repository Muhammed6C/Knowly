<?php

namespace App\Modules\Notions\Models;

use App\Modules\Shared\Models\SyncableModel;

class NotionMedia extends SyncableModel
{
    protected $table = 'notion_medias';

    protected $fillable = [
        'id',
        'user_id',
        'notion_id',
        'type',
        'chemin',
        'duree_sec',
        'version',
    ];

    protected $casts = [
        'duree_sec' => 'integer',
        'version' => 'integer',
    ];

    public static function syncValidationRules(bool $isUpdate = false): array
    {
        $req = $isUpdate ? 'sometimes' : 'required';

        return [
            'notion_id' => [$req, 'uuid', 'exists:notions,id'],
            'type' => [$req, 'string', 'in:photo,audio'],
            'chemin' => ['nullable', 'string', 'max:500'],
            'duree_sec' => ['nullable', 'integer', 'min:1', 'max:300'],
        ];
    }
}
