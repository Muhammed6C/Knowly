<?php

namespace App\Modules\AiService\Services;

use App\Models\User;
use App\Modules\AiService\Contracts\FeynmanAiAnalyzer;
use App\Modules\AiService\Models\AiVerification;
use App\Modules\Notions\Models\Notion;
use App\Modules\Notions\Models\NotionMedia;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;

class NotionVerificationService
{
    public function __construct(
        private readonly FeynmanAiAnalyzer $analyzer,
    ) {}

    public function uploadMedia(
        User $user,
        string $notionId,
        string $mediaId,
        string $type,
        UploadedFile $file,
        ?int $dureeSec = null,
    ): NotionMedia {
        $notion = Notion::where('id', $notionId)
            ->where('user_id', $user->id)
            ->firstOrFail();

        $existing = NotionMedia::where('id', $mediaId)
            ->where('user_id', $user->id)
            ->where('notion_id', $notion->id)
            ->first();

        if ($existing !== null) {
            return $existing;
        }

        $path = $file->store("notions/{$user->id}/{$notion->id}", 'local');

        return NotionMedia::create([
            'id' => $mediaId,
            'user_id' => $user->id,
            'notion_id' => $notion->id,
            'type' => $type,
            'chemin' => $path,
            'duree_sec' => $type === 'audio' ? $dureeSec : null,
            'version' => 1,
        ]);
    }

    public function verify(
        User $user,
        string $notionId,
        string $verificationId,
        string $audioId,
        ?string $photoId = null,
    ): AiVerification {
        $notion = Notion::where('id', $notionId)
            ->where('user_id', $user->id)
            ->firstOrFail();

        $existing = AiVerification::where('id', $verificationId)
            ->where('user_id', $user->id)
            ->where('notion_id', $notion->id)
            ->first();

        if ($existing !== null) {
            return $existing;
        }

        $audio = NotionMedia::where('id', $audioId)
            ->where('user_id', $user->id)
            ->where('notion_id', $notion->id)
            ->where('type', 'audio')
            ->firstOrFail();

        $photo = null;
        if ($photoId !== null) {
            $photo = NotionMedia::where('id', $photoId)
                ->where('user_id', $user->id)
                ->where('notion_id', $notion->id)
                ->where('type', 'photo')
                ->firstOrFail();
        }

        $analysis = $this->analyzer->analyze($notion, $audio, $photo);
        $score = max(0, min(100, (int) $analysis['score']));

        return DB::transaction(function () use ($user, $notion, $verificationId, $audio, $photo, $analysis, $score) {
            $verification = AiVerification::create([
                'id' => $verificationId,
                'user_id' => $user->id,
                'notion_id' => $notion->id,
                'audio_id' => $audio->id,
                'photo_id' => $photo?->id,
                'score' => $score,
                'points_valides' => $analysis['points_valides'],
                'points_manquants' => $analysis['points_manquants'],
                'tableau_analyse' => (bool) $analysis['tableau_analyse'] && $photo !== null,
                'version' => 1,
            ]);

            $notion->mastery = $score;
            $notion->version = (int) $notion->version + 1;
            $notion->save();

            return $verification->fresh();
        });
    }
}
