import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Small wrapper around SharedPreferences for tokens and the theme choice.
class LocalStorageProvider {
  LocalStorageProvider._();

  static late SharedPreferences _prefs;

  static const _accessTokenKey = 'access-token';
  static const _refreshTokenKey = 'refresh-token';
  static const _themeKey = 'theme';

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static String? get getAccessToken => _prefs.getString(_accessTokenKey);

  static String? get getRefreshToken => _prefs.getString(_refreshTokenKey);

  static Future<void> setTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    final saved = await Future.wait([
      _prefs.setString(_accessTokenKey, accessToken),
      _prefs.setString(_refreshTokenKey, refreshToken),
    ]);
    if (saved.contains(false)) {
      throw StateError('Unable to save the login session');
    }
  }

  static Future<void> clearTokens() async {
    await _prefs.remove(_accessTokenKey);
    await _prefs.remove(_refreshTokenKey);
  }

  static ThemeMode get getTheme {
    final value = _prefs.getString(_themeKey);
    return ThemeMode.values.firstWhere(
      (mode) => mode.name == value,
      orElse: () => ThemeMode.system,
    );
  }

  static Future<void> setThemeMode(ThemeMode mode) async {
    await _prefs.setString(_themeKey, mode.name);
  }
}
