<?php

namespace Database\Seeders;

use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

class FeynmanSampleSeeder extends Seeder
{
    public function run(): void
    {
        $user = User::where('email', 'test@example.com')->first();
        if (! $user) {
            return;
        }

        $now = now()->utc();
        $matiereId = (string) Str::uuid();
        $notionId = (string) Str::uuid();
        $audioId = (string) Str::uuid();
        $photoId = (string) Str::uuid();

        DB::table('matieres')->insert([
            'id' => $matiereId,
            'user_id' => $user->id,
            'name' => 'Algèbre linéaire',
            'color' => '#22A9D8',
            'icon' => 'functions',
            'description' => 'Réduction des endomorphismes',
            'version' => 1,
            'created_at' => $now,
            'updated_at' => $now,
        ]);

        DB::table('notions')->insert([
            'id' => $notionId,
            'user_id' => $user->id,
            'matiere_id' => $matiereId,
            'dossier_id' => null,
            'title' => 'Valeurs propres',
            'content' => 'Un scalaire λ est valeur propre de u s’il existe x ≠ 0 tel que u(x) = λx.',
            'feynman_explanation' => null,
            'mastery_level' => 88,
            'mastery' => 88,
            'version' => 1,
            'created_at' => $now,
            'updated_at' => $now,
        ]);

        DB::table('flashcards')->insert([
            'id' => (string) Str::uuid(),
            'user_id' => $user->id,
            'notion_id' => $notionId,
            'question' => 'Comment trouve-t-on les valeurs propres d’une matrice A ?',
            'answer' => 'En résolvant det(A - λI) = 0 (racines du polynôme caractéristique).',
            'indice' => 'Pense au déterminant avec λI.',
            'version' => 1,
            'created_at' => $now,
            'updated_at' => $now,
        ]);

        DB::table('notion_medias')->insert([
            [
                'id' => $audioId,
                'user_id' => $user->id,
                'notion_id' => $notionId,
                'type' => 'audio',
                'chemin' => 'feynman/sample-audio.m4a',
                'duree_sec' => 112,
                'version' => 1,
                'created_at' => $now,
                'updated_at' => $now,
            ],
            [
                'id' => $photoId,
                'user_id' => $user->id,
                'notion_id' => $notionId,
                'type' => 'photo',
                'chemin' => 'feynman/sample-board.jpg',
                'duree_sec' => null,
                'version' => 1,
                'created_at' => $now,
                'updated_at' => $now,
            ],
        ]);

        DB::table('ai_verifications')->insert([
            'id' => (string) Str::uuid(),
            'user_id' => $user->id,
            'notion_id' => $notionId,
            'audio_id' => $audioId,
            'photo_id' => $photoId,
            'score' => 88,
            'points_valides' => json_encode(['Polynôme caractéristique', 'Invariance']),
            'points_manquants' => json_encode(['Multiplicité des valeurs propres']),
            'tableau_analyse' => true,
            'version' => 1,
            'created_at' => $now,
            'updated_at' => $now,
        ]);

        DB::table('review_logs')->insert([
            'id' => (string) Str::uuid(),
            'user_id' => $user->id,
            'notion_id' => $notionId,
            'reviewed_at' => $now,
            'version' => 1,
            'created_at' => $now,
            'updated_at' => $now,
        ]);
    }
}
