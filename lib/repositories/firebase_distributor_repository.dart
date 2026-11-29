import 'package:cloud_firestore/cloud_firestore.dart' show CollectionReference;

import '../models/distributor.dart';
import 'distributor_repository.dart';
import 'store_path.dart';

/// Distributors in `stores/{storeId}/distributors`, keyed by their id.
class FirebaseDistributorRepository extends DistributorRepository {
  CollectionReference<Map<String, dynamic>> get distributors =>
      storeCollection("distributors");

  @override
  Future<List<Distributor>> getDistributors() async {
    final snapshot = await distributors.orderBy("name").get();
    return snapshot.docs
        .map((doc) => Distributor.fromJson(doc.data()))
        .toList();
  }

  @override
  Future<void> saveDistributor(Distributor distributor) =>
      distributors.doc(distributor.id).set(distributor.toJson());

  @override
  Future<void> deleteDistributor(String id) => distributors.doc(id).delete();
}
