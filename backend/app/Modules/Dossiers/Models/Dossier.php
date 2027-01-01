<?php

namespace App\Modules\Dossiers\Models;

use App\Modules\Shared\Models\SyncableModel;
use Illuminate\Validation\Rule;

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

    public static function syncValidationRules(bool $isUpdate = false, ?int $userId = null): array
    {
        $req = $isUpdate ? 'sometimes' : 'required';
        $matiereExists = $userId !== null
            ? Rule::exists('matieres', 'id')->where('user_id', $userId)
            : 'exists:matieres,id';

        return [
            'matiere_id' => [$req, 'uuid', $matiereExists],
            'parent_id' => ['nullable', 'uuid'],
            'name' => [$req, 'string', 'max:255'],
        ];
    }
}
