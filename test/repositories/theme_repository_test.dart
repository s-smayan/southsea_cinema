import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:southsea_cinema/repositories/theme_repository.dart';

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    ThemeRepository.instance.themeMode.value = ThemeMode.dark;
  });

  group('ThemeRepository', () {
    test('defaults to dark mode', () {
      expect(ThemeRepository.instance.themeMode.value, ThemeMode.dark);
    });

    test('loads the saved light mode', () async {
      final SharedPreferencesAsync prefs = SharedPreferencesAsync();
      await prefs.setString(themeModePreferenceKey, ThemeMode.light.name);

      await ThemeRepository.instance.loadThemeMode();

      expect(ThemeRepository.instance.themeMode.value, ThemeMode.light);
    });

    test('updates and saves the selected mode', () async {
      await ThemeRepository.instance.setThemeMode(ThemeMode.light);

      expect(ThemeRepository.instance.themeMode.value, ThemeMode.light);
      final SharedPreferencesAsync prefs = SharedPreferencesAsync();
      expect(
        await prefs.getString(themeModePreferenceKey),
        ThemeMode.light.name,
      );
    });
  });
}
