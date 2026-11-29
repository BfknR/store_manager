import '../models/store_event.dart';

/// Calendar events the store creates (tournaments, other events).
/// Release events aren't stored: they come from product release dates.
abstract class EventRepository {
  Future<List<StoreEvent>> getEvents();
  Future<void> saveEvent(StoreEvent event);
  Future<void> deleteEvent(String id);
}
