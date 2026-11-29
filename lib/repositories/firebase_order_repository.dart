import '../models/delivery.dart';
import '../models/order.dart';
import 'order_repository.dart';
import 'store_path.dart';

/// Orders in `stores/{storeId}/orders` and deliveries in
/// `stores/{storeId}/deliveries`, keyed by their id. Order and delivery
/// lines are stored inside their document, not as separate collections.
class FirebaseOrderRepository extends OrderRepository {
  final orders = storeCollection("orders");
  final deliveries = storeCollection("deliveries");

  @override
  Future<List<Order>> getOrders() async {
    final snapshot = await orders.get();
    return snapshot.docs.map((doc) => Order.fromJson(doc.data())).toList();
  }

  @override
  Future<List<Delivery>> getDeliveries() async {
    final snapshot = await deliveries.get();
    return snapshot.docs.map((doc) => Delivery.fromJson(doc.data())).toList();
  }

  @override
  Future<void> saveOrder(Order order) =>
      orders.doc(order.id).set(order.toJson());

  @override
  Future<void> deleteOrder(String id) => orders.doc(id).delete();

  @override
  Future<void> saveDelivery(Delivery delivery) =>
      deliveries.doc(delivery.id).set(delivery.toJson());

  @override
  Future<void> deleteDelivery(String id) => deliveries.doc(id).delete();
}
