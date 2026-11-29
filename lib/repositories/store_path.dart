import 'package:cloud_firestore/cloud_firestore.dart';

import '../data/store_session.dart';

/// Every store keeps its data under `stores/{storeId}/` (design doc §6).
/// The store is the signed-in user's, from [StoreSession].
CollectionReference<Map<String, dynamic>> storeCollection(String name) =>
    FirebaseFirestore.instance
        .collection("stores")
        .doc(StoreSession.storeId)
        .collection(name);
