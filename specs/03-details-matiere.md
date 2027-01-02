# Feature : Détail d'une matière (liste des notions)

## 1. Objectif & Règles métier
- **But** : l'étudiant parcourt les notions d'une matière et ouvre celle qu'il veut travailler dans l'écran Feynman IA.
- **Règle 1 (propriété)** : seules les données de l'utilisateur connecté, avec `deleted_at IS NULL`, sont affichées. Le serveur filtre aussi par `user_id`.
- **Règle 2 (hors ligne)** : l'écran lit **uniquement SQLite**, via les repositories. Il fonctionne sans connexion.
- **Règle 3 (moyennes)** : maîtrise d'un dossier ou d'une matière = moyenne du `mastery` de ses notions (jamais révisée = 0). Arrondi à la fin. La moyenne de la matière se calcule sur **toutes ses notions**, pas sur les moyennes des dossiers. Sans notion : « — ».
- **Règle 4 (libellés, identiques à Feynman IA)** : 80 et plus « Maîtrisé » (menthe) ; 50 à 79 « En progrès » (jaune) ; moins de 50 « À revoir » (rose). Jamais révisée : « Nouvelle » (bleu pâle).
- **Règle 5 (filtre « À travailler »)** : toutes les notions sous 80.
- **Règle 6 (notion la plus faible)** : `mastery` le plus bas ; à égalité, la révision la plus ancienne. Si toutes sont à 80 ou plus, le bouton est caché.
- **Règle 7 (navigation)** : un clic sur **n'importe quelle notion** ouvre `FeynmanNotionScreen(notionId)`.
- **Règle 8 (cohérence des données)** :
  - On transmet **seulement `notionId`**, jamais une copie du titre ou du score.
  - L'écran Feynman recharge depuis SQLite le titre, le dossier, la matière, le `mastery`, la photo, l'audio, la dernière vérification et les flashcards **de ce `notionId`**.
  - Le score de la liste et celui de Feynman viennent de la même valeur : `notions.mastery`.
  - Aucune donnée de la notion précédente ne doit apparaître, même brièvement.
- **Règle 9 (retour)** : on retrouve le même dossier ouvert, le même filtre et la même position. Les scores sont à jour.
- **Règle 10 (erreur)** : notion supprimée entre-temps → message « Notion introuvable », retour à la liste. Échec de synchronisation → les données locales restent affichées.

## 2. Modèle de données & Contrat API
- **Tables impactées** (noms **à vérifier dans le code**) :
  - `matieres` (`id`, `user_id`, `nom`)
  - `dossiers` (`id`, `matiere_id`, `nom`)
  - `notions` (`id`, `dossier_id`, `titre`, `mastery`)
  - En lecture sur Feynman : `flashcards`, `notion_medias`, `ai_verifications`, `review_logs` (toutes liées par `notion_id`)
- **Endpoint(s)** : aucun nouveau. `GET /api/v1/sync/pull?since=<last_pulled_at>` et `POST /api/v1/sync/push`.
- **Réponse JSON (200 OK)** : *forme indicative, à aligner sur `SyncController`*
  ```json
  {
    "status": "success",
    "data": {
      "dossiers": [ { "id": "uuid-d4", "matiere_id": "uuid-m1", "nom": "Valeurs propres", "version": 1, "deleted_at": null } ],
      "notions": [ { "id": "uuid-n12", "dossier_id": "uuid-d4", "titre": "Diagonalisation", "mastery": 62, "version": 4, "deleted_at": null } ]
    }
  }
  ```
- **Données fournies à l'écran** (objet local `MatiereDetailState`) :
  ```json
  {
    "matiere": { "id": "uuid-m1", "nom": "Algèbre linéaire", "maitrise": 85, "nb_notions": 12, "nb_a_travailler": 2 },
    "dossiers": [
      {
        "id": "uuid-d4",
        "nom": "Valeurs propres",
        "maitrise": 70,
        "notions": [
          { "id": "uuid-n11", "titre": "Valeurs et vecteurs propres", "mastery": 78 },
          { "id": "uuid-n12", "titre": "Diagonalisation", "mastery": 62 }
        ]
      }
    ]
  }
  ```

## 3. Directives UI & UX (Frontend)
- **Composants à créer** (`mobile/lib/features/matieres/`) : `MatiereDetailScreen`, `GlassSurface` (dans `core/theme`), `GlassHeader`, `MasterySummaryCard`, `NotionFilterBar`, `DossierSection`, `NotionTile`, `GlassActionDock`.
- **Maquette** : planche « Détail d'une matière » (interactive).
- **Liquid glass** (en-tête, filtre et barre du bas seulement) :
  - `ClipRRect` + `BackdropFilter` avec flou d'environ 22 ;
  - blanc transparent (78 % vers 46 %), bordure blanche 1 px, ombre douce ;
  - le contenu défile **sous** l'en-tête et la barre du bas ;
  - les cartes de contenu restent presque opaques pour être lisibles ;
  - sur un téléphone lent ou avec transparence réduite : fond blanc à 94 %, sans flou.
- **Style** : fond `#F1FBFF` avec halos discrets `#83D8F7` et `#BDF4E4`, texte `#124F70`, bouton principal `#124F70`, Nunito incluse dans l'app, marges 20, zones tactiles d'au moins 48 × 48.
- **Disposition** : en-tête (retour, matière, compteurs, recherche) → anneau de maîtrise → filtre « Toutes / À travailler » → dossiers dépliables → barre « Travailler la notion la plus faible ».
- **Interactions & États** :
  - *Chargement* : skeleton (résumé + 4 dossiers).
  - *Vide* : « Aucune notion pour le moment » + bouton d'ajout ; filtre sans résultat → « Tout est maîtrisé » ; recherche sans résultat → « Aucune notion trouvée ».
  - *Action* : un dossier ouvert à la fois ; recherche par titre ; clic sur une notion → transition vers Feynman IA ; un double clic n'ouvre qu'un seul écran.

## 4. Plan d'exécution
- [x] **Étape 1 (BDD)** : vérifier `dossiers`, `notions` et `mastery`. Données de test : 4 dossiers, 12 notions.
- [x] **Étape 2 (Backend)** : vérifier que `Dossier` et `Notion` sont synchronisés et filtrés par utilisateur. Tests `php artisan test`.
- [x] **Étape 3 (Frontend UI)** : interface statique avec `MatiereDetailState` fictif.
- [ ] **Étape 4 (Branchement)** : repositories SQLite, route `MatiereDetailScreen(matiereId)` puis `FeynmanNotionScreen(notionId)`, mise à jour automatique au retour.
- [ ] **Étape 5 (Tests)** :
  - ouvrir 2 notions différentes : titre, score et flashcards correspondent à chaque fois ;
  - tester hors ligne, notion supprimée, filtre et calcul des moyennes.

## Dépendances
- `02-feynman-notion.md` : l'écran doit recevoir `notionId`.
- Dashboard (autre développeur) : le clic sur une matière doit transmettre `matiereId`.