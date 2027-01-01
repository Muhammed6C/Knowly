<?php

namespace App\Modules\Dossiers\Models;

use App\Modules\Shared\Models\SyncableModel;

class Dossier extends SyncableModel
{
    protected $table = 'dossiers';

    protected $fillable = [
        'id',
        'user_id',
        'matiere_id',
        'parent_id',
        'name',
        'version',
    ];

    public static function syncValidationRules(bool $isUpdate = false): array
    {
        $req = $isUpdate ? 'sometimes' : 'required';

        return [
            'matiere_id' => [$req, 'uuid', 'exists:matieres,id'],
            'parent_id' => ['nullable', 'uuid'],
            'name' => [$req, 'string', 'max:255'],
        ];
    }
}
