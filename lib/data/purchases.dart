import '../models/delivery.dart';
import '../models/distributor.dart';
import '../models/order.dart';
import '../repositories/distributor_repository.dart';
import '../repositories/firebase_distributor_repository.dart';
import '../repositories/firebase_order_repository.dart';
import '../repositories/order_repository.dart';
import 'catalog.dart';

/// The store's distributors, orders and deliveries, read from Firestore
/// through the repositories when the app starts and kept up to date on
/// every save or delete, like [Catalog] does for products. Order cards,
/// the product picker and A03 need them while they build.
class Purchases {
  static final DistributorRepository distributorRepository =
      FirebaseDistributorRepository();
  static final OrderRepository orderRepository = FirebaseOrderRepository();

  static List<Distributor> distributors = [];
  static List<Order> orders = [];
  static List<Delivery> deliveries = [];

  /// Reads everything again from Firestore.
  static Future<void> load() async {
    final results = await Future.wait([
      distributorRepository.getDistributors(),
      orderRepository.getOrders(),
      orderRepository.getDeliveries(),
    ]);
    distributors = results[0] as List<Distributor>;
    orders = results[1] as List<Order>;
    deliveries = results[2] as List<Delivery>;
  }

  static bool get isEmpty => distributors.isEmpty && orders.isEmpty;

  // Each save or delete waits for Firestore, then updates this copy, so a
  // failed write leaves the screens showing what's really stored.

  static Future<void> saveDistributor(Distributor distributor) async {
    await distributorRepository.saveDistributor(distributor);
    replace(distributors, distributor, (d) => d.id == distributor.id);
    distributors.sort((a, b) => a.name.compareTo(b.name));
  }

  /// Only offered when the distributor has no orders.
  static Future<void> deleteDistributor(String id) async {
    await distributorRepository.deleteDistributor(id);
    distributors.removeWhere((d) => d.id == id);
  }

  static Future<void> saveOrder(Order order) async {
    await orderRepository.saveOrder(order);
    replace(orders, order, (o) => o.id == order.id);
  }

  /// Only allowed when the order has no deliveries, so the register of
  /// what arrived isn't lost by accident.
  static Future<void> deleteOrder(String id) async {
    await orderRepository.deleteOrder(id);
    orders.removeWhere((o) => o.id == id);
  }

  /// Saves [delivery]. Received products then take the order's cost as
  /// their latest distributor price (design doc §6 Rules).
  static Future<void> saveDelivery(Delivery delivery) async {
    await orderRepository.saveDelivery(delivery);
    replace(deliveries, delivery, (d) => d.id == delivery.id);
    final order = orderById(delivery.orderId);
    for (final line in delivery.lines) {
      if (line.receivedUnits == 0) continue;
      final orderLine = order?.lines
          .where((l) => l.productId == line.productId)
          .firstOrNull;
      final product = productById(line.productId);
      if (orderLine == null || product == null) continue;
      if (product.distributorPrice != orderLine.unitCost) {
        await Catalog.saveProduct(
          product.withDistributorPrice(orderLine.unitCost),
        );
      }
    }
  }

  /// Its units become pending again on the order.
  static Future<void> deleteDelivery(String id) async {
    await orderRepository.deleteDelivery(id);
    deliveries.removeWhere((d) => d.id == id);
  }

  /// Puts [item] where [same] matches, or adds it at the end.
  static void replace<T>(List<T> list, T item, bool Function(T) same) {
    final index = list.indexWhere(same);
    if (index == -1) {
      list.add(item);
    } else {
      list[index] = item;
    }
  }
}

Distributor? distributorById(String id) {
  for (final distributor in Purchases.distributors) {
    if (distributor.id == id) return distributor;
  }
  return null;
}

Order? orderById(String id) {
  for (final order in Purchases.orders) {
    if (order.id == id) return order;
  }
  return null;
}

/// Deliveries of one order, oldest first.
List<Delivery> deliveriesOf(String orderId) =>
    Purchases.deliveries.where((d) => d.orderId == orderId).toList()
      ..sort((a, b) => a.date.compareTo(b.date));

bool distributorHasOrders(String id) =>
    Purchases.orders.any((order) => order.distributorId == id);
