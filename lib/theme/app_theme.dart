import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Central visual tokens for the marketplace.
class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double section = 28;
}

class AppRadius {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double pill = 999;
}

class AppResponsive {
  const AppResponsive._();

  static double pagePadding(BuildContext context) {
    return MediaQuery.of(context).size.width < 360 ? 12 : 16;
  }

  static double cardWidth(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width < 360) return 156;
    if (width >= 700) return 210;
    return 176;
  }

  static double cardHeight(BuildContext context) {
    return MediaQuery.of(context).size.width < 360 ? 218 : 230;
  }

  static const double maxContentWidth = 720;
}

/// Light and dark Material 3 themes with consistent component defaults.
class AppTheme {
  const AppTheme._();

  static final ThemeData light = _buildTheme(Brightness.light);
  static final ThemeData dark = _buildTheme(Brightness.dark);

  static ThemeData _buildTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final surface = isDark ? AppColors.darkSurfaceColor : AppColors.surfaceColor;
    final background =
        isDark ? AppColors.darkBackgroundColor : AppColors.backgroundColor;
    final onSurface = isDark ? AppColors.darkTitleColor : AppColors.titleColor;
    final onSurfaceVariant =
        isDark ? AppColors.darkSubtitleColor : AppColors.subtitleColor;
    final primary = isDark ? const Color(0xFF5EEAD4) : AppColors.primaryColor;
    final onPrimary = isDark ? const Color(0xFF042F2E) : Colors.white;

    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.primaryColor,
      brightness: brightness,
    ).copyWith(
      primary: primary,
      onPrimary: onPrimary,
      secondary: isDark ? const Color(0xFFFBBF24) : AppColors.accentColor,
      onSecondary: isDark ? const Color(0xFF451A03) : Colors.black,
      surface: surface,
      onSurface: onSurface,
      onSurfaceVariant: onSurfaceVariant,
      surfaceContainer: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
      surfaceContainerHighest:
          isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
    );

    final base = ThemeData(useMaterial3: true, brightness: brightness);
    final textTheme = base.textTheme.apply(
      bodyColor: onSurface,
      displayColor: onSurface,
    );

    return base.copyWith(
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: surface,
        foregroundColor: onSurface,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: onSurface,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: 14,
        ),
        hintStyle: TextStyle(color: onSurfaceVariant, fontSize: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: scheme.primary),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: surface,
        selectedItemColor: scheme.primary,
        unselectedItemColor: onSurfaceVariant,
        elevation: 0,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: scheme.primary),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      iconTheme: IconThemeData(color: onSurfaceVariant),
    );
  }
}
