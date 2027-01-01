<?php

namespace App\Modules\Flashcards\Models;

use App\Modules\Shared\Models\SyncableModel;

class Flashcard extends SyncableModel
{
    protected $table = 'flashcards';

    protected $fillable = [
        'id',
        'user_id',
        'notion_id',
        'question',
        'answer',
        'indice',
        'ease_factor',
        'interval_days',
        'repetitions',
        'next_review_at',
        'version',
    ];

    protected $casts = [
        'ease_factor' => 'float',
        'interval_days' => 'integer',
        'repetitions' => 'integer',
        'next_review_at' => 'datetime',
        'version' => 'integer',
    ];

    public static function syncValidationRules(bool $isUpdate = false): array
    {
        $req = $isUpdate ? 'sometimes' : 'required';

        return [
            'notion_id' => [$req, 'uuid', 'exists:notions,id'],
            'question' => [$req, 'string'],
            'answer' => [$req, 'string'],
            'indice' => ['nullable', 'string'],
            'ease_factor' => ['sometimes', 'numeric', 'min:1.3'],
            'interval_days' => ['sometimes', 'integer', 'min:0'],
            'repetitions' => ['sometimes', 'integer', 'min:0'],
            'next_review_at' => ['nullable', 'date'],
        ];
    }
}
