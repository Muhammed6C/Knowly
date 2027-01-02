import 'package:material_ui/material_ui.dart';

import 'core/theme/app_theme.dart';
import 'features/matieres/screens/matiere_detail_screen.dart';

void main() {
  runApp(const KnowlyApp());
}

class KnowlyApp extends StatelessWidget {
  const KnowlyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Knowly',
      theme: AppTheme.light,
      debugShowCheckedModeBanner: false,
      home: const MatiereDetailScreen(),
    );
  }
}
