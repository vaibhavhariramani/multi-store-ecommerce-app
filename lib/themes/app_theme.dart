import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

part 'light_theme.dart';
part 'dark_theme.dart';

/// Shared brand palette + type scale that both the light and dark themes
/// are built from, so the two stay visually consistent.
class AppTheme {
  /// Rich emerald - a deeper, more premium take on the "green" accent that
  /// was already used ad hoc across the app (buttons, favorite hearts, tab
  /// indicators), now formalized as the single brand seed color.
  static const Color brandSeed = Color(0xFF0F9D6C);
  static const Color brandSeedDark = Color(0xFF34C98E);

  /// Warm amber for ratings/deals badges - kept separate from the brand
  /// green so "4.8 ★" and "20% off" pills read as distinct accents.
  static const Color amber = Color(0xFFF5A623);
  static const Color error = Color(0xFFE5484D);

  static TextStyle get _headingFontStyle => GoogleFonts.poppins();
  static TextStyle get _bodyFontStyle => GoogleFonts.inter();

  static TextTheme buildTextTheme(Color heading, Color body) {
    return TextTheme(
      displayLarge: _headingFontStyle.copyWith(
        fontSize: 34,
        fontWeight: FontWeight.w700,
        color: heading,
        letterSpacing: -0.5,
      ),
      displayMedium: _headingFontStyle.copyWith(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        color: heading,
        letterSpacing: -0.4,
      ),
      displaySmall: _headingFontStyle.copyWith(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        color: heading,
      ),
      headlineMedium: _headingFontStyle.copyWith(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        color: heading,
      ),
      headlineSmall: _headingFontStyle.copyWith(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: heading,
      ),
      titleLarge: _headingFontStyle.copyWith(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: heading,
      ),
      titleMedium: _bodyFontStyle.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: heading,
      ),
      titleSmall: _bodyFontStyle.copyWith(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: body,
      ),
      bodyLarge: _bodyFontStyle.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: heading,
      ),
      bodyMedium: _bodyFontStyle.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: body,
      ),
      bodySmall: _bodyFontStyle.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: body,
      ),
      labelLarge: _bodyFontStyle.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: heading,
      ),
      labelSmall: _bodyFontStyle.copyWith(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        color: body,
      ),
    );
  }
}

/// Consistent corner-radius and spacing scale used by the redesigned
/// components (cards, chips, sections) so the whole app reads as one system
/// instead of every widget picking its own numbers.
class AppRadius {
  AppRadius._();
  static const double sm = 10;
  static const double md = 16;
  static const double lg = 22;
  static const double pill = 999;
}

class AppSpacing {
  AppSpacing._();
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
}

/// Small, deliberately restrained elevation scale - most surfaces should sit
/// flat (`none`) with a hairline border instead of a shadow; reserve
/// `raised`/`floating` for things that genuinely sit above the page (sticky
/// bars, dialogs), not every card.
class AppElevation {
  AppElevation._();
  static const double none = 0;
  static const double raised = 2;
  static const double floating = 8;
}

/// Motion should be quick and felt, not seen - keep every transition inside
/// this range (see redesign brief: 150-350ms).
class AppDuration {
  AppDuration._();
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration medium = Duration(milliseconds: 250);
  static const Duration slow = Duration(milliseconds: 350);
}
