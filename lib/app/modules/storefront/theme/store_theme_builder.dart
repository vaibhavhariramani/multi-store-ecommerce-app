import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../models/storefront/storefront_config.dart';
import '../../../../themes/app_theme.dart';

/// Converts a merchant's `StorefrontTheme` into a real `ThemeData`.
///
/// A merchant configures exactly ONE palette (`StorefrontTheme` has no
/// separate light/dark variants), so this deliberately does not branch on
/// the visitor's OS dark-mode preference - the effective "brightness" is
/// derived from the merchant's own `backgroundColor` instead, and text/
/// surface colors are built as safe, contrast-checked derivatives of it.
/// A merchant's storefront looks the same for every visitor, the same way
/// a real Shopify store does.
class StoreThemeBuilder {
  static ThemeData build(StorefrontTheme theme) {
    final Color primary = _parseColor(theme.primaryColor) ?? AppTheme.brandSeed;
    final Color secondary = _parseColor(theme.secondaryColor) ?? AppTheme.amber;
    final Color accent = _parseColor(theme.accentColor) ?? AppTheme.brandSeed;
    final Color background = _parseColor(theme.backgroundColor) ?? LightColors.background;
    final Brightness brightness = ThemeData.estimateBrightnessForColor(background);
    final bool isDark = brightness == Brightness.dark;

    // Card/divider colors as a subtle step away from the background, rather
    // than a hardcoded light/dark surface constant - reads correctly
    // whatever shade of background the merchant picked.
    final Color surface = Color.alphaBlend(
      (isDark ? Colors.white : Colors.black).withOpacity(isDark ? 0.06 : 0.025),
      background,
    );
    final Color border = Color.alphaBlend(
      (isDark ? Colors.white : Colors.black).withOpacity(isDark ? 0.14 : 0.10),
      background,
    );

    // The merchant's chosen text color, unless it doesn't contrast enough
    // against their own background to be readable - a bad/incomplete
    // config must never ship invisible text.
    final Color textColor = _ensureContrast(
      _parseColor(theme.textColor) ?? (isDark ? Colors.white : LightColors.primary_color),
      background,
    );

    final double radius = theme.borderRadius.clamp(0, 32).toDouble();

    final ColorScheme colorScheme = ColorScheme.fromSeed(
      seedColor: primary,
      brightness: brightness,
    ).copyWith(
      primary: primary,
      secondary: secondary,
      tertiary: accent,
      surface: surface,
      onSurface: textColor,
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
      dividerColor: border,
      disabledColor: textColor.withOpacity(0.38),
      textTheme: textTheme,
      iconTheme: IconThemeData(color: textColor),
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
          foregroundColor: _ensureContrast(Colors.white, primary),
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
          side: BorderSide(color: border),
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

  /// WCAG-style contrast ratio check - if [foreground] doesn't contrast
  /// enough against [background] (e.g. a merchant left the default dark
  /// text color while picking a dark background), synthesize black or
  /// white instead of shipping invisible text.
  static Color _ensureContrast(Color foreground, Color background) {
    if (_contrastRatio(foreground, background) >= 3.0) return foreground;
    return background.computeLuminance() > 0.5 ? Colors.black : Colors.white;
  }

  static double _contrastRatio(Color a, Color b) {
    final double la = a.computeLuminance();
    final double lb = b.computeLuminance();
    final double lighter = la > lb ? la : lb;
    final double darker = la > lb ? lb : la;
    return (lighter + 0.05) / (darker + 0.05);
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
