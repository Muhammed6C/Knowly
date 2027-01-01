<?php

namespace App\Modules\Notions\Models;

use App\Modules\Shared\Models\SyncableModel;
use Illuminate\Validation\Rule;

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

    public static function syncValidationRules(bool $isUpdate = false, ?int $userId = null): array
    {
        $req = $isUpdate ? 'sometimes' : 'required';
        $matiereExists = $userId !== null
            ? Rule::exists('matieres', 'id')->where('user_id', $userId)
            : 'exists:matieres,id';
        $dossierExists = $userId !== null
            ? Rule::exists('dossiers', 'id')->where('user_id', $userId)
            : 'exists:dossiers,id';

        return [
            'matiere_id' => [$req, 'uuid', $matiereExists],
            'dossier_id' => ['nullable', 'uuid', $dossierExists],
            'title' => [$req, 'string', 'max:255'],
            'content' => ['nullable', 'string'],
            'feynman_explanation' => ['nullable', 'string'],
            'mastery_level' => ['sometimes', 'integer', 'min:0', 'max:100'],
        ];
    }
}
