import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

import '../data/local_provider/local_storage_provider.dart';

part 'app_theme_state.dart';

class AppThemeCubit extends Cubit<AppThemeState> {
  AppThemeCubit() : super(AppThemeState(LocalStorageProvider.getTheme));

  void changeTheme(ThemeMode themeMode) async {
    await LocalStorageProvider.setThemeMode(themeMode);
    emit(AppThemeState(themeMode));
  }
}
