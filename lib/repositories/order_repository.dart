import '../models/delivery.dart';
import '../models/order.dart';

/// Orders to distributors and the deliveries that arrive for them.
abstract class OrderRepository {
  Future<List<Order>> getOrders();
  Future<List<Delivery>> getDeliveries();
  Future<void> saveOrder(Order order);
  Future<void> deleteOrder(String id);
  Future<void> saveDelivery(Delivery delivery);
  Future<void> deleteDelivery(String id);
}
