/// One product in an order: how many were asked for and at what cost.
class OrderLine {
  final String productId;
  final int orderedUnits;

  /// What this distributor charges for one unit.
  final double unitCost;

  OrderLine({
    required this.productId,
    required this.orderedUnits,
    required this.unitCost,
  });

  factory OrderLine.fromJson(Map<String, dynamic> json) => OrderLine(
    productId: json["productId"],
    orderedUnits: json["orderedUnits"],
    unitCost: (json["unitCost"] as num).toDouble(),
  );

  Map<String, dynamic> toJson() => {
    "productId": productId,
    "orderedUnits": orderedUnits,
    "unitCost": unitCost,
  };
}

/// Products asked to a distributor. What arrives is recorded in deliveries,
/// so the order keeps what the distributor didn't send.
class Order {
  final String id;

  /// Optional name to recognise the order, e.g. "First order of Delta
  /// Reign". Without one, the order is shown by its distributor and date.
  final String? title;
  final String distributorId;
  final DateTime orderDate;
  final DateTime? expectedDate;
  final String? notes;
  final List<OrderLine> lines;

  Order({
    required this.id,
    this.title,
    required this.distributorId,
    required this.orderDate,
    this.expectedDate,
    this.notes,
    required this.lines,
  });

  int get orderedUnits => lines.fold(0, (sum, line) => sum + line.orderedUnits);

  double get total =>
      lines.fold(0.0, (sum, line) => sum + line.orderedUnits * line.unitCost);

  factory Order.fromJson(Map<String, dynamic> json) => Order(
    id: json["id"],
    title: json["title"],
    distributorId: json["distributorId"],
    orderDate: DateTime.parse(json["orderDate"]),
    expectedDate: json["expectedDate"] == null
        ? null
        : DateTime.parse(json["expectedDate"]),
    notes: json["notes"],
    lines: [for (final line in json["lines"]) OrderLine.fromJson(line)],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "title": title,
    "distributorId": distributorId,
    "orderDate": orderDate.toIso8601String(),
    "expectedDate": expectedDate?.toIso8601String(),
    "notes": notes,
    "lines": [for (final line in lines) line.toJson()],
  };

  @override
  bool operator ==(Object other) => other is Order && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
