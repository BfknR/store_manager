import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:store_manager/data/demo_reset.dart';
import 'package:store_manager/data/sample_data.dart';

void main() {
  group("demoResetIsDue", () {
    final now = DateTime(2026, 12, 7, 10, 0);

    test("is due when the demo was never reset", () {
      expect(demoResetIsDue(null, now), isTrue);
    });

    test("waits a whole day after a reset", () {
      expect(demoResetIsDue(DateTime(2026, 12, 6, 10, 1), now), isFalse);
      expect(demoResetIsDue(DateTime(2026, 12, 6, 10, 0), now), isTrue);
      expect(demoResetIsDue(DateTime(2026, 12, 1), now), isTrue);
    });

    test("is due when the last reset is in the future", () {
      expect(demoResetIsDue(DateTime(2026, 12, 8), now), isTrue);
    });
  });

  test("SampleData.documents holds every item under its id", () {
    final sample = SampleData.fromJson(
      jsonDecode(File("assets/sample_data.json").readAsStringSync()),
      today: DateTime(2026, 12, 7),
    );
    final docs = sample.documents;
    expect(docs.keys, [
      "categories",
      "collections",
      "products",
      "distributors",
      "orders",
      "deliveries",
      "events",
    ]);
    expect(docs.values.fold(0, (n, items) => n + items.length), 38);
    expect(docs["orders"]?["o4"]?["expectedDate"], "2026-12-18T00:00:00.000");
  });
}
