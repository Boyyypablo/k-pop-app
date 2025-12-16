import 'package:flutter/material.dart';

/// Paleta de cores K-Pop Fandom Dark Mode
/// Baseado no design system fornecido
class AppColors {
  // ============================================
  // BACKGROUNDS
  // ============================================
  static const Color primaryBackground = Color(0xFF180D21);
  static const Color secondaryBackground = Color(0xFF281738);
  static const Color tertiaryBackground = Color(0xFF332145);
  
  // Aliases para compatibilidade
  static const Color background = primaryBackground;
  static const Color surface = secondaryBackground;
  static const Color surfaceLight = tertiaryBackground;
  static const Color surfaceHighlight = Color(0xFF3D2952);
  
  // ============================================
  // ACCENTS
  // ============================================
  static const Color primaryAccent = Color(0xFFD91C80); // Magenta vibrante
  static const Color secondaryAccent = Color(0xFF8A2BE2); // Roxo elétrico
  
  // Aliases
  static const Color primary = primaryAccent;
  static const Color secondary = secondaryAccent;
  static const Color accent = Color(0xFFFF2D78);
  static const Color accentAlt = Color(0xFF64D2FF);
  
  // ============================================
  // STATUS COLORS
  // ============================================
  static const Color success = Color(0xFF28A745);
  static const Color warning = Color(0xFFFFC107);
  static const Color error = Color(0xFFFF453A);
  static const Color info = Color(0xFF64D2FF);
  
  // ============================================
  // TEXT COLORS
  // ============================================
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFB0B0B0);
  static const Color textTertiary = Color(0xFF808080);
  static const Color textMuted = textTertiary;
  static const Color textAccent = primaryAccent;
  
  // ============================================
  // OVERLAY
  // ============================================
  static const Color overlay = Color(0x80000000);
  
  // ============================================
  // RANKING COLORS
  // ============================================
  static const Color gold = Color(0xFFFFD700);
  static const Color silver = Color(0xFFC0C0C0);
  static const Color bronze = Color(0xFFCD7F32);
  
  // ============================================
  // GRADIENTS
  // ============================================
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFFD91C80), Color(0xFFFF4DA6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient backgroundGradient = LinearGradient(
    colors: [primaryBackground, Color(0xFF1E1030), primaryBackground],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
  
  static const LinearGradient accentGradient = LinearGradient(
    colors: [primaryAccent, secondaryAccent],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient cardGradient = LinearGradient(
    colors: [secondaryBackground, Color(0xFF2D1E40)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  // ============================================
  // GROUP COLORS (Lightstick colors)
  // ============================================
  static const Map<String, Color> groupColors = {
    'BTS': Color(0xFF9933FF),
    'BLACKPINK': Color(0xFFFF1493),
    'TWICE': Color(0xFFFF6B81),
    'EXO': Color(0xFFC0C0C0),
    'NCT': Color(0xFF00FF7F),
    'SEVENTEEN': Color(0xFFFFB6C1),
    'Stray Kids': Color(0xFFFF0000),
    'ITZY': Color(0xFFFF69B4),
    'aespa': Color(0xFF7B68EE),
    'NewJeans': Color(0xFF87CEEB),
    'LE SSERAFIM': Color(0xFF4169E1),
    'IVE': Color(0xFFFF1493),
  };
  
  // ============================================
  // SHADOWS
  // ============================================
  static List<BoxShadow> get primaryShadow => [
    BoxShadow(
      color: primaryAccent.withValues(alpha: 0.4),
      blurRadius: 15,
      spreadRadius: 0,
      offset: const Offset(0, 4),
    ),
  ];
  
  static List<BoxShadow> get cardShadow => [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.2),
      blurRadius: 5,
      offset: const Offset(0, 2),
    ),
  ];
  
  static List<BoxShadow> get elevatedShadow => [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.3),
      blurRadius: 10,
      offset: const Offset(0, 4),
    ),
  ];
}
