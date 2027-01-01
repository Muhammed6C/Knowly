import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/features/feynman/screens/feynman_notion_screen.dart';

void main() {
  testWidgets(
      'FeynmanNotionScreen renders prototype UI, flips card, and opens blurred photo modal',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const FeynmanNotionScreen(),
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

    // Open enlarged blurred photo modal
    await tester.tap(find.byIcon(Icons.open_in_full_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Capture tableau · ALGÈBRE LINÉAIRE'), findsOneWidget);
    expect(find.byIcon(Icons.close_rounded), findsOneWidget);

    // Close modal
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Capture tableau · ALGÈBRE LINÉAIRE'), findsNothing);

    // Flip flashcard on tap
    await tester.ensureVisible(find.text('QUESTION · 1/6'));
    await tester.tap(find.text('QUESTION · 1/6'));
    await tester.pumpAndSettle();

    expect(find.text('RÉPONSE · 1/6'), findsOneWidget);
  });
}
