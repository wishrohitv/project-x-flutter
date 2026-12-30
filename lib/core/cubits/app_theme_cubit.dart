import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/local_provider/local_storage_provider.dart';

part 'app_theme_state.dart';

class AppThemeCubit extends Cubit<AppThemeState> {
  AppThemeCubit() : super(AppThemeState(LocalStorageProvider.getTheme));

  /// Applies the mode right away, then saves it for the next launch.
  Future<void> changeTheme(ThemeMode themeMode) async {
    emit(AppThemeState(themeMode));
    await LocalStorageProvider.setThemeMode(themeMode);
  }
}
