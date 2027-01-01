import 'package:flutter_test/flutter_test.dart';

import 'package:mobile/features/feynman/screens/feynman_notion_screen.dart';
import 'package:mobile/main.dart';

void main() {
  testWidgets('KnowlyApp renders FeynmanNotionScreen smoke test',
      (WidgetTester tester) async {
    await tester.pumpWidget(const KnowlyApp());

    expect(find.byType(FeynmanNotionScreen), findsOneWidget);
    expect(find.text('Feynman IA'), findsOneWidget);
    expect(find.text('Valeurs propres'), findsOneWidget);
  });
}
