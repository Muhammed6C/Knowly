<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('notion_medias', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->foreignUuid('notion_id')->constrained('notions')->cascadeOnDelete();
            $table->string('type', 20); // 'photo' | 'audio'
            $table->string('chemin')->nullable();
            $table->unsignedInteger('duree_sec')->nullable();
            $table->unsignedInteger('version')->default(1);
            $table->timestampsTz();
            $table->softDeletesTz();

            $table->index(['user_id', 'updated_at']);
            $table->index('notion_id');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('notion_medias');
    }
};
