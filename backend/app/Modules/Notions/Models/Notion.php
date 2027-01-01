<?php

namespace App\Modules\Notions\Models;

use App\Modules\Shared\Models\SyncableModel;

class Notion extends SyncableModel
{
    protected $table = 'notions';

    protected $fillable = [
        'id',
        'user_id',
        'matiere_id',
        'dossier_id',
        'title',
        'content',
        'feynman_explanation',
        'mastery_level',
        'mastery',
        'version',
    ];

    protected $casts = [
        'mastery_level' => 'integer',
        'mastery' => 'integer',
        'version' => 'integer',
    ];

    public static function syncValidationRules(bool $isUpdate = false): array
    {
        $req = $isUpdate ? 'sometimes' : 'required';

        return [
            'matiere_id' => [$req, 'uuid', 'exists:matieres,id'],
            'dossier_id' => ['nullable', 'uuid', 'exists:dossiers,id'],
            'title' => [$req, 'string', 'max:255'],
            'content' => ['nullable', 'string'],
            'feynman_explanation' => ['nullable', 'string'],
            'mastery_level' => ['sometimes', 'integer', 'min:0', 'max:100'],
        ];
    }
}
