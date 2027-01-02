import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/features/matieres/models/matiere_detail_state.dart';
import 'package:mobile/features/matieres/screens/matiere_detail_screen.dart';

void main() {
  test(
    'DossierIllustration resolves category assets with default fallback',
    () {
      expect(
        DossierIllustration.assetFor('Espaces vectoriels'),
        'assets/illustrations/dossier-espaces-vectoriels.svg',
      );
      expect(
        DossierIllustration.assetFor('Applications linéaires'),
        'assets/illustrations/dossier-applications-lineaires.svg',
      );
      expect(
        DossierIllustration.assetFor('Matrices'),
        'assets/illustrations/dossier-matrices.svg',
      );
      expect(
        DossierIllustration.assetFor('Valeurs propres'),
        'assets/illustrations/dossier-valeurs-propres.svg',
      );
      expect(
        DossierIllustration.assetFor('Catégorie inconnue'),
        'assets/illustrations/tableau.svg',
      );
    },
  );

  testWidgets(
    'MatiereDetailScreen renders coral UI, illustrations, add notion form, and has no scrollbar',
    (WidgetTester tester) async {
      String? openedNotionId;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: MatiereDetailScreen(onOpenNotion: (id) => openedNotionId = id),
        ),
      );

      // Header, coral hero card, filter bar, and action dock
      expect(find.text('Algèbre linéaire'), findsOneWidget);
      expect(find.text('🔥 6 jours de suite'), findsOneWidget);
      expect(find.text('Tu y es presque !'), findsOneWidget);
      expect(find.text('85%'), findsOneWidget);
      expect(find.text('2 notions à travailler'), findsOneWidget);
      expect(find.text('Toutes (12)'), findsOneWidget);
      expect(find.text('À travailler (2)'), findsOneWidget);
      expect(find.text('Travailler la plus faible'), findsOneWidget);
      expect(find.byType(Scrollbar), findsNothing);

      // Open Add Notion form via '+' button in bottom dock
      await tester.tap(find.byIcon(Icons.add_rounded).last);
      await tester.pumpAndSettle();

      expect(find.text('Nouvelle notion'), findsOneWidget);
      await tester.enterText(find.byType(TextField).first, 'Espace quotient');
      await tester.tap(find.text('Ajouter la notion'));
      await tester.pumpAndSettle();

      expect(find.text('Toutes (13)'), findsOneWidget);
      expect(find.text('Espace quotient'), findsOneWidget);

      // Filter "À travailler"
      await tester.tap(find.text('À travailler (3)'));
      await tester.pumpAndSettle();
      expect(find.text('Valeurs propres'), findsOneWidget);

      // Tap weakest notion button
      await tester.tap(find.text('Travailler la plus faible'));
      await tester.pumpAndSettle();
      expect(openedNotionId, 'uuid-n12');
    },
  );
}
