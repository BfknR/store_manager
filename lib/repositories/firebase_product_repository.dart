import 'package:cloud_firestore/cloud_firestore.dart' show CollectionReference;

import '../models/product.dart';
import 'product_repository.dart';
import 'store_path.dart';

/// Products in `stores/{storeId}/products`, one document per product,
/// keyed by its id.
class FirebaseProductRepository extends ProductRepository {
  CollectionReference<Map<String, dynamic>> get products =>
      storeCollection("products");

  @override
  Future<List<Product>> getProducts() async {
    final snapshot = await products.orderBy("name").get();
    return snapshot.docs.map((doc) => Product.fromJson(doc.data())).toList();
  }

  @override
  Stream<Product?> watchProduct(String id) {
    return products.doc(id).snapshots().map((snapshot) {
      final data = snapshot.data();
      return data == null ? null : Product.fromJson(data);
    });
  }

  @override
  Future<void> saveProduct(Product product) =>
      products.doc(product.id).set(product.toJson());

  @override
  Future<void> deleteProduct(String id) => products.doc(id).delete();
}
