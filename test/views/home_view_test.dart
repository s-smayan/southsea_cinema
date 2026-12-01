import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/views/home_view.dart';

void main() {
  group('HomeView widget tests', () {
    testWidgets('shows an error message when films fail to load',
        (WidgetTester tester) async {
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMessageHandler('flutter/assets',
          (ByteData? message) async {
        return null;
      });
      addTearDown(
        () => messenger.setMockMessageHandler('flutter/assets', null),
      );

      await tester.pumpWidget(const MaterialApp(home: HomeView()));
      await tester.pumpAndSettle();

      expect(find.textContaining('Could not load the films:'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });
  });
}
