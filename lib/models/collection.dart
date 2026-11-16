/// A set or expansion that belongs to a [Game].
class Collection {
  final String id;
  final String gameId;
  final String name;
  final DateTime? releaseDate;

  Collection({
    required this.id,
    required this.gameId,
    required this.name,
    this.releaseDate,
  });

  factory Collection.fromJson(Map<String, dynamic> json) => Collection(
    id: json["id"],
    gameId: json["gameId"],
    name: json["name"],
    releaseDate: json["releaseDate"] == null
        ? null
        : DateTime.parse(json["releaseDate"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "gameId": gameId,
    "name": name,
    "releaseDate": releaseDate?.toIso8601String(),
  };

  @override
  bool operator ==(Object other) => other is Collection && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
