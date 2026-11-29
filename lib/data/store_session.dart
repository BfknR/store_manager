import 'package:firebase_auth/firebase_auth.dart';

import '../models/membership.dart';
import '../repositories/firebase_membership_repository.dart';
import '../repositories/membership_repository.dart';

/// The store the signed-in user works in. Set by the splash screen (or
/// the join-store screen) before any store data is read; every repository
/// reads and writes under `stores/{storeId}/`.
class StoreSession {
  static final MembershipRepository membershipRepository =
      FirebaseMembershipRepository();

  static Membership? membership;

  static String get storeId => membership!.storeId;

  /// Reads the signed-in user's store. False if they haven't joined one.
  static Future<bool> load() async {
    final user = FirebaseAuth.instance.currentUser!;
    membership = await membershipRepository.getMembership(user.uid);
    return membership != null;
  }

  /// Joins the store with [code]. False if the code doesn't exist.
  static Future<bool> join(String code) async {
    final user = FirebaseAuth.instance.currentUser!;
    membership = await membershipRepository.joinWithCode(
      user.uid,
      normalizeStoreCode(code),
    );
    return membership != null;
  }

  static void clear() => membership = null;
}

/// Codes are stored in capitals without spaces ("ab12 cd34" → "AB12CD34"),
/// so they can be typed in any case. The dash is kept.
String normalizeStoreCode(String code) =>
    code.toUpperCase().replaceAll(RegExp(r"\s"), "");
