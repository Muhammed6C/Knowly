<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('notions', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->foreignUuid('matiere_id')->constrained('matieres')->cascadeOnDelete();
            $table->foreignUuid('dossier_id')->nullable()->constrained('dossiers')->nullOnDelete();
            $table->string('title');
            $table->text('content')->nullable();
            $table->text('feynman_explanation')->nullable();
            $table->unsignedSmallInteger('mastery_level')->default(0);
            $table->unsignedInteger('version')->default(1);
            $table->timestampsTz();
            $table->softDeletesTz();

            $table->index(['user_id', 'updated_at']);
            $table->index('matiere_id');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('notions');
    }
};
