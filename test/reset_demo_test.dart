import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:store_manager/data/sample_data.dart';

import '../tool/reset_demo.dart';

void main() {
  final sample = SampleData.fromJson(
    jsonDecode(File("assets/sample_data.json").readAsStringSync()),
    today: DateTime(2026, 12, 7),
  );

  group("firestoreValue", () {
    test("keeps the types the app writes", () {
      expect(firestoreValue(null), {"nullValue": null});
      expect(firestoreValue(true), {"booleanValue": true});
      expect(firestoreValue(72), {"integerValue": "72"});
      expect(firestoreValue(4.0), {"doubleValue": 4.0});
      expect(firestoreValue("p1"), {"stringValue": "p1"});
    });

    test("nests lists and maps", () {
      expect(
        firestoreValue([
          {"productId": "p1", "orderedUnits": 2},
        ]),
        {
          "arrayValue": {
            "values": [
              {
                "mapValue": {
                  "fields": {
                    "productId": {"stringValue": "p1"},
                    "orderedUnits": {"integerValue": "2"},
                  },
                },
              },
            ],
          },
        },
      );
    });
  });

  group("sampleDocuments", () {
    test("puts every sample item in stores/demo", () {
      final docs = sampleDocuments(sample);
      expect(docs, hasLength(38));
      expect(docs.keys, everyElement(startsWith("$storePath/")));
      expect(
        docs["$storePath/products/p1"]?["name"],
        "Echoes of the Rift - Play Booster",
      );
    });

    test("writes the moved dates", () {
      final docs = sampleDocuments(sample);
      expect(
        docs["$storePath/orders/o4"]?["expectedDate"],
        "2026-12-18T00:00:00.000",
      );
    });
  });

  group("planWrites", () {
    test("deletes what visitors added and overwrites the samples", () {
      final docs = sampleDocuments(sample);
      final writes = planWrites({
        "$storePath/products/p1", // a sample a visitor may have edited
        "$storePath/products/visitor-1",
        "$storePath/orders/visitor-2",
      }, docs);

      final deletes = [for (final w in writes) w["delete"]].nonNulls;
      expect(deletes, [
        "$storePath/orders/visitor-2",
        "$storePath/products/visitor-1",
      ]);
      expect(writes.where((w) => w.containsKey("update")), hasLength(38));
    });

    test("never writes a document twice", () {
      final docs = sampleDocuments(sample);
      final writes = planWrites(docs.keys.toSet(), docs);
      final names = [
        for (final w in writes) w["delete"] ?? w["update"]["name"],
      ];
      expect(names.toSet(), hasLength(names.length));
    });
  });
}
