import 'package:material_ui/material_ui.dart';

class KnowlyColors {
  KnowlyColors._();

  static const Color background = Color(0xFFF1FBFF);
  static const Color card = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF124F70);
  static const Color textSecondary = Color(0xFF5A8099);
  static const Color action = Color(0xFF22A9D8);
  static const Color softBlue = Color(0xFFDDF5FF);
  static const Color aiCard = Color(0xFFBDF4E4);
  static const Color warningDot = Color(0xFFFFD978);
}

class AppTheme {
  AppTheme._();

  static ThemeData get light => ThemeData(
        useMaterial3: true,
        fontFamily: 'Nunito',
        scaffoldBackgroundColor: KnowlyColors.background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: KnowlyColors.action,
          surface: KnowlyColors.card,
        ),
        textTheme: const TextTheme(
          titleLarge: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: KnowlyColors.textPrimary,
          ),
          titleMedium: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: KnowlyColors.textPrimary,
          ),
          bodyMedium: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: KnowlyColors.textPrimary,
          ),
          bodySmall: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: KnowlyColors.textSecondary,
          ),
        ),
      );
}
