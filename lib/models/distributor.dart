/// A company the store orders products from.
class Distributor {
  final String id;
  final String name;
  final String? email;
  final String? phone;
  final String? notes;

  Distributor({
    required this.id,
    required this.name,
    this.email,
    this.phone,
    this.notes,
  });

  factory Distributor.fromJson(Map<String, dynamic> json) => Distributor(
    id: json["id"],
    name: json["name"],
    email: json["email"],
    phone: json["phone"],
    notes: json["notes"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "email": email,
    "phone": phone,
    "notes": notes,
  };

  @override
  bool operator ==(Object other) => other is Distributor && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
