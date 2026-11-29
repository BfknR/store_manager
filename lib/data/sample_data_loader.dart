import 'package:cloud_firestore/cloud_firestore.dart';

import '../repositories/store_path.dart';
import 'catalog.dart';
import 'events.dart';
import 'purchases.dart';
import 'sample_data.dart';

// TEMPORARY: copies the sample data into Firestore so the app has data to
// work with. Remove once the store has entered its own data (design doc,
// Phase 8).

/// Writes the sample catalog in one batch, keeping the sample ids (p1,
/// mtg-1…) so the sample orders and events still find their products.
/// Then reloads [Catalog].
Future<void> loadSampleCatalog() async {
  final batch = FirebaseFirestore.instance.batch();
  final categories = storeCollection("categories");
  final collections = storeCollection("collections");
  final products = storeCollection("products");
  for (final category in sampleCategories) {
    batch.set(categories.doc(category.id), category.toJson());
  }
  for (final collection in sampleCollections) {
    batch.set(collections.doc(collection.id), collection.toJson());
  }
  for (final product in sampleProducts) {
    batch.set(products.doc(product.id), product.toJson());
  }
  await batch.commit();
  await Catalog.load();
}

/// Writes the sample distributors, orders and deliveries in one batch,
/// keeping their sample ids, then reloads [Purchases]. The orders use the
/// sample product ids, so load the sample catalog too.
Future<void> loadSamplePurchases() async {
  final batch = FirebaseFirestore.instance.batch();
  final distributors = storeCollection("distributors");
  final orders = storeCollection("orders");
  final deliveries = storeCollection("deliveries");
  for (final distributor in sampleDistributors) {
    batch.set(distributors.doc(distributor.id), distributor.toJson());
  }
  for (final order in sampleOrders) {
    batch.set(orders.doc(order.id), order.toJson());
  }
  for (final delivery in sampleDeliveries) {
    batch.set(deliveries.doc(delivery.id), delivery.toJson());
  }
  await batch.commit();
  await Purchases.load();
}

/// Writes the sample events in one batch, keeping their sample ids, then
/// reloads [Events]. Tournaments use the sample product ids.
Future<void> loadSampleEvents() async {
  final batch = FirebaseFirestore.instance.batch();
  final events = storeCollection("events");
  for (final event in sampleEvents) {
    batch.set(events.doc(event.id), event.toJson());
  }
  await batch.commit();
  await Events.load();
}
