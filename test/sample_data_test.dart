import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:store_manager/data/sample_data.dart';

void main() {
  final json =
      jsonDecode(File("assets/sample_data.json").readAsStringSync())
          as Map<String, dynamic>;

  group("sampleWeeksToShift", () {
    final anchor = DateTime(2026, 11, 16); // a Monday

    test("is 0 for any day of the anchor's week", () {
      expect(sampleWeeksToShift(anchor, DateTime(2026, 11, 16)), 0);
      expect(sampleWeeksToShift(anchor, DateTime(2026, 11, 22, 23, 59)), 0);
    });

    test("counts whole weeks after it", () {
      expect(sampleWeeksToShift(anchor, DateTime(2026, 11, 23)), 1);
      expect(sampleWeeksToShift(anchor, DateTime(2026, 12, 7)), 3);
      expect(sampleWeeksToShift(anchor, DateTime(2027, 6, 1)), 28);
    });

    test("goes back for days before it", () {
      expect(sampleWeeksToShift(anchor, DateTime(2026, 11, 15)), -1);
    });
  });

  group("shiftSampleDate", () {
    test("keeps the time of day across a summer time change", () {
      // Spain moves its clocks back on Oct 25, 2026.
      expect(
        shiftSampleDate("2026-10-20T18:00:00.000", 2),
        "2026-11-03T18:00:00.000",
      );
    });

    test("crosses months and years", () {
      expect(
        shiftSampleDate("2026-12-19T16:00:00.000", 3),
        "2027-01-09T16:00:00.000",
      );
    });
  });

  group("SampleData.fromJson", () {
    test("reads every list of the file", () {
      final data = SampleData.fromJson(json, today: DateTime(2026, 11, 16));
      expect(data.categories, hasLength(5));
      expect(data.collections, hasLength(5));
      expect(data.products, hasLength(9));
      expect(data.distributors, hasLength(2));
      expect(data.orders, hasLength(4));
      expect(data.deliveries, hasLength(4));
      expect(data.events, hasLength(9));
    });

    test("keeps the written dates in the anchor's week", () {
      final data = SampleData.fromJson(json, today: DateTime(2026, 11, 18));
      final fnm = data.events.firstWhere((e) => e.id == "e4");
      expect(fnm.start, DateTime(2026, 11, 6, 18, 0));
    });

    test("moves every date by whole weeks, keeping weekdays", () {
      final data = SampleData.fromJson(json, today: DateTime(2026, 12, 7));
      final fnm = data.events.firstWhere((e) => e.id == "e4");
      expect(fnm.start, DateTime(2026, 11, 27, 18, 0));
      expect(fnm.start.weekday, DateTime.friday);
      final order = data.orders.firstWhere((o) => o.id == "o4");
      expect(order.orderDate, DateTime(2026, 12, 1));
      expect(order.expectedDate, DateTime(2026, 12, 18));
      final sleeves = data.products.firstWhere((p) => p.id == "p9");
      expect(sleeves.releaseDate, isNull);
    });

    test("only points at items that exist", () {
      final data = SampleData.fromJson(json, today: DateTime(2026, 11, 16));
      final categoryIds = {for (final c in data.categories) c.id};
      final collectionIds = {for (final c in data.collections) c.id};
      final productIds = {for (final p in data.products) p.id};
      final distributorIds = {for (final d in data.distributors) d.id};
      final orderIds = {for (final o in data.orders) o.id};

      for (final c in data.collections) {
        expect(categoryIds, contains(c.categoryId));
      }
      for (final p in data.products) {
        expect(categoryIds, contains(p.categoryId));
        if (p.collectionId != null) {
          expect(collectionIds, contains(p.collectionId));
        }
      }
      for (final o in data.orders) {
        expect(distributorIds, contains(o.distributorId));
        for (final line in o.lines) {
          expect(productIds, contains(line.productId));
        }
      }
      for (final d in data.deliveries) {
        expect(orderIds, contains(d.orderId));
        for (final line in d.lines) {
          expect(productIds, contains(line.productId));
        }
      }
      for (final e in data.events) {
        if (e.categoryId != null) expect(categoryIds, contains(e.categoryId));
        for (final line in e.reserve) {
          expect(productIds, contains(line.productId));
        }
      }
    });
  });
}
