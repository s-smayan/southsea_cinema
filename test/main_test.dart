import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/constants.dart';
import 'package:southsea_cinema/main.dart';
import 'package:southsea_cinema/repositories/theme_repository.dart';
import 'package:southsea_cinema/views/home_view.dart';
import 'package:southsea_cinema/views/movie_listing.dart';
import 'package:southsea_cinema/widgets/movie_card.dart';

void main() {
  setUp(() {
    rootBundle.clear();
    ThemeRepository.instance.themeMode.value = ThemeMode.dark;
  });

  group('App smoke tests', () {
    testWidgets('App applies and updates the selected theme',
        (WidgetTester tester) async {
      await tester.pumpWidget(const SouthseaCinemaApp());
      await tester.pumpAndSettle();

      MaterialApp app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(app.themeMode, ThemeMode.dark);
      expect(
        Theme.of(tester.element(find.byType(HomeView))).scaffoldBackgroundColor,
        cinemaBackground,
      );
      expect(
        Theme.of(tester.element(find.byType(HomeView)))
            .appBarTheme
            .backgroundColor,
        cinemaSurface,
      );

      ThemeRepository.instance.themeMode.value = ThemeMode.light;
      await tester.pumpAndSettle();

      app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(app.themeMode, ThemeMode.light);
      expect(
        Theme.of(tester.element(find.byType(HomeView))).scaffoldBackgroundColor,
        cinemaLightBackground,
      );
      expect(
        Theme.of(tester.element(find.byType(HomeView)))
            .appBarTheme
            .backgroundColor,
        cinemaLightSurface,
      );
      expect(
        Theme.of(tester.element(find.byType(HomeView))).colorScheme.onSurface,
        cinemaLightText,
      );
    });

    testWidgets('App displays HomeView as home', (WidgetTester tester) async {
      await tester.pumpWidget(const SouthseaCinemaApp());
      await tester.pumpAndSettle();

      expect(find.byType(HomeView), findsOneWidget);
      expect(find.text(appTitle), findsOneWidget);
    });

    testWidgets('Shows a loading indicator before films load',
        (WidgetTester tester) async {
      await tester.pumpWidget(const SouthseaCinemaApp());

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await tester.pumpAndSettle();

      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('Displays movie cards with titles and booking buttons',
        (WidgetTester tester) async {
      await tester.pumpWidget(const SouthseaCinemaApp());
      await tester.pumpAndSettle();

      expect(find.byType(MovieCard), findsWidgets);
      expect(find.text('Scarface'), findsOneWidget);
      expect(find.text('Fight Club'), findsOneWidget);
      expect(find.text('BOOK NOW'), findsWidgets);
    });

    testWidgets('Tapping BOOK NOW opens MovieListing and shows feedback',
        (WidgetTester tester) async {
      await tester.pumpWidget(const SouthseaCinemaApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text('BOOK NOW').first);
      await tester.pumpAndSettle();

      expect(find.byType(MovieListing), findsOneWidget);
      expect(find.text('SCARFACE (18)'), findsOneWidget);
      expect(find.text('Friday 13 Nov 2026, 19:30'), findsOneWidget);

      await tester.tap(find.text('ADD TO ORDER'));
      await tester.pump();

      expect(find.text('Added 1 tickets to the order'), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.byType(HomeView), findsOneWidget);
      expect(find.byType(MovieListing), findsNothing);

      await tester.tap(find.text('BOOK NOW').last);
      await tester.pumpAndSettle();

      expect(find.text('FIGHT CLUB (18)'), findsOneWidget);
      expect(find.text('Saturday 14 Nov 2026, 20:00'), findsOneWidget);
      expect(find.text('Added 1 tickets to the order'), findsNothing);
    });
  });

  group('Platform tests', () {
    test('Android is supported', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      expect(isSupportedPlatform(), isTrue);
      debugDefaultTargetPlatformOverride = null;
    });

    test('Other platforms are not supported', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      expect(isSupportedPlatform(), isFalse);
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      expect(isSupportedPlatform(), isFalse);
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      expect(isSupportedPlatform(), isFalse);
      debugDefaultTargetPlatformOverride = TargetPlatform.linux;
      expect(isSupportedPlatform(), isFalse);
      debugDefaultTargetPlatformOverride = null;
    });

    testWidgets('The unsupported platform screen explains what to do',
        (WidgetTester tester) async {
      await tester.pumpWidget(const UnsupportedPlatformApp());
      expect(find.textContaining('Android emulator'), findsOneWidget);
    });
  });
}
