# Architecture de Knowly

Ce document décrit l'architecture technique du monorepo **Knowly** (méthode Feynman, flashcards, IA et mode Pomodoro) afin de permettre à tout développeur ou assistant IA de comprendre les flux de données, les invariants et la procédure d'implémentation d'une nouvelle fonctionnalité.

---

## 1. Vue d'ensemble et Stack

- **Monorepo** : `C:\Users\DELL\Herd\Knowly`
- **Backend (`backend/`)** : PHP 8.4+, Laravel 13, Laravel Sanctum (Bearer tokens), architecture modulaire dans `app/Modules/`.
- **Base de données centrale** : PostgreSQL 16 (`postgres:16-alpine`) via Docker Compose (`docker-compose.yml`), liée uniquement à `127.0.0.1:5432`.
- **Mobile (`mobile/`)** : Flutter (Dart 3), architecture Feature-first dans `lib/`, stockage local SQLite (`sqflite`).
- **Modèle de données** : **Offline-first** avec synchronisation bidirectionnelle (`push` / `pull`), détection de conflits optimiste (`version`) et suppressions par *tombstones* (`deleted_at`).

---

## 2. Structure du monorepo

```text
Knowly/
├── docker-compose.yml               # PostgreSQL 16 + volume persistant knowly_pgdata
├── .env / .env.example              # Identifiants PostgreSQL pour Docker
├── Architecture.md                  # Ce document
├── backend/
│   ├── .env / .env.example          # Configuration Laravel (DB_CONNECTION=pgsql)
│   ├── routes/api.php               # Routes API v1 (/health, /auth/*, /sync/*, CRUD)
│   ├── database/migrations/         # Schéma PostgreSQL (UUID, version, timestampsTz, softDeletesTz)
│   ├── app/Modules/
│   │   ├── Shared/
│   │   │   ├── Models/SyncableModel.php
│   │   │   └── Controllers/SyncableResourceController.php
│   │   ├── Auth/Controllers/AuthController.php
│   │   ├── Sync/
│   │   │   ├── Services/EntityRegistry.php
│   │   │   ├── Services/SyncService.php
│   │   │   └── Controllers/SyncController.php
│   │   ├── Matieres/Models/Matiere.php
│   │   ├── Dossiers/Models/Dossier.php
│   │   ├── Notions/Models/Notion.php
│   │   ├── Flashcards/Models/Flashcard.php
│   │   ├── Focus/Models/FocusSession.php
│   │   └── AiService/               # Réservé aux futurs services IA
│   └── tests/Feature/               # AuthAndCrudApiTest.php, SyncApiTest.php
└── mobile/
    ├── lib/
    │   ├── core/
    │   │   ├── constants/           # api_constants.dart, db_constants.dart
    │   │   ├── database/            # database_helper.dart, offline_first_repository.dart
    │   │   ├── network/             # api_client.dart, connectivity_service.dart
    │   │   ├── sync/                # sync_operation.dart, sync_queue_dao.dart, conflict_resolver.dart, sync_service.dart
    │   │   └── theme/
    │   └── features/
    │       ├── auth/                # auth_service.dart, auth_repository.dart
    │       ├── matieres/            # models/matiere.dart, repositories/matiere_repository.dart
    │       ├── dossiers/
    │       ├── notions/
    │       ├── flashcards/
    │       └── focus/
    └── test/offline_sync_test.dart  # Tests SQLite réel (sqflite_common_ffi) + MockClient
```

---

## 3. Flux de données et de synchronisation

### Règle fondamentale
**Flutter ne communique jamais directement avec PostgreSQL.** Toute requête distante passe par l'API REST Laravel authentifiée via Sanctum (`Authorization: Bearer <token>`).

### Schéma du flux Offline-First

```text
[UI / Feature]
      │
      ▼  (1) Lecture / Écriture immédiate
[OfflineFirstRepository<T>]
      │
      ├──► [SQLite : table métier]        (stockage local immédiat, sync_status='pending')
      └──► [SQLite : sync_queue]          (même transaction SQLite + fusion des opérations)
      │
      ▼  (2) Quand connexion disponible (ConnectivityService / SyncService)
[SyncService.synchronize()]
      │
      ├──► PUSH : POST /api/v1/sync/push  ──► [Laravel SyncController] ──► [PostgreSQL]
      │       ├── status='applied'  ──► MAJ version + sync_status='synced', suppression de sync_queue
      │       ├── status='conflict' ──► ConflictResolver (serverWins / clientWins / lastWriteWins)
      │       └── erreur / offline  ──► Conservation locale + retry_count++ + backoff exponentiel
      │
      └──► PULL : GET /api/v1/sync/pull?since=<last_pulled_at>
              └── Upsert dans SQLite (ignore les entités ayant une opération locale en attente)
```

### Contrat d'une entité synchronisable
Chaque table métier (PostgreSQL et SQLite) respecte ce contrat :
- `id` : UUID v4 généré côté client lors de la création hors ligne.
- `user_id` : propriétaire de la ressource (isolation stricte côté Laravel).
- `version` : entier incrémenté à chaque modification/suppression serveur (contrôle optimiste des conflits).
- `created_at`, `updated_at` : horodatages UTC ISO-8601.
- `deleted_at` : *soft delete* (tombstone) pour propager les suppressions entre appareils.
- `sync_status` *(SQLite uniquement)* : `'pending'` | `'synced'` | `'conflict'`.

### Fusion dans la file d'attente (`SyncQueueDao.enqueue`)
Lorsqu'une entité possède déjà une opération `pending` dans `sync_queue` :
- `create` + `update` → fusionne le payload dans le `create` existant.
- `create` + `delete` → supprime le `create` de la file (jamais envoyé au serveur).
- `update` + `update` → fusionne le payload dans l'`update` existant.
- `update` + `delete` → convertit en `delete` en conservant `base_version`.

---

## 4. Guide pour implémenter une nouvelle fonctionnalité

Pour ajouter ou compléter un module (ex. `Dossiers`, `Notions`, `Flashcards`, `Focus`) :

### Étape A — Backend (`backend/`)
1. **Migration** *(si nouvelle table)* : créer la migration dans `database/migrations/` avec `uuid('id')->primary()`, `foreignId('user_id')`, `unsignedInteger('version')->default(1)`, `timestampsTz()`, `softDeletesTz()`.
2. **Modèle** : créer ou compléter le modèle dans `app/Modules/<Module>/Models/` en étendant `SyncableModel` et en implémentant `syncValidationRules(bool $isUpdate)`.
3. **Enregistrement Sync & REST** *(si nouvelle entité)* :
   - Ajouter le mapping dans `EntityRegistry::MAP` (`app/Modules/Sync/Services/EntityRegistry.php`).
   - Ajouter le `entity_type` dans la validation de `SyncController::push` (`app/Modules/Sync/Controllers/SyncController.php`).
   - Ajouter la route dans `$resources` de `routes/api.php` (ou créer un contrôleur dédié si logique métier spécifique, ex. `AiService`).
4. **Tests** : ajouter des tests Feature dans `tests/Feature/` et exécuter `php artisan test`.

### Étape B — Mobile (`mobile/`)
1. **Schéma SQLite** *(si nouvelle table)* : ajouter la table dans `DatabaseHelper._onCreate` (ou incrémenter `DbConstants.databaseVersion` et ajouter `onUpgrade`) dans `lib/core/database/database_helper.dart`, et enregistrer le mapping dans `SyncService.entityTableMap`.
2. **Modèle Dart** : créer `lib/features/<feature>/models/<entity>.dart` implémentant `SyncableEntity` (`toDbMap()`, `toSyncPayload()`, `fromDbMap()`, `copyWith()`).
3. **Repository** : créer `lib/features/<feature>/repositories/<entity>_repository.dart` en étendant `OfflineFirstRepository<T>`.
4. **Service / UI** : connecter les écrans Flutter uniquement au Repository (et jamais directement à `ApiClient` ou `DatabaseHelper` pour les données métier).
5. **Tests** : tester le CRUD hors ligne, la file `sync_queue` et la synchronisation via `flutter test` avec `sqflite_common_ffi`.

---

## 5. Invariants à respecter

1. **Offline-first strict** : toute mutation métier passe d'abord par SQLite + `sync_queue` dans une transaction.
2. **Sécurité des identifiants** : les secrets restent uniquement dans `.env` (racine) et `backend/.env`, jamais en dur dans `config/` ou dans Flutter.
3. **Isolation utilisateur** : toute requête Laravel doit filtrer par `$request->user()->id`.
4. **Préservation des données** : en cas d'échec réseau ou HTTP 5xx, ne jamais supprimer ni l'enregistrement SQLite ni l'entrée de `sync_queue`.
