# Feature : Home Dashboard (Accueil)

## 1. Objectif & Règles métier
- **But** : l'étudiant voit en un coup d'œil sa progression, ses matières et quoi réviser, **même sans connexion**.
- **Règle 1 (source des données)** : l'écran lit **uniquement SQLite**, via les repositories. Il n'appelle jamais l'API directement. Les calculs sont faits sur le mobile.
- **Règle 2 (filtre)** : ne prendre que les données de l'utilisateur connecté, avec `deleted_at IS NULL`.
- **Règle 3 (progression d'une matière)** : moyenne du `mastery` (0 à 100) de ses notions. Une notion jamais révisée vaut 0. Une matière sans notion affiche « — ».
- **Règle 4 (progression globale)** : moyenne simple des matières qui ont des notions. Exemple : (88 + 62) / 2 = **75 %**. On arrondit seulement à la fin.
- **Règle 5 (badge matière)** : moins de 70 % → « À revoir » ; sinon le pourcentage.
- **Règle 6 (message)** : moins de 40 % « C'est un bon début ! » ; de 40 à 69 % « Tu progresses ! » ; 70 % et plus « Tu avances bien ! ».
- **Règle 7 (série)** : nombre de jours consécutifs (heure du téléphone) avec au moins une révision. La série reste visible si la dernière révision date d'hier. Sinon, le badge est caché.
- **Règle 8 (aujourd'hui)** : nombre de notions **différentes** révisées aujourd'hui.
- **Règle 9 (matières actives)** : nombre de matières non supprimées.
- **Règle 10 (défi Feynman)** : proposer la notion au `mastery` le plus faible. Aucune notion → carte cachée. Pas de « XP » en V1 (aucune donnée ne les gère).
- **Règle 11 (succès / erreur)** : les données locales s'affichent tout de suite, puis se mettent à jour après la synchronisation. Si le réseau ou le serveur échoue, elles restent affichées et rien n'est supprimé de `sync_queue`.

## 2. Modèle de données & Contrat API
- **Tables impactées** (noms et colonnes **à vérifier dans le code**) :
  - `matieres` (`id`, `user_id`, `nom`, `deleted_at`)
  - `dossiers` (`id`, `matiere_id`, `deleted_at`)
  - `notions` (`id`, `dossier_id`, `titre`, **`mastery`** *à ajouter*, `deleted_at`)
  - **`review_logs`** *(nouvelle)* : `id`, `user_id`, `notion_id`, `reviewed_at`, `version`, `created_at`, `updated_at`, `deleted_at` (+ `sync_status` en SQLite)
  - `sync_queue` (lecture, pour l'état de synchronisation)
- **Endpoint(s)** : aucun nouvel endpoint. On réutilise `GET /api/v1/sync/pull?since=<last_pulled_at>` et `POST /api/v1/sync/push`.
- **Réponse JSON (200 OK)** : *forme indicative, à aligner sur `SyncController`*
  ```json
  {
    "status": "success",
    "data": {
      "notions": [
        { "id": "uuid", "dossier_id": "uuid", "titre": "Valeurs propres", "mastery": 45, "version": 3, "deleted_at": null }
      ],
      "review_logs": [
        { "id": "uuid", "notion_id": "uuid", "reviewed_at": "2027-01-01T09:30:00Z", "version": 1, "deleted_at": null }
      ]
    }
  }
  ```
- **Données fournies à l'écran** (objet local `DashboardState`) :
  ```json
  {
    "prenom": null,
    "sync": "synced",
    "progression_globale": 75,
    "serie_jours": 6,
    "revisees_aujourdhui": 3,
    "matieres": [
      { "id": "uuid-1", "nom": "Algèbre linéaire", "notions": 12, "dossiers": 4, "progression": 88 },
      { "id": "uuid-2", "nom": "Systèmes & réseaux", "notions": 8, "dossiers": 2, "progression": 62 }
    ],
    "defi": { "notion_id": "uuid", "titre": "Valeurs propres", "duree_min": 3 }
  }
  ```

## 3. Directives UI & UX (Frontend)
- **Composants à créer** (dans `mobile/lib/features/dashboard/`) : `DashboardScreen`, `DashboardHeader`, `SyncBadge`, `ProgressCard`, `ProgressRing`, `SubjectCard`, `FeynmanChallengeCard`, `KnowlyBottomNav`.
- **Design** :
  - Mode clair. Fond `#F1FBFF`, cartes `#FFFFFF`, texte `#124F70`, actions `#22A9D8`, fonds doux `#DDF5FF` / `#BDF4E4`, série et défi `#FFD978`.
  - Police Nunito **incluse dans l'application** (pour marcher hors ligne).
  - Marges latérales 20, espacements multiples de 8, rayons 16 à 22, ombres légères.
  - Zones tactiles d'au moins 48 × 48.
  - La barre d'état (heure, batterie) est celle du téléphone : ne pas la dessiner.
- **Disposition** (de haut en bas, écran défilable) :
  1. En-tête : mascotte, « KNOWLY · ESPACE », « Bonjour, {prénom} 👋 » (sinon « étudiant »), badge de synchronisation.
  2. Carte progression : anneau avec le %, badge série, message, notions révisées aujourd'hui. Le % n'est **pas répété** dans le titre.
  3. « Mes matières » + « {n} actives ».
  4. Cartes matières : icône, nom, badge, « {n} notions · {n} dossiers », barre, flèche.
  5. Carte « Défi Feynman prêt ! » : notion et durée.
  6. Barre du bas fixe : Accueil, Apprendre, « + », Progrès, Profil.
- **Petits écrans** : le nom de la matière passe sur 2 lignes au lieu d'être coupé. Le badge « À revoir » reste sur 1 ligne. La liste ne passe pas sous la barre du bas.
- **Badge de synchronisation** (le premier cas vrai gagne) :

  | Cas | Texte |
  |---|---|
  | Au moins un élément en `conflict` | À vérifier |
  | Pas de connexion | Hors ligne |
  | Synchronisation en cours | Synchronisation… |
  | Opérations dans `sync_queue` | En attente |
  | Sinon | Synchronisé |

- **Interactions & États** :
  - *Chargement* : skeleton pendant la lecture SQLite, et pendant la première synchronisation si la base est vide.
  - *Vide* : mascotte + « Ajoute ta première matière » + bouton. Anneau et défi cachés.
  - *Erreur* : si SQLite échoue, message + « Réessayer ». Si seule la synchronisation échoue, garder les données.
  - *Action* : matière → détail de la matière ; défi → écran Feynman de la notion ; « + » → ajout rapide ; tirer vers le bas → `SyncService.synchronize()`.

## 4. Plan d'exécution
- [ ] **Étape 1 (BDD)** : vérifier les colonnes existantes. Migration PostgreSQL pour `notions.mastery` et `review_logs` (contrat synchronisable). Côté SQLite, augmenter `DbConstants.databaseVersion` et écrire `onUpgrade`. Ajouter des données de test.
- [ ] **Étape 2 (Backend)** : modèle `ReviewLog` (étend `SyncableModel`), validation de `mastery` (entier de 0 à 100), ajout dans `EntityRegistry::MAP`, `SyncController::push` et `SyncService.entityTableMap`. Vérifier que chaque requête filtre par utilisateur. Lancer `php artisan test`.
- [ ] **Étape 3 (Frontend UI)** : intégrer l'écran avec un `DashboardState` fictif (valeurs de la Section 2).
- [ ] **Étape 4 (Branchement)** : créer `DashboardService` qui lit les repositories et applique les règles de la Section 1. Supprimer les données fictives.
- [ ] **Étape 5 (Tests)** : `flutter test` sur les calculs (moyenne, matière vide, série), le mode hors ligne et les éléments supprimés.

## Hors périmètre
Écrans Apprendre, Progrès et Profil, contenu de l'ajout rapide, points XP, et calcul du `mastery` (à définir dans la spec Feynman / flashcards).