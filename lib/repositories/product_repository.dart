import '../models/product.dart';

/// The products the store orders.
abstract class ProductRepository {
  Future<List<Product>> getProducts();

  /// The product as it changes; null once it's deleted.
  Stream<Product?> watchProduct(String id);
  Future<void> saveProduct(Product product);
  Future<void> deleteProduct(String id);
}
