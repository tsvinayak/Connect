import 'package:flutter/material.dart';

class AppTheme {
  static const Color primary = Color(0xFF12665B);
  static const Color primaryAccent = Color(0xFF0D8979);
  static const Color background = Color(0xFFF4F7F6);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceMuted = Color(0xFFF7F9F8);

  static const Color textPrimary = Color(0xFF243C39);
  static const Color textMuted = Color(0xFF7A8C84);
  static const Color border = Color(0xFFE0E8E2);
  static const Color divider = Color(0xFFEEF1ED);

  // Tag & Alert Colors
  static const Color tagGoldBg = Color(0xFFFAF2DE);
  static const Color tagGoldText = Color(0xFFA3893D);
  static const Color tagRedBg = Color(0xFFFBECE6);
  static const Color tagRedText = Color(0xFFB76C4E);
  static const Color tagGreenBg = Color(0xFFEDF5EF);
  static const Color tagGreenText = Color(0xFF39785C);
  static const Color tagGrayBg = Color(0xFFF0F2EF);
  static const Color tagGrayText = Color(0xFF7C8780);

  // Avatar pastel backgrounds
  static const List<Color> avatarColors = [
    Color(0xFFE8F0E9), // Greenish
    Color(0xFFF2EDE1), // Sand
    Color(0xFFE9EDF6), // Blueish
  ];
  static const List<Color> avatarTextColors = [
    Color(0xFF456A54),
    Color(0xFF917B40),
    Color(0xFF687CA0),
  ];

  static ThemeData get themeData {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: background,
      primaryColor: primary,
      colorScheme: ColorScheme.light(
        primary: primary,
        secondary: primaryAccent,
        surface: surface,
        onPrimary: Colors.white,
        onSurface: textPrimary,
      ),
      fontFamily: 'Roboto',
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: textPrimary,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: border, width: 1),
        ),
      ),
    );
  }
}
