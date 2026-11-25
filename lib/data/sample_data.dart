import 'dart:math';

import '../models/collection.dart';
import '../models/game.dart';
import '../models/product.dart';
import '../models/sale.dart';
import '../models/store_event.dart';

// Sample data used by the screens until Firebase is connected.
// Collection names are made up.

final List<Game> sampleGames = [
  Game(id: "mtg", name: "Magic"),
  Game(id: "pkm", name: "Pokémon"),
  Game(id: "op", name: "One Piece"),
  Game(id: "lor", name: "Lorcana"),
];

final List<Collection> sampleCollections = [
  Collection(
    id: "mtg-1",
    gameId: "mtg",
    name: "Echoes of the Rift",
    releaseDate: DateTime(2026, 9, 26),
  ),
  Collection(
    id: "mtg-2",
    gameId: "mtg",
    name: "Crown of Embers",
    releaseDate: DateTime(2026, 12, 5),
  ),
  Collection(
    id: "pkm-1",
    gameId: "pkm",
    name: "Stellar Tides",
    releaseDate: DateTime(2026, 11, 7),
  ),
  Collection(
    id: "op-1",
    gameId: "op",
    name: "Grand Voyage",
    releaseDate: DateTime(2026, 10, 17),
  ),
  Collection(
    id: "lor-1",
    gameId: "lor",
    name: "Whispering Woods",
    releaseDate: DateTime(2026, 8, 29),
  ),
];

final List<Product> sampleProducts = [
  Product(
    id: "p1",
    name: "Echoes of the Rift - Play Booster",
    gameId: "mtg",
    collectionId: "mtg-1",
    type: "Booster",
    releaseDate: DateTime(2026, 9, 26),
    distributorPrice: 4.10,
    sellingPrice: 6.00,
    stock: 42,
    soldUnits: 90,
  ),
  Product(
    id: "p2",
    name: "Echoes of the Rift - Play Booster Display",
    gameId: "mtg",
    collectionId: "mtg-1",
    type: "Display",
    releaseDate: DateTime(2026, 9, 26),
    distributorPrice: 128.00,
    sellingPrice: 170.00,
    stock: 3,
    soldUnits: 5,
  ),
  Product(
    id: "p3",
    name: "Crown of Embers - Prerelease Pack",
    gameId: "mtg",
    collectionId: "mtg-2",
    type: "Prerelease",
    releaseDate: DateTime(2026, 11, 28),
    distributorPrice: 24.00,
    sellingPrice: 32.00,
    stock: 0,
    soldUnits: 0,
  ),
  Product(
    id: "p4",
    name: "Stellar Tides - Booster",
    gameId: "pkm",
    collectionId: "pkm-1",
    type: "Booster",
    releaseDate: DateTime(2026, 11, 7),
    distributorPrice: 3.20,
    sellingPrice: 5.00,
    stock: 60,
    soldUnits: 34,
  ),
  Product(
    id: "p5",
    name: "Stellar Tides - Elite Trainer Box",
    gameId: "pkm",
    collectionId: "pkm-1",
    type: "Bundle",
    releaseDate: DateTime(2026, 11, 7),
    distributorPrice: 38.00,
    sellingPrice: 55.00,
    stock: 6,
    soldUnits: 4,
  ),
  Product(
    id: "p6",
    name: "Grand Voyage - Booster",
    gameId: "op",
    collectionId: "op-1",
    type: "Booster",
    releaseDate: DateTime(2026, 10, 17),
    distributorPrice: 2.90,
    sellingPrice: 4.50,
    stock: 24,
    soldUnits: 48,
  ),
  Product(
    id: "p7",
    name: "Grand Voyage - Starter Deck",
    gameId: "op",
    collectionId: "op-1",
    type: "Deck",
    releaseDate: DateTime(2026, 10, 17),
    distributorPrice: 9.50,
    sellingPrice: 14.00,
    stock: 8,
    soldUnits: 7,
  ),
  Product(
    id: "p8",
    name: "Whispering Woods - Booster",
    gameId: "lor",
    collectionId: "lor-1",
    type: "Booster",
    releaseDate: DateTime(2026, 8, 29),
    distributorPrice: 3.60,
    sellingPrice: 5.50,
    stock: 15,
    soldUnits: 21,
  ),
  Product(
    id: "p9",
    name: "Card Sleeves (100)",
    gameId: "mtg",
    type: "Accessory",
    distributorPrice: 5.00,
    sellingPrice: 9.00,
    stock: 30,
    soldUnits: 12,
  ),
];

Game? gameById(String id) {
  for (final game in sampleGames) {
    if (game.id == id) return game;
  }
  return null;
}

Collection? collectionById(String? id) {
  for (final collection in sampleCollections) {
    if (collection.id == id) return collection;
  }
  return null;
}

/// Adds [product], or replaces the one with the same id. In memory only.
void saveProduct(Product product) {
  final index = sampleProducts.indexWhere((p) => p.id == product.id);
  if (index == -1) {
    sampleProducts.add(product);
  } else {
    sampleProducts[index] = product;
  }
}

/// Removes the product with [id]. In memory only.
void deleteProduct(String id) {
  sampleProducts.removeWhere((p) => p.id == id);
}

// ---------- Events ----------

// Release events are not listed here: they come from product release dates.
final List<StoreEvent> sampleEvents = [
  StoreEvent(
    id: "e1",
    title: "Commander Night",
    type: "Tournament",
    gameId: "mtg",
    start: DateTime(2026, 11, 2, 19, 0),
    end: DateTime(2026, 11, 2, 23, 0),
  ),
  StoreEvent(
    id: "e2",
    title: "Distributor delivery",
    type: "Other",
    start: DateTime(2026, 11, 2, 10, 0),
    end: DateTime(2026, 11, 2, 11, 0),
    notes: "Check the order against the invoice.",
  ),
  StoreEvent(
    id: "e3",
    title: "Pokémon League",
    type: "Tournament",
    gameId: "pkm",
    start: DateTime(2026, 11, 4, 17, 30),
    end: DateTime(2026, 11, 4, 20, 0),
    repeatsWeekly: true,
  ),
  StoreEvent(
    id: "e4",
    title: "Friday Night Magic",
    type: "Tournament",
    gameId: "mtg",
    start: DateTime(2026, 11, 6, 18, 0),
    end: DateTime(2026, 11, 6, 22, 0),
    repeatsWeekly: true,
    notes: "8 players max. 1 booster per player.",
  ),
  StoreEvent(
    id: "e5",
    title: "One Piece Store Tournament",
    type: "Tournament",
    gameId: "op",
    start: DateTime(2026, 11, 21, 10, 0),
    end: DateTime(2026, 11, 21, 14, 0),
  ),
  StoreEvent(
    id: "e6",
    title: "Lorcana Casual Day",
    type: "Tournament",
    gameId: "lor",
    start: DateTime(2026, 11, 26, 18, 0),
    end: DateTime(2026, 11, 26, 21, 0),
  ),
  StoreEvent(
    id: "e7",
    title: "Crown of Embers Prerelease",
    type: "Tournament",
    gameId: "mtg",
    start: DateTime(2026, 11, 28, 10, 0),
    end: DateTime(2026, 11, 28, 20, 0),
    notes: "6 boosters per player (Prerelease Pack).",
  ),
  StoreEvent(
    id: "e8",
    title: "Inventory count",
    type: "Other",
    start: DateTime(2026, 11, 30),
    allDay: true,
  ),
  StoreEvent(
    id: "e9",
    title: "Christmas Tournament",
    type: "Tournament",
    gameId: "mtg",
    start: DateTime(2026, 12, 19, 16, 0),
    end: DateTime(2026, 12, 19, 21, 0),
  ),
];

/// All-day release events built from products that have a release date.
List<StoreEvent> productReleaseEvents() => [
  for (final product in sampleProducts)
    if (product.releaseDate != null)
      StoreEvent(
        id: "release-${product.id}",
        title: product.name,
        type: "Release",
        gameId: product.gameId,
        start: product.releaseDate!,
        allDay: true,
        productId: product.id,
      ),
];

/// Events on [day]: stored events (including weekly repeats) and product
/// releases. All-day events first, then by start time.
List<StoreEvent> eventsForDay(DateTime day) {
  final events = [
    for (final event in sampleEvents)
      if (event.occursOn(day)) event.onDay(day),
    for (final event in productReleaseEvents())
      if (event.occursOn(day)) event,
  ];
  events.sort((a, b) {
    if (a.allDay != b.allDay) return a.allDay ? -1 : 1;
    return a.start.compareTo(b.start);
  });
  return events;
}

/// Removes the event with [id] (all repeats of a weekly event). In memory only.
void deleteEvent(String id) {
  sampleEvents.removeWhere((e) => e.id == id);
}

/// Adds [event], or replaces the one with the same id. In memory only.
void saveEvent(StoreEvent event) {
  final index = sampleEvents.indexWhere((e) => e.id == event.id);
  if (index == -1) {
    sampleEvents.add(event);
  } else {
    sampleEvents[index] = event;
  }
}

/// The stored event with [id] (for weekly events, the original with its
/// first date), or null for release events and unknown ids.
StoreEvent? storedEventById(String id) {
  for (final event in sampleEvents) {
    if (event.id == id) return event;
  }
  return null;
}

// ---------- Sales ----------

/// Generated sales from Jan 1, 2025 to today, until SumUp is connected.
/// More sales on Fridays and weekends, and in the two weeks after a
/// release. A product is only sold from its release date.
final List<Sale> sampleSales = generateSampleSales();

List<Sale> generateSampleSales() {
  final random = Random(42); // Same sales every time the app starts.
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final sales = <Sale>[];
  for (
    var day = DateTime(2025, 1, 1);
    !day.isAfter(today);
    day = DateTime(day.year, day.month, day.day + 1)
  ) {
    final busy = switch (day.weekday) {
      DateTime.friday => 2.5,
      DateTime.saturday => 2.0,
      DateTime.sunday => 1.3,
      _ => 1.0,
    };
    for (final product in sampleProducts) {
      final release = product.releaseDate;
      if (release != null && day.isBefore(release)) continue;
      final isLaunch = release != null && day.difference(release).inDays < 14;
      final factor = busy * (isLaunch ? 2 : 1);
      final units = sampleUnits(random, product.type, factor);
      if (units == 0) continue;
      sales.add(
        Sale(
          id: "s${sales.length + 1}",
          productId: product.id,
          date: DateTime(day.year, day.month, day.day, 10 + random.nextInt(10)),
          units: units,
          unitPrice: product.sellingPrice,
          unitCost: product.distributorPrice,
        ),
      );
    }
  }
  return sales;
}

/// Units of one product sold in a day, by product type.
int sampleUnits(Random random, String type, double factor) {
  switch (type) {
    case "Booster":
      return random.nextInt((3 * factor).round() + 1);
    case "Display":
    case "Bundle":
      return random.nextDouble() < 0.06 * factor ? 1 : 0;
    case "Deck":
    case "Prerelease":
      return random.nextDouble() < 0.25 * factor ? 1 + random.nextInt(2) : 0;
    default:
      return random.nextDouble() < 0.4 * factor ? 1 + random.nextInt(2) : 0;
  }
}

/// Sales between [from] (included) and [to] (not included).
List<Sale> salesBetween(DateTime from, DateTime to) => [
  for (final sale in sampleSales)
    if (!sale.date.isBefore(from) && sale.date.isBefore(to)) sale,
];

Product? productById(String id) {
  for (final product in sampleProducts) {
    if (product.id == id) return product;
  }
  return null;
}
