<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('review_logs', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->foreignUuid('notion_id')->constrained('notions')->cascadeOnDelete();
            $table->timestampTz('reviewed_at');
            $table->unsignedInteger('version')->default(1);
            $table->timestampsTz();
            $table->softDeletesTz();

            $table->index(['user_id', 'updated_at']);
            $table->index(['user_id', 'reviewed_at']);
            $table->index('notion_id');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('review_logs');
    }
};
