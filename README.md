# Southsea Cinema

A Flutter app for browsing films, selecting tickets, and managing cinema bookings.

## Features

- Films are loaded from a JSON asset and displayed on the home page.
- Each movie listing shows film details and a ticket-quantity dropdown (1–5); selected tickets can be added to the basket.
- Checkout saves numbered bookings to SQLite. Past bookings are shown on the basket page.
- The customer profile includes name, address, email, and newsletter preference, saved with shared preferences.
- Light and dark mode can be selected in settings and is saved with shared preferences.

## Screenshots

![Home screen](screenshots/home.png)
![Basket and past bookings](screenshots/basket.png)
![Settings with dark mode](screenshots/settings.png)

## Screenshots

- Home / film list: _Screenshot placeholder_
- Movie listing / ticket selection: _Screenshot placeholder_
- Basket / past bookings: _Screenshot placeholder_
- Customer profile / theme setting: _Screenshot placeholder_

## Platform

The app runs on **Android only**, using an Android emulator or physical device.

## Setup and run

Install Flutter and configure an Android emulator or device, then run:

```bash
flutter pub get
flutter run
```

## Test and analyze

```bash
flutter test
dart analyze
```

## Project structure

```text
lib/
├── models/
├── repositories/
├── database/
├── views/
└── widgets/
test/  # Mirrors lib/
```
