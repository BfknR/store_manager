import '../models/collection.dart';
import '../models/game.dart';
import '../models/product.dart';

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
