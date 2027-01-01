import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/features/feynman/models/feynman_ui_state.dart';
import 'package:mobile/features/feynman/screens/feynman_notion_screen.dart';

void main() {
  testWidgets('FeynmanNotionScreen renders static mock data and flips card', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const FeynmanNotionScreen(
          state: FeynmanUiState(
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
            flashcardAnswer: 'Lorsque det(A - λI) = 0, c’est-à-dire que λ est racine du polynôme caractéristique.',
            flashcardHint: 'déterminant...',
            flashcardNeedsReview: true,
          ),
        ),
      ),
    );

    expect(find.text('ALGÈBRE LINÉAIRE'), findsOneWidget);
    expect(find.text('Valeurs propres'), findsOneWidget);
    expect(find.text('Feynman IA'), findsOneWidget);
    expect(find.text('Tableau analysé'), findsOneWidget);
    expect(find.text('Résumé Vocal'), findsOneWidget);
    expect(find.text('01:09 / 02:30'), findsOneWidget);
    expect(find.text('88% Maîtrisé — Points clés validés'), findsOneWidget);
    expect(find.text('Lancer le Duel Vocal IA'), findsOneWidget);
    expect(find.text('QUESTION · 1/6'), findsOneWidget);

    // Flip flashcard on tap
    await tester.ensureVisible(find.text('QUESTION · 1/6'));
    await tester.tap(find.text('QUESTION · 1/6'));
    await tester.pump();

    expect(find.text('RÉPONSE · 1/6'), findsOneWidget);
  });
}
