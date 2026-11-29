import 'package:flutter_test/flutter_test.dart';
import 'package:store_manager/utils/ean.dart';

void main() {
  group("EAN", () {
    test("accepts valid 13, 12 and 8 digit codes", () {
      expect(isValidEan("8427001000013"), isTrue);
      expect(isValidEan("810199506364"), isTrue); // UPC-A
      expect(isValidEan("96385074"), isTrue); // EAN-8
    });

    test("rejects a wrong check digit or length", () {
      expect(isValidEan("8427001000014"), isFalse);
      expect(isValidEan("842700100001"), isFalse);
      expect(isValidEan("12345"), isFalse);
    });

    test("normalizes spaces, dashes and 12 digits", () {
      expect(normalizeEan("842 7001-000013"), "8427001000013");
      expect(normalizeEan("810199506364"), "0810199506364");
    });

    test("explains what's wrong", () {
      expect(eanError(""), isNull);
      expect(eanError("8427001000013"), isNull);
      expect(eanError("abc"), "Only numbers");
      expect(eanError("12345"), contains("this has 5"));
      expect(eanError("8427001000014"), contains("doesn't match"));
    });

    test("prefix search needs 3 digits and handles the leading 0", () {
      expect(eanStartsWith("8427001000013", "842"), isTrue);
      expect(eanStartsWith("8427001000013", "84"), isFalse);
      expect(eanStartsWith("0810199506364", "81019"), isTrue);
      expect(eanStartsWith("8427001000013", "Pokémon 842"), isFalse);
      expect(eanStartsWith(null, "842"), isFalse);
    });
  });
}
