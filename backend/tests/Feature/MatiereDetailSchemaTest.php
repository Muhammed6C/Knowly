<?php

namespace Tests\Feature;

use App\Models\User;
use Database\Seeders\MatiereDetailSampleSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;
use Tests\TestCase;

class MatiereDetailSchemaTest extends TestCase
{
    use RefreshDatabase;

    public function test_dossiers_notions_mastery_columns_and_seeder_data(): void
    {
        $this->assertTrue(Schema::hasColumns('dossiers', [
            'id', 'user_id', 'matiere_id', 'parent_id', 'name', 'version', 'deleted_at',
        ]));

        $this->assertTrue(Schema::hasColumns('notions', [
            'id', 'user_id', 'matiere_id', 'dossier_id', 'title', 'mastery', 'version', 'deleted_at',
        ]));

        $user = User::factory()->create([
            'name' => 'Test User',
            'email' => 'test@example.com',
        ]);

        $this->seed(MatiereDetailSampleSeeder::class);

        $this->assertSame(4, DB::table('dossiers')->where('user_id', $user->id)->count());
        $this->assertSame(12, DB::table('notions')->where('user_id', $user->id)->count());
    }
}
