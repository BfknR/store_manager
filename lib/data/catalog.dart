import '../models/collection.dart';
import '../models/product.dart';
import '../models/product_category.dart';
import '../repositories/catalog_repository.dart';
import '../repositories/firebase_catalog_repository.dart';
import '../repositories/firebase_product_repository.dart';
import '../repositories/product_repository.dart';

/// The store's categories, collections and products, read from Firestore
/// through the repositories when the app starts (splash screen) and kept
/// up to date when a product is saved or deleted.
///
/// Many widgets need to look a product up by id while they build (order
/// cards, pickers, the calendar), so they read this copy instead of
/// waiting for Firestore each time.
class Catalog {
  static final CatalogRepository catalogRepository =
      FirebaseCatalogRepository();
  static final ProductRepository productRepository =
      FirebaseProductRepository();

  static List<ProductCategory> categories = [];
  static List<Collection> collections = [];
  static List<Product> products = [];

  /// Reads everything again from Firestore.
  static Future<void> load() async {
    final results = await Future.wait([
      catalogRepository.getCategories(),
      catalogRepository.getCollections(),
      productRepository.getProducts(),
    ]);
    categories = results[0] as List<ProductCategory>;
    collections = results[1] as List<Collection>;
    products = results[2] as List<Product>;
  }

  static bool get isEmpty => categories.isEmpty && products.isEmpty;

  /// Saves [product] in Firestore, then in this copy.
  static Future<void> saveProduct(Product product) async {
    await productRepository.saveProduct(product);
    final index = products.indexWhere((p) => p.id == product.id);
    if (index == -1) {
      products.add(product);
    } else {
      products[index] = product;
    }
    products.sort((a, b) => a.name.compareTo(b.name));
  }

  /// Deletes the product in Firestore, then in this copy.
  static Future<void> deleteProduct(String id) async {
    await productRepository.deleteProduct(id);
    products.removeWhere((p) => p.id == id);
  }
}

ProductCategory? categoryById(String id) {
  for (final category in Catalog.categories) {
    if (category.id == id) return category;
  }
  return null;
}

Collection? collectionById(String? id) {
  for (final collection in Catalog.collections) {
    if (collection.id == id) return collection;
  }
  return null;
}

Product? productById(String id) {
  for (final product in Catalog.products) {
    if (product.id == id) return product;
  }
  return null;
}

/// The product with this EAN (stored form), other than [exceptId].
/// Used to stop two products sharing an EAN.
Product? productByEan(String ean, {String? exceptId}) {
  for (final product in Catalog.products) {
    if (product.ean == ean && product.id != exceptId) return product;
  }
  return null;
}
