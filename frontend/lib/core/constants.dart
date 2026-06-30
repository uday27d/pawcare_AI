import 'package:flutter/material.dart';

// ─── Dark Color Palette ───────────────────────────────────────
class AppColors {
  // Backgrounds
  static const Color bg = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color card = Color(0xFFF0F7F0);
  static const Color cardHover = Color(0xFFE8F5E9);

  // Brand
  static const Color primary = Color(0xFF4CBB17);      // Warm orange
  static const Color primaryDark = Color(0xFF008000);
  static const Color secondary = Color(0xFF708238);    // Purpleaccent
  static const Color accent = Color(0xFF90EE90);       // Teal

  // Risk levels
  static const Color riskLow = Color(0xFF27AE60);
  static const Color riskModerate = Color(0xFFF39C12);
  static const Color riskHigh = Color(0xFFE67E22);
  static const Color riskCritical = Color(0xFFE74C3C);

  // Text
  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF4A4A4A);
  static const Color textHint = Color(0xFF5A5A3A);

  // Misc
  static const Color divider = Color(0xFFEEEEEE);
  static const Color border = Color(0xFF708238);
  static const Color dogGold = Color(0xFFD97706);
  static const Color catPurple = Color(0xFF90EE90);
}

// ─── Theme ───────────────────────────────────────────────────
class AppTheme {
  static ThemeData get dark => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.bg,
        colorScheme: const ColorScheme.dark(
          primary: AppColors.primary,
          secondary: AppColors.secondary,
          surface: AppColors.surface,
          onPrimary: Colors.white,
          onSurface: AppColors.textPrimary,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.bg,
          foregroundColor: AppColors.textPrimary,
          elevation: 0,
          centerTitle: true,
          iconTheme: IconThemeData(color: AppColors.textPrimary),
          titleTextStyle: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        cardTheme: CardThemeData(
          color: AppColors.card,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: AppColors.border, width: 1),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            elevation: 0,
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.surface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: AppColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: AppColors.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: AppColors.primary, width: 2),
          ),
          hintStyle: TextStyle(color: AppColors.textHint),
          labelStyle: TextStyle(color: AppColors.textSecondary),
        ),
        dividerColor: AppColors.divider,
        iconTheme: IconThemeData(color: AppColors.textSecondary),
        textTheme: const TextTheme(
          displayLarge: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold),
          titleLarge: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600),
          titleMedium: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w500),
          bodyLarge: TextStyle(color: AppColors.textPrimary),
          bodyMedium: TextStyle(color: AppColors.textSecondary),
          labelSmall: TextStyle(color: AppColors.textHint),
        ),
      );
}

// ─── Constants ───────────────────────────────────────────────
class AppConstants {
  static const String baseUrl = 'http://localhost:3000/api'; // Android emulator → localhost
  // For physical device, use your PC's local IP: 'http://192.168.x.x:3000/api'
  static const String appName = 'PawCare AI';
  static const String tagline = 'Intelligent Pet Health Monitoring';
}

// ─── Risk helpers ─────────────────────────────────────────────
Color riskColor(String level) {
  switch (level.toLowerCase()) {
    case 'critical': return AppColors.riskCritical;
    case 'high': return AppColors.riskHigh;
    case 'moderate': return AppColors.riskModerate;
    default: return AppColors.riskLow;
  }
}

IconData riskIcon(String level) {
  switch (level.toLowerCase()) {
    case 'critical': return Icons.emergency_rounded;
    case 'high': return Icons.warning_amber_rounded;
    case 'moderate': return Icons.info_outline_rounded;
    default: return Icons.check_circle_outline_rounded;
  }
}

String speciesEmoji(String species) => species == 'cat' ? '🐱' : '🐶';
Color speciesColor(String species) => species == 'cat' ? AppColors.catPurple : AppColors.dogGold;
