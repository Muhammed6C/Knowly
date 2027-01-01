<?php

namespace App\Modules\Matieres\Models;

use App\Modules\Shared\Models\SyncableModel;

class Matiere extends SyncableModel
{
    protected $table = 'matieres';

    protected $fillable = [
        'id',
        'user_id',
        'name',
        'color',
        'icon',
        'description',
        'version',
    ];

    public static function syncValidationRules(bool $isUpdate = false): array
    {
        $req = $isUpdate ? 'sometimes' : 'required';

        return [
            'name' => [$req, 'string', 'max:255'],
            'color' => ['nullable', 'string', 'max:20'],
            'icon' => ['nullable', 'string', 'max:50'],
            'description' => ['nullable', 'string'],
        ];
    }
}
