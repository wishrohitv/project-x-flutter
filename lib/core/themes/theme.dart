import 'package:flutter/material.dart';

import 'app_colors.dart';

TextTheme _appTextTheme({required Color textColor, required Color mutedColor}) {
  return TextTheme(
    displayLarge: TextStyle(
      color: textColor,
      fontFamily: "Epilogue",
      fontSize: 40,
      fontWeight: FontWeight.w800,
      height: 1.1,
    ),
    displayMedium: TextStyle(
      color: textColor,
      fontFamily: "Epilogue",
      fontSize: 34,
      fontWeight: FontWeight.w800,
      height: 1.1,
    ),
    displaySmall: TextStyle(
      color: textColor,
      fontFamily: "Epilogue",
      fontSize: 28,
      fontWeight: FontWeight.w800,
      height: 1.15,
    ),
    headlineLarge: TextStyle(
      color: textColor,
      fontFamily: "Epilogue",
      fontSize: 24,
      fontWeight: FontWeight.w800,
      height: 1.15,
    ),
    headlineMedium: TextStyle(
      color: textColor,
      fontFamily: "Epilogue",
      fontSize: 20,
      fontWeight: FontWeight.w800,
      height: 1.2,
    ),
    headlineSmall: TextStyle(
      color: textColor,
      fontFamily: "Epilogue",
      fontSize: 16,
      fontWeight: FontWeight.w700,
      height: 1.25,
    ),
    titleLarge: TextStyle(
      color: textColor,
      fontFamily: "Epilogue",
      fontSize: 18,
      fontWeight: FontWeight.w700,
      height: 1.25,
    ),
    titleMedium: TextStyle(
      color: textColor,
      fontFamily: "Epilogue",
      fontSize: 15,
      fontWeight: FontWeight.w700,
      height: 1.3,
    ),
    titleSmall: TextStyle(
      color: textColor,
      fontFamily: "Epilogue",
      fontSize: 14,
      fontWeight: FontWeight.w700,
      height: 1.3,
    ),
    bodyLarge: TextStyle(
      color: textColor,
      fontFamily: "Manrope",
      fontSize: 16,
      height: 1.5,
    ),
    bodyMedium: TextStyle(
      color: textColor,
      fontFamily: "Manrope",
      fontSize: 14,
      height: 1.45,
    ),
    bodySmall: TextStyle(
      color: mutedColor,
      fontFamily: "Manrope",
      fontSize: 12,
      height: 1.35,
    ),
    labelLarge: TextStyle(
      color: mutedColor,
      fontFamily: "Manrope",
      fontSize: 14,
      fontWeight: FontWeight.w700,
      height: 1.2,
    ),
    labelMedium: TextStyle(
      color: mutedColor,
      fontFamily: "Manrope",
      fontSize: 12,
      fontWeight: FontWeight.w700,
      height: 1.2,
    ),
    labelSmall: TextStyle(
      color: mutedColor,
      fontFamily: "Manrope",
      fontSize: 11,
      fontWeight: FontWeight.w600,
      height: 1.2,
    ),
  );
}

ThemeData lightTheme = ThemeData(
  primaryColor: AppColors.primaryColor,
  fontFamily: "Epilogue",
  scaffoldBackgroundColor: AppColors.backgroundColor,
  colorScheme: ColorScheme.fromSeed(
    seedColor: AppColors.primaryColor,
    surface: AppColors.backgroundColor,
  ),
  appBarTheme: AppBarTheme(
    backgroundColor: AppColors.backgroundColor,
    elevation: 0,
    centerTitle: false,
    titleTextStyle: TextStyle(
      fontFamily: "Epilogue",
      fontWeight: FontWeight.bold,
      fontSize: 20,
      color: AppColors.textColor,
    ),
  ),
  cardTheme: CardThemeData(
    color: Colors.white,
    elevation: 0,
    margin: EdgeInsets.zero,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
  ),
  listTileTheme: const ListTileThemeData(
    contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 2),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(20)),
    ),
  ),
  textTheme: _appTextTheme(
    textColor: AppColors.textColor,
    mutedColor: AppColors.grayColor,
  ),
  inputDecorationTheme: InputDecorationThemeData(
    filled: true,
    disabledBorder: OutlineInputBorder(
      borderSide: BorderSide(width: 0),
      borderRadius: BorderRadius.circular(20.0),
    ),
    enabledBorder: OutlineInputBorder(
      borderSide: BorderSide.none,
      borderRadius: BorderRadius.circular(20.0),
    ),
    border: OutlineInputBorder(
      borderSide: BorderSide(width: 2),
      borderRadius: BorderRadius.circular(20.0),
    ),
    focusedBorder: OutlineInputBorder(
      borderSide: BorderSide(width: 2, color: AppColors.primaryColor),
      borderRadius: BorderRadius.circular(20.0),
    ),
  ),
  dropdownMenuTheme: DropdownMenuThemeData(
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
      backgroundColor: AppColors.primaryColor,
      foregroundColor: Colors.white,
      minimumSize: const Size.fromHeight(50),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      textStyle: const TextStyle(
        fontFamily: "Epilogue",
        fontWeight: FontWeight.bold,
      ),
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: AppColors.primaryColor,
      side: const BorderSide(color: AppColors.primaryColor),
      minimumSize: const Size(0, 44),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      textStyle: const TextStyle(
        fontFamily: "Epilogue",
        fontWeight: FontWeight.bold,
      ),
    ),
  ),
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(
      foregroundColor: AppColors.primaryColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      textStyle: const TextStyle(
        fontFamily: "Epilogue",
        fontWeight: FontWeight.bold,
      ),
    ),
  ),
  iconButtonTheme: IconButtonThemeData(
    style: IconButton.styleFrom(foregroundColor: AppColors.grayColor),
  ),
  snackBarTheme: SnackBarThemeData(
    behavior: SnackBarBehavior.floating,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
  ),
  tabBarTheme: TabBarThemeData(
    labelStyle: TextStyle(
      fontFamily: "Epilogue",
      color: AppColors.grayColor,
      fontSize: 16.0,
    ),
    indicatorColor: AppColors.primaryColor,
    labelColor: AppColors.primaryColor,
  ),
);

ThemeData darkTheme = ThemeData(
  primaryColor: AppColors.primaryColor,
  brightness: Brightness.dark,
  fontFamily: "Epilogue",
  scaffoldBackgroundColor: const Color(0xFF17151A),
  colorScheme: ColorScheme.fromSeed(
    seedColor: AppColors.primaryColor,
    brightness: Brightness.dark,
  ),
  appBarTheme: const AppBarTheme(elevation: 0, centerTitle: false),
  cardTheme: CardThemeData(
    elevation: 0,
    margin: EdgeInsets.zero,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(20)),
    ),
  ),
  listTileTheme: const ListTileThemeData(
    contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 2),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(20)),
    ),
  ),
  textTheme: _appTextTheme(textColor: Colors.white, mutedColor: Colors.white70),
  inputDecorationTheme: InputDecorationThemeData(
    filled: true,
    disabledBorder: OutlineInputBorder(
      borderSide: BorderSide(width: 0),
      borderRadius: BorderRadius.circular(20.0),
    ),
    enabledBorder: OutlineInputBorder(
      borderSide: BorderSide.none,
      borderRadius: BorderRadius.circular(20.0),
    ),
    border: OutlineInputBorder(
      borderSide: BorderSide(width: 2),
      borderRadius: BorderRadius.circular(20.0),
    ),
    focusedBorder: OutlineInputBorder(
      borderSide: BorderSide(width: 2, color: AppColors.primaryColor),
      borderRadius: BorderRadius.circular(20.0),
    ),
  ),
  tabBarTheme: TabBarThemeData(
    labelStyle: TextStyle(
      fontFamily: "Epilogue",
      color: AppColors.grayColor,
      fontSize: 16.0,
    ),
    indicatorColor: AppColors.primaryColor,
    labelColor: AppColors.primaryColor,
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: AppColors.primaryColor,
      foregroundColor: Colors.white,
      minimumSize: const Size.fromHeight(50),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: AppColors.primaryColor,
      side: const BorderSide(color: AppColors.primaryColor),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
  ),
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(foregroundColor: AppColors.primaryColor),
  ),
);
