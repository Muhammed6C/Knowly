import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/features/matieres/screens/matiere_detail_screen.dart';

void main() {
  testWidgets(
      'MatiereDetailScreen renders mock data, filters, searches, and has no scrollbar',
      (WidgetTester tester) async {
    String? openedNotionId;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: MatiereDetailScreen(
          onOpenNotion: (id) => openedNotionId = id,
        ),
      ),
    );

    // Header & summary card
    expect(find.text('Algèbre linéaire'), findsOneWidget);
    expect(find.text('4 dossiers · 12 notions'), findsOneWidget);
    expect(find.text('85%'), findsOneWidget);
    expect(find.text('Très bonne maîtrise'), findsOneWidget);
    expect(find.text('Toutes (12)'), findsOneWidget);
    expect(find.text('À travailler (2)'), findsOneWidget);
    expect(find.text('Travailler la notion la plus faible'), findsOneWidget);

    // No scrollbar rendered
    expect(find.byType(Scrollbar), findsNothing);

    // First dossier is expanded by default
    expect(find.text('Définition et axiomes'), findsOneWidget);

    // Filter "À travailler (2)" shows only Valeurs propres (< 80%)
    await tester.tap(find.text('À travailler (2)'));
    await tester.pumpAndSettle();

    expect(find.text('Valeurs propres'), findsOneWidget);
    expect(find.text('Espaces vectoriels'), findsNothing);

    // Tap weakest notion button
    await tester.tap(find.text('Travailler la notion la plus faible'));
    await tester.pumpAndSettle();
    expect(openedNotionId, 'uuid-n12');

    // Search by title
    await tester.tap(find.text('Toutes (12)'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.search_rounded));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Diagonal');
    await tester.pumpAndSettle();

    expect(find.text('Diagonalisation'), findsOneWidget);
    expect(find.text('Pivot de Gauss'), findsNothing);
  });
}
