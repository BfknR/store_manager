/// A sellable item: a booster, a display box, a deck…
class Product {
  final String id;
  final String name;
  final String gameId;
  final String? collectionId;

  /// Booster, Display, Deck, Bundle, Accessory…
  final String type;
  final String? imageUrl;
  final DateTime? releaseDate;
  final double distributorPrice;
  final double sellingPrice;

  /// Units physically in the store.
  final int stock;
  final int soldUnits;

  Product({
    required this.id,
    required this.name,
    required this.gameId,
    this.collectionId,
    required this.type,
    this.imageUrl,
    this.releaseDate,
    required this.distributorPrice,
    required this.sellingPrice,
    required this.stock,
    required this.soldUnits,
  });

  factory Product.fromJson(Map<String, dynamic> json) => Product(
    id: json["id"],
    name: json["name"],
    gameId: json["gameId"],
    collectionId: json["collectionId"],
    type: json["type"],
    imageUrl: json["imageUrl"],
    releaseDate: json["releaseDate"] == null
        ? null
        : DateTime.parse(json["releaseDate"]),
    distributorPrice: (json["distributorPrice"] as num).toDouble(),
    sellingPrice: (json["sellingPrice"] as num).toDouble(),
    stock: json["stock"],
    soldUnits: json["soldUnits"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "gameId": gameId,
    "collectionId": collectionId,
    "type": type,
    "imageUrl": imageUrl,
    "releaseDate": releaseDate?.toIso8601String(),
    "distributorPrice": distributorPrice,
    "sellingPrice": sellingPrice,
    "stock": stock,
    "soldUnits": soldUnits,
  };

  @override
  bool operator ==(Object other) => other is Product && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

/// Product types the app offers in the editing form.
const List<String> productTypes = [
  "Booster",
  "Display",
  "Deck",
  "Bundle",
  "Prerelease",
  "Accessory",
  "Other",
];
