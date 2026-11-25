/// Units of one product that arrived in a delivery.
class DeliveryLine {
  final String productId;
  final int receivedUnits;

  DeliveryLine({required this.productId, required this.receivedUnits});

  factory DeliveryLine.fromJson(Map<String, dynamic> json) => DeliveryLine(
    productId: json["productId"],
    receivedUnits: json["receivedUnits"],
  );

  Map<String, dynamic> toJson() => {
    "productId": productId,
    "receivedUnits": receivedUnits,
  };
}

/// What arrived from an order on one date. An order can have several.
class Delivery {
  final String id;
  final String orderId;
  final DateTime date;
  final String? notes;
  final List<DeliveryLine> lines;

  Delivery({
    required this.id,
    required this.orderId,
    required this.date,
    this.notes,
    required this.lines,
  });

  int get receivedUnits =>
      lines.fold(0, (sum, line) => sum + line.receivedUnits);

  factory Delivery.fromJson(Map<String, dynamic> json) => Delivery(
    id: json["id"],
    orderId: json["orderId"],
    date: DateTime.parse(json["date"]),
    notes: json["notes"],
    lines: [for (final line in json["lines"]) DeliveryLine.fromJson(line)],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "orderId": orderId,
    "date": date.toIso8601String(),
    "notes": notes,
    "lines": [for (final line in lines) line.toJson()],
  };

  @override
  bool operator ==(Object other) => other is Delivery && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
