import 'dart:math';

import '../models/collection.dart';
import '../models/delivery.dart';
import '../models/distributor.dart';
import '../models/order.dart';
import '../models/product_category.dart';
import '../models/product.dart';
import '../models/sale.dart';
import '../models/store_event.dart';

// Sample data used by the screens until Firebase is connected.
// Collection names are made up.

final List<ProductCategory> sampleCategories = [
  ProductCategory(id: "mtg", name: "Magic"),
  ProductCategory(id: "pkm", name: "Pokémon"),
  ProductCategory(id: "op", name: "One Piece"),
  ProductCategory(id: "lor", name: "Lorcana"),
  ProductCategory(id: "acc", name: "Accessories"),
];

final List<Collection> sampleCollections = [
  Collection(
    id: "mtg-1",
    categoryId: "mtg",
    name: "Echoes of the Rift",
    releaseDate: DateTime(2026, 9, 26),
  ),
  Collection(
    id: "mtg-2",
    categoryId: "mtg",
    name: "Crown of Embers",
    releaseDate: DateTime(2026, 12, 5),
  ),
  Collection(
    id: "pkm-1",
    categoryId: "pkm",
    name: "Stellar Tides",
    releaseDate: DateTime(2026, 11, 7),
  ),
  Collection(
    id: "op-1",
    categoryId: "op",
    name: "Grand Voyage",
    releaseDate: DateTime(2026, 10, 17),
  ),
  Collection(
    id: "lor-1",
    categoryId: "lor",
    name: "Whispering Woods",
    releaseDate: DateTime(2026, 8, 29),
  ),
];

final List<Product> sampleProducts = [
  Product(
    id: "p1",
    name: "Echoes of the Rift - Play Booster",
    categoryId: "mtg",
    collectionId: "mtg-1",
    type: "Booster",
    releaseDate: DateTime(2026, 9, 26),
    distributorPrice: 4.10,
    sellingPrice: 6.00,
    stock: 42,
  ),
  Product(
    id: "p2",
    name: "Echoes of the Rift - Play Booster Display",
    categoryId: "mtg",
    collectionId: "mtg-1",
    type: "Display",
    releaseDate: DateTime(2026, 9, 26),
    distributorPrice: 128.00,
    sellingPrice: 170.00,
    stock: 3,
  ),
  Product(
    id: "p3",
    name: "Crown of Embers - Prerelease Pack",
    categoryId: "mtg",
    collectionId: "mtg-2",
    type: "Prerelease",
    releaseDate: DateTime(2026, 11, 28),
    distributorPrice: 24.00,
    sellingPrice: 32.00,
    stock: 0,
  ),
  Product(
    id: "p4",
    name: "Stellar Tides - Booster",
    categoryId: "pkm",
    collectionId: "pkm-1",
    type: "Booster",
    releaseDate: DateTime(2026, 11, 7),
    distributorPrice: 3.20,
    sellingPrice: 5.00,
    stock: 60,
  ),
  Product(
    id: "p5",
    name: "Stellar Tides - Elite Trainer Box",
    categoryId: "pkm",
    collectionId: "pkm-1",
    type: "Bundle",
    releaseDate: DateTime(2026, 11, 7),
    distributorPrice: 38.00,
    sellingPrice: 55.00,
    stock: 6,
  ),
  Product(
    id: "p6",
    name: "Grand Voyage - Booster",
    categoryId: "op",
    collectionId: "op-1",
    type: "Booster",
    releaseDate: DateTime(2026, 10, 17),
    distributorPrice: 2.90,
    sellingPrice: 4.50,
    stock: 24,
  ),
  Product(
    id: "p7",
    name: "Grand Voyage - Starter Deck",
    categoryId: "op",
    collectionId: "op-1",
    type: "Deck",
    releaseDate: DateTime(2026, 10, 17),
    distributorPrice: 9.50,
    sellingPrice: 14.00,
    stock: 8,
  ),
  Product(
    id: "p8",
    name: "Whispering Woods - Booster",
    categoryId: "lor",
    collectionId: "lor-1",
    type: "Booster",
    releaseDate: DateTime(2026, 8, 29),
    distributorPrice: 3.60,
    sellingPrice: 5.50,
    stock: 15,
  ),
  Product(
    id: "p9",
    name: "Card Sleeves (100)",
    categoryId: "acc",
    type: "Accessory",
    distributorPrice: 5.00,
    sellingPrice: 9.00,
    stock: 30,
  ),
];

ProductCategory? categoryById(String id) {
  for (final category in sampleCategories) {
    if (category.id == id) return category;
  }
  return null;
}

Collection? collectionById(String? id) {
  for (final collection in sampleCollections) {
    if (collection.id == id) return collection;
  }
  return null;
}

/// Adds [product], or replaces the one with the same id. In memory only.
void saveProduct(Product product) {
  final index = sampleProducts.indexWhere((p) => p.id == product.id);
  if (index == -1) {
    sampleProducts.add(product);
  } else {
    sampleProducts[index] = product;
  }
}

/// Removes the product with [id]. In memory only.
void deleteProduct(String id) {
  sampleProducts.removeWhere((p) => p.id == id);
}

// ---------- Events ----------

// Release events are not listed here: they come from product release dates.
final List<StoreEvent> sampleEvents = [
  StoreEvent(
    id: "e1",
    title: "Commander Night",
    type: "Tournament",
    categoryId: "mtg",
    start: DateTime(2026, 11, 2, 19, 0),
    end: DateTime(2026, 11, 2, 23, 0),
  ),
  StoreEvent(
    id: "e2",
    title: "Distributor delivery",
    type: "Other",
    start: DateTime(2026, 11, 2, 10, 0),
    end: DateTime(2026, 11, 2, 11, 0),
    notes: "Check the order against the invoice.",
  ),
  StoreEvent(
    id: "e3",
    title: "Pokémon League",
    type: "Tournament",
    categoryId: "pkm",
    start: DateTime(2026, 11, 4, 17, 30),
    end: DateTime(2026, 11, 4, 20, 0),
    repeatsWeekly: true,
    players: 6,
    reserve: [ReserveLine(productId: "p4", unitsPerPlayer: 1)],
  ),
  StoreEvent(
    id: "e4",
    title: "Friday Night Magic",
    type: "Tournament",
    categoryId: "mtg",
    start: DateTime(2026, 11, 6, 18, 0),
    end: DateTime(2026, 11, 6, 22, 0),
    repeatsWeekly: true,
    notes: "8 players max.",
    players: 8,
    reserve: [ReserveLine(productId: "p1", unitsPerPlayer: 1)],
  ),
  StoreEvent(
    id: "e5",
    title: "One Piece Store Tournament",
    type: "Tournament",
    categoryId: "op",
    start: DateTime(2026, 11, 21, 10, 0),
    end: DateTime(2026, 11, 21, 14, 0),
  ),
  StoreEvent(
    id: "e6",
    title: "Lorcana Casual Day",
    type: "Tournament",
    categoryId: "lor",
    start: DateTime(2026, 11, 26, 18, 0),
    end: DateTime(2026, 11, 26, 21, 0),
    players: 6,
    reserve: [ReserveLine(productId: "p8", unitsPerPlayer: 2)],
  ),
  StoreEvent(
    id: "e7",
    title: "Crown of Embers Prerelease",
    type: "Tournament",
    categoryId: "mtg",
    start: DateTime(2026, 11, 28, 10, 0),
    end: DateTime(2026, 11, 28, 20, 0),
    notes: "One Prerelease Pack (6 boosters) per player.",
    players: 16,
    reserve: [ReserveLine(productId: "p3", unitsPerPlayer: 1)],
  ),
  StoreEvent(
    id: "e8",
    title: "Inventory count",
    type: "Other",
    start: DateTime(2026, 11, 30),
    allDay: true,
  ),
  StoreEvent(
    id: "e9",
    title: "Christmas Tournament",
    type: "Tournament",
    categoryId: "mtg",
    start: DateTime(2026, 12, 19, 16, 0),
    end: DateTime(2026, 12, 19, 21, 0),
    players: 16,
    reserve: [ReserveLine(productId: "p1", unitsPerPlayer: 3)],
  ),
];

/// All-day release events built from products that have a release date.
List<StoreEvent> productReleaseEvents() => [
  for (final product in sampleProducts)
    if (product.releaseDate != null)
      StoreEvent(
        id: "release-${product.id}",
        title: product.name,
        type: "Release",
        categoryId: product.categoryId,
        start: product.releaseDate!,
        allDay: true,
        productId: product.id,
      ),
];

/// Events on [day]: stored events (including weekly repeats) and product
/// releases. All-day events first, then by start time.
List<StoreEvent> eventsForDay(DateTime day) {
  final events = [
    for (final event in sampleEvents)
      if (event.occursOn(day)) event.onDay(day),
    for (final event in productReleaseEvents())
      if (event.occursOn(day)) event,
  ];
  events.sort((a, b) {
    if (a.allDay != b.allDay) return a.allDay ? -1 : 1;
    return a.start.compareTo(b.start);
  });
  return events;
}

/// Removes the event with [id] (all repeats of a weekly event). In memory only.
void deleteEvent(String id) {
  sampleEvents.removeWhere((e) => e.id == id);
}

/// Adds [event], or replaces the one with the same id. In memory only.
void saveEvent(StoreEvent event) {
  final index = sampleEvents.indexWhere((e) => e.id == event.id);
  if (index == -1) {
    sampleEvents.add(event);
  } else {
    sampleEvents[index] = event;
  }
}

/// The stored event with [id] (for weekly events, the original with its
/// first date), or null for release events and unknown ids.
StoreEvent? storedEventById(String id) {
  for (final event in sampleEvents) {
    if (event.id == id) return event;
  }
  return null;
}

// ---------- Sales ----------

/// Generated sales from Jan 1, 2025 to today, until SumUp is connected.
/// More sales on Fridays and weekends, and in the two weeks after a
/// release. A product is only sold from its release date.
final List<Sale> sampleSales = generateSampleSales();

List<Sale> generateSampleSales() {
  final random = Random(42); // Same sales every time the app starts.
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final sales = <Sale>[];
  for (
    var day = DateTime(2025, 1, 1);
    !day.isAfter(today);
    day = DateTime(day.year, day.month, day.day + 1)
  ) {
    final busy = switch (day.weekday) {
      DateTime.friday => 2.5,
      DateTime.saturday => 2.0,
      DateTime.sunday => 1.3,
      _ => 1.0,
    };
    for (final product in sampleProducts) {
      final release = product.releaseDate;
      if (release != null && day.isBefore(release)) continue;
      final isLaunch = release != null && day.difference(release).inDays < 14;
      final factor = busy * (isLaunch ? 2 : 1);
      final units = sampleUnits(random, product.type, factor);
      if (units == 0) continue;
      sales.add(
        Sale(
          id: "s${sales.length + 1}",
          productId: product.id,
          date: DateTime(day.year, day.month, day.day, 10 + random.nextInt(10)),
          units: units,
          unitPrice: product.sellingPrice,
          unitCost: product.distributorPrice,
        ),
      );
    }
  }
  return sales;
}

/// Units of one product sold in a day, by product type.
int sampleUnits(Random random, String type, double factor) {
  switch (type) {
    case "Booster":
      return random.nextInt((3 * factor).round() + 1);
    case "Display":
    case "Bundle":
      return random.nextDouble() < 0.06 * factor ? 1 : 0;
    case "Deck":
    case "Prerelease":
      return random.nextDouble() < 0.25 * factor ? 1 + random.nextInt(2) : 0;
    default:
      return random.nextDouble() < 0.4 * factor ? 1 + random.nextInt(2) : 0;
  }
}

/// Sales between [from] (included) and [to] (not included).
List<Sale> salesBetween(DateTime from, DateTime to) => [
  for (final sale in sampleSales)
    if (!sale.date.isBefore(from) && sale.date.isBefore(to)) sale,
];

Product? productById(String id) {
  for (final product in sampleProducts) {
    if (product.id == id) return product;
  }
  return null;
}

/// Units of a product sold, counted from its sales.
int soldUnitsOf(String productId) => sampleSales
    .where((sale) => sale.productId == productId)
    .fold(0, (sum, sale) => sum + sale.units);

// ---------- Distributors, orders and deliveries ----------
// Distributor names and contacts are made up.

final List<Distributor> sampleDistributors = [
  Distributor(
    id: "d1",
    name: "Iberian Cards Distribution",
    email: "orders@iberiancards.example",
    phone: "+34 600 000 001",
  ),
  Distributor(
    id: "d2",
    name: "TCG Wholesale Europe",
    email: "sales@tcgwholesale.example",
    notes: "Orders close on Mondays.",
  ),
];

final List<Order> sampleOrders = [
  Order(
    id: "o1",
    distributorId: "d1",
    orderDate: DateTime(2026, 9, 1),
    expectedDate: DateTime(2026, 9, 20),
    lines: [
      OrderLine(productId: "p1", orderedUnits: 72, unitCost: 4.10),
      OrderLine(productId: "p2", orderedUnits: 4, unitCost: 128.00),
    ],
  ),
  Order(
    id: "o2",
    distributorId: "d2",
    orderDate: DateTime(2026, 10, 1),
    expectedDate: DateTime(2026, 10, 14),
    lines: [
      OrderLine(productId: "p6", orderedUnits: 48, unitCost: 2.90),
      OrderLine(productId: "p7", orderedUnits: 10, unitCost: 9.50),
    ],
  ),
  Order(
    id: "o3",
    distributorId: "d2",
    orderDate: DateTime(2026, 10, 20),
    expectedDate: DateTime(2026, 11, 5),
    lines: [
      OrderLine(productId: "p4", orderedUnits: 36, unitCost: 3.20),
      OrderLine(productId: "p5", orderedUnits: 6, unitCost: 38.00),
    ],
  ),
  Order(
    id: "o4",
    distributorId: "d1",
    orderDate: DateTime(2026, 11, 10),
    expectedDate: DateTime(2026, 11, 27),
    notes: "Prerelease packs for the Crown of Embers prerelease.",
    lines: [
      OrderLine(productId: "p3", orderedUnits: 24, unitCost: 24.00),
      OrderLine(productId: "p1", orderedUnits: 36, unitCost: 4.10),
    ],
  ),
];

// Sample stock already includes these deliveries.
final List<Delivery> sampleDeliveries = [
  Delivery(
    id: "dl1",
    orderId: "o1",
    date: DateTime(2026, 9, 22),
    notes: "12 boosters missing, not on the invoice.",
    lines: [
      DeliveryLine(productId: "p1", receivedUnits: 60),
      DeliveryLine(productId: "p2", receivedUnits: 4),
    ],
  ),
  Delivery(
    id: "dl2",
    orderId: "o2",
    date: DateTime(2026, 10, 14),
    lines: [
      DeliveryLine(productId: "p6", receivedUnits: 48),
      DeliveryLine(productId: "p7", receivedUnits: 8),
    ],
  ),
  Delivery(
    id: "dl3",
    orderId: "o3",
    date: DateTime(2026, 11, 5),
    lines: [
      DeliveryLine(productId: "p4", receivedUnits: 24),
      DeliveryLine(productId: "p5", receivedUnits: 6),
    ],
  ),
  Delivery(
    id: "dl4",
    orderId: "o3",
    date: DateTime(2026, 11, 12),
    lines: [DeliveryLine(productId: "p4", receivedUnits: 12)],
  ),
];

Distributor? distributorById(String id) {
  for (final distributor in sampleDistributors) {
    if (distributor.id == id) return distributor;
  }
  return null;
}

Order? orderById(String id) {
  for (final order in sampleOrders) {
    if (order.id == id) return order;
  }
  return null;
}

/// Deliveries of one order, oldest first.
List<Delivery> deliveriesOf(String orderId) =>
    sampleDeliveries.where((d) => d.orderId == orderId).toList()
      ..sort((a, b) => a.date.compareTo(b.date));

/// Adds [distributor], or replaces the one with the same id. In memory only.
void saveDistributor(Distributor distributor) {
  final index = sampleDistributors.indexWhere((d) => d.id == distributor.id);
  if (index == -1) {
    sampleDistributors.add(distributor);
  } else {
    sampleDistributors[index] = distributor;
  }
}

bool distributorHasOrders(String id) =>
    sampleOrders.any((order) => order.distributorId == id);

/// Removes a distributor. Only allowed when it has no orders.
void deleteDistributor(String id) {
  sampleDistributors.removeWhere((d) => d.id == id);
}

/// Adds [order], or replaces the one with the same id. In memory only.
void saveOrder(Order order) {
  final index = sampleOrders.indexWhere((o) => o.id == order.id);
  if (index == -1) {
    sampleOrders.add(order);
  } else {
    sampleOrders[index] = order;
  }
}

/// Removes an order. Only allowed when it has no deliveries, so stock
/// never loses track of what arrived.
void deleteOrder(String id) {
  sampleOrders.removeWhere((o) => o.id == id);
}

/// Adds [delivery], or replaces the one with the same id, and moves the
/// difference into stock. Received products take the order's cost as
/// their latest distributor price. In memory only.
void saveDelivery(Delivery delivery) {
  final index = sampleDeliveries.indexWhere((d) => d.id == delivery.id);
  final previous = index == -1 ? null : sampleDeliveries[index];
  final order = orderById(delivery.orderId);
  for (final line in delivery.lines) {
    final before =
        previous?.lines
            .where((l) => l.productId == line.productId)
            .fold(0, (sum, l) => sum + l.receivedUnits) ??
        0;
    final orderLine = order?.lines
        .where((l) => l.productId == line.productId)
        .firstOrNull;
    changeStock(
      line.productId,
      line.receivedUnits - before,
      newDistributorPrice: line.receivedUnits > 0 ? orderLine?.unitCost : null,
    );
  }
  if (index == -1) {
    sampleDeliveries.add(delivery);
  } else {
    sampleDeliveries[index] = delivery;
  }
}

/// Removes a delivery and takes its units back out of stock.
void deleteDelivery(String id) {
  final delivery = sampleDeliveries.where((d) => d.id == id).firstOrNull;
  if (delivery == null) return;
  for (final line in delivery.lines) {
    changeStock(line.productId, -line.receivedUnits);
  }
  sampleDeliveries.remove(delivery);
}

/// Adds [units] (negative to remove) to a product's stock, never below 0.
void changeStock(String productId, int units, {double? newDistributorPrice}) {
  final product = productById(productId);
  if (product == null) return;
  if (units == 0 && newDistributorPrice == null) return;
  final stock = product.stock + units;
  saveProduct(
    product.withStock(
      stock < 0 ? 0 : stock,
      newDistributorPrice: newDistributorPrice,
    ),
  );
}
