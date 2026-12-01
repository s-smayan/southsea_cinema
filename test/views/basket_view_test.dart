import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/constants.dart';
import 'package:southsea_cinema/database/cinema_db.dart';
import 'package:southsea_cinema/models/basket_item.dart';
import 'package:southsea_cinema/models/booking.dart';
import 'package:southsea_cinema/models/movie.dart';
import 'package:southsea_cinema/repositories/basket_repository.dart';
import 'package:southsea_cinema/views/basket_view.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

const Movie testMovie = Movie(
  id: 'test',
  title: 'Test Movie',
  synopsis: 'A test film.',
  ageRating: '15',
  screeningTime: 'Monday 16 Nov 2026, 18:00',
  price: 10.0,
  posterPath: 'assets/images/scarface.jpg',
);

const Movie secondMovie = Movie(
  id: 'second',
  title: 'Second Movie',
  synopsis: 'Another test film.',
  ageRating: '12A',
  screeningTime: 'Tuesday 17 Nov 2026, 18:00',
  price: 8.0,
  posterPath: 'assets/images/fight_club.jpg',
);

const Movie thirdMovie = Movie(
  id: 'third',
  title: 'Third Movie',
  synopsis: 'A third test film.',
  ageRating: 'PG',
  screeningTime: 'Wednesday 18 Nov 2026, 18:00',
  price: 6.0,
  posterPath: 'assets/images/scarface.jpg',
);

void main() {
  setUp(() async {
    BasketRepository.instance.clear();
    sqfliteFfiInit();
    final Database database = await databaseFactoryFfiNoIsolate.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: CinemaDatabase.instance.createTables,
      ),
    );
    CinemaDatabase.instance.setDatabase(database);
  });

  tearDown(() async {
    await CinemaDatabase.instance.close();
  });

  group('BasketView widget tests', () {
    testWidgets('uses light theme colors for basket and booking content',
        (WidgetTester tester) async {
      await tester.runAsync(() async {
        await CinemaDatabase.instance.insertBooking(
          const Booking(
            bookingNumber: 1001,
            summary: '1 x Test Movie',
            total: 10.0,
            date: '01/12/2026 10:00',
          ),
        );
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData.light().copyWith(
              scaffoldBackgroundColor: cinemaLightBackground,
              colorScheme: const ColorScheme.light(
                primary: cinemaBrand,
                surface: cinemaLightSurface,
                onSurface: cinemaLightText,
                onSurfaceVariant: cinemaLightFontMuted,
              ),
            ),
            home: const BasketView(),
          ),
        );
        await tester.pumpAndSettle();
      });
      await tester.pump();

      final Text emptyBasket = tester.widget<Text>(
        find.text('Your basket is empty'),
      );
      expect(emptyBasket.style?.color, cinemaLightFontMuted);

      final Card bookingCard = tester.widget<Card>(find.byType(Card));
      expect(bookingCard.color, cinemaLightSurface);

      final Text bookingDate = tester.widget<Text>(
        find.text('01/12/2026 10:00'),
      );
      expect(bookingDate.style?.color, cinemaLightFontMuted);

      final Text pastBookingsHeading = tester.widget<Text>(
        find.text('Past bookings'),
      );
      expect(pastBookingsHeading.style?.color, cinemaLightText);
    });

    testWidgets('shows empty basket and no past bookings',
        (WidgetTester tester) async {
      await tester.runAsync(() async {
        await tester.pumpWidget(const MaterialApp(home: BasketView()));
        await tester.pumpAndSettle();
      });
      await tester.pump();

      expect(find.text('Your basket is empty'), findsOneWidget);
      expect(find.text('No past bookings yet'), findsOneWidget);
      expect(find.text('CHECKOUT'), findsNothing);
    });

    testWidgets('renders tickets and removes them when delete pressed',
        (WidgetTester tester) async {
      BasketRepository.instance.addItem(
        const BasketItem(movie: testMovie, quantity: 2),
      );

      await tester.runAsync(() async {
        await tester.pumpWidget(const MaterialApp(home: BasketView()));
        await tester.pumpAndSettle();
      });
      await tester.pump();

      expect(find.text('Your basket'), findsOneWidget);
      expect(find.text('2 x Test Movie'), findsOneWidget);
      expect(find.text('£20.00'), findsWidgets);
      expect(find.text('CHECKOUT'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.delete_outline));
      await tester.pump();

      expect(find.text('Your basket is empty'), findsOneWidget);
    });

    testWidgets('deleting the middle film keeps the other two',
        (WidgetTester tester) async {
      BasketRepository.instance.addItem(
        const BasketItem(movie: testMovie, quantity: 1),
      );
      BasketRepository.instance.addItem(
        const BasketItem(movie: secondMovie, quantity: 1),
      );
      BasketRepository.instance.addItem(
        const BasketItem(movie: thirdMovie, quantity: 1),
      );

      await tester.runAsync(() async {
        await tester.pumpWidget(const MaterialApp(home: BasketView()));
        await tester.pumpAndSettle();
      });
      await tester.pump();

      expect(find.text('1 x Test Movie'), findsOneWidget);
      expect(find.text('1 x Second Movie'), findsOneWidget);
      expect(find.text('1 x Third Movie'), findsOneWidget);

      await tester.tap(find.byKey(const Key('delete_button_1')));
      await tester.pump();

      expect(find.text('1 x Test Movie'), findsOneWidget);
      expect(find.text('1 x Second Movie'), findsNothing);
      expect(find.text('1 x Third Movie'), findsOneWidget);
      expect(BasketRepository.instance.getItems().length, 2);
    });

    testWidgets('checkout saves a booking, clears basket and lists it',
        (WidgetTester tester) async {
      BasketRepository.instance.addItem(
        const BasketItem(movie: testMovie, quantity: 2),
      );

      await tester.runAsync(() async {
        await tester.pumpWidget(const MaterialApp(home: BasketView()));
        await tester.pumpAndSettle();
      });
      await tester.pump();

      await tester.runAsync(() async {
        await tester.tap(find.text('CHECKOUT'));
        await tester.pumpAndSettle();
      });
      await tester.pump();

      final List<Booking>? bookings = await tester.runAsync(() async {
        return await CinemaDatabase.instance.getAllBookings();
      });

      expect(bookings, isNotNull);
      if (bookings != null) {
        expect(bookings.length, 1);
        expect(bookings[0].bookingNumber, 1001);
        expect(bookings[0].summary, '2 x Test Movie');
        expect(bookings[0].total, 20.0);
      }
      expect(BasketRepository.instance.getItems(), isEmpty);
      expect(find.text('Booking 1001 saved'), findsOneWidget);
      expect(find.text('Booking #1001'), findsOneWidget);
    });

    testWidgets('checkout keeps the basket when saving fails',
        (WidgetTester tester) async {
      BasketRepository.instance.addItem(
        const BasketItem(movie: testMovie, quantity: 2),
      );

      await tester.runAsync(() async {
        final Database database = await CinemaDatabase.instance.database;
        await database.execute('DROP TABLE bookings');
      });

      await tester.runAsync(() async {
        await tester.pumpWidget(const MaterialApp(home: BasketView()));
        await tester.pumpAndSettle();
      });
      await tester.pump();

      await tester.runAsync(() async {
        await tester.tap(find.text('CHECKOUT'));
        await tester.pumpAndSettle();
      });
      await tester.pump();

      expect(BasketRepository.instance.getItems().length, 1);
      expect(find.text('2 x Test Movie'), findsOneWidget);
      expect(
        find.textContaining('Could not save your booking'),
        findsOneWidget,
      );
    });

    testWidgets('past bookings are listed with the newest first',
        (WidgetTester tester) async {
      await tester.runAsync(() async {
        await CinemaDatabase.instance.insertBooking(
          const Booking(
            bookingNumber: 1001,
            summary: '1 x Fight Club',
            total: 7.50,
            date: '01/12/2026 10:00',
          ),
        );
        await CinemaDatabase.instance.insertBooking(
          const Booking(
            bookingNumber: 1002,
            summary: '2 x Scarface',
            total: 15.00,
            date: '01/12/2026 11:00',
          ),
        );
        await tester.pumpWidget(const MaterialApp(home: BasketView()));
        await tester.pumpAndSettle();
      });
      await tester.pump();

      expect(find.text('Booking #1002'), findsOneWidget);
      expect(find.text('Booking #1001'), findsOneWidget);
      final double newestY = tester.getTopLeft(find.text('Booking #1002')).dy;
      final double oldestY = tester.getTopLeft(find.text('Booking #1001')).dy;
      expect(newestY, lessThan(oldestY));
    });
  });
}