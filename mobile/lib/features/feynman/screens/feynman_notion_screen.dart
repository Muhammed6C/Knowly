import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../models/feynman_ui_state.dart';
import '../widgets/ai_verification_card.dart';
import '../widgets/board_photo_card.dart';
import '../widgets/flashcard_preview.dart';
import '../widgets/notion_header.dart';
import '../widgets/voice_summary_player.dart';

class FeynmanNotionScreen extends StatelessWidget {
  const FeynmanNotionScreen({
    super.key,
    this.notionId,
    this.state,
  });

  final String? notionId;
  final FeynmanUiState? state;

  @override
  Widget build(BuildContext context) {
    final data = state ??
        const FeynmanUiState(
          matiereName: 'ALGÈBRE LINÉAIRE',
          notionTitle: 'Valeurs propres',
          hasPhoto: true,
          tableauAnalyse: true,
          hasAudio: true,
          audioElapsedSec: 69,
          audioDurationSec: 150,
          score: 88,
          pointsValides: ['Polynôme caractéristique', 'Invariance'],
          pointsManquants: ['Multiplicité des valeurs propres'],
          flashcardIndex: 1,
          flashcardTotal: 6,
          flashcardQuestion:
              'À quelle condition λ est-elle valeur propre de la matrice A ?',
          flashcardAnswer:
              'Lorsque det(A - λI) = 0, c’est-à-dire que λ est racine du polynôme caractéristique.',
          flashcardHint: 'déterminant...',
          flashcardNeedsReview: true,
        );

    return Scaffold(
      backgroundColor: KnowlyColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              NotionHeader(
                matiereName: data.matiereName,
                notionTitle: data.notionTitle,
              ),
              const SizedBox(height: 16),
              BoardPhotoCard(
                hasPhoto: data.hasPhoto,
                tableauAnalyse: data.tableauAnalyse,
                caption: 'Capture tableau · ${data.matiereName}',
              ),
              const SizedBox(height: 16),
              VoiceSummaryPlayer(
                hasAudio: data.hasAudio,
                elapsedSec: data.audioElapsedSec,
                durationSec: data.audioDurationSec,
              ),
              const SizedBox(height: 16),
              AiVerificationCard(
                score: data.score,
                masteryLabel: data.masteryLabel,
                pointsValides: data.pointsValides,
                pointsManquants: data.pointsManquants,
              ),
              const SizedBox(height: 16),
              FlashcardPreview(
                index: data.flashcardIndex,
                total: data.flashcardTotal,
                question: data.flashcardQuestion,
                answer: data.flashcardAnswer,
                hint: data.flashcardHint,
                needsReview: data.flashcardNeedsReview,
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
