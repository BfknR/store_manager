import '../models/distributor.dart';

/// The companies the store orders from.
abstract class DistributorRepository {
  Future<List<Distributor>> getDistributors();
  Future<void> saveDistributor(Distributor distributor);
  Future<void> deleteDistributor(String id);
}
