<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('notions', function (Blueprint $table) {
            $table->unsignedSmallInteger('mastery')->default(0)->after('feynman_explanation');
        });
    }

    public function down(): void
    {
        Schema::table('notions', function (Blueprint $table) {
            $table->dropColumn('mastery');
        });
    }
};
