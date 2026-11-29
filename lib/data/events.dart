import '../models/store_event.dart';
import '../repositories/event_repository.dart';
import '../repositories/firebase_event_repository.dart';
import 'catalog.dart';

/// The store's events, read from Firestore through the repository when
/// the app starts and kept up to date on every save or delete, like
/// [Catalog] and Purchases. The calendar asks for the events of each day
/// cell while it builds.
class Events {
  static final EventRepository eventRepository = FirebaseEventRepository();

  /// Stored events only (a weekly event once, with its first date).
  static List<StoreEvent> stored = [];

  /// Reads the events again from Firestore.
  static Future<void> load() async {
    stored = await eventRepository.getEvents();
  }

  /// Saves [event] in Firestore, then in this copy.
  static Future<void> saveEvent(StoreEvent event) async {
    await eventRepository.saveEvent(event);
    final index = stored.indexWhere((e) => e.id == event.id);
    if (index == -1) {
      stored.add(event);
    } else {
      stored[index] = event;
    }
  }

  /// Deletes the event (all repeats of a weekly event) in Firestore, then
  /// in this copy.
  static Future<void> deleteEvent(String id) async {
    await eventRepository.deleteEvent(id);
    stored.removeWhere((e) => e.id == id);
  }
}

/// All-day release events built from products that have a release date.
List<StoreEvent> productReleaseEvents() => [
  for (final product in Catalog.products)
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
    for (final event in Events.stored)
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

/// The stored event with [id] (for weekly events, the original with its
/// first date), or null for release events and unknown ids.
StoreEvent? storedEventById(String id) {
  for (final event in Events.stored) {
    if (event.id == id) return event;
  }
  return null;
}
