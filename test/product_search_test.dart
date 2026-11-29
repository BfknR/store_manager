import 'package:flutter_test/flutter_test.dart';
import 'package:store_manager/models/order.dart';
import 'package:store_manager/models/product.dart';
import 'package:store_manager/utils/product_search.dart';

void main() {
  Product product(String id, String name, String category, {String? ean}) =>
      Product(
        id: id,
        name: name,
        categoryId: category,
        type: "Booster",
        ean: ean,
        distributorPrice: 4,
        sellingPrice: 6,
      );

  final products = [
    product("a", "Stellar Tides - Booster", "Pokémon", ean: "8427001000044"),
    product("b", "Booster Sleeves", "Accessories"),
    product("c", "Echoes of the Rift - Play Booster", "Magic",
        ean: "8427001000013"),
    product("d", "One Piece Starter", "One Piece", ean: "0810199506364"),
  ];
  String category(Product p) => p.categoryId;
  List<String> ids(String query) =>
      [for (final p in searchProducts(products, query, category)) p.id];

  group("product search", () {
    test("ignores case and accents", () {
      expect(foldText("Pokémon"), "pokemon");
      expect(matchStart("Pokémon league", "POKEMON"), 0);
      expect(ids("pokemon"), ["a"]);
    });

    test("names that start with the query come before names containing it",
        () {
      expect(ids("booster"), ["b", "c", "a"]);
    });

    test("EAN prefix from the third digit, exact EAN first", () {
      expect(ids("84"), isEmpty);
      expect(ids("842700"), ["c", "a"]);
      expect(ids("8427001000044"), ["a"]);
      expect(ids("81019"), ["d"]);
    });

    test("each word can match the name or the category", () {
      expect(ids("pokemon boo"), ["a"]);
      expect(ids("magic play"), ["c"]);
      expect(ids("magic sleeves"), isEmpty);
      expect(matchRanges("Stellar Tides - Booster", "pokemon boo"), [
        (16, 3),
      ]);
    });

    test("empty query lists everything by name", () {
      expect(ids(""), ["b", "c", "d", "a"]);
    });

    test("exact EAN match only for a full valid code", () {
      expect(exactEanMatch(products, "8427001000044")?.id, "a");
      expect(exactEanMatch(products, "810199506364")?.id, "d");
      expect(exactEanMatch(products, "842700100004"), isNull);
      expect(exactEanMatch(products, "8427001000043"), isNull);
    });

    test("last order cost comes from the newest order", () {
      final orders = [
        Order(
          id: "o1",
          distributorId: "d",
          orderDate: DateTime(2026, 9, 1),
          lines: [OrderLine(productId: "a", orderedUnits: 1, unitCost: 3.1)],
        ),
        Order(
          id: "o2",
          distributorId: "d",
          orderDate: DateTime(2026, 10, 1),
          lines: [OrderLine(productId: "a", orderedUnits: 1, unitCost: 3.4)],
        ),
      ];
      expect(lastOrderCost("a", orders), 3.4);
      expect(lastOrderCost("b", orders), isNull);
    });
  });
}
