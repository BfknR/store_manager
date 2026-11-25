/// Units of one product sold at the till. Prices are kept as they were
/// at the time of the sale, so later price changes don't rewrite history.
class Sale {
  final String id;
  final String productId;
  final DateTime date;
  final int units;

  /// Selling price of one unit.
  final double unitPrice;

  /// Distributor price of one unit.
  final double unitCost;

  /// Id of the SumUp transaction, once sales are read from SumUp.
  final String? sumupId;

  Sale({
    required this.id,
    required this.productId,
    required this.date,
    required this.units,
    required this.unitPrice,
    required this.unitCost,
    this.sumupId,
  });

  double get revenue => units * unitPrice;
  double get profit => units * (unitPrice - unitCost);

  factory Sale.fromJson(Map<String, dynamic> json) => Sale(
    id: json["id"],
    productId: json["productId"],
    date: DateTime.parse(json["date"]),
    units: json["units"],
    unitPrice: (json["unitPrice"] as num).toDouble(),
    unitCost: (json["unitCost"] as num).toDouble(),
    sumupId: json["sumupId"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "productId": productId,
    "date": date.toIso8601String(),
    "units": units,
    "unitPrice": unitPrice,
    "unitCost": unitCost,
    "sumupId": sumupId,
  };

  @override
  bool operator ==(Object other) => other is Sale && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
