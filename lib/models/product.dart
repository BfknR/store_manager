/// A sellable item: a booster, a display box, a deck…
/// Stock is not tracked here: the store manages it in SumUp.
class Product {
  final String id;
  final String name;
  final String categoryId;
  final String? collectionId;

  /// Booster, Display, Deck, Bundle, Accessory…
  final String type;

  /// The number under the barcode, stored as 8 or 13 digits (see
  /// utils/ean.dart). Optional, but no two products share one.
  final String? ean;
  final String? imageUrl;
  final DateTime? releaseDate;
  final double distributorPrice;
  final double sellingPrice;

  Product({
    required this.id,
    required this.name,
    required this.categoryId,
    this.collectionId,
    required this.type,
    this.ean,
    this.imageUrl,
    this.releaseDate,
    required this.distributorPrice,
    required this.sellingPrice,
  });

  /// A copy with a new distributor price.
  Product withDistributorPrice(double newDistributorPrice) => Product(
    id: id,
    name: name,
    categoryId: categoryId,
    collectionId: collectionId,
    type: type,
    ean: ean,
    imageUrl: imageUrl,
    releaseDate: releaseDate,
    distributorPrice: newDistributorPrice,
    sellingPrice: sellingPrice,
  );

  factory Product.fromJson(Map<String, dynamic> json) => Product(
    id: json["id"],
    name: json["name"],
    categoryId: json["categoryId"],
    collectionId: json["collectionId"],
    type: json["type"],
    ean: json["ean"],
    imageUrl: json["imageUrl"],
    releaseDate: json["releaseDate"] == null
        ? null
        : DateTime.parse(json["releaseDate"]),
    distributorPrice: (json["distributorPrice"] as num).toDouble(),
    sellingPrice: (json["sellingPrice"] as num).toDouble(),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "categoryId": categoryId,
    "collectionId": collectionId,
    "type": type,
    "ean": ean,
    "imageUrl": imageUrl,
    "releaseDate": releaseDate?.toIso8601String(),
    "distributorPrice": distributorPrice,
    "sellingPrice": sellingPrice,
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
