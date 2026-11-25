/// A sellable item: a booster, a display box, a deck…
class Product {
  final String id;
  final String name;
  final String categoryId;
  final String? collectionId;

  /// Booster, Display, Deck, Bundle, Accessory…
  final String type;
  final String? imageUrl;
  final DateTime? releaseDate;
  final double distributorPrice;
  final double sellingPrice;

  /// Units physically in the store. Deliveries add to it, sales take
  /// from it, and it can be corrected by hand in A04.
  final int stock;

  Product({
    required this.id,
    required this.name,
    required this.categoryId,
    this.collectionId,
    required this.type,
    this.imageUrl,
    this.releaseDate,
    required this.distributorPrice,
    required this.sellingPrice,
    required this.stock,
  });

  /// A copy with a new stock and, optionally, a new distributor price.
  Product withStock(int newStock, {double? newDistributorPrice}) => Product(
    id: id,
    name: name,
    categoryId: categoryId,
    collectionId: collectionId,
    type: type,
    imageUrl: imageUrl,
    releaseDate: releaseDate,
    distributorPrice: newDistributorPrice ?? distributorPrice,
    sellingPrice: sellingPrice,
    stock: newStock,
  );

  factory Product.fromJson(Map<String, dynamic> json) => Product(
    id: json["id"],
    name: json["name"],
    categoryId: json["categoryId"],
    collectionId: json["collectionId"],
    type: json["type"],
    imageUrl: json["imageUrl"],
    releaseDate: json["releaseDate"] == null
        ? null
        : DateTime.parse(json["releaseDate"]),
    distributorPrice: (json["distributorPrice"] as num).toDouble(),
    sellingPrice: (json["sellingPrice"] as num).toDouble(),
    stock: json["stock"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "categoryId": categoryId,
    "collectionId": collectionId,
    "type": type,
    "imageUrl": imageUrl,
    "releaseDate": releaseDate?.toIso8601String(),
    "distributorPrice": distributorPrice,
    "sellingPrice": sellingPrice,
    "stock": stock,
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
