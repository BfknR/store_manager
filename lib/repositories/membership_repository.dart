import '../models/membership.dart';

/// Which store the signed-in user belongs to, and joining one with its
/// store code.
abstract class MembershipRepository {
  /// The user's store, or null if they haven't joined one yet.
  Future<Membership?> getMembership(String userId);

  /// Joins the store that [code] belongs to as staff. Returns the new
  /// membership, or null if no store has that code.
  Future<Membership?> joinWithCode(String userId, String code);
}
