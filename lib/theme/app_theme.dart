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

  // Recruiter Dashboard Semantic Status Colors
  static const Color statusHotLead = Color(0xFF2E7D32);
  static const Color statusHotLeadBg = Color(0xFFE8F5E9);
  static const Color statusFollowUp = Color(0xFFE65100);
  static const Color statusFollowUpBg = Color(0xFFFFF3E0);
  static const Color statusNew = Color(0xFF1565C0);
  static const Color statusNewBg = Color(0xFFE3F2FD);
  static const Color statusWarm = Color(0xFF8D6E63);
  static const Color statusWarmBg = Color(0xFFEFEBE9);
  static const Color statusDnc = Color(0xFFC62828);
  static const Color statusDncBg = Color(0xFFFFEBEE);
  static const Color statusUnclaimed = Color(0xFF6A1B9A);
  static const Color statusUnclaimedBg = Color(0xFFF3E5F5);

  // AI Match Score Colors
  static const Color matchHighText = Color(0xFF1B5E20);
  static const Color matchHighBg = Color(0xFFE8F5E9);
  static const Color matchMedText = Color(0xFFE65100);
  static const Color matchMedBg = Color(0xFFFFF3E0);
  static const Color matchLowText = Color(0xFF616161);
  static const Color matchLowBg = Color(0xFFEEEEEE);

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
