import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Central theme controller supporting dynamic Dark Mode & Light Mode
class AppThemeController extends ChangeNotifier {
  static final AppThemeController instance = AppThemeController._internal();

  AppThemeController._internal() {
    _loadPreference();
  }

  ThemeMode _themeMode = ThemeMode.dark;

  ThemeMode get themeMode => _themeMode;
  bool get isDark => _themeMode == ThemeMode.dark;

  Future<void> _loadPreference() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final isDarkMode = prefs.getBool('is_dark_mode') ?? true;
      _themeMode = isDarkMode ? ThemeMode.dark : ThemeMode.light;
      notifyListeners();
    } catch (_) {}
  }

  Future<void> toggleTheme() async {
    _themeMode = isDark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('is_dark_mode', isDark);
    } catch (_) {}
  }

  Future<void> setTheme(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('is_dark_mode', isDark);
    } catch (_) {}
  }
}

class AppColors {
  static bool get isDark => AppThemeController.instance.isDark;

  // Adaptive Surfaces
  static Color get darkCanvas => isDark ? const Color(0xFF090A15) : const Color(0xFFF1F5F9);
  static Color get darkBg => isDark ? const Color(0xFF0C0E1B) : const Color(0xFFF8FAFC);
  static Color get background => darkBg;
  static Color get cardBg => isDark ? const Color(0xFF16172E) : Colors.white;
  static Color get cardBgElevated => isDark ? const Color(0xFF1E203E) : const Color(0xFFF1F5F9);
  static Color get darkSurface => isDark ? const Color(0xFF121326) : const Color(0xFFF8FAFC);
  static Color get cardBorder => isDark ? const Color(0xFF282A4E) : const Color(0xFFE2E8F0);
  static Color get cardBorderHighlight => isDark ? const Color(0xFF8B5CF6) : const Color(0xFF7C3AED);

  // Light Mode Surfaces
  static const Color lightBg = Color(0xFFF8FAFC);
  static const Color lightCanvas = Color(0xFFF1F5F9);
  static const Color lightCardBg = Colors.white;
  static const Color lightCardBgElevated = Color(0xFFF1F5F9);
  static const Color lightSurface = Colors.white;
  static const Color lightCardBorder = Color(0xFFCBD5E1);

  // Adaptive Colors (Convenience aliases)
  static Color get adaptiveBg => darkBg;
  static Color get adaptiveCardBg => cardBg;
  static Color get adaptiveCardBgElevated => cardBgElevated;
  static Color get adaptiveSurface => darkSurface;
  static Color get adaptiveBorder => cardBorder;
  static Color get adaptiveTextPrimary => textPrimary;
  static Color get adaptiveTextSecondary => textSecondary;

  // Neon & Stadium Accents (Consistent vibrancy across modes)
  static const Color neonPurple = Color(0xFFA855F7);
  static const Color neonViolet = Color(0xFF7C3AED);
  static const Color neonMagenta = Color(0xFFD946EF);
  static const Color neonCyan = Color(0xFF06B6D4);
  static const Color neonGreen = Color(0xFF10B981);

  // Pitch & Turf Green
  static const Color turfGreen = Color(0xFF10B981);
  static const Color turfGreenDark = Color(0xFF059669);
  static const Color turfGreenDeep = Color(0xFF065F46);
  static const Color turfGreenLight = Color(0xFF34D399);
  static const Color turfGreenPale = Color(0xFF064E3B);
  static const Color turfGreenBorder = Color(0xFF059669);
  static const Color turfStripeLight = Color(0xFF0F2F1D);
  static const Color turfStripeDark = Color(0xFF091F13);

  // Electric & Team Accents
  static const Color teamAOrange = Color(0xFFF97316);
  static const Color teamAOrangeEnd = Color(0xFFFB923C);
  static const Color teamBBlue = Color(0xFF2563EB);
  static const Color teamBBlueEnd = Color(0xFF60A5FA);

  static const Color coralRed = Color(0xFFFF5252);
  static const Color coralRedDark = Color(0xFFE11D48);

  static const Color electricGold = Color(0xFFF59E0B);
  static const Color sunGold = Color(0xFFFBBF24);
  static const Color sunGoldPale = Color(0xFF451A03);
  static const Color coinGold = Color(0xFFFBBF24);

  static const Color purpleAccent = Color(0xFF8B5CF6);
  static const Color purplePale = Color(0xFF2E1065);

  static const Color wicketRed = Color(0xFFDC2626);
  static const Color wicketRedPale = Color(0xFF450A0A);

  // Text Colors (Dynamic based on Theme)
  static Color get textPrimary => isDark ? Colors.white : const Color(0xFF0F172A);
  static Color get textSecondary => isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569);
  static Color get textMuted => isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8);
  static const Color textLight = Colors.white;
  static const Color textGold = Color(0xFFFBBF24);
  static const Color textPitch = Color(0xFF34D399);

  // Ball Outcome Bubble Colors (Glowing Dark Neon / Crisp Day)
  static Color get dotBg => isDark ? const Color(0xFF1E203E) : const Color(0xFFE2E8F0);
  static Color get dotText => isDark ? const Color(0xFF94A3B8) : const Color(0xFF475569);

  static const Color runSingleBg = Color(0xFF064E3B);
  static const Color runSingleText = Color(0xFF34D399);
  static const Color runSingleBorder = Color(0xFF10B981);

  static const Color runFourBg = Color(0xFF0C4A6E);
  static const Color runFourText = Color(0xFF38BDF8);
  static const Color runFourBorder = Color(0xFF0284C7);

  static const Color runSixBg = Color(0xFF3B0764);
  static const Color runSixText = Color(0xFFE879F9);
  static const Color runSixBorder = Color(0xFFA855F7);

  static const Color wicketBg = Color(0xFF450A0A);
  static const Color wicketText = Color(0xFFF87171);
  static const Color wicketBorder = Color(0xFFDC2626);

  static const Color extraBg = Color(0xFF431407);
  static const Color extraText = Color(0xFFFB923C);
  static const Color extraBorder = Color(0xFFEA580C);

  // Gradients
  static const LinearGradient teamAGradient = LinearGradient(
    colors: [Color(0xFFF97316), Color(0xFFFB923C)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient teamBGradient = LinearGradient(
    colors: [Color(0xFF2563EB), Color(0xFF60A5FA)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Primary Action Pill Gradient (Signature Gradient)
  static const LinearGradient neonPillGradient = LinearGradient(
    colors: [Color(0xFF7C3AED), Color(0xFFC026D3)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const LinearGradient startButtonGradient = LinearGradient(
    colors: [Color(0xFF7C3AED), Color(0xFFC026D3)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static LinearGradient get turfHeaderGradient => isDark
      ? const LinearGradient(
          colors: [Color(0xFF0C0E1B), Color(0xFF16172E)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        )
      : const LinearGradient(
          colors: [Color(0xFFFFFFFF), Color(0xFFF1F5F9)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        );

  static const LinearGradient fourGradient = LinearGradient(
    colors: [Color(0xFF0284C7), Color(0xFF06B6D4)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient sixGradient = LinearGradient(
    colors: [Color(0xFF9333EA), Color(0xFFD946EF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient oneTipGradient = LinearGradient(
    colors: [Color(0xFFEA580C), Color(0xFFF97316)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient wicketGradient = LinearGradient(
    colors: [Color(0xFFDC2626), Color(0xFFB91C1C)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient goldCoinGradient = LinearGradient(
    colors: [Color(0xFFFFE082), Color(0xFFF59E0B), Color(0xFFB45309)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient goldTrophyGradient = LinearGradient(
    colors: [Color(0xFFFEF08A), Color(0xFFFDE047), Color(0xFFEAB308)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
