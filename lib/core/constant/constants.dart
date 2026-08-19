import 'package:flutter/material.dart';

class AppColors {
  static const Color scaffoldBg = Color(0xFF0D1117);
  static const Color cardBg = Color(0xFF161B22);
  static const Color cardBgLight = Color(0xFF1C2333);
  static const Color surfaceBorder = Color(0xFF30363D);

  static const Color textPrimary = Color(0xFFF0F6FC);
  static const Color textSecondary = Color(0xFF8B949E);
  static const Color textMuted = Color(0xFF6E7681);

  static const Color accentBlue = Color(0xFF58A6FF);
  static const Color accentGreen = Color(0xFF3FB950);
  static const Color accentOrange = Color(0xFFD29922);
  static const Color accentRed = Color(0xFFF85149);
  static const Color accentPurple = Color(0xFFBC8CFF);

  static const Color priorityHigh = Color(0xFFF85149);
  static const Color priorityMedium = Color(0xFFD29922);
  static const Color priorityLow = Color(0xFF3FB950);

  static const Color completed = Color(0xFF3FB950);
  static const Color pending = Color(0xFFD29922);
  static const Color overdue = Color(0xFFF85149);
  static const Color synced = Color(0xFF3FB950);
  static const Color unsynced = Color(0xFFD29922);
  static const Color offline = Color(0xFF8B949E);

  static Color getPriorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'high':
        return priorityHigh;
      case 'medium':
        return priorityMedium;
      case 'low':
        return priorityLow;
      default:
        return priorityMedium;
    }
  }
}

class AppSpacing {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;
}

class AppRadius {
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 20.0;
}
