import '../models/order.dart';
import '../models/product.dart';
import 'ean.dart';

// Search for the product picker (design doc A10, "Suggestions while
// typing"). Pure functions, so they can be tested and work the same with
// Firebase later.

/// Most suggestions shown while searching.
const int maxSuggestions = 8;

/// Lowercase without accents, one character for one character, so an
/// index in the folded text is the same index in the original
/// ("Pokémon" → "pokemon").
String foldText(String text) {
  const from = "áàâäãåéèêëíìîïóòôöõúùûüñçÁÀÂÄÃÅÉÈÊËÍÌÎÏÓÒÔÖÕÚÙÛÜÑÇ";
  const to = "aaaaaaeeeeiiiiooooouuuuncaaaaaaeeeeiiiiooooouuuunc";
  final buffer = StringBuffer();
  for (final char in text.split("")) {
    final index = from.indexOf(char);
    buffer.write(index == -1 ? char.toLowerCase() : to[index]);
  }
  return buffer.toString();
}

/// Where [query] appears in [text], ignoring case and accents, or -1.
int matchStart(String text, String query) {
  final folded = foldText(query.trim());
  if (folded.isEmpty) return -1;
  return foldText(text).indexOf(folded);
}

/// The words of [query], folded, without empty ones.
List<String> queryWords(String query) => [
  for (final word in foldText(query).split(RegExp(r"\s+")))
    if (word.isNotEmpty) word,
];

/// Parts of [text] to show in bold for [query]: the whole query where it
/// appears, otherwise each word on its own. As (start, length) pairs.
List<(int, int)> matchRanges(String text, String query) {
  final whole = matchStart(text, query);
  if (whole >= 0) return [(whole, query.trim().length)];
  final folded = foldText(text);
  return [
    for (final word in queryWords(query))
      if (folded.indexOf(word) case final start when start >= 0)
        (start, word.length),
  ];
}

/// How well [product] matches [query]: lower is better, null is no match.
/// 0 exact EAN, 1 EAN starts with it, 2 name starts with it, 3 name
/// contains it, 4 category contains it, 5 every word is in the name or
/// the category ("pokemon booster").
int? matchRank(Product product, String categoryName, String query) {
  final trimmed = query.trim();
  if (trimmed.isEmpty) return null;
  final ean = normalizeEan(trimmed);
  if (product.ean != null && isValidEan(eanDigits(trimmed)) && product.ean == ean) {
    return 0;
  }
  if (eanStartsWith(product.ean, trimmed)) return 1;
  final nameMatch = matchStart(product.name, trimmed);
  if (nameMatch == 0) return 2;
  if (nameMatch > 0) return 3;
  if (matchStart(categoryName, trimmed) >= 0) return 4;
  final words = queryWords(trimmed);
  final haystack = "${foldText(product.name)} ${foldText(categoryName)}";
  if (words.length > 1 && words.every(haystack.contains)) return 5;
  return null;
}

/// Products matching [query], best first, then by name. With an empty
/// query every product is returned by name, so the list can be browsed.
List<Product> searchProducts(
  List<Product> products,
  String query,
  String Function(Product) categoryName,
) {
  if (query.trim().isEmpty) {
    return [...products]..sort((a, b) => a.name.compareTo(b.name));
  }
  final ranked = <(int, Product)>[
    for (final product in products)
      if (matchRank(product, categoryName(product), query) case final rank?)
        (rank, product),
  ]..sort((a, b) {
      final byRank = a.$1.compareTo(b.$1);
      return byRank != 0 ? byRank : a.$2.name.compareTo(b.$2.name);
    });
  return [for (final (_, product) in ranked.take(maxSuggestions)) product];
}

/// The product with exactly this EAN when [query] is a full, valid EAN.
/// The picker adds it straight away, without a tap.
Product? exactEanMatch(List<Product> products, String query) {
  final digits = eanDigits(query);
  if (!RegExp(r"^[0-9\s-]+$").hasMatch(query.trim())) return null;
  if (!isValidEan(digits)) return null;
  final ean = normalizeEan(digits);
  for (final product in products) {
    if (product.ean == ean) return product;
  }
  return null;
}

/// The cost of [productId] in its most recent order, or null if it was
/// never ordered. Helps tell similar products apart in the picker.
double? lastOrderCost(String productId, List<Order> orders) {
  Order? latest;
  double? cost;
  for (final order in orders) {
    for (final line in order.lines) {
      if (line.productId != productId) continue;
      if (latest == null || order.orderDate.isAfter(latest.orderDate)) {
        latest = order;
        cost = line.unitCost;
      }
    }
  }
  return cost;
}
