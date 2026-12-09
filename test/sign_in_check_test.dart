import 'package:flutter_test/flutter_test.dart';
import 'package:store_manager/data/sign_in_check.dart';

void main() {
  group("Saved sign-in check", () {
    test("keeps the sign-in when the problem is temporary", () {
      expect(isRejectedSignIn("network-request-failed"), isFalse);
      expect(isRejectedSignIn("too-many-requests"), isFalse);
    });

    test("drops the sign-in when Firebase rejects it", () {
      expect(isRejectedSignIn("user-not-found"), isTrue);
      expect(isRejectedSignIn("user-disabled"), isTrue);
      expect(isRejectedSignIn("user-token-expired"), isTrue);
      expect(isRejectedSignIn("internal-error"), isTrue);
    });
  });
}
