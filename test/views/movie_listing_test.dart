import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/models/movie.dart';
import 'package:southsea_cinema/views/movie_listing.dart';

void main() {
  group('MovieListing widget tests', () {
    testWidgets('uses a Column for ticket details on a narrow screen',
        (WidgetTester tester) async {
      await tester.binding.setSurfaceSize(const Size(400, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        const MaterialApp(
          home: MovieListing(
            movie: Movie(
              id: 'test',
              title: 'Test Movie',
              synopsis: 'A test film.',
              ageRating: '15',
              screeningTime: 'Monday 16 Nov 2026, 18:00',
              price: 7.50,
              posterPath: 'assets/images/scarface.jpg',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final Finder ticketColumn = find.descendant(
        of: find.byType(LayoutBuilder),
        matching: find.byType(Column),
      );
      expect(ticketColumn, findsOneWidget);

      final Column column = tester.widget<Column>(ticketColumn);
      expect(column.crossAxisAlignment, CrossAxisAlignment.start);
      expect(
        find.descendant(
          of: ticketColumn,
          matching: find.byType(DropdownMenu<int>),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: ticketColumn,
          matching: find.text('Adult (£7.50)'),
        ),
        findsOneWidget,
      );
    });
  });
}
