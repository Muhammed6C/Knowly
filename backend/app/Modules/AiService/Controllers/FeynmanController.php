<?php

namespace App\Modules\AiService\Controllers;

use App\Http\Controllers\Controller;
use App\Modules\AiService\Exceptions\AiUnavailableException;
use App\Modules\AiService\Services\NotionVerificationService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class FeynmanController extends Controller
{
    public function __construct(
        private readonly NotionVerificationService $verificationService,
    ) {}

    public function uploadMedia(Request $request, string $id): JsonResponse
    {
        $type = (string) $request->input('type');
        $fileRules = match ($type) {
            'photo' => ['required', 'file', 'mimes:jpg,jpeg,png', 'max:10240'],
            'audio' => ['required', 'file', 'mimes:m4a,mp3,wav,aac,ogg,webm,mp4', 'max:20480'],
            default => ['required', 'file'],
        };

        $validated = $request->validate([
            'id' => ['required', 'uuid'],
            'type' => ['required', 'string', 'in:photo,audio'],
            'duree_sec' => ['nullable', 'integer', 'min:1', 'max:300'],
            'file' => $fileRules,
        ]);

        $media = $this->verificationService->uploadMedia(
            user: $request->user(),
            notionId: $id,
            mediaId: $validated['id'],
            type: $validated['type'],
            file: $request->file('file'),
            dureeSec: isset($validated['duree_sec']) ? (int) $validated['duree_sec'] : null,
        );

        return response()->json([
            'status' => 'success',
            'data' => $media,
        ], 201);
    }

    public function verify(Request $request, string $id): JsonResponse
    {
        $validated = $request->validate([
            'id' => ['required', 'uuid'],
            'audio_id' => ['required', 'uuid'],
            'photo_id' => ['nullable', 'uuid'],
        ]);

        try {
            $verification = $this->verificationService->verify(
                user: $request->user(),
                notionId: $id,
                verificationId: $validated['id'],
                audioId: $validated['audio_id'],
                photoId: $validated['photo_id'] ?? null,
            );
        } catch (AiUnavailableException $e) {
            return response()->json([
                'status' => 'error',
                'message' => $e->getMessage(),
            ], 503);
        }

        return response()->json([
            'status' => 'success',
            'data' => [
                'id' => $verification->id,
                'notion_id' => $verification->notion_id,
                'score' => $verification->score,
                'points_valides' => $verification->points_valides,
                'points_manquants' => $verification->points_manquants,
                'tableau_analyse' => $verification->tableau_analyse,
                'created_at' => $verification->created_at?->toIso8601String(),
            ],
        ]);
    }
}
