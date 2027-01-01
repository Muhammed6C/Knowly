<?php

namespace Tests\Feature;

use App\Models\User;
use App\Modules\Dossiers\Models\Dossier;
use App\Modules\Matieres\Models\Matiere;
use App\Modules\Notions\Models\Notion;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Str;
use Tests\TestCase;

class DossierAndNotionSyncTest extends TestCase
{
    use RefreshDatabase;

    public function test_dossier_and_notion_are_synced_and_filtered_by_user(): void
    {
        $owner = User::factory()->create();
        $other = User::factory()->create();

        $ownerMatiere = Matiere::create([
            'id' => (string) Str::uuid(),
            'user_id' => $owner->id,
            'name' => 'Algèbre linéaire',
            'version' => 1,
        ]);

        $ownerDossierId = (string) Str::uuid();
        $ownerNotionId = (string) Str::uuid();

        // Owner creates dossier and notion via sync/push
        $pushRes = $this->actingAs($owner, 'sanctum')->postJson('/api/v1/sync/push', [
            'operations' => [
                [
                    'id' => 'op-dossier-1',
                    'entity_type' => 'dossier',
                    'entity_id' => $ownerDossierId,
                    'operation' => 'create',
                    'payload' => [
                        'matiere_id' => $ownerMatiere->id,
                        'name' => 'Valeurs propres',
                    ],
                ],
                [
                    'id' => 'op-notion-1',
                    'entity_type' => 'notion',
                    'entity_id' => $ownerNotionId,
                    'operation' => 'create',
                    'payload' => [
                        'matiere_id' => $ownerMatiere->id,
                        'dossier_id' => $ownerDossierId,
                        'title' => 'Diagonalisation',
                        'mastery' => 99, // ignored by server validation/fillable filter
                    ],
                ],
            ],
        ]);

        $pushRes->assertOk()
            ->assertJsonPath('results.0.status', 'applied')
            ->assertJsonPath('results.1.status', 'applied')
            ->assertJsonPath('results.1.record.mastery', 0);

        // Update mastery server-side and verify pull returns it only to owner
        Notion::where('id', $ownerNotionId)->update(['mastery' => 62]);

        $ownerPull = $this->actingAs($owner, 'sanctum')->getJson('/api/v1/sync/pull');
        $ownerPull->assertOk()
            ->assertJsonCount(1, 'changes.dossier')
            ->assertJsonCount(1, 'changes.notion')
            ->assertJsonPath('changes.dossier.0.id', $ownerDossierId)
            ->assertJsonPath('changes.notion.0.id', $ownerNotionId)
            ->assertJsonPath('changes.notion.0.mastery', 62);

        // Other user sees 0 dossiers and 0 notions in pull & REST
        $this->actingAs($other, 'sanctum')
            ->getJson('/api/v1/sync/pull')
            ->assertOk()
            ->assertJsonCount(0, 'changes.dossier')
            ->assertJsonCount(0, 'changes.notion');

        $this->actingAs($other, 'sanctum')
            ->getJson('/api/v1/dossiers')
            ->assertOk()
            ->assertJsonCount(0, 'data');

        $this->actingAs($other, 'sanctum')
            ->getJson('/api/v1/notions')
            ->assertOk()
            ->assertJsonCount(0, 'data');
    }

    public function test_other_user_cannot_modify_or_reference_owners_dossier_or_notion(): void
    {
        $owner = User::factory()->create();
        $other = User::factory()->create();

        $ownerMatiere = Matiere::create([
            'id' => (string) Str::uuid(),
            'user_id' => $owner->id,
            'name' => 'Algèbre',
            'version' => 1,
        ]);

        $ownerDossier = Dossier::create([
            'id' => (string) Str::uuid(),
            'user_id' => $owner->id,
            'matiere_id' => $ownerMatiere->id,
            'name' => 'Espaces vectoriels',
            'version' => 1,
        ]);

        $ownerNotion = Notion::create([
            'id' => (string) Str::uuid(),
            'user_id' => $owner->id,
            'matiere_id' => $ownerMatiere->id,
            'dossier_id' => $ownerDossier->id,
            'title' => 'Sous-espaces',
            'mastery' => 80,
            'version' => 1,
        ]);

        // Other user cannot attach a dossier to owner's matiere
        $this->actingAs($other, 'sanctum')->postJson('/api/v1/dossiers', [
            'matiere_id' => $ownerMatiere->id,
            'name' => 'Pirate dossier',
        ])->assertStatus(422);

        // Other user cannot attach a notion to owner's matiere/dossier via sync/push
        $otherMatiere = Matiere::create([
            'id' => (string) Str::uuid(),
            'user_id' => $other->id,
            'name' => 'Physique',
            'version' => 1,
        ]);

        $pushHijack = $this->actingAs($other, 'sanctum')->postJson('/api/v1/sync/push', [
            'operations' => [
                [
                    'id' => 'op-hijack-1',
                    'entity_type' => 'notion',
                    'entity_id' => (string) Str::uuid(),
                    'operation' => 'create',
                    'payload' => [
                        'matiere_id' => $otherMatiere->id,
                        'dossier_id' => $ownerDossier->id,
                        'title' => 'Pirate notion',
                    ],
                ],
                [
                    'id' => 'op-hijack-2',
                    'entity_type' => 'notion',
                    'entity_id' => $ownerNotion->id,
                    'operation' => 'update',
                    'base_version' => 1,
                    'payload' => ['title' => 'Modified'],
                ],
            ],
        ]);

        $pushHijack->assertOk()
            ->assertJsonPath('results.0.status', 'validation_error')
            ->assertJsonPath('results.1.status', 'not_found');

        $this->assertSame('Sous-espaces', $ownerNotion->fresh()->title);
    }
}
