/// A set or expansion that belongs to a [ProductCategory].
class Collection {
  final String id;
  final String categoryId;
  final String name;
  final DateTime? releaseDate;

  Collection({
    required this.id,
    required this.categoryId,
    required this.name,
    this.releaseDate,
  });

  factory Collection.fromJson(Map<String, dynamic> json) => Collection(
    id: json["id"],
    categoryId: json["categoryId"],
    name: json["name"],
    releaseDate: json["releaseDate"] == null
        ? null
        : DateTime.parse(json["releaseDate"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "categoryId": categoryId,
    "name": name,
    "releaseDate": releaseDate?.toIso8601String(),
  };

  @override
  bool operator ==(Object other) => other is Collection && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
