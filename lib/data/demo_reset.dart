import 'package:cloud_firestore/cloud_firestore.dart';

import '../repositories/store_path.dart';
import 'sample_data_loader.dart';
import 'store_session.dart';

// Puts the public demo store back to the sample data (design doc §6, Demo
// reset). Runs only in the demo store: a real store never resets.

/// The public demo's store, joined with the code DEMO.
const demoStoreId = "demo";

/// How old the last reset must be for the next visitor to reset again.
const demoResetInterval = Duration(hours: 24);

/// Whether the signed-in user is in the public demo store.
bool get isDemoStore => StoreSession.membership?.storeId == demoStoreId;

/// Whether the demo is due a reset: never reset, last reset at least
/// [demoResetInterval] ago, or a last reset in the future (a device with a
/// wrong clock must not block resets for everyone else).
bool demoResetIsDue(DateTime? lastReset, DateTime now) =>
    lastReset == null ||
    lastReset.isAfter(now) ||
    now.difference(lastReset) >= demoResetInterval;

/// `stores/demo/meta/demoReset` → { lastReset }: when the demo was last
/// reset. Members can write it like any other store data.
DocumentReference<Map<String, dynamic>> get _resetDoc =>
    storeCollection("meta").doc("demoReset");

/// Resets the demo store if it's due. Does nothing outside the demo store.
/// True if it reset. Call before loading the store's data, so the app
/// reads the reset data.
Future<bool> resetDemoStoreIfDue() async {
  if (!isDemoStore) return false;
  final raw = (await _resetDoc.get()).data()?["lastReset"];
  final lastReset = raw is String ? DateTime.tryParse(raw) : null;
  if (!demoResetIsDue(lastReset, DateTime.now())) return false;
  await resetDemoStore();
  return true;
}

/// Deletes every document visitors added to the demo's data, writes the
/// sample data again (dates moved to this week) and records the reset.
/// Members are kept, so visitors stay joined. Two visitors resetting at
/// once is harmless: both write the same data. Doesn't reload Catalog,
/// Purchases or Events; the caller does.
Future<void> resetDemoStore() async {
  if (!isDemoStore) {
    throw StateError("Only the demo store can be reset");
  }
  final sample = await readSampleData();
  final docs = sample.documents;

  final existing = await Future.wait([
    for (final collection in docs.keys) storeCollection(collection).get(),
  ]);

  final writes = <void Function(WriteBatch)>[];
  var i = 0;
  for (final MapEntry(key: collection, value: items) in docs.entries) {
    for (final doc in existing[i++].docs) {
      if (!items.containsKey(doc.id)) {
        writes.add((batch) => batch.delete(doc.reference));
      }
    }
    for (final MapEntry(key: id, value: data) in items.entries) {
      final ref = storeCollection(collection).doc(id);
      writes.add((batch) => batch.set(ref, data));
    }
  }
  // Last, so the reset only counts as done once everything is written.
  writes.add(
    (batch) =>
        batch.set(_resetDoc, {"lastReset": DateTime.now().toIso8601String()}),
  );

  // At most 500 writes per batch. The demo's size fits in one, so a reset
  // is all-or-nothing.
  for (var start = 0; start < writes.length; start += 500) {
    final batch = FirebaseFirestore.instance.batch();
    for (final write in writes.skip(start).take(500)) {
      write(batch);
    }
    await batch.commit();
  }
}
