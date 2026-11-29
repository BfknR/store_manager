/// What a user can do in a store. Only [staff] is given out for now
/// (joining with the store code); [owner] is set by hand in the Firebase
/// console. Roles are stored so later screens and rules can tell them
/// apart (design doc §6, Stores and members).
class StoreRole {
  static const String owner = "owner";
  static const String staff = "staff";
}

/// A user's place in a store: `stores/{storeId}/members/{userId}`.
class Membership {
  final String storeId;
  final String storeName;
  final String role;

  Membership({
    required this.storeId,
    required this.storeName,
    required this.role,
  });

  bool get isOwner => role == StoreRole.owner;
}
