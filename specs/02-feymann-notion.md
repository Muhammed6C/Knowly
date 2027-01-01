# Feature : Feynman IA (écran d'une notion)

## 1. Objectif & Règles métier
- **But** : l'étudiant explique une notion à voix haute, vérifie sa compréhension avec l'IA et la révise avec des flashcards.
- **Règle 1 (propriété)** : le serveur refuse toute notion qui n'appartient pas à l'utilisateur connecté.
- **Règle 2 (hors ligne)** : photo, audio, dernier résultat IA et flashcards déjà présents sur le téléphone restent consultables. L'analyse IA et le duel demandent une connexion.
- **Règle 3 (résumé vocal)** : c'est l'enregistrement **de l'étudiant**. Durée max 5 min, taille max 20 Mo.
- **Règle 4 (photo du tableau)** : JPG ou PNG, 10 Mo max. Le badge « Tableau analysé » n'apparaît que si l'IA a réellement lu la photo.
- **Règle 5 (score)** : calculé **uniquement par le serveur**, de 0 à 100. Le mobile ne peut pas le modifier. Le dernier score réussi devient `notions.mastery`.
- **Règle 6 (libellé)** : 80 et plus « Maîtrisé » ; de 50 à 79 « En progrès » ; moins de 50 « À revoir ».
- **Règle 7 (nouvel audio)** : l'ancien score reste affiché avec la mention « À revérifier ».
- **Règle 8 (flashcards)** : une carte à la fois. Après la réponse, l'étudiant choisit « Je savais » ou « À revoir ». Ce choix crée une ligne dans `review_logs`, même hors ligne.
- **Règle 9 (succès)** : le résultat est enregistré sur le serveur, puis dans SQLite, et l'écran se met à jour.
- **Règle 10 (erreur)** : si l'IA ou le réseau échoue, l'audio et la photo sont conservés, l'ancien score ne change pas et un bouton « Réessayer » apparaît.

## 2. Modèle de données & Contrat API
- **Tables impactées** (noms existants **à vérifier dans le code**) :
  - `notions` (`id`, `user_id`, `titre`, `mastery`)
  - `flashcards` (`id`, `notion_id`, `question`, `reponse`, `indice`)
  - **`notion_medias`** *(nouvelle)* : `id`, `notion_id`, `type` (`photo` | `audio`), `chemin`, `duree_sec`, + chemin local en SQLite
  - **`ai_verifications`** *(nouvelle)* : `id`, `notion_id`, `audio_id`, `photo_id`, `score`, `points_valides`, `points_manquants`
  - `review_logs` (`id`, `notion_id`, `reviewed_at`)
  - Chaque nouvelle table respecte le contrat synchronisable (`user_id`, `version`, dates, `deleted_at`).
- **Endpoint(s)** :
  - `POST /api/v1/notions/{id}/medias` : envoi d'un fichier (`multipart/form-data` : `id`, `type`, `file`)
  - `POST /api/v1/notions/{id}/verification` : lancer l'analyse IA
  - `GET /api/v1/sync/pull` et `POST /api/v1/sync/push` (existants) : notions, flashcards, révisions
- **Payload attendu (vérification)** :
  ```json
  {
    "id": "uuid-genere-par-le-mobile",
    "audio_id": "uuid-audio",
    "photo_id": "uuid-photo"
  }
  ```
  `photo_id` est facultatif. Renvoyer le même `id` ne relance pas une deuxième analyse.
- **Réponse JSON attendue (200 OK)** :
  ```json
  {
    "status": "success",
    "data": {
      "id": "uuid",
      "notion_id": "uuid",
      "score": 88,
      "points_valides": ["Polynôme caractéristique", "Invariance"],
      "points_manquants": ["Multiplicité des valeurs propres"],
      "tableau_analyse": true,
      "created_at": "2027-01-01T16:53:00Z"
    }
  }
  ```
- **Erreurs** : `401` non connecté, `404` notion introuvable ou d'un autre utilisateur, `422` fichier invalide, `429` trop de demandes, `503` IA indisponible.

## 3. Directives UI & UX (Frontend)
- **Composants à créer** (dans `mobile/lib/features/feynman/`) : `FeynmanNotionScreen`, `NotionHeader`, `BoardPhotoCard`, `VoiceSummaryPlayer`, `AiVerificationCard`, `FlashcardPreview`.
- **Design** :
  - Fond `#F1FBFF`, cartes blanches, texte `#124F70`, actions `#22A9D8`, carte IA `#BDF4E4`, police Nunito.
  - Marges 20, espacements multiples de 8, rayons 16 à 22, zones tactiles d'au moins 48 × 48.
  - Pas de barre de navigation en bas. L'écran défile.
- **Disposition** (de haut en bas) :
  1. Retour, nom de la matière, titre de la notion (2 lignes max), badge « Feynman IA » sur 1 ligne.
  2. Photo du tableau avec badge et bouton agrandir.
  3. Lecteur « Résumé Vocal » : lecture/pause, onde, temps écoulé / durée.
  4. Carte « Vérification Feynman IA » : mascotte, score, libellé, points validés, points à revoir, bouton « Lancer le Duel Vocal IA ».
  5. « Flashcard active » : numéro (1/6), question, indice, « Toucher pour retourner ».
- **Point jaune de la flashcard** : affiché si la carte est marquée « À revoir ».
- **Interactions & États** :
  - *Chargement* : skeleton à l'ouverture ; « Analyse en cours… » avec spinner pendant l'IA (bouton désactivé, délai max 60 s).
  - *Vide* :
    - sans photo → « Ajouter une photo du tableau » ;
    - sans audio → « Enregistrer mon explication » ;
    - audio sans score → « Vérifier avec l'IA » ;
    - sans flashcard → « Aucune flashcard pour cette notion ».
  - *Hors ligne* : boutons IA désactivés avec « Connexion requise ». Les fichiers non envoyés sont marqués « En attente » et envoyés au retour du réseau.
  - *Action* : agrandir → photo plein écran ; lecture → joue l'audio ; carte → retourne ; duel → écran Duel Vocal (actif seulement après une première vérification).

## 4. Plan d'exécution
- [x] **Étape 1 (BDD)** : migrations PostgreSQL et SQLite (`onUpgrade`) pour les nouvelles tables et `mastery`, si pas déjà fait. Données de test.
- [x] **Étape 2 (Backend)** : contrôleur et service dans `app/Modules/AiService/`, stockage privé des fichiers, clé IA dans `backend/.env` uniquement, limite de demandes, enregistrement des entités dans la synchronisation. Tests avec une fausse IA (`php artisan test`).
- [x] **Étape 3 (Frontend UI)** : écran statique avec les données fictives de la Section 2.
- [x] **Étape 4 (Branchement)** : repositories, envoi des fichiers avec file d'attente (`sync_queue` ne transporte que les données, pas les fichiers), appel IA via un service dédié, états de chargement et d'erreur. Supprimer les données fictives.
- [ ] **Étape 5 (Tests)** : `flutter test` (hors ligne, fichier en attente, erreur IA, flashcards).

## Hors périmètre
Écran Duel Vocal, création des flashcards, choix du fournisseur d'IA.