import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:store_manager/models/delivery.dart';
import 'package:store_manager/models/order.dart';
import 'package:store_manager/models/product.dart';
import 'package:store_manager/utils/order_filter.dart';

void main() {
  final today = DateTime(2026, 11, 29);
  final products = {
    "p1": Product(
      id: "p1",
      name: "Delta Reign - Booster",
      categoryId: "pkm",
      type: "Booster",
      ean: "8427001000013",
      distributorPrice: 3,
      sellingPrice: 5,
    ),
    "p2": Product(
      id: "p2",
      name: "Grand Voyage - Starter Deck",
      categoryId: "op",
      type: "Deck",
      distributorPrice: 9,
      sellingPrice: 14,
    ),
  };
  Product? productById(String id) => products[id];

  Order order(
    String id,
    String distributor,
    DateTime date,
    String product, {
    String? title,
    String? notes,
  }) => Order(
    id: id,
    title: title,
    notes: notes,
    distributorId: distributor,
    orderDate: date,
    lines: [OrderLine(productId: product, orderedUnits: 10, unitCost: 1)],
  );

  final orders = [
    order("a", "d1", DateTime(2026, 11, 10), "p1", title: "First Delta order"),
    order("b", "d2", DateTime(2026, 9, 1), "p2", notes: "Ref ABC-123"),
    order("c", "d1", DateTime(2025, 12, 20), "p2"),
  ];
  // "b" is complete, the others pending.
  final deliveries = [
    Delivery(
      id: "dl",
      orderId: "b",
      date: DateTime(2026, 9, 10),
      lines: [DeliveryLine(productId: "p2", receivedUnits: 10)],
    ),
  ];
  List<String> ids(OrderFilter filter) => [
    for (final o in filterOrders(orders, deliveries, filter, productById, today))
      o.id,
  ];

  group("order filter", () {
    test("no filter keeps everything", () {
      expect(ids(OrderFilter()), ["a", "b", "c"]);
      expect(OrderFilter().isActive, isFalse);
    });

    test("search matches title, notes, product names and EAN start", () {
      expect(ids(OrderFilter(query: "delta reign")), ["a"]);
      expect(ids(OrderFilter(query: "abc-123")), ["b"]);
      expect(ids(OrderFilter(query: "starter")), ["b", "c"]);
      expect(ids(OrderFilter(query: "842700")), ["a"]);
      expect(ids(OrderFilter(query: "delta starter")), isEmpty);
    });

    test("several distributors", () {
      expect(ids(OrderFilter(distributorIds: {"d1"})), ["a", "c"]);
      expect(ids(OrderFilter(distributorIds: {"d1", "d2"})), ["a", "b", "c"]);
    });

    test("date presets", () {
      expect(ids(OrderFilter(datePreset: DatePreset.thisMonth)), ["a"]);
      expect(ids(OrderFilter(datePreset: DatePreset.last3Months)), ["a", "b"]);
      expect(ids(OrderFilter(datePreset: DatePreset.thisYear)), ["a", "b"]);
      expect(
        ids(
          OrderFilter(
            datePreset: DatePreset.custom,
            customRange: DateTimeRange(
              start: DateTime(2025, 12, 1),
              end: DateTime(2026, 9, 1),
            ),
          ),
        ),
        ["b", "c"],
      );
    });

    test("statuses and hide complete", () {
      expect(ids(OrderFilter(statuses: {"Complete"})), ["b"]);
      expect(ids(OrderFilter(statuses: {"Pending", "Complete"})), [
        "a",
        "b",
        "c",
      ]);
      expect(ids(OrderFilter(hideComplete: true)), ["a", "c"]);
    });
  });
}
