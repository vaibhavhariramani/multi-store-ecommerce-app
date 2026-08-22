import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../models/storefront/storefront_config.dart';
import '../../../../themes/app_theme.dart';

/// Converts a merchant's `StorefrontTheme` into a real `ThemeData`, with a
/// safe per-field fallback to this app's own brand defaults for anything
/// missing or malformed - a broken/incomplete config must never crash the
/// storefront (see task requirement: theme safety).
class StoreThemeBuilder {
  static ThemeData build(StorefrontTheme theme, {required Brightness brightness}) {
    final bool isDark = brightness == Brightness.dark;
    final Color primary = _parseColor(theme.primaryColor) ?? AppTheme.brandSeed;
    final Color secondary = _parseColor(theme.secondaryColor) ?? AppTheme.amber;
    final Color accent = _parseColor(theme.accentColor) ?? AppTheme.brandSeed;
    final Color background = _parseColor(theme.backgroundColor) ??
        (isDark ? DarkColors.background : LightColors.background);
    final Color surface = isDark ? DarkColors.surface : LightColors.surface;
    final Color textColor = _parseColor(theme.textColor) ??
        (isDark ? DarkColors.heading : LightColors.primary_color);
    final double radius = theme.borderRadius.clamp(0, 32).toDouble();

    final ColorScheme colorScheme = ColorScheme.fromSeed(
      seedColor: primary,
      brightness: brightness,
    ).copyWith(
      primary: primary,
      secondary: secondary,
      tertiary: accent,
      surface: surface,
    );

    final TextTheme textTheme = _buildTextTheme(theme.fontFamily, textColor);

    final BorderRadius buttonRadius = theme.buttonStyle == predefinedButtonStyles[2] // square
        ? BorderRadius.circular(4)
        : theme.buttonStyle == predefinedButtonStyles[1] // pill
            ? BorderRadius.circular(999)
            : BorderRadius.circular(radius);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      primaryColor: primary,
      scaffoldBackgroundColor: background,
      canvasColor: background,
      cardColor: surface,
      dividerColor: isDark ? DarkColors.border : LightColors.border,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: textColor),
        titleTextStyle: textTheme.headlineSmall,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: buttonRadius),
        ),
      ),
      cardTheme: CardTheme(
        color: surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
          side: BorderSide(color: isDark ? DarkColors.border : LightColors.border),
        ),
      ),
    );
  }

  static Color? _parseColor(String hex) {
    try {
      String cleaned = hex.trim().replaceFirst('#', '');
      if (cleaned.length == 6) cleaned = 'FF$cleaned';
      if (cleaned.length != 8) return null;
      return Color(int.parse(cleaned, radix: 16));
    } catch (_) {
      return null;
    }
  }

  static TextTheme _buildTextTheme(String fontFamily, Color textColor) {
    final TextTheme base = TextTheme(
      displaySmall: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
      headlineSmall: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
      titleMedium: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      titleSmall: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
      bodyLarge: const TextStyle(fontSize: 16, fontWeight: FontWeight.w400),
      bodyMedium: const TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
      bodySmall: const TextStyle(fontSize: 12, fontWeight: FontWeight.w400),
      labelLarge: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      labelSmall: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
    ).apply(bodyColor: textColor, displayColor: textColor);

    if (fontFamily.isEmpty || fontFamily == predefinedFontFamilies.first /* System Default */) {
      return base;
    }
    try {
      return GoogleFonts.getTextTheme(fontFamily, base);
    } catch (_) {
      return base;
    }
  }
}
