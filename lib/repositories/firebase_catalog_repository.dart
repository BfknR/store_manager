import '../models/collection.dart';
import '../models/product_category.dart';
import 'catalog_repository.dart';
import 'store_path.dart';

/// Categories and collections in `stores/{storeId}/categories` and
/// `stores/{storeId}/collections`, one document per item, keyed by its id.
class FirebaseCatalogRepository extends CatalogRepository {
  final categories = storeCollection("categories");
  final collections = storeCollection("collections");

  @override
  Future<List<ProductCategory>> getCategories() async {
    final snapshot = await categories.orderBy("name").get();
    return snapshot.docs
        .map((doc) => ProductCategory.fromJson(doc.data()))
        .toList();
  }

  @override
  Future<List<Collection>> getCollections() async {
    final snapshot = await collections.orderBy("name").get();
    return snapshot.docs.map((doc) => Collection.fromJson(doc.data())).toList();
  }

  @override
  Future<void> saveCategory(ProductCategory category) =>
      categories.doc(category.id).set(category.toJson());

  @override
  Future<void> saveCollection(Collection collection) =>
      collections.doc(collection.id).set(collection.toJson());
}
