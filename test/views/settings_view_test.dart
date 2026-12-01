import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:southsea_cinema/repositories/theme_repository.dart';
import 'package:southsea_cinema/views/settings_view.dart';

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    ThemeRepository.instance.themeMode.value = ThemeMode.dark;
  });

  group('SettingsView widget tests', () {
    testWidgets('SettingsView displays form fields and switches',
        (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(home: SettingsView()));
      await tester.pumpAndSettle();

      expect(find.text('Customer Profile'), findsOneWidget);
      expect(find.byType(TextField), findsNWidgets(3));
      expect(find.byType(Switch), findsNWidgets(2));
      expect(find.text('Dark mode'), findsOneWidget);
      expect(find.text('SAVE SETTINGS'), findsOneWidget);
    });

    testWidgets('profile heading uses the current theme text color',
        (WidgetTester tester) async {
      final ThemeData lightTheme = ThemeData.light();
      await tester.pumpWidget(
        MaterialApp(
          theme: lightTheme,
          home: const SettingsView(),
        ),
      );
      await tester.pumpAndSettle();

      final Text heading = tester.widget<Text>(find.text('Customer Profile'));
      expect(heading.style?.color, lightTheme.colorScheme.onSurface);
    });

    testWidgets('Dark mode switch updates and persists the theme',
        (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(home: SettingsView()));
      await tester.pumpAndSettle();

      final Finder themeSwitch = find.byKey(const Key('theme_mode_switch'));
      expect(tester.widget<Switch>(themeSwitch).value, isTrue);

      await tester.tap(themeSwitch);
      await tester.pump();

      expect(ThemeRepository.instance.themeMode.value, ThemeMode.light);
      expect(tester.widget<Switch>(themeSwitch).value, isFalse);

      final SharedPreferencesAsync prefs = SharedPreferencesAsync();
      expect(
        await prefs.getString(themeModePreferenceKey),
        ThemeMode.light.name,
      );
    });

    testWidgets('SettingsView pre-fills saved settings on open',
        (WidgetTester tester) async {
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.withData(<String, Object>{
        prefName: 'Abdul Kadir',
        prefAddress: 'Portsmouth Guildhall, PO1 2AJ',
        prefEmail: 'abdul.kadir@example.com',
        prefNewsletter: true,
      });

      await tester.pumpWidget(const MaterialApp(home: SettingsView()));
      await tester.pumpAndSettle();

      expect(find.text('Abdul Kadir'), findsOneWidget);
      expect(find.text('Portsmouth Guildhall, PO1 2AJ'), findsOneWidget);
      expect(find.text('abdul.kadir@example.com'), findsOneWidget);
      final Switch switchWidget = tester.widget<Switch>(
        find.byKey(const Key('newsletter_switch')),
      );
      expect(switchWidget.value, isTrue);
    });

    testWidgets('Saving settings persists them and reloads on reopen',
        (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(home: SettingsView()));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextField, 'Full name'),
        'Alex Smith',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Address'),
        '10 Elm Road, Portsmouth',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Email address'),
        'alex@example.com',
      );

      final Finder switchFinder = find.byKey(const Key('newsletter_switch'));
      expect(tester.widget<Switch>(switchFinder).value, isFalse);
      await tester.tap(switchFinder);
      await tester.pump();
      expect(tester.widget<Switch>(switchFinder).value, isTrue);

      await tester.tap(find.text('SAVE SETTINGS'));
      await tester.pumpAndSettle();

      expect(find.text('Settings saved for Alex Smith'), findsOneWidget);

      final SharedPreferencesAsync prefs = SharedPreferencesAsync();
      expect(await prefs.getString(prefName), 'Alex Smith');
      expect(await prefs.getString(prefAddress), '10 Elm Road, Portsmouth');
      expect(await prefs.getString(prefEmail), 'alex@example.com');
      expect(await prefs.getBool(prefNewsletter), isTrue);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(const MaterialApp(home: SettingsView()));
      await tester.pumpAndSettle();

      expect(find.text('Alex Smith'), findsOneWidget);
      expect(find.text('10 Elm Road, Portsmouth'), findsOneWidget);
      expect(find.text('alex@example.com'), findsOneWidget);
      final Switch reopenedSwitch = tester.widget<Switch>(
        find.byKey(const Key('newsletter_switch')),
      );
      expect(reopenedSwitch.value, isTrue);
    });
  });
}
