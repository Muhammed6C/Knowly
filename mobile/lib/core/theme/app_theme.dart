import 'package:material_ui/material_ui.dart';

class KnowlyColors {
  KnowlyColors._();

  static const Color background = Color(0xFFF1FBFF);
  static const Color card = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF124F70);
  static const Color textSecondary = Color(0xFF5A8099);
  static const Color action = Color(0xFF22A9D8);
  static const Color actionPressed = Color(0xFF1B98C4);
  static const Color skyAccent = Color(0xFF83D8F7);
  static const Color softBlue = Color(0xFFDDF5FF);
  static const Color aiCard = Color(0xFFBDF4E4);
  static const Color aiCardBorder = Color(0xFF9FEAD4);
  static const Color warningDot = Color(0xFFFFD978);
}

class KnowlyShadows {
  KnowlyShadows._();

  static const List<BoxShadow> card = [
    BoxShadow(
      color: Color(0x12124F70),
      blurRadius: 28,
      spreadRadius: -6,
      offset: Offset(0, 10),
    ),
    BoxShadow(
      color: Color(0x0D22A9D8),
      blurRadius: 8,
      spreadRadius: -2,
      offset: Offset(0, 2),
    ),
  ];

  static const List<BoxShadow> fab = [
    BoxShadow(
      color: Color(0x7322A9D8),
      blurRadius: 22,
      spreadRadius: -4,
      offset: Offset(0, 10),
    ),
    BoxShadow(
      color: Color(0x1F124F70),
      blurRadius: 6,
      offset: Offset(0, 2),
    ),
  ];

  static const List<BoxShadow> dock = [
    BoxShadow(
      color: Color(0x24124F70),
      blurRadius: 32,
      spreadRadius: -6,
      offset: Offset(0, 14),
    ),
    BoxShadow(
      color: Color(0x1422A9D8),
      blurRadius: 12,
      spreadRadius: -2,
      offset: Offset(0, 4),
    ),
  ];
}

class KnowlyFonts {
  KnowlyFonts._();

  static const String primary = 'Inter';
  static const String flashcard = 'JetBrainsMono';
}

class AppTheme {
  AppTheme._();

  static ThemeData get light => ThemeData(
        useMaterial3: true,
        fontFamily: KnowlyFonts.primary,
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
