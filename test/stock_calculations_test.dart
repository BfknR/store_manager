import 'package:flutter_test/flutter_test.dart';
import 'package:store_manager/models/collection.dart';
import 'package:store_manager/models/delivery.dart';
import 'package:store_manager/models/order.dart';
import 'package:store_manager/models/product.dart';
import 'package:store_manager/models/store_event.dart';
import 'package:store_manager/utils/stock_calculations.dart';

void main() {
  final booster = Product(
    id: "p1",
    name: "Booster",
    categoryId: "mtg",
    type: "Booster",
    distributorPrice: 4,
    sellingPrice: 6,
    stock: 40,
  );

  final order = Order(
    id: "o1",
    distributorId: "d1",
    orderDate: DateTime(2026, 9, 1),
    lines: [
      OrderLine(productId: "p1", orderedUnits: 72, unitCost: 4),
      OrderLine(productId: "p2", orderedUnits: 4, unitCost: 128),
    ],
  );

  Delivery delivery(String id, int boosters, int displays) => Delivery(
    id: id,
    orderId: "o1",
    date: DateTime(2026, 9, 20),
    lines: [
      DeliveryLine(productId: "p1", receivedUnits: boosters),
      DeliveryLine(productId: "p2", receivedUnits: displays),
    ],
  );

  group("orders", () {
    test("nothing received is Pending", () {
      expect(orderStatus(order, []), statusPending);
      expect(orderPendingUnits(order, []), 76);
    });

    test("received adds up across deliveries", () {
      final deliveries = [delivery("a", 30, 4), delivery("b", 30, 0)];
      expect(receivedUnits("o1", "p1", deliveries), 60);
      expect(pendingUnits("o1", order.lines[0], deliveries), 12);
      expect(orderStatus(order, deliveries), statusPartial);
    });

    test("deliveries of other orders don't count", () {
      final other = Delivery(
        id: "x",
        orderId: "o2",
        date: DateTime(2026, 9, 20),
        lines: [DeliveryLine(productId: "p1", receivedUnits: 72)],
      );
      expect(receivedUnits("o1", "p1", [other]), 0);
    });

    test("everything received is Complete, extra units don't go negative", () {
      final deliveries = [delivery("a", 80, 4)];
      expect(pendingUnits("o1", order.lines[0], deliveries), 0);
      expect(orderStatus(order, deliveries), statusComplete);
    });

    test("on order sums pending units across orders", () {
      expect(onOrderUnits("p1", [order], [delivery("a", 50, 0)]), 22);
      expect(onOrderUnits("p9", [order], []), 0);
    });
  });

  group("tournament reserve", () {
    final today = DateTime(2026, 11, 25);
    final collections = [
      Collection(
        id: "old",
        categoryId: "mtg",
        name: "Old",
        releaseDate: DateTime(2026, 9, 26),
      ),
      Collection(
        id: "next",
        categoryId: "mtg",
        name: "Next",
        releaseDate: DateTime(2026, 12, 5),
      ),
      Collection(
        id: "later",
        categoryId: "mtg",
        name: "Later",
        releaseDate: DateTime(2027, 2, 6),
      ),
      Collection(
        id: "pkm",
        categoryId: "pkm",
        name: "Other game",
        releaseDate: DateTime(2026, 11, 30),
      ),
    ];

    StoreEvent fnm({
      bool weekly = true,
      int players = 8,
      String type = "Tournament",
    }) => StoreEvent(
      id: "fnm",
      title: "FNM",
      type: type,
      categoryId: "mtg",
      start: DateTime(2026, 11, 6, 18),
      repeatsWeekly: weekly,
      players: players,
      reserve: [ReserveLine(productId: "p1", unitsPerPlayer: 1)],
    );

    test("window ends at the next collection of the same category", () {
      expect(
        reserveWindowEnd(booster, collections, today),
        DateTime(2026, 12, 5),
      );
    });

    test("with no upcoming collection the window is 4 weeks", () {
      expect(
        reserveWindowEnd(booster, collections.take(1).toList(), today),
        DateTime(2026, 12, 23),
      );
    });

    test("weekly tournament counts each week before the next collection", () {
      // Fridays Nov 27 and Dec 4: 2 × 8 players × 1 booster.
      expect(reservedUnits(booster, [fnm()], collections, today), 16);
      expect(availableUnits(booster, [fnm()], collections, today), 24);
    });

    test("past one-off tournaments and other types are not reserved", () {
      expect(
        reservedUnits(booster, [fnm(weekly: false)], collections, today),
        0,
      );
      expect(
        reservedUnits(booster, [fnm(type: "Other")], collections, today),
        0,
      );
    });

    test("tournaments after the next collection are not reserved", () {
      final christmas = StoreEvent(
        id: "xmas",
        title: "Christmas",
        type: "Tournament",
        start: DateTime(2026, 12, 19, 16),
        players: 16,
        reserve: [ReserveLine(productId: "p1", unitsPerPlayer: 3)],
      );
      expect(reservedUnits(booster, [christmas], collections, today), 0);
    });

    test("a tournament today counts", () {
      final today = DateTime(2026, 11, 27);
      expect(reservedUnits(booster, [fnm()], collections, today), 16);
    });
  });
}
