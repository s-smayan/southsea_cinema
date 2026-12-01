import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String themeModePreferenceKey = 'theme_mode';

class ThemeRepository {
  ThemeRepository._internal();

  static final ThemeRepository instance = ThemeRepository._internal();

  final ValueNotifier<ThemeMode> themeMode = ValueNotifier<ThemeMode>(
    ThemeMode.dark,
  );

  Future<void> loadThemeMode() async {
    final SharedPreferencesAsync prefs = SharedPreferencesAsync();
    final String? savedMode = await prefs.getString(themeModePreferenceKey);
    themeMode.value =
        savedMode == ThemeMode.light.name ? ThemeMode.light : ThemeMode.dark;
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    themeMode.value = mode;
    final SharedPreferencesAsync prefs = SharedPreferencesAsync();
    await prefs.setString(themeModePreferenceKey, mode.name);
  }
}
