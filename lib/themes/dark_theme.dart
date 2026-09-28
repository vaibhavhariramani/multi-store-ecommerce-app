part of 'app_theme.dart';

class DarkColors {
  static const Color background = Color(0xFF101214);
  static const Color surface = Color(0xFF191C1F);
  static const Color border = Color(0xFF2A2E33);
  static const Color heading = Color(0xFFF2F3F5);
  static const Color secondary = Color(0xFF9AA0A6);
}

class DarkAppTheme {
  static final ColorScheme colorScheme = ColorScheme.fromSeed(
    seedColor: AppTheme.brandSeedDark,
    brightness: Brightness.dark,
  ).copyWith(
    primary: AppTheme.brandSeedDark,
    secondary: AppTheme.amber,
    error: AppTheme.error,
    surface: DarkColors.surface,
  );

  static TextTheme get _textTheme => AppTheme.buildTextTheme(
        DarkColors.heading,
        DarkColors.secondary,
      );

  static const TextSelectionThemeData _textSelectionTheme =
      TextSelectionThemeData(
    cursorColor: AppTheme.brandSeedDark,
    selectionHandleColor: AppTheme.brandSeedDark,
  );

  static InputDecorationTheme get _inputTheme => InputDecorationTheme(
        filled: true,
        fillColor: DarkColors.surface,
        hintStyle: _textTheme.bodyMedium?.copyWith(
          color: DarkColors.secondary,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: DarkColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: DarkColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide:
              const BorderSide(color: AppTheme.brandSeedDark, width: 1.5),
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
          borderSide: const BorderSide(color: DarkColors.border),
        ),
      );

  static AppBarTheme get _appBarTheme => AppBarTheme(
        backgroundColor: DarkColors.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: DarkColors.heading),
        toolbarTextStyle: _textTheme.headlineSmall,
        titleTextStyle: _textTheme.headlineSmall,
      );

  static CardThemeData get _cardTheme => CardThemeData(
        color: DarkColors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: const BorderSide(color: DarkColors.border),
        ),
      );

  static ElevatedButtonThemeData get _elevatedButtonTheme =>
      ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.brandSeedDark,
          foregroundColor: DarkColors.background,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
          textStyle: _textTheme.labelLarge?.copyWith(
            color: DarkColors.background,
          ),
        ),
      );

  static OutlinedButtonThemeData get _outlinedButtonTheme =>
      OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppTheme.brandSeedDark,
          side: const BorderSide(color: AppTheme.brandSeedDark),
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
          textStyle: _textTheme.labelLarge?.copyWith(
            color: AppTheme.brandSeedDark,
          ),
        ),
      );

  static ChipThemeData get _chipTheme => ChipThemeData(
        backgroundColor: AppTheme.brandSeedDark.withOpacity(0.12),
        selectedColor: AppTheme.brandSeedDark,
        labelStyle:
            _textTheme.labelSmall?.copyWith(color: AppTheme.brandSeedDark),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        side: BorderSide.none,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      );

  static ThemeData get themeData => ThemeData(
        useMaterial3: true,
        colorScheme: colorScheme,
        brightness: Brightness.dark,
        primaryColor: AppTheme.brandSeedDark,
        scaffoldBackgroundColor: DarkColors.background,
        canvasColor: DarkColors.background,
        cardColor: DarkColors.surface,
        dividerColor: DarkColors.border,
        disabledColor: DarkColors.secondary,
        indicatorColor: AppTheme.brandSeedDark,
        splashColor: AppTheme.brandSeedDark.withOpacity(0.1),
        highlightColor: Colors.transparent,
        hoverColor: AppTheme.brandSeedDark.withOpacity(0.06),
        appBarTheme: _appBarTheme,
        textTheme: _textTheme,
        cardTheme: _cardTheme,
        chipTheme: _chipTheme,
        elevatedButtonTheme: _elevatedButtonTheme,
        outlinedButtonTheme: _outlinedButtonTheme,
        inputDecorationTheme: _inputTheme,
        textSelectionTheme: _textSelectionTheme,
        iconTheme: const IconThemeData(color: DarkColors.heading),
        tabBarTheme: TabBarThemeData(
          labelStyle: _textTheme.labelLarge,
          labelColor: AppTheme.brandSeedDark,
          unselectedLabelColor: DarkColors.secondary,
          unselectedLabelStyle: _textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w500,
          ),
          indicatorColor: AppTheme.brandSeedDark,
          indicatorSize: TabBarIndicatorSize.label,
        ),
      );
}
