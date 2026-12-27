import 'package:material_ui/material_ui.dart';

/// Central colour tokens matching the FamilyShield senior-first M3 spec.
/// Hard rule: NEVER use green "safe" styling on scan results.
abstract final class AppColors {
  static const Color primaryNavy = Color(0xFF0B2545);
  static const Color primaryNavyMid = Color(0xFF133968);
  static const Color primaryNavyLight = Color(0xFF1A4880);
  static const Color navyTint = Color(0xFFE8EEF6);
  static const Color navPill = Color(0xFFE3EBF5);

  static const Color background = Color(0xFFF4F6FA);
  static const Color backgroundLight = Color(0xFFF8FAFC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color hairline = Color(0x100B2545);
  static const Color outline = Color(0xFFCBD5E1);

  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF475569);
  static const Color textMuted = Color(0xFF64748B);

  static const Color riskHigh = Color(0xFFB3261E);
  static const Color riskHighDark = Color(0xFF7F1D1D);
  static const Color riskHighContainer = Color(0xFFFCE8E6);
  static const Color riskHighContainerLight = Color(0xFFFFF5F4);

  static const Color riskSuspicious = Color(0xFFB45309);
  static const Color riskSuspiciousDark = Color(0xFF78350F);
  static const Color riskSuspiciousContainer = Color(0xFFFEF3C7);
  static const Color riskSuspiciousContainerLight = Color(0xFFFFFBEB);

  static const Color riskNeutral = Color(0xFF475569);
  static const Color riskNeutralDark = Color(0xFF1E293B);
  static const Color riskNeutralContainer = Color(0xFFE2E8F0);
  static const Color riskNeutralContainerLight = Color(0xFFF1F5F9);
}

/// Shared spacing constants.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
}

/// Shared border radii for calm expressive Material 3 geometry.
abstract final class AppRadii {
  static const double card = 24;
  static const double hero = 28;
  static const double iconWell = 16;
  static const double pill = 999;
}
