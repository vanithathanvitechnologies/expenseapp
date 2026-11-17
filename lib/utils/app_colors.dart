import 'package:flutter/material.dart';

class AppColors {
  // Brand Colors matching screenshot (Lilac, Royal Purple, Neon Green)
  static const Color primary = Color(0xFF6C5CE7); // Royal Purple
  static const Color primaryDark = Color(0xFF5849D6);
  static const Color primaryLight = Color(0xFF8C7CFF);
  static const Color accent = Color(0xFF22C55E); // Bright Neon/Emerald Green from screenshot
  static const Color secondary = Color(0xFF06B6D4); // Cyan
  static const Color voicePink = Color(0xFFEC4899);

  // Background & Surfaces (Soft Lilac / Lavender & Crisp White)
  static const Color background = Color(0xFFF6F5FD); // Very soft lilac-tinted white
  static const Color backgroundTop = Color(0xFFEDE8FE); // Header lilac tint
  static const Color surface = Color(0xFFFFFFFF); // Pure white card
  static const Color surfaceMuted = Color(0xFFF3F0FC); // Soft lavender container
  static const Color cardColor = Color(0xFFFFFFFF);
  static const Color cardBorder = Color(0xFFECE7FA);

  // Status Colors
  static const Color success = Color(0xFF16A34A);
  static const Color warning = Color(0xFFF59E0B);
  static const Color danger = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);

  // Text Colors (High contrast, refined typography)
  static const Color textPrimary = Color(0xFF1E1B4B); // Deep midnight violet
  static const Color textSecondary = Color(0xFF6B7280); // Cool gray
  static const Color textMuted = Color(0xFF9CA3AF); // Light gray
  static const Color darkButton = Color(0xFF1E1B4B); // Dark floating button from screenshot

  // Gradients matching screenshot
  static const LinearGradient pageBackgroundGradient = LinearGradient(
    colors: [
      Color(0xFFE4DBFF), // Soft lilac mist at top
      Color(0xFFF2EDFF),
      Color(0xFFF8F7FD),
      Color(0xFFFFFFFF), // Crisp clean bottom
    ],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF6C5CE7), Color(0xFF8B5CF6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient heroCardGradient = LinearGradient(
    colors: [Color(0xFF7C3AED), Color(0xFF6C5CE7)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient voiceGradient = LinearGradient(
    colors: [Color(0xFFEC4899), Color(0xFF8B5CF6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
