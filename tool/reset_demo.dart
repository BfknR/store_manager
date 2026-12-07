// Puts the public demo store back to the sample data (design doc §6, Demo
// reset). Deletes every document visitors added or changed in
// stores/demo, except its members, and writes assets/sample_data.json
// again with its dates moved to the current week.
//
// Run from the project root, with an access token of an account that can
// write to Firestore (the token bypasses the security rules):
//
//   FIRESTORE_TOKEN=$(gcloud auth print-access-token) dart run tool/reset_demo.dart --dry-run
//   FIRESTORE_TOKEN=$(gcloud auth print-access-token) dart run tool/reset_demo.dart
//
// --dry-run only lists what would change. Uses dart:io and Firestore's
// REST API, so it needs no extra packages.

// A command-line script: print is its output.
// ignore_for_file: avoid_print

import 'dart:convert';
import 'dart:io';

import 'package:store_manager/data/sample_data.dart';

const projectId = "store-manager-ajproductions";

// Fixed on purpose: this script must never touch a real store.
const storeId = "demo";

/// Collections of the store that the reset leaves alone, so guests stay
/// joined and don't need the code again.
const keptCollections = {"members"};

const documentsPath = "projects/$projectId/databases/(default)/documents";
const storePath = "$documentsPath/stores/$storeId";
const apiRoot = "https://firestore.googleapis.com/v1";

/// Firestore allows at most 500 writes per commit.
const maxWritesPerCommit = 500;

Future<void> main(List<String> args) async {
  final dryRun = args.contains("--dry-run");
  final token = Platform.environment["FIRESTORE_TOKEN"];
  if (token == null || token.isEmpty) {
    stderr.writeln(
      "Set FIRESTORE_TOKEN, e.g. FIRESTORE_TOKEN=\$(gcloud auth print-access-token)",
    );
    exitCode = 64;
    return;
  }

  final json = jsonDecode(File("assets/sample_data.json").readAsStringSync());
  final sample = SampleData.fromJson(json, today: DateTime.now());
  final api = FirestoreApi(token);
  try {
    final existing = <String>{};
    for (final collection in await api.listCollectionIds(storePath)) {
      if (keptCollections.contains(collection)) continue;
      existing.addAll(await api.listDocumentNames("$storePath/$collection"));
    }

    final writes = planWrites(existing, sampleDocuments(sample));
    printSummary(writes);
    if (dryRun) {
      print("Dry run: nothing changed.");
      return;
    }
    for (var i = 0; i < writes.length; i += maxWritesPerCommit) {
      final end = (i + maxWritesPerCommit).clamp(0, writes.length);
      await api.commit(writes.sublist(i, end));
    }
    print("Demo store reset.");
  } finally {
    api.close();
  }
}

/// The sample data as Firestore documents: full document name → data.
/// Uses each item's toJson(), as the app's repositories do.
Map<String, Map<String, dynamic>> sampleDocuments(SampleData sample) {
  final lists = <String, List<({String id, Map<String, dynamic> data})>>{
    "categories": [
      for (final x in sample.categories) (id: x.id, data: x.toJson()),
    ],
    "collections": [
      for (final x in sample.collections) (id: x.id, data: x.toJson()),
    ],
    "products": [for (final x in sample.products) (id: x.id, data: x.toJson())],
    "distributors": [
      for (final x in sample.distributors) (id: x.id, data: x.toJson()),
    ],
    "orders": [for (final x in sample.orders) (id: x.id, data: x.toJson())],
    "deliveries": [
      for (final x in sample.deliveries) (id: x.id, data: x.toJson()),
    ],
    "events": [for (final x in sample.events) (id: x.id, data: x.toJson())],
  };
  return {
    for (final MapEntry(key: collection, value: items) in lists.entries)
      for (final item in items) "$storePath/$collection/${item.id}": item.data,
  };
}

/// The writes that reset the store: a delete for every existing document
/// that isn't a sample one, then a full overwrite of every sample document
/// (which also undoes visitors' edits to it). A document is written only
/// once, as Firestore requires within a commit.
List<Map<String, dynamic>> planWrites(
  Set<String> existing,
  Map<String, Map<String, dynamic>> sample,
) => [
  for (final name in existing.toList()..sort())
    if (!sample.containsKey(name)) {"delete": name},
  for (final MapEntry(key: name, value: data) in sample.entries)
    {
      "update": {"name": name, "fields": firestoreFields(data)},
    },
];

void printSummary(List<Map<String, dynamic>> writes) {
  final counts = <String, ({int deleted, int written})>{};
  for (final write in writes) {
    final isDelete = write.containsKey("delete");
    final name = isDelete
        ? write["delete"] as String
        : write["update"]["name"] as String;
    final collection = name.substring(storePath.length + 1).split("/").first;
    final c = counts[collection] ?? (deleted: 0, written: 0);
    counts[collection] = isDelete
        ? (deleted: c.deleted + 1, written: c.written)
        : (deleted: c.deleted, written: c.written + 1);
  }
  for (final MapEntry(key: collection, value: c) in counts.entries) {
    print("$collection: ${c.deleted} to delete, ${c.written} to write");
  }
}

/// A JSON map as Firestore `fields`.
Map<String, dynamic> firestoreFields(Map<String, dynamic> data) => {
  for (final MapEntry(:key, :value) in data.entries) key: firestoreValue(value),
};

/// One JSON value as a Firestore `Value`, with the same types the app's
/// Firestore SDK writes (Dart ints as integers, doubles as doubles).
Map<String, dynamic> firestoreValue(Object? value) => switch (value) {
  null => {"nullValue": null},
  bool b => {"booleanValue": b},
  int i => {"integerValue": "$i"},
  double d => {"doubleValue": d},
  String s => {"stringValue": s},
  List l => {
    "arrayValue": {
      "values": [for (final x in l) firestoreValue(x)],
    },
  },
  Map m => {
    "mapValue": {"fields": firestoreFields(Map<String, dynamic>.from(m))},
  },
  _ => throw ArgumentError("Can't store ${value.runtimeType} in Firestore"),
};

/// The few Firestore REST calls the reset needs.
class FirestoreApi {
  final String token;
  final HttpClient _client = HttpClient();

  FirestoreApi(this.token);

  Future<Map<String, dynamic>> _send(
    String method,
    String path, [
    Map<String, dynamic>? body,
  ]) async {
    final request = await _client.openUrl(method, Uri.parse("$apiRoot/$path"));
    request.headers.set(HttpHeaders.authorizationHeader, "Bearer $token");
    if (body != null) {
      request.headers.contentType = ContentType.json;
      request.write(jsonEncode(body));
    }
    final response = await request.close();
    final text = await response.transform(utf8.decoder).join();
    if (response.statusCode >= 300) {
      throw HttpException("$method $path: ${response.statusCode} $text");
    }
    return text.isEmpty ? {} : jsonDecode(text) as Map<String, dynamic>;
  }

  Future<List<String>> listCollectionIds(String documentName) async {
    final ids = <String>[];
    String? pageToken;
    do {
      final page = await _send("POST", "$documentName:listCollectionIds", {
        "pageSize": 100,
        "pageToken": ?pageToken,
      });
      ids.addAll([for (final id in page["collectionIds"] ?? []) id as String]);
      pageToken = page["nextPageToken"];
    } while (pageToken != null);
    return ids;
  }

  Future<List<String>> listDocumentNames(String collectionName) async {
    final names = <String>[];
    String? pageToken;
    do {
      final query = pageToken == null
          ? ""
          : "&pageToken=${Uri.encodeQueryComponent(pageToken)}";
      final page = await _send("GET", "$collectionName?pageSize=300$query");
      names.addAll([
        for (final doc in page["documents"] ?? []) doc["name"] as String,
      ]);
      pageToken = page["nextPageToken"];
    } while (pageToken != null);
    return names;
  }

  Future<void> commit(List<Map<String, dynamic>> writes) =>
      _send("POST", "$documentsPath:commit", {"writes": writes});

  void close() => _client.close();
}
