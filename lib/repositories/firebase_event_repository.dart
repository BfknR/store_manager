import 'package:cloud_firestore/cloud_firestore.dart' show CollectionReference;

import '../models/store_event.dart';
import 'event_repository.dart';
import 'store_path.dart';

/// Events in `stores/{storeId}/events`, keyed by their id. A weekly event
/// is one document with its first date; the app works out the repeats.
class FirebaseEventRepository extends EventRepository {
  CollectionReference<Map<String, dynamic>> get events =>
      storeCollection("events");

  @override
  Future<List<StoreEvent>> getEvents() async {
    final snapshot = await events.get();
    return snapshot.docs.map((doc) => StoreEvent.fromJson(doc.data())).toList();
  }

  @override
  Future<void> saveEvent(StoreEvent event) =>
      events.doc(event.id).set(event.toJson());

  @override
  Future<void> deleteEvent(String id) => events.doc(id).delete();
}
