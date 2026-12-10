part of 'app_theme.dart';

class LightColors {
  // Legacy names still referenced directly by a couple of older widgets
  // (social_media_auth_button.dart) - kept so those don't need touching yet.
  static const Color primary_color = Color(0xFF14171A);
  static const Color light_text1 = Color(0xFF6B7280);
  static const Color light_text2 = Color(0xFFE5E7EB);
  static const Color disabled1 = Color(0xFFE5E7EB);
  static const Color disabled2 = Color(0xFFC9C5CA);
  static const Color ice_blue_two = Color(0xFFF1F6F4);
  static const Color steel_grey_50 = Color(0x80798288);
  static const Color white_57 = Color(0x91FFFFFF);
  static const Color white_15 = Color(0x26FFFFFF);

  static const Color background = Color(0xFFF6F7F9);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFEBEDF0);
}

class LightAppTheme {
  static final ColorScheme colorScheme = ColorScheme.fromSeed(
    seedColor: AppTheme.brandSeed,
    brightness: Brightness.light,
  ).copyWith(
    primary: AppTheme.brandSeed,
    secondary: AppTheme.amber,
    error: AppTheme.error,
    surface: LightColors.surface,
  );

  static TextTheme get _textTheme => AppTheme.buildTextTheme(
        LightColors.primary_color,
        LightColors.light_text1,
      );

  static const TextSelectionThemeData _textSelectionTheme =
      TextSelectionThemeData(
    cursorColor: AppTheme.brandSeed,
    selectionHandleColor: AppTheme.brandSeed,
  );

  static InputDecorationTheme get _inputTheme => InputDecorationTheme(
        filled: true,
        fillColor: LightColors.surface,
        hintStyle: _textTheme.bodyMedium?.copyWith(
          color: LightColors.light_text1,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: LightColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: LightColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppTheme.brandSeed, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppTheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppTheme.error, width: 1.5),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: LightColors.border),
        ),
      );

  static AppBarTheme get _appBarTheme => AppBarTheme(
        backgroundColor: LightColors.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: LightColors.primary_color),
        toolbarTextStyle: _textTheme.headlineSmall,
        titleTextStyle: _textTheme.headlineSmall,
      );

  static CardThemeData get _cardTheme => CardThemeData(
        color: LightColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: const BorderSide(color: LightColors.border),
        ),
      );

  static ElevatedButtonThemeData get _elevatedButtonTheme =>
      ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.brandSeed,
          foregroundColor: Colors.white,
          disabledBackgroundColor: LightColors.disabled1,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
          textStyle: _textTheme.labelLarge?.copyWith(color: Colors.white),
        ),
      );

  static OutlinedButtonThemeData get _outlinedButtonTheme =>
      OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppTheme.brandSeed,
          side: const BorderSide(color: AppTheme.brandSeed),
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
          textStyle: _textTheme.labelLarge?.copyWith(color: AppTheme.brandSeed),
        ),
      );

  static ChipThemeData get _chipTheme => ChipThemeData(
        backgroundColor: AppTheme.brandSeed.withOpacity(0.08),
        selectedColor: AppTheme.brandSeed,
        labelStyle: _textTheme.labelSmall?.copyWith(color: AppTheme.brandSeed),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        side: BorderSide.none,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      );

  static ThemeData get themeData => ThemeData(
        useMaterial3: true,
        colorScheme: colorScheme,
        brightness: Brightness.light,
        primaryColor: AppTheme.brandSeed,
        scaffoldBackgroundColor: LightColors.background,
        canvasColor: LightColors.background,
        cardColor: LightColors.surface,
        dividerColor: LightColors.border,
        disabledColor: LightColors.disabled2,
        indicatorColor: AppTheme.brandSeed,
        splashColor: AppTheme.brandSeed.withOpacity(0.08),
        highlightColor: Colors.transparent,
        hoverColor: AppTheme.brandSeed.withOpacity(0.04),
        appBarTheme: _appBarTheme,
        textTheme: _textTheme,
        cardTheme: _cardTheme,
        chipTheme: _chipTheme,
        elevatedButtonTheme: _elevatedButtonTheme,
        outlinedButtonTheme: _outlinedButtonTheme,
        inputDecorationTheme: _inputTheme,
        textSelectionTheme: _textSelectionTheme,
        iconTheme: const IconThemeData(color: LightColors.primary_color),
        tabBarTheme: TabBarThemeData(
          labelStyle: _textTheme.labelLarge,
          labelColor: AppTheme.brandSeed,
          unselectedLabelColor: LightColors.light_text1,
          unselectedLabelStyle: _textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w500,
          ),
          indicatorColor: AppTheme.brandSeed,
          indicatorSize: TabBarIndicatorSize.label,
        ),
      );
}
