<?php

namespace App\Modules\AiService\Services;

use App\Modules\AiService\Contracts\FeynmanAiAnalyzer;
use App\Modules\AiService\Exceptions\AiUnavailableException;
use App\Modules\Notions\Models\Notion;
use App\Modules\Notions\Models\NotionMedia;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Storage;
use Throwable;

class FeynmanAiService implements FeynmanAiAnalyzer
{
    public function analyze(Notion $notion, NotionMedia $audio, ?NotionMedia $photo = null): array
    {
        $apiKey = config('services.ai.key');
        $apiUrl = config('services.ai.url');

        if (empty($apiKey) || empty($apiUrl)) {
            throw new AiUnavailableException('Le service IA n’est pas configuré.');
        }

        try {
            $response = Http::withToken((string) $apiKey)
                ->timeout(55)
                ->post((string) $apiUrl, [
                    'notion_title' => $notion->title,
                    'notion_content' => $notion->content,
                    'audio_exists' => $audio->chemin ? Storage::disk('local')->exists($audio->chemin) : false,
                    'has_photo' => $photo !== null && $photo->chemin !== null && Storage::disk('local')->exists($photo->chemin),
                ]);

            if (! $response->successful()) {
                throw new AiUnavailableException('Le service IA est momentanément indisponible.');
            }

            $data = $response->json();

            return [
                'score' => max(0, min(100, (int) ($data['score'] ?? 0))),
                'points_valides' => array_values((array) ($data['points_valides'] ?? [])),
                'points_manquants' => array_values((array) ($data['points_manquants'] ?? [])),
                'tableau_analyse' => (bool) ($data['tableau_analyse'] ?? false),
            ];
        } catch (AiUnavailableException $e) {
            throw $e;
        } catch (Throwable) {
            throw new AiUnavailableException('Erreur de communication avec le service IA.');
        }
    }
}
