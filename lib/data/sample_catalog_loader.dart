import 'package:cloud_firestore/cloud_firestore.dart';

import '../repositories/store_path.dart';
import 'catalog.dart';
import 'sample_data.dart';

// TEMPORARY: copies the sample categories, collections and products into
// Firestore so the app has data to work with. Remove once the store has
// entered its own products (design doc, Phase 8).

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
