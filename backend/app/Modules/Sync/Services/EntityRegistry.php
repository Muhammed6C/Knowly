<?php

namespace App\Modules\Sync\Services;

use App\Modules\Dossiers\Models\Dossier;
use App\Modules\Flashcards\Models\Flashcard;
use App\Modules\Focus\Models\FocusSession;
use App\Modules\Matieres\Models\Matiere;
use App\Modules\Notions\Models\Notion;
use App\Modules\Shared\Models\SyncableModel;
use InvalidArgumentException;

class EntityRegistry
{
    /**
     * @var array<string, class-string<SyncableModel>>
     */
    private const MAP = [
        'matiere' => Matiere::class,
        'dossier' => Dossier::class,
        'notion' => Notion::class,
        'flashcard' => Flashcard::class,
        'focus_session' => FocusSession::class,
    ];

    /**
     * @return class-string<SyncableModel>
     */
    public static function resolve(string $entityType): string
    {
        if (! isset(self::MAP[$entityType])) {
            throw new InvalidArgumentException("Unsupported entity_type: {$entityType}");
        }

        return self::MAP[$entityType];
    }

    /**
     * @return array<string, class-string<SyncableModel>>
     */
    public static function all(): array
    {
        return self::MAP;
    }
}
