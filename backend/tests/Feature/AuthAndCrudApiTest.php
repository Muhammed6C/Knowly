<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Str;
use Tests\TestCase;

class AuthAndCrudApiTest extends TestCase
{
    use RefreshDatabase;

    public function test_user_can_register_login_and_crud_matiere(): void
    {
        $registerResponse = $this->postJson('/api/v1/auth/register', [
            'name' => 'Test User',
            'email' => 'test@knowly.app',
            'password' => 'password123',
            'password_confirmation' => 'password123',
        ]);

        $registerResponse->assertCreated()->assertJsonStructure(['user', 'token']);
        $token = $registerResponse->json('token');

        $matiereId = (string) Str::uuid();

        // Create
        $createResponse = $this->withToken($token)->postJson('/api/v1/matieres', [
            'id' => $matiereId,
            'name' => 'Algèbre Linéaire',
            'color' => '#4F46E5',
            'description' => 'Espaces vectoriels et matrices',
        ]);

        $createResponse->assertCreated()
            ->assertJsonPath('data.id', $matiereId)
            ->assertJsonPath('data.version', 1);

        // Update with matching version
        $updateResponse = $this->withToken($token)->putJson("/api/v1/matieres/{$matiereId}", [
            'name' => 'Algèbre Linéaire Avancée',
            'version' => 1,
        ]);

        $updateResponse->assertOk()
            ->assertJsonPath('data.name', 'Algèbre Linéaire Avancée')
            ->assertJsonPath('data.version', 2);

        // Stale version triggers 409 Conflict
        $conflictResponse = $this->withToken($token)->putJson("/api/v1/matieres/{$matiereId}", [
            'name' => 'Écrasement obsolète',
            'version' => 1,
        ]);

        $conflictResponse->assertStatus(409)
            ->assertJsonPath('server_record.version', 2);

        // Delete (soft delete)
        $this->withToken($token)->deleteJson("/api/v1/matieres/{$matiereId}")->assertOk();
        $this->assertSoftDeleted('matieres', ['id' => $matiereId]);
    }

    public function test_user_cannot_access_another_users_matiere(): void
    {
        $owner = User::factory()->create();
        $other = User::factory()->create();
        $matiereId = (string) Str::uuid();

        $this->actingAs($owner, 'sanctum')->postJson('/api/v1/matieres', [
            'id' => $matiereId,
            'name' => 'Physique Quantique',
        ])->assertCreated();

        $this->actingAs($other, 'sanctum')
            ->getJson("/api/v1/matieres/{$matiereId}")
            ->assertNotFound();
    }
}
