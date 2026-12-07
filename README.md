<p align="center">
  <img src="docs/logo.svg" width="120" alt="Store Manager logo">
</p>

<h1 align="center">Store Manager</h1>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.47-02569B?logo=flutter&logoColor=white" alt="Flutter 3.47">
  <img src="https://img.shields.io/badge/Dart-3.13-0175C2?logo=dart&logoColor=white" alt="Dart 3.13">
  <img src="https://img.shields.io/badge/Firebase-Auth%20%C2%B7%20Firestore-FFCA28?logo=firebase&logoColor=black" alt="Firebase Auth and Firestore">
  <img src="https://img.shields.io/badge/platforms-iOS%20%C2%B7%20Android%20%C2%B7%20Web-1C406D" alt="Platforms: iOS, Android and web">
  <a href="https://storemanager.ajproductions.dev"><img src="https://img.shields.io/badge/demo-live-2E7D32" alt="Live demo"></a>
  <img src="https://img.shields.io/badge/status-in%20development-CA0013" alt="Status: in development">
</p>

Flutter app (iOS, Android and web) for a card-game store to track orders to distributors: what was ordered, what arrived in each delivery, and what is still missing.

Built for **El Encuentro**, a hobby store whose distributors often ship incomplete orders and only charge for what they send, so nothing kept track of what never arrived. Started as my final project for a Flutter course, built for a real client.

## Try the demo

Open **[storemanager.ajproductions.dev](https://storemanager.ajproductions.dev)**, tap **Continue as guest** and enter the store code **`DEMO`**.

The demo store is filled with sample products, orders and events. It's shared by everyone who opens the demo, so feel free to add or change things, but don't enter anything real. The real store's data is separate and private.

The demo puts itself back to the sample data once a day, with dates moved to the current week so there are always orders on their way and upcoming tournaments. To start over sooner, use **Settings → Reset demo**.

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

The web build runs on port 8080, the local port the Firebase API key allows:

```bash
flutter run -d chrome --web-port 8080
```

Every push to `main` builds the web app and publishes it to the demo with GitHub Actions (`.github/workflows/deploy-web.yml`).

The sample data lives in `assets/sample_data.json`. To reset the demo store from a computer (with a Google account that can write to the project's Firestore), drop `--dry-run` once the preview looks right:

```bash
FIRESTORE_TOKEN=$(gcloud auth print-access-token) dart run tool/reset_demo.dart --dry-run
```

Status: in active development.

## License

All rights reserved. The code is public to read as a portfolio sample, not for reuse. El Encuentro has permission to use the app. See [LICENSE](LICENSE).
