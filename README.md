# Store Manager

Flutter app (iOS and Android) for a card-game store to track orders to distributors: what was ordered, what arrived in each delivery, and what is still missing.

Built for **El Encuentro**, a hobby store whose distributors often ship incomplete orders and only charge for what they send, so nothing kept track of what never arrived. Started as my final project for a Flutter course, built for a real client.

## Features

- **Orders and deliveries:** ordered, received and pending units per product, with filters by distributor, date and product.
- **Fast product entry:** find products by name or EAN barcode, or create them while making an order.
- **Calendar:** product releases and tournaments, with the units each one needs.
- **Catalog:** products grouped by category and collection.
- **Stores and members:** users join their store once with a code; each store's data is private to its members.

## Architecture

- **Repository pattern.** Each data type has an abstract repository (`lib/repositories/*_repository.dart`) with a Firestore implementation, so screens never talk to Firebase directly.
- **Security rules as the backend.** `firestore.rules` makes sure a user only reads and writes the store they belong to. Join codes can be read only by their exact value, never listed, and new members can only join as staff.
- **Anonymous sign-in first.** Firebase anonymous auth gives every user a real id from day one, and can later be linked to email and password without losing data.
- **Tested logic.** Pure Dart logic (EAN validation, stock calculations, order filtering, product search) lives in `lib/utils` and is covered by unit tests in `test/`.

## Stack

Flutter · Dart · Firebase Auth · Cloud Firestore · table_calendar

## Running it

```bash
flutter pub get
flutter test   # unit tests
flutter run
```

Status: in active development.
