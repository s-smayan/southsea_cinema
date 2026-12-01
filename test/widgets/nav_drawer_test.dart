import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/widgets/nav_drawer.dart';

Widget buildTestApp() {
  return MaterialApp(
    initialRoute: '/home',
    routes: {
      '/home': (BuildContext context) => Scaffold(
            appBar: AppBar(title: const Text('Home page')),
            drawer: const NavDrawer(),
            body: const Text('Selected route: /home'),
          ),
      '/': (BuildContext context) =>
          const Scaffold(body: Text('Selected route: /')),
      '/basket': (BuildContext context) =>
          const Scaffold(body: Text('Selected route: /basket')),
      '/settings': (BuildContext context) =>
          const Scaffold(body: Text('Selected route: /settings')),
    },
  );
}

void main() {
  group('NavDrawer widget tests', () {
    testWidgets('close button closes the drawer', (WidgetTester tester) async {
      await tester.pumpWidget(buildTestApp());
      await tester.tap(find.byTooltip('Open navigation menu'));
      await tester.pumpAndSettle();

      expect(find.byType(Drawer), findsOneWidget);

      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();

      expect(find.byType(Drawer), findsNothing);
      expect(find.text('Selected route: /home'), findsOneWidget);
    });

    testWidgets('tapping Home navigates to the home route',
        (WidgetTester tester) async {
      await tester.pumpWidget(buildTestApp());
      await tester.tap(find.byTooltip('Open navigation menu'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();

      expect(find.text('Selected route: /'), findsOneWidget);
      expect(find.byType(Drawer), findsNothing);
    });

    testWidgets('tapping My Basket navigates to the basket route',
        (WidgetTester tester) async {
      await tester.pumpWidget(buildTestApp());
      await tester.tap(find.byTooltip('Open navigation menu'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('My Basket'));
      await tester.pumpAndSettle();

      expect(find.text('Selected route: /basket'), findsOneWidget);
      expect(find.byType(Drawer), findsNothing);
    });

    testWidgets('tapping My Settings navigates to the settings route',
        (WidgetTester tester) async {
      await tester.pumpWidget(buildTestApp());
      await tester.tap(find.byTooltip('Open navigation menu'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('My Settings'));
      await tester.pumpAndSettle();

      expect(find.text('Selected route: /settings'), findsOneWidget);
      expect(find.byType(Drawer), findsNothing);
    });
  });
}
