import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../config/theme/app_themes.dart';
import '../../../core/packages/local_storage/local_storage.dart';
import '../../../core/utils/resources/app_storage_keys.dart';
part 'theme_state.dart';

class ThemeCubit extends Cubit<ThemeState> {
  final ILocalStorage _localStorage;

  ThemeCubit(this._localStorage)
      : super(ThemeState(AppThemes.themeFor(AppThemeMode.light), mode: AppThemeMode.light));

  void getSavedTheme() {
    final savedThemeName = _localStorage.read<String>(AppStorageKeys.theme);
    if (savedThemeName == null || savedThemeName.isEmpty) return;

    final mode = AppThemeModeExtension.fromStorage(savedThemeName);
    emit(ThemeState(AppThemes.themeFor(mode), mode: mode));
  }

  void updateThemeMode(AppThemeMode mode) {
    _localStorage.write(AppStorageKeys.theme, mode.name);
    emit(ThemeState(AppThemes.themeFor(mode), mode: mode));
  }

  void updateTheme(Brightness themeBrightness) {
    final mode = themeBrightness == Brightness.dark ? AppThemeMode.dark : AppThemeMode.light;
    updateThemeMode(mode);
  }

  void triggerTheme() {
    if (state.theme.brightness == Brightness.dark) {
      updateThemeMode(AppThemeMode.light);
    } else {
      updateThemeMode(AppThemeMode.dark);
    }
  }
}
