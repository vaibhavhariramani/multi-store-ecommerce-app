import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

part 'light_theme.dart';
part 'dark_theme.dart';

class AppTheme {
  static TextStyle globalFontStyle = GoogleFonts.poppins();

  static final TextTheme globalTextTheme =
      GoogleFonts.poppinsTextTheme().copyWith(
    headlineLarge: globalFontStyle.copyWith(
      fontSize: 30,
    ),
    headlineMedium: globalFontStyle.copyWith(
      fontSize: 28,
    ),
    headlineSmall: globalFontStyle.copyWith(
      fontSize: 26,
    ),
    // headlineMedium: globalFontStyle.copyWith(
    //   fontSize: 24,
    // ),
    // headlineSmall: globalFontStyle.copyWith(
    //   fontSize: 22,
    // ),
    titleLarge: globalFontStyle.copyWith(
      fontSize: 20,
    ),
    titleMedium: globalFontStyle.copyWith(
      fontSize: 14,
    ),
    titleSmall: globalFontStyle.copyWith(
      fontSize: 12,
    ),
    bodyLarge: globalFontStyle.copyWith(
      fontSize: 16,
    ),
    bodyMedium: globalFontStyle.copyWith(
      fontSize: 14,
    ),
    bodySmall: globalFontStyle.copyWith(
      fontSize: 12,
    ),
    labelLarge: globalFontStyle.copyWith(
      fontSize: 16,
    ),
    labelSmall: globalFontStyle.copyWith(
      fontSize: 12,
    ),
  );

  static AppBarTheme get _appBarTheme => ThemeData().appBarTheme.copyWith(
        elevation: 0,
        backgroundColor: Colors.transparent,
        centerTitle: true,
        toolbarTextStyle: globalTextTheme.headlineMedium?.copyWith(
          fontSize: 20,
        ),
        titleTextStyle: globalTextTheme.headlineMedium?.copyWith(
          fontSize: 20,
        ),
      );

  static ThemeData get globalThemeData => ThemeData(
        appBarTheme: _appBarTheme,
        fontFamily: globalFontStyle.fontFamily,
        dividerColor: Colors.transparent,
        textTheme: globalTextTheme,
        platform: TargetPlatform.iOS,
      );
}
