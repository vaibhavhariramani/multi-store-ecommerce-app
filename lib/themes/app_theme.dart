import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

part 'light_theme.dart';
part 'dark_theme.dart';

class AppTheme {
  static TextStyle globalFontStyle = GoogleFonts.poppins();

  static final TextTheme globalTextTheme =
      GoogleFonts.poppinsTextTheme().copyWith(
    headline1: globalFontStyle.copyWith(
      fontSize: 30,
    ),
    headline2: globalFontStyle.copyWith(
      fontSize: 28,
    ),
    headline3: globalFontStyle.copyWith(
      fontSize: 26,
    ),
    headline4: globalFontStyle.copyWith(
      fontSize: 24,
    ),
    headline5: globalFontStyle.copyWith(
      fontSize: 22,
    ),
    headline6: globalFontStyle.copyWith(
      fontSize: 20,
    ),
    subtitle1: globalFontStyle.copyWith(
      fontSize: 14,
    ),
    subtitle2: globalFontStyle.copyWith(
      fontSize: 12,
    ),
    bodyText1: globalFontStyle.copyWith(
      fontSize: 16,
    ),
    bodyText2: globalFontStyle.copyWith(
      fontSize: 14,
    ),
    caption: globalFontStyle.copyWith(
      fontSize: 12,
    ),
    button: globalFontStyle.copyWith(
      fontSize: 16,
    ),
    overline: globalFontStyle.copyWith(
      fontSize: 12,
    ),
  );

  static AppBarTheme get _appBarTheme => ThemeData().appBarTheme.copyWith(
        elevation: 0,
        backgroundColor: Colors.transparent,
        centerTitle: true,
        toolbarTextStyle: globalTextTheme.headline4?.copyWith(
          fontSize: 20,
        ),
        titleTextStyle: globalTextTheme.headline4?.copyWith(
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
