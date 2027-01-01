<?php

namespace Tests\Feature;

use App\Models\User;
use App\Modules\AiService\Contracts\FeynmanAiAnalyzer;
use App\Modules\AiService\Exceptions\AiUnavailableException;
use App\Modules\Matieres\Models\Matiere;
use App\Modules\Notions\Models\Notion;
use App\Modules\Notions\Models\NotionMedia;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;
use Tests\TestCase;

class FeynmanVerificationTest extends TestCase
{
    use RefreshDatabase;

    private function createUserNotion(User $user): Notion
    {
        $matiere = Matiere::create([
            'id' => (string) Str::uuid(),
            'user_id' => $user->id,
            'name' => 'Algèbre',
            'version' => 1,
        ]);

        return Notion::create([
            'id' => (string) Str::uuid(),
            'user_id' => $user->id,
            'matiere_id' => $matiere->id,
            'title' => 'Valeurs propres',
            'mastery' => 0,
            'version' => 1,
        ]);
    }

    public function test_upload_media_verify_with_fake_ai_and_idempotency(): void
    {
        Storage::fake('local');

        $calls = 0;
        $this->app->instance(FeynmanAiAnalyzer::class, new class($calls) implements FeynmanAiAnalyzer
        {
            public function __construct(private int &$calls) {}

            public function analyze(Notion $notion, NotionMedia $audio, ?NotionMedia $photo = null): array
            {
                $this->calls++;

                return [
                    'score' => 88,
                    'points_valides' => ['Polynôme caractéristique', 'Invariance'],
                    'points_manquants' => ['Multiplicité des valeurs propres'],
                    'tableau_analyse' => $photo !== null,
                ];
            }
        });

        $user = User::factory()->create();
        $notion = $this->createUserNotion($user);

        $audioId = (string) Str::uuid();
        $photoId = (string) Str::uuid();
        $verificationId = (string) Str::uuid();

        $audioRes = $this->actingAs($user, 'sanctum')->postJson("/api/v1/notions/{$notion->id}/medias", [
            'id' => $audioId,
            'type' => 'audio',
            'duree_sec' => 95,
            'file' => UploadedFile::fake()->create('voice.m4a', 512, 'audio/mp4'),
        ]);

        $audioRes->assertCreated()->assertJsonPath('status', 'success');
        Storage::disk('local')->assertExists($audioRes->json('data.chemin'));

        $photoRes = $this->actingAs($user, 'sanctum')->postJson("/api/v1/notions/{$notion->id}/medias", [
            'id' => $photoId,
            'type' => 'photo',
            'file' => UploadedFile::fake()->image('board.jpg', 800, 600),
        ]);

        $photoRes->assertCreated();
        Storage::disk('local')->assertExists($photoRes->json('data.chemin'));

        // First verification call
        $verifyRes = $this->actingAs($user, 'sanctum')->postJson("/api/v1/notions/{$notion->id}/verification", [
            'id' => $verificationId,
            'audio_id' => $audioId,
            'photo_id' => $photoId,
        ]);

        $verifyRes->assertOk()
            ->assertJsonPath('status', 'success')
            ->assertJsonPath('data.id', $verificationId)
            ->assertJsonPath('data.notion_id', $notion->id)
            ->assertJsonPath('data.score', 88)
            ->assertJsonPath('data.tableau_analyse', true);

        $this->assertSame(1, $calls);
        $this->assertSame(88, $notion->fresh()->mastery);
        $this->assertSame(2, $notion->fresh()->version);

        // Idempotent retry with same verification id -> does NOT call AI again
        $retryRes = $this->actingAs($user, 'sanctum')->postJson("/api/v1/notions/{$notion->id}/verification", [
            'id' => $verificationId,
            'audio_id' => $audioId,
            'photo_id' => $photoId,
        ]);

        $retryRes->assertOk()->assertJsonPath('data.id', $verificationId);
        $this->assertSame(1, $calls);
    }

    public function test_ownership_validation_503_and_rate_limit(): void
    {
        Storage::fake('local');
        $owner = User::factory()->create();
        $other = User::factory()->create();
        $notion = $this->createUserNotion($owner);

        // Other user gets 404
        $this->actingAs($other, 'sanctum')->postJson("/api/v1/notions/{$notion->id}/medias", [
            'id' => (string) Str::uuid(),
            'type' => 'audio',
            'file' => UploadedFile::fake()->create('voice.m4a', 100, 'audio/mp4'),
        ])->assertNotFound();

        // Invalid photo type returns 422
        $this->actingAs($owner, 'sanctum')->postJson("/api/v1/notions/{$notion->id}/medias", [
            'id' => (string) Str::uuid(),
            'type' => 'photo',
            'file' => UploadedFile::fake()->create('doc.pdf', 100, 'application/pdf'),
        ])->assertStatus(422);

        // AI unavailable returns 503 and preserves mastery
        $audioId = (string) Str::uuid();
        $this->actingAs($owner, 'sanctum')->postJson("/api/v1/notions/{$notion->id}/medias", [
            'id' => $audioId,
            'type' => 'audio',
            'file' => UploadedFile::fake()->create('voice.m4a', 100, 'audio/mp4'),
        ])->assertCreated();

        $this->app->instance(FeynmanAiAnalyzer::class, new class implements FeynmanAiAnalyzer
        {
            public function analyze(Notion $notion, NotionMedia $audio, ?NotionMedia $photo = null): array
            {
                throw new AiUnavailableException('IA indisponible');
            }
        });

        $this->actingAs($owner, 'sanctum')->postJson("/api/v1/notions/{$notion->id}/verification", [
            'id' => (string) Str::uuid(),
            'audio_id' => $audioId,
        ])->assertStatus(503);

        $this->assertSame(0, $notion->fresh()->mastery);

        // Rate limit returns 429 after 10 requests
        for ($i = 0; $i < 9; $i++) {
            $this->actingAs($owner, 'sanctum')->postJson("/api/v1/notions/{$notion->id}/verification", [
                'id' => (string) Str::uuid(),
                'audio_id' => $audioId,
            ])->assertStatus(503);
        }

        $this->actingAs($owner, 'sanctum')->postJson("/api/v1/notions/{$notion->id}/verification", [
            'id' => (string) Str::uuid(),
            'audio_id' => $audioId,
        ])->assertStatus(429);
    }

    public function test_review_log_sync_push_and_pull(): void
    {
        $user = User::factory()->create();
        $notion = $this->createUserNotion($user);
        $reviewId = (string) Str::uuid();

        $pushRes = $this->actingAs($user, 'sanctum')->postJson('/api/v1/sync/push', [
            'operations' => [
                [
                    'id' => 'op-review-1',
                    'entity_type' => 'review_log',
                    'entity_id' => $reviewId,
                    'operation' => 'create',
                    'payload' => [
                        'notion_id' => $notion->id,
                        'reviewed_at' => now()->toIso8601String(),
                    ],
                ],
            ],
        ]);

        $pushRes->assertOk()->assertJsonPath('results.0.status', 'applied');

        $pullRes = $this->actingAs($user, 'sanctum')->getJson('/api/v1/sync/pull');
        $pullRes->assertOk()
            ->assertJsonCount(1, 'changes.review_log')
            ->assertJsonStructure([
                'changes' => [
                    'notion_media',
                    'ai_verification',
                    'review_log',
                ],
            ]);
    }
}
