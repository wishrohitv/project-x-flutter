import 'package:flutter/material.dart';

import 'app_colors.dart';

TextTheme _textTheme(Color text, Color muted) {
  TextStyle epilogue(double size, FontWeight weight, double height) =>
      TextStyle(
        color: text,
        fontFamily: 'Epilogue',
        fontSize: size,
        fontWeight: weight,
        height: height,
      );
  TextStyle manrope(
    double size, {
    FontWeight weight = FontWeight.w400,
    double height = 1.4,
    Color? color,
  }) => TextStyle(
    color: color ?? text,
    fontFamily: 'Manrope',
    fontSize: size,
    fontWeight: weight,
    height: height,
  );

  return TextTheme(
    displayLarge: epilogue(40, FontWeight.w800, 1.1),
    displayMedium: epilogue(34, FontWeight.w800, 1.1),
    displaySmall: epilogue(28, FontWeight.w800, 1.15),
    headlineLarge: epilogue(24, FontWeight.w800, 1.15),
    headlineMedium: epilogue(20, FontWeight.w800, 1.2),
    headlineSmall: epilogue(16, FontWeight.w700, 1.25),
    titleLarge: epilogue(18, FontWeight.w700, 1.25),
    titleMedium: epilogue(15, FontWeight.w700, 1.3),
    titleSmall: epilogue(14, FontWeight.w700, 1.3),
    bodyLarge: manrope(16, height: 1.5),
    bodyMedium: manrope(14, height: 1.45),
    bodySmall: manrope(12, height: 1.35, color: muted),
    labelLarge: manrope(14, weight: FontWeight.w700, height: 1.2, color: muted),
    labelMedium: manrope(12, weight: FontWeight.w700, height: 1.2, color: muted),
    labelSmall: manrope(11, weight: FontWeight.w600, height: 1.2, color: muted),
  );
}

ThemeData _buildTheme(Brightness brightness) {
  final isDark = brightness == Brightness.dark;
  final seeded = ColorScheme.fromSeed(
    seedColor: AppColors.primaryColor,
    brightness: brightness,
  );
  // Light mode uses the brand purple itself; dark mode keeps the seeded,
  // lighter purple for contrast. Use colorScheme.primary everywhere.
  final colors = isDark
      ? seeded.copyWith(surface: AppColors.darkBackgroundColor)
      : seeded.copyWith(
          primary: AppColors.primaryColor,
          surface: AppColors.backgroundColor,
        );
  final background = isDark
      ? AppColors.darkBackgroundColor
      : AppColors.backgroundColor;
  final textTheme = _textTheme(
    isDark ? Colors.white : AppColors.textColor,
    isDark ? Colors.white70 : AppColors.grayColor,
  );
  final rounded = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(20),
  );
  const buttonText = TextStyle(
    fontFamily: 'Epilogue',
    fontWeight: FontWeight.bold,
  );

  return ThemeData(
    brightness: brightness,
    colorScheme: colors,
    primaryColor: colors.primary,
    fontFamily: 'Epilogue',
    scaffoldBackgroundColor: background,
    textTheme: textTheme,
    appBarTheme: AppBarTheme(
      backgroundColor: background,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: textTheme.headlineMedium,
    ),
    cardTheme: CardThemeData(
      color: isDark ? colors.surfaceContainerHigh : Colors.white,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: rounded,
    ),
    listTileTheme: ListTileThemeData(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      shape: rounded,
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide.none,
        borderRadius: BorderRadius.circular(20),
      ),
      border: OutlineInputBorder(
        borderSide: const BorderSide(width: 2),
        borderRadius: BorderRadius.circular(20),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(width: 2, color: colors.primary),
        borderRadius: BorderRadius.circular(20),
      ),
      errorBorder: OutlineInputBorder(
        borderSide: BorderSide(width: 1.5, color: colors.error),
        borderRadius: BorderRadius.circular(20),
      ),
    ),
    dropdownMenuTheme: const DropdownMenuThemeData(
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        border: OutlineInputBorder(
          borderSide: BorderSide.none,
          borderRadius: BorderRadius.all(Radius.circular(20)),
        ),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
        minimumSize: const Size.fromHeight(50),
        shape: rounded,
        textStyle: buttonText,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 44),
        shape: rounded,
        textStyle: buttonText,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: colors.primary,
        side: BorderSide(color: colors.primary),
        minimumSize: const Size(0, 44),
        shape: rounded,
        textStyle: buttonText,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: colors.primary,
        shape: rounded,
        textStyle: buttonText,
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        foregroundColor: isDark ? Colors.white70 : AppColors.grayColor,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: rounded,
    ),
    tabBarTheme: TabBarThemeData(
      labelStyle: const TextStyle(fontFamily: 'Epilogue', fontSize: 16),
      indicatorColor: colors.primary,
      labelColor: colors.primary,
      unselectedLabelColor: isDark ? Colors.white70 : AppColors.grayColor,
    ),
  );
}

final ThemeData lightTheme = _buildTheme(Brightness.light);
final ThemeData darkTheme = _buildTheme(Brightness.dark);
