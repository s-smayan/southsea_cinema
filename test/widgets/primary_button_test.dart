import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/constants.dart';
import 'package:southsea_cinema/widgets/primary_button.dart';

void main() {
  group('PrimaryButton widget tests', () {
    testWidgets('PrimaryButton renders its label', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PrimaryButton(label: 'BOOK NOW', onPressed: () {}),
          ),
        ),
      );

      expect(find.text('BOOK NOW'), findsOneWidget);
    });

    testWidgets('PrimaryButton invokes onPressed when tapped',
        (WidgetTester tester) async {
      bool wasPressed = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PrimaryButton(
              label: 'BOOK NOW',
              onPressed: () {
                wasPressed = true;
              },
            ),
          ),
        ),
      );

      await tester.tap(find.text('BOOK NOW'));
      await tester.pump();

      expect(wasPressed, isTrue);
    });

    testWidgets('PrimaryButton keeps its brand color and square shape',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PrimaryButton(label: 'BOOK NOW', onPressed: () {}),
          ),
        ),
      );

      final ElevatedButton button =
          tester.widget<ElevatedButton>(find.byType(ElevatedButton));
      final ButtonStyle style = button.style!;
      expect(style.backgroundColor!.resolve(<WidgetState>{}), cinemaBrand);
      expect(style.foregroundColor!.resolve(<WidgetState>{}), cinemaFontWhite);
      final RoundedRectangleBorder shape =
          style.shape!.resolve(<WidgetState>{})! as RoundedRectangleBorder;
      expect(shape.borderRadius, BorderRadius.zero);
    });
  });
}
