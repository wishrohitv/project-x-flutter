import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageProvider {
  static late SharedPreferences _sharedPreferences;

  LocalStorageProvider._();

  static Future<void> init() async {
    _sharedPreferences = await SharedPreferences.getInstance();
  }

  static String? get getAccessToken {
    return _sharedPreferences.getString("access-token");
  }

  static String? get getRefreshToken {
    return _sharedPreferences.getString("refresh-token");
  }

  static Future<bool> setAccessToken(String token) async {
    return await _sharedPreferences.setString("access-token", token);
  }

  static Future<bool> setRefreshToken(String token) async {
    return await _sharedPreferences.setString("refresh-token", token);
  }

  static Future<void> clearTokens() async {
    await _sharedPreferences.remove("access-token");
    await _sharedPreferences.remove("refresh-token");
  }

  static ThemeMode get getTheme {
    var val = _sharedPreferences.getString("theme");
    if (val == null) {
      return ThemeMode.system;
    } else if (val == ThemeMode.dark.name) {
      return ThemeMode.dark;
    } else if (val == ThemeMode.light.name) {
      return ThemeMode.light;
    } else {
      return ThemeMode.system;
    }
  }

  static Future setThemeMode(ThemeMode mode) async {
    return await _sharedPreferences.setString("theme", mode.name);
  }
}
