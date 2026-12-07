import '../models/collection.dart';
import '../models/delivery.dart';
import '../models/distributor.dart';
import '../models/order.dart';
import '../models/product_category.dart';
import '../models/product.dart';
import '../models/store_event.dart';

// Sample data for the demo store and Settings > Sample data. The data
// itself lives in assets/sample_data.json; this file reads it and moves its
// dates to the current week (design doc §6, Demo store).
//
// Plain Dart on purpose (no Flutter imports), so the demo reset script can
// use it too. Collection, product and distributor names are made up.

/// The date fields of each list in sample_data.json. Release events aren't
/// in the file: the calendar builds them from product release dates.
const Map<String, List<String>> sampleDateFields = {
  "collections": ["releaseDate"],
  "products": ["releaseDate"],
  "orders": ["orderDate", "expectedDate"],
  "deliveries": ["date"],
  "events": ["start", "end"],
};

/// How many whole weeks the sample dates move so that [today] falls in the
/// same week as [anchor]. Whole weeks keep every weekday, so a Friday
/// tournament stays on Fridays.
int sampleWeeksToShift(DateTime anchor, DateTime today) {
  final from = DateTime.utc(anchor.year, anchor.month, anchor.day);
  final to = DateTime.utc(today.year, today.month, today.day);
  return (to.difference(from).inDays / 7).floor();
}

/// Moves an ISO date [weeks] weeks, keeping its time of day (adding days
/// to the calendar date, not a Duration, so a change to or from summer
/// time doesn't move 18:00 to 17:00).
String shiftSampleDate(String iso, int weeks) {
  final d = DateTime.parse(iso);
  final day = d.day + weeks * 7;
  final shifted = d.isUtc
      ? DateTime.utc(d.year, d.month, day, d.hour, d.minute, d.second)
      : DateTime(d.year, d.month, day, d.hour, d.minute, d.second);
  return shifted.toIso8601String();
}

/// The parsed contents of sample_data.json, with its dates moved to the
/// week of `today`.
class SampleData {
  final List<ProductCategory> categories;
  final List<Collection> collections;
  final List<Product> products;
  final List<Distributor> distributors;
  final List<Order> orders;
  final List<Delivery> deliveries;
  final List<StoreEvent> events;

  SampleData._({
    required this.categories,
    required this.collections,
    required this.products,
    required this.distributors,
    required this.orders,
    required this.deliveries,
    required this.events,
  });

  factory SampleData.fromJson(
    Map<String, dynamic> json, {
    required DateTime today,
  }) {
    final weeks = sampleWeeksToShift(DateTime.parse(json["anchorDate"]), today);

    List<Map<String, dynamic>> list(String name) => [
      for (final item in json[name])
        {
          ...item as Map<String, dynamic>,
          for (final field in sampleDateFields[name] ?? const <String>[])
            if (item[field] != null) field: shiftSampleDate(item[field], weeks),
        },
    ];

    return SampleData._(
      categories: list("categories").map(ProductCategory.fromJson).toList(),
      collections: list("collections").map(Collection.fromJson).toList(),
      products: list("products").map(Product.fromJson).toList(),
      distributors: list("distributors").map(Distributor.fromJson).toList(),
      orders: list("orders").map(Order.fromJson).toList(),
      deliveries: list("deliveries").map(Delivery.fromJson).toList(),
      events: list("events").map(StoreEvent.fromJson).toList(),
    );
  }

  /// The data as Firestore documents: collection → document id → data,
  /// using each item's toJson(), as the app's repositories do.
  Map<String, Map<String, Map<String, dynamic>>> get documents => {
    "categories": {for (final x in categories) x.id: x.toJson()},
    "collections": {for (final x in collections) x.id: x.toJson()},
    "products": {for (final x in products) x.id: x.toJson()},
    "distributors": {for (final x in distributors) x.id: x.toJson()},
    "orders": {for (final x in orders) x.id: x.toJson()},
    "deliveries": {for (final x in deliveries) x.id: x.toJson()},
    "events": {for (final x in events) x.id: x.toJson()},
  };
}
