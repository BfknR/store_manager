/// "6.00 €"
String formatMoney(double amount) => "${amount.toStringAsFixed(2)} €";

/// Reads a price typed with a comma or a dot: "6,5" and "6.5" are 6.50.
double? parsePrice(String text) =>
    double.tryParse(text.trim().replaceAll(",", "."));
