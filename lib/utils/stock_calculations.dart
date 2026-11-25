import '../models/collection.dart';
import '../models/delivery.dart';
import '../models/order.dart';
import '../models/product.dart';
import '../models/store_event.dart';

// Stock numbers that are calculated, not stored (design doc §6 Rules).
// They take the lists as parameters so they work the same with sample
// data now and with Firebase later.

/// Order statuses, from nothing received to everything received.
const String statusPending = "Pending";
const String statusPartial = "Partial";
const String statusComplete = "Complete";

/// Units of [productId] received in every delivery of [orderId].
int receivedUnits(String orderId, String productId, List<Delivery> deliveries) {
  var total = 0;
  for (final delivery in deliveries) {
    if (delivery.orderId != orderId) continue;
    for (final line in delivery.lines) {
      if (line.productId == productId) total += line.receivedUnits;
    }
  }
  return total;
}

/// Units of [line] the distributor still hasn't sent. Never below 0,
/// even if they sent more than ordered.
int pendingUnits(String orderId, OrderLine line, List<Delivery> deliveries) {
  final pending =
      line.orderedUnits - receivedUnits(orderId, line.productId, deliveries);
  return pending < 0 ? 0 : pending;
}

/// Pending units of the whole order.
int orderPendingUnits(Order order, List<Delivery> deliveries) => order.lines
    .fold(0, (sum, line) => sum + pendingUnits(order.id, line, deliveries));

/// Pending, Partial or Complete.
String orderStatus(Order order, List<Delivery> deliveries) {
  final pending = orderPendingUnits(order, deliveries);
  if (pending == 0) return statusComplete;
  return pending == order.orderedUnits ? statusPending : statusPartial;
}

/// Units of a product still to arrive, across every order.
int onOrderUnits(
  String productId,
  List<Order> orders,
  List<Delivery> deliveries,
) {
  var total = 0;
  for (final order in orders) {
    for (final line in order.lines) {
      if (line.productId == productId) {
        total += pendingUnits(order.id, line, deliveries);
      }
    }
  }
  return total;
}

/// How many days the reserve covers when no next collection is known.
const int reserveFallbackDays = 28;

/// The reserve covers tournaments from [today] until the next collection of
/// the product's category comes out (that day not included). With no
/// upcoming collection, it covers the next 4 weeks.
DateTime reserveWindowEnd(
  Product product,
  List<Collection> collections,
  DateTime today,
) {
  final day = DateTime(today.year, today.month, today.day);
  DateTime? next;
  for (final collection in collections) {
    final release = collection.releaseDate;
    if (collection.categoryId != product.categoryId || release == null) {
      continue;
    }
    if (release.isAfter(day) && (next == null || release.isBefore(next))) {
      next = release;
    }
  }
  return next ?? DateTime(day.year, day.month, day.day + reserveFallbackDays);
}

/// Units of [product] kept for tournaments: players × units per player for
/// every tournament day in the reserve window. Each week of a weekly
/// tournament counts once.
int reservedUnits(
  Product product,
  List<StoreEvent> events,
  List<Collection> collections,
  DateTime today,
) {
  final end = reserveWindowEnd(product, collections, today);
  var total = 0;
  for (final event in events) {
    if (event.type != "Tournament" || event.players == null) continue;
    final perPlayer = event.reserve
        .where((line) => line.productId == product.id)
        .fold(0, (sum, line) => sum + line.unitsPerPlayer);
    if (perPlayer == 0) continue;
    total += event.players! * perPlayer * daysInWindow(event, today, end);
  }
  return total;
}

/// Days from [from] (included) to [end] (not included) when [event] happens.
int daysInWindow(StoreEvent event, DateTime from, DateTime end) {
  var count = 0;
  for (
    var day = DateTime(from.year, from.month, from.day);
    day.isBefore(end);
    day = DateTime(day.year, day.month, day.day + 1)
  ) {
    if (event.occursOn(day)) count++;
  }
  return count;
}

/// Stock left after the reserve. Negative means more is needed.
int availableUnits(
  Product product,
  List<StoreEvent> events,
  List<Collection> collections,
  DateTime today,
) => product.stock - reservedUnits(product, events, collections, today);
