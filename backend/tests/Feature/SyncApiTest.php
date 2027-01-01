<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Str;
use Tests\TestCase;

class SyncApiTest extends TestCase
{
    use RefreshDatabase;

    public function test_sync_push_pull_conflict_and_tombstone_propagation(): void
    {
        $user = User::factory()->create();
        $matiereId = (string) Str::uuid();
        $dossierId = (string) Str::uuid();
        $notionId = (string) Str::uuid();
        $flashcardId = (string) Str::uuid();
        $focusId = (string) Str::uuid();

        // 1. Batch push create operations
        $pushCreate = $this->actingAs($user, 'sanctum')->postJson('/api/v1/sync/push', [
            'operations' => [
                [
                    'id' => 'op-1',
                    'entity_type' => 'matiere',
                    'entity_id' => $matiereId,
                    'operation' => 'create',
                    'payload' => ['name' => 'Biologie', 'color' => '#10B981'],
                ],
                [
                    'id' => 'op-2',
                    'entity_type' => 'dossier',
                    'entity_id' => $dossierId,
                    'operation' => 'create',
                    'payload' => ['matiere_id' => $matiereId, 'name' => 'Génétique'],
                ],
                [
                    'id' => 'op-3',
                    'entity_type' => 'notion',
                    'entity_id' => $notionId,
                    'operation' => 'create',
                    'payload' => [
                        'matiere_id' => $matiereId,
                        'dossier_id' => $dossierId,
                        'title' => 'Réplication de l’ADN',
                        'feynman_explanation' => 'L’hélicase ouvre la double hélice...',
                        'mastery_level' => 60,
                    ],
                ],
                [
                    'id' => 'op-4',
                    'entity_type' => 'flashcard',
                    'entity_id' => $flashcardId,
                    'operation' => 'create',
                    'payload' => [
                        'notion_id' => $notionId,
                        'question' => 'Quelle enzyme déroule l’ADN ?',
                        'answer' => 'L’ADN hélicase',
                    ],
                ],
                [
                    'id' => 'op-5',
                    'entity_type' => 'focus_session',
                    'entity_id' => $focusId,
                    'operation' => 'create',
                    'payload' => [
                        'notion_id' => $notionId,
                        'duration_minutes' => 25,
                        'mode' => 'pomodoro',
                        'status' => 'completed',
                        'started_at' => now()->subMinutes(25)->toIso8601String(),
                        'ended_at' => now()->toIso8601String(),
                    ],
                ],
            ],
        ]);

        $pushCreate->assertOk();
        foreach ($pushCreate->json('results') as $result) {
            $this->assertSame('applied', $result['status']);
        }

        // 2. Update matiere to version 2
        $pushUpdate = $this->actingAs($user, 'sanctum')->postJson('/api/v1/sync/push', [
            'operations' => [
                [
                    'id' => 'op-6',
                    'entity_type' => 'matiere',
                    'entity_id' => $matiereId,
                    'operation' => 'update',
                    'base_version' => 1,
                    'payload' => ['name' => 'Biologie Cellulaire'],
                ],
            ],
        ]);

        $pushUpdate->assertOk()
            ->assertJsonPath('results.0.status', 'applied')
            ->assertJsonPath('results.0.record.version', 2);

        // 3. Stale update (base_version = 1) triggers conflict
        $pushConflict = $this->actingAs($user, 'sanctum')->postJson('/api/v1/sync/push', [
            'operations' => [
                [
                    'id' => 'op-7',
                    'entity_type' => 'matiere',
                    'entity_id' => $matiereId,
                    'operation' => 'update',
                    'base_version' => 1,
                    'payload' => ['name' => 'Conflit'],
                ],
            ],
        ]);

        $pushConflict->assertOk()
            ->assertJsonPath('results.0.status', 'conflict')
            ->assertJsonPath('results.0.server_record.version', 2)
            ->assertJsonPath('results.0.server_record.name', 'Biologie Cellulaire');

        // 4. Delete flashcard -> soft deleted tombstone
        $pushDelete = $this->actingAs($user, 'sanctum')->postJson('/api/v1/sync/push', [
            'operations' => [
                [
                    'id' => 'op-8',
                    'entity_type' => 'flashcard',
                    'entity_id' => $flashcardId,
                    'operation' => 'delete',
                    'base_version' => 1,
                ],
            ],
        ]);

        $pushDelete->assertOk()->assertJsonPath('results.0.status', 'applied');

        // 5. Pull returns all records including tombstone for flashcard
        $pullResponse = $this->actingAs($user, 'sanctum')->getJson('/api/v1/sync/pull');
        $pullResponse->assertOk()
            ->assertJsonCount(1, 'changes.matiere')
            ->assertJsonCount(1, 'changes.dossier')
            ->assertJsonCount(1, 'changes.notion')
            ->assertJsonCount(1, 'changes.flashcard')
            ->assertJsonCount(1, 'changes.focus_session');

        $this->assertNotNull($pullResponse->json('changes.flashcard.0.deleted_at'));
    }
}
