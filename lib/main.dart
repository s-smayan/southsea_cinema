import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:southsea_cinema/constants.dart';
import 'package:southsea_cinema/repositories/theme_repository.dart';
import 'package:southsea_cinema/views/basket_view.dart';
import 'package:southsea_cinema/views/home_view.dart';
import 'package:southsea_cinema/views/settings_view.dart';

final ThemeData _darkTheme = ThemeData.dark().copyWith(
  scaffoldBackgroundColor: cinemaBackground,
  colorScheme: ColorScheme.fromSeed(
    seedColor: cinemaBrand,
    primary: cinemaBrand,
    surface: cinemaSurface,
  ).copyWith(
    onSurface: cinemaFontWhite,
    onSurfaceVariant: cinemaFontMuted,
  ),
  appBarTheme: const AppBarTheme(
    backgroundColor: cinemaSurface,
    iconTheme: IconThemeData(color: cinemaBrand),
    titleTextStyle: cinemaHeaderStyle,
    elevation: 0,
  ),
);

final ThemeData _lightTheme = ThemeData.light().copyWith(
  scaffoldBackgroundColor: cinemaLightBackground,
  colorScheme: ColorScheme.fromSeed(
    seedColor: cinemaBrand,
    brightness: Brightness.light,
    primary: cinemaBrand,
    surface: cinemaLightSurface,
  ).copyWith(
    onSurface: cinemaLightText,
    onSurfaceVariant: cinemaLightFontMuted,
  ),
  appBarTheme: AppBarTheme(
    backgroundColor: cinemaLightSurface,
    iconTheme: const IconThemeData(color: cinemaBrand),
    titleTextStyle: cinemaHeaderStyle.copyWith(color: cinemaLightText),
    elevation: 0,
  ),
);

bool isSupportedPlatform() {
  if (kIsWeb) {
    return false;
  }
  if (defaultTargetPlatform == TargetPlatform.android) {
    return true;
  }
  return false;
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (isSupportedPlatform()) {
    await ThemeRepository.instance.loadThemeMode();
    runApp(const SouthseaCinemaApp());
  } else {
    runApp(const UnsupportedPlatformApp());
  }
}

class SouthseaCinemaApp extends StatelessWidget {
  const SouthseaCinemaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeRepository.instance.themeMode,
      builder: (BuildContext context, ThemeMode themeMode, Widget? child) {
        return MaterialApp(
          title: "Southsea Cinema & Arts Centre",
          debugShowCheckedModeBanner: false,
          theme: _lightTheme,
          darkTheme: _darkTheme,
          themeMode: themeMode,
          initialRoute: '/',
          routes: {
            '/': (context) => const HomeView(),
            '/basket': (context) => const BasketView(),
            '/settings': (context) => const SettingsView(),
          },
        );
      },
    );
  }
}

class UnsupportedPlatformApp extends StatelessWidget {
  const UnsupportedPlatformApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(24.0),
            child: Text(
              'This app saves bookings with SQLite and is set up to run on '
              'Android only. Stop the app and run it on an Android emulator '
              'or device instead.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}
