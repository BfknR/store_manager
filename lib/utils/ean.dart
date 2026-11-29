// EAN codes: the number printed under a product's barcode (design doc
// §6 Rules). 8, 12 (UPC-A, used by US products) and 13 digits are
// accepted. A 12-digit code is stored as 13 digits with a leading 0, so
// both forms of the same code match.

/// Only the digits of [text]: spaces, dashes and anything else removed.
String eanDigits(String text) => text.replaceAll(RegExp(r"[^0-9]"), "");

/// The form an EAN is stored in: digits only, 12 digits padded to 13.
/// Doesn't check that it's valid.
String normalizeEan(String text) {
  final digits = eanDigits(text);
  return digits.length == 12 ? "0$digits" : digits;
}

/// True when [digits] has a valid length and its last digit is the right
/// check digit, which catches most typos.
bool isValidEan(String digits) {
  if (!RegExp(r"^[0-9]+$").hasMatch(digits)) return false;
  if (![8, 12, 13].contains(digits.length)) return false;
  return eanCheckDigit(digits.substring(0, digits.length - 1)) ==
      int.parse(digits[digits.length - 1]);
}

/// The check digit for [body] (every digit but the last). From the
/// right, digits are weighted 3, 1, 3, 1…
int eanCheckDigit(String body) {
  var sum = 0;
  for (var i = 0; i < body.length; i++) {
    final digit = int.parse(body[body.length - 1 - i]);
    sum += i.isEven ? digit * 3 : digit;
  }
  return (10 - sum % 10) % 10;
}

/// Error message for the EAN field, or null when it's fine. An empty
/// field is fine: the EAN is optional.
String? eanError(String text) {
  final digits = eanDigits(text);
  if (digits.isEmpty) return text.trim().isEmpty ? null : "Only numbers";
  if (![8, 12, 13].contains(digits.length)) {
    return "An EAN has 8, 12 or 13 digits (this has ${digits.length})";
  }
  if (!isValidEan(digits)) return "Check the digits, the last one doesn't match";
  return null;
}

/// True when [ean] (stored form) starts with the digits typed in [query].
/// Needs at least 3 digits, since fewer would match almost everything.
/// "81019…" also finds the stored "081019…".
bool eanStartsWith(String? ean, String query) {
  if (ean == null) return false;
  // Only digits, spaces and dashes: "Pokémon 151" is a name search.
  if (!RegExp(r"^[0-9\s-]+$").hasMatch(query.trim())) return false;
  final digits = eanDigits(query);
  if (digits.length < 3) return false;
  return ean.startsWith(digits) || ean.startsWith("0$digits");
}
