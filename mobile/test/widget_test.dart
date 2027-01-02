import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mobile/features/feynman/screens/feynman_notion_screen.dart';
import 'package:mobile/features/matieres/screens/matiere_detail_screen.dart';
import 'package:mobile/main.dart';

void main() {
  testWidgets('KnowlyApp navigates from MatiereDetailScreen to FeynmanNotionScreen and back',
      (WidgetTester tester) async {
    await tester.pumpWidget(const KnowlyApp());

    expect(find.byType(MatiereDetailScreen), findsOneWidget);
    expect(find.text('Algèbre linéaire'), findsOneWidget);

    // Tap a notion to navigate to FeynmanNotionScreen
    await tester.tap(find.text('Définition et axiomes'));
    await tester.pumpAndSettle();

    expect(find.byType(FeynmanNotionScreen), findsOneWidget);
    expect(find.text('Feynman IA'), findsOneWidget);

    // Tap back button in NotionHeader to return to MatiereDetailScreen
    await tester.tap(find.byIcon(Icons.chevron_left_rounded));
    await tester.pumpAndSettle();

    expect(find.byType(MatiereDetailScreen), findsOneWidget);
    expect(find.byType(FeynmanNotionScreen), findsNothing);
    expect(find.text('Définition et axiomes'), findsOneWidget);
  });
}
