import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/membership.dart';
import 'membership_repository.dart';

/// Memberships in Firestore:
/// - `joinCodes/{code}` → `{storeId}`: which store a code opens. It can be
///   read only by asking for that exact code, so codes can't be listed.
/// - `stores/{storeId}` → `{name}`: readable by its members.
/// - `stores/{storeId}/members/{userId}` → `{role, joinCode, joinedAt}`.
///   The rules only let a user create their own, as staff, with a code
///   that really belongs to that store.
/// - `users/{userId}` → `{storeId}`: the store the app opens.
class FirebaseMembershipRepository extends MembershipRepository {
  final firestore = FirebaseFirestore.instance;

  @override
  Future<Membership?> getMembership(String userId) async {
    final user = await firestore.collection("users").doc(userId).get();
    final storeId = user.data()?["storeId"] as String?;
    if (storeId == null) return null;
    final store = firestore.collection("stores").doc(storeId);
    final member = await store.collection("members").doc(userId).get();
    if (!member.exists) return null;
    final storeData = (await store.get()).data();
    return Membership(
      storeId: storeId,
      storeName: storeData?["name"] ?? storeId,
      role: member.data()?["role"] ?? StoreRole.staff,
    );
  }

  @override
  Future<Membership?> joinWithCode(String userId, String code) async {
    final codeDoc = await firestore.collection("joinCodes").doc(code).get();
    final storeId = codeDoc.data()?["storeId"] as String?;
    if (storeId == null) return null;
    final store = firestore.collection("stores").doc(storeId);
    // Both in one batch: the rules check the membership exists once the
    // batch is applied before accepting the user record.
    final batch = firestore.batch();
    batch.set(store.collection("members").doc(userId), {
      "role": StoreRole.staff,
      "joinCode": code,
      "joinedAt": FieldValue.serverTimestamp(),
    });
    batch.set(firestore.collection("users").doc(userId), {"storeId": storeId});
    await batch.commit();
    return getMembership(userId);
  }
}
