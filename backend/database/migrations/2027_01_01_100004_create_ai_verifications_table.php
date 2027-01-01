<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('ai_verifications', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->foreignUuid('notion_id')->constrained('notions')->cascadeOnDelete();
            $table->foreignUuid('audio_id')->nullable()->constrained('notion_medias')->nullOnDelete();
            $table->foreignUuid('photo_id')->nullable()->constrained('notion_medias')->nullOnDelete();
            $table->unsignedSmallInteger('score');
            $table->json('points_valides');
            $table->json('points_manquants');
            $table->boolean('tableau_analyse')->default(false);
            $table->unsignedInteger('version')->default(1);
            $table->timestampsTz();
            $table->softDeletesTz();

            $table->index(['user_id', 'updated_at']);
            $table->index('notion_id');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('ai_verifications');
    }
};
