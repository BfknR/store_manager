import '../models/collection.dart';
import '../models/product_category.dart';

/// Categories (games, Accessories) and their collections.
abstract class CatalogRepository {
  Future<List<ProductCategory>> getCategories();
  Future<List<Collection>> getCollections();
  Future<void> saveCategory(ProductCategory category);
  Future<void> saveCollection(Collection collection);
  Future<void> deleteCategory(String id);
  Future<void> deleteCollection(String id);
}
