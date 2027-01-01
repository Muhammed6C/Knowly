<?php

namespace App\Modules\AiService\Models;

use App\Modules\Shared\Models\SyncableModel;

class AiVerification extends SyncableModel
{
    protected $table = 'ai_verifications';

    protected $fillable = [
        'id',
        'user_id',
        'notion_id',
        'audio_id',
        'photo_id',
        'score',
        'points_valides',
        'points_manquants',
        'tableau_analyse',
        'version',
    ];

    protected $casts = [
        'score' => 'integer',
        'points_valides' => 'array',
        'points_manquants' => 'array',
        'tableau_analyse' => 'boolean',
        'version' => 'integer',
    ];

    public static function syncValidationRules(bool $isUpdate = false): array
    {
        $req = $isUpdate ? 'sometimes' : 'required';

        return [
            'notion_id' => [$req, 'uuid', 'exists:notions,id'],
            'audio_id' => ['nullable', 'uuid', 'exists:notion_medias,id'],
            'photo_id' => ['nullable', 'uuid', 'exists:notion_medias,id'],
            'score' => [$req, 'integer', 'min:0', 'max:100'],
            'points_valides' => [$req, 'array'],
            'points_manquants' => [$req, 'array'],
            'tableau_analyse' => ['sometimes', 'boolean'],
        ];
    }
}
