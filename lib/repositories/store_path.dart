import 'package:cloud_firestore/cloud_firestore.dart';

/// Every store keeps its data under `stores/{storeId}/` (design doc §6).
/// Fixed for now; it will come from the signed-in user once stores have
/// real accounts.
const String currentStoreId = "el-encuentro";

/// `stores/{currentStoreId}/{name}`.
CollectionReference<Map<String, dynamic>> storeCollection(String name) =>
    FirebaseFirestore.instance
        .collection("stores")
        .doc(currentStoreId)
        .collection(name);
