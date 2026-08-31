import 'package:flutter/material.dart';

import 'app_colors.dart';

ThemeData lightTheme = ThemeData(
  primaryColor: AppColors.primaryColor,
  textTheme: TextTheme(
    headlineLarge: TextStyle(
      fontFamily: "Epilogue",
      fontWeight: FontWeight.bold,
      fontSize: 24.0,
    ),
    headlineMedium: TextStyle(
      fontFamily: "Epilogue",
      fontWeight: FontWeight.bold,
      fontSize: 20.0,
    ),
    headlineSmall: TextStyle(
      fontFamily: "Epilogue",
      fontWeight: FontWeight.bold,
      fontSize: 14.0,
    ),
    titleLarge: TextStyle(fontFamily: "Epilogue"),
    titleMedium: TextStyle(fontFamily: "Epilogue"),
    labelLarge: TextStyle(
      fontFamily: "Epilogue",
      color: AppColors.grayColor,
      fontSize: 16.0,
    ),
    labelMedium: TextStyle(
      fontFamily: "Epilogue",
      color: AppColors.grayColor,
      fontSize: 14.0,
    ),
    labelSmall: TextStyle(
      fontFamily: "Epilogue",
      color: AppColors.grayColor,
      fontSize: 12.0,
    ),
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
  textTheme: TextTheme(
    headlineLarge: TextStyle(
      fontFamily: "Epilogue",
      fontWeight: FontWeight.bold,
      fontSize: 24.0,
    ),
    headlineMedium: TextStyle(
      fontFamily: "Epilogue",
      fontWeight: FontWeight.bold,
      fontSize: 20.0,
    ),
    headlineSmall: TextStyle(
      fontFamily: "Epilogue",
      fontWeight: FontWeight.bold,
      fontSize: 14.0,
    ),
    titleLarge: TextStyle(fontFamily: "Epilogue"),
    titleMedium: TextStyle(fontFamily: "Epilogue"),
    labelLarge: TextStyle(
      fontFamily: "Epilogue",
      color: AppColors.grayColor,
      fontSize: 16.0,
    ),
    labelMedium: TextStyle(
      fontFamily: "Epilogue",
      color: AppColors.grayColor,
      fontSize: 14.0,
    ),
    labelSmall: TextStyle(
      fontFamily: "Epilogue",
      color: AppColors.grayColor,
      fontSize: 12.0,
    ),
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
