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

  /// Saves [category] in Firestore, then in this copy.
  static Future<void> saveCategory(ProductCategory category) async {
    await catalogRepository.saveCategory(category);
    final index = categories.indexWhere((c) => c.id == category.id);
    if (index == -1) {
      categories.add(category);
    } else {
      categories[index] = category;
    }
    categories.sort((a, b) => a.name.compareTo(b.name));
  }

  /// Only offered when nothing uses it ([categoryInUse]).
  static Future<void> deleteCategory(String id) async {
    await catalogRepository.deleteCategory(id);
    categories.removeWhere((c) => c.id == id);
  }

  /// Saves [collection] in Firestore, then in this copy.
  static Future<void> saveCollection(Collection collection) async {
    await catalogRepository.saveCollection(collection);
    final index = collections.indexWhere((c) => c.id == collection.id);
    if (index == -1) {
      collections.add(collection);
    } else {
      collections[index] = collection;
    }
    collections.sort((a, b) => a.name.compareTo(b.name));
  }

  /// Only offered when no product uses it ([collectionInUse]).
  static Future<void> deleteCollection(String id) async {
    await catalogRepository.deleteCollection(id);
    collections.removeWhere((c) => c.id == id);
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

/// What still uses a category, for the delete check in A16 ("2
/// collections and 5 products"), or null if nothing does.
String? categoryInUse(String id) {
  final collections = Catalog.collections.where((c) => c.categoryId == id);
  final products = Catalog.products.where((p) => p.categoryId == id);
  return describeUses(collections.length, products.length);
}

/// What still uses a collection, or null if no product does.
String? collectionInUse(String id) {
  final products = Catalog.products.where((p) => p.collectionId == id);
  return describeUses(0, products.length);
}

String? describeUses(int collections, int products) {
  final parts = [
    if (collections > 0)
      collections == 1 ? "1 collection" : "$collections collections",
    if (products > 0) products == 1 ? "1 product" : "$products products",
  ];
  return parts.isEmpty ? null : parts.join(" and ");
}
