import 'package:familyshield/app/theme/app_colors.dart';
import 'package:familyshield/core/config/app_config.dart';
import 'package:material_ui/material_ui.dart';

/// Builds the calm, high-contrast Material 3 theme (no blur / Liquid Glass).
abstract final class AppTheme {
  static ThemeData light() {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.primaryNavy,
      onPrimary: Colors.white,
      primaryContainer: AppColors.navyTint,
      onPrimaryContainer: AppColors.primaryNavy,
      secondary: AppColors.riskNeutral,
      onSecondary: Colors.white,
      secondaryContainer: AppColors.riskNeutralContainer,
      onSecondaryContainer: AppColors.riskNeutralDark,
      error: AppColors.riskHigh,
      onError: Colors.white,
      errorContainer: AppColors.riskHighContainer,
      onErrorContainer: AppColors.riskHighDark,
      surface: AppColors.surface,
      onSurface: AppColors.textPrimary,
      onSurfaceVariant: AppColors.textSecondary,
      outline: AppColors.outline,
      outlineVariant: Color(0xFFE2E8F0),
    );

    const textTheme = TextTheme(
      displaySmall: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w800,
        height: 1.22,
        letterSpacing: -0.4,
        color: AppColors.primaryNavy,
      ),
      headlineMedium: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        height: 1.26,
        letterSpacing: -0.2,
        color: AppColors.primaryNavy,
      ),
      titleLarge: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        height: 1.3,
        color: AppColors.textPrimary,
      ),
      titleMedium: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        height: 1.35,
        color: AppColors.textPrimary,
      ),
      bodyLarge: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: AppColors.textPrimary,
      ),
      bodyMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.48,
        color: AppColors.textSecondary,
      ),
      labelLarge: TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w700,
        height: 1.2,
      ),
      labelMedium: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        height: 1.2,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.background,
      fontFamily: 'NotoSans',
      fontFamilyFallback: const ['NotoSansDevanagari'],
      textTheme: textTheme,
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(AppConfig.minPrimaryButtonHeight),
          shape: const StadiumBorder(),
          textStyle: const TextStyle(
            fontFamily: 'NotoSans',
            fontFamilyFallback: ['NotoSansDevanagari'],
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(AppConfig.minPrimaryButtonHeight),
          side: const BorderSide(color: AppColors.outline, width: 1.5),
          shape: const StadiumBorder(),
          foregroundColor: AppColors.primaryNavy,
          textStyle: const TextStyle(
            fontFamily: 'NotoSans',
            fontFamilyFallback: ['NotoSansDevanagari'],
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.card),
          side: const BorderSide(color: AppColors.hairline),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.surface,
        indicatorColor: AppColors.navPill,
        elevation: 2,
        height: 76,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: 'NotoSans',
            fontFamilyFallback: const ['NotoSansDevanagari'],
            fontSize: 13,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            color: selected ? AppColors.primaryNavy : AppColors.textMuted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 24,
            color: selected ? AppColors.primaryNavy : AppColors.textMuted,
          );
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.background,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppColors.primaryNavy, width: 2),
        ),
      ),
    );
  }
}
