<?php

namespace App\Modules\AiService\Contracts;

use App\Modules\Notions\Models\Notion;
use App\Modules\Notions\Models\NotionMedia;

interface FeynmanAiAnalyzer
{
    /**
     * Analyze a student's voice explanation (and optional board photo).
     *
     * @return array{
     *   score: int,
     *   points_valides: list<string>,
     *   points_manquants: list<string>,
     *   tableau_analyse: bool
     * }
     */
    public function analyze(Notion $notion, NotionMedia $audio, ?NotionMedia $photo = null): array;
}
