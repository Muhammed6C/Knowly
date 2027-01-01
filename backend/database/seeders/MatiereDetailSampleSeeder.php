<?php

namespace Database\Seeders;

use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

class MatiereDetailSampleSeeder extends Seeder
{
    public function run(): void
    {
        $user = User::where('email', 'test@example.com')->first();
        if (! $user) {
            return;
        }

        $now = now()->utc();

        $matiereId = DB::table('matieres')
            ->where('user_id', $user->id)
            ->where('name', 'Algèbre linéaire')
            ->whereNull('deleted_at')
            ->value('id');

        if (! $matiereId) {
            $matiereId = (string) Str::uuid();
            DB::table('matieres')->insert([
                'id' => $matiereId,
                'user_id' => $user->id,
                'name' => 'Algèbre linéaire',
                'color' => '#22A9D8',
                'icon' => 'functions',
                'description' => 'Espaces vectoriels, matrices et réduction',
                'version' => 1,
                'created_at' => $now,
                'updated_at' => $now,
            ]);
        }

        $structure = [
            'Espaces vectoriels' => [
                ['title' => 'Sous-espaces vectoriels', 'mastery' => 92],
                ['title' => 'Familles libres et génératrices', 'mastery' => 86],
                ['title' => 'Dimension et bases', 'mastery' => 90],
            ],
            'Applications linéaires' => [
                ['title' => 'Noyau et image', 'mastery' => 84],
                ['title' => 'Théorème du rang', 'mastery' => 88],
                ['title' => 'Matrice associée', 'mastery' => 81],
            ],
            'Matrices & Déterminants' => [
                ['title' => 'Pivot de Gauss', 'mastery' => 95],
                ['title' => 'Inversion de matrice', 'mastery' => 85],
                ['title' => 'Propriétés du déterminant', 'mastery' => 76],
            ],
            'Valeurs propres' => [
                ['title' => 'Valeurs et vecteurs propres', 'mastery' => 78],
                ['title' => 'Diagonalisation', 'mastery' => 62],
                ['title' => 'Trigonalisation', 'mastery' => 0],
            ],
        ];

        foreach ($structure as $dossierName => $notions) {
            $dossierId = (string) Str::uuid();

            DB::table('dossiers')->insert([
                'id' => $dossierId,
                'user_id' => $user->id,
                'matiere_id' => $matiereId,
                'parent_id' => null,
                'name' => $dossierName,
                'version' => 1,
                'created_at' => $now,
                'updated_at' => $now,
            ]);

            foreach ($notions as $notion) {
                DB::table('notions')->insert([
                    'id' => (string) Str::uuid(),
                    'user_id' => $user->id,
                    'matiere_id' => $matiereId,
                    'dossier_id' => $dossierId,
                    'title' => $notion['title'],
                    'content' => null,
                    'feynman_explanation' => null,
                    'mastery_level' => $notion['mastery'],
                    'mastery' => $notion['mastery'],
                    'version' => 1,
                    'created_at' => $now,
                    'updated_at' => $now,
                ]);
            }
        }
    }
}
