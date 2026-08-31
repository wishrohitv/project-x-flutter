part of 'app_theme_cubit.dart';

class AppThemeState extends Equatable {
  final ThemeMode themeMode;

  const AppThemeState(this.themeMode);

  @override
  List<Object?> get props => [themeMode];
}
