import 'package:flutter/material.dart';

import '../data/catalog.dart';
import '../data/purchases.dart';
import '../models/product.dart';
import '../styles/app_styles.dart';
import '../utils/ean.dart';
import '../utils/number_format.dart';
import '../utils/product_search.dart';
import 'image_placeholder.dart';

/// Bottom sheet to choose a product (design doc A10, "Adding products
/// quickly"). One search box matches the name, the category or the start
/// of the EAN, and suggestions update with every character.
///
/// - [excludeIds] are left out of the list.
/// - [inOrderIds] are shown as "In order" and can't be chosen again.
/// - With [allowCreate], a last row creates a new product on the spot.
class ProductPicker extends StatefulWidget {
  const ProductPicker({
    super.key,
    this.excludeIds = const {},
    this.inOrderIds = const {},
    this.allowCreate = false,
  });

  final Set<String> excludeIds;
  final Set<String> inOrderIds;
  final bool allowCreate;

  /// Completes with the chosen or created product, or null if closed.
  static Future<Product?> show(
    BuildContext context, {
    Set<String> excludeIds = const {},
    Set<String> inOrderIds = const {},
    bool allowCreate = false,
  }) {
    return showModalBottomSheet<Product>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => FractionallySizedBox(
        heightFactor: 0.85,
        child: ProductPicker(
          excludeIds: excludeIds,
          inOrderIds: inOrderIds,
          allowCreate: allowCreate,
        ),
      ),
    );
  }

  @override
  State<ProductPicker> createState() => _ProductPickerState();
}

class _ProductPickerState extends State<ProductPicker> {
  final searchController = TextEditingController();

  /// true while the "Create product" form is shown instead of the list.
  bool creating = false;

  List<Product> get candidates => Catalog.products
      .where((p) => !widget.excludeIds.contains(p.id))
      .toList();

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  String categoryName(Product product) =>
      categoryById(product.categoryId)?.name ?? "";

  void onSearchChanged(String text) {
    // A full EAN that matches exactly is added without a tap.
    final exact = exactEanMatch(candidates, text);
    if (exact != null && !widget.inOrderIds.contains(exact.id)) {
      Navigator.pop(context, exact);
      return;
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final query = searchController.text;
    if (creating) {
      final digitsOnly = RegExp(r"^[0-9\s-]+$").hasMatch(query.trim());
      return _QuickProductForm(
        initialName: digitsOnly ? "" : query.trim(),
        initialEan: digitsOnly ? query.trim() : "",
        onBack: () {
          creating = false;
          setState(() {});
        },
      );
    }
    final results = searchProducts(candidates, query, categoryName);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: TextField(
            controller: searchController,
            autocorrect: false,
            decoration: InputDecoration(
              hintText: "Search by name, category or EAN",
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
              isDense: true,
            ),
            onChanged: onSearchChanged,
          ),
        ),
        Expanded(
          child: ListView(
            padding: EdgeInsets.only(
              bottom: MediaQuery.viewInsetsOf(context).bottom + 16,
            ),
            children: [
              if (results.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    query.trim().isEmpty ? "No products" : "No matches",
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              for (final product in results) suggestionTile(product, query),
              if (widget.allowCreate) createTile(query),
            ],
          ),
        ),
      ],
    );
  }

  /// Name, category, EAN and last cost, with the typed part in bold.
  Widget suggestionTile(Product product, String query) {
    final colors = Theme.of(context).colorScheme;
    final inOrder = widget.inOrderIds.contains(product.id);
    final cost = lastOrderCost(product.id, Purchases.orders);
    final subtitleStyle = TextStyle(color: colors.onSurfaceVariant);
    return ListTile(
      enabled: !inOrder,
      leading: Icon(ImagePlaceholder.iconForType(product.type)),
      title: Text.rich(
        highlightedSpan(product.name, matchRanges(product.name, query)),
        style: DefaultTextStyle.of(context).style.copyWith(fontSize: 16),
      ),
      subtitle: Text.rich(
        TextSpan(
          style: subtitleStyle,
          children: [
            TextSpan(text: categoryName(product)),
            if (product.ean != null) ...[
              TextSpan(text: " · "),
              eanSpan(product.ean!, query),
            ],
            TextSpan(
              text: cost == null
                  ? " · Never ordered"
                  : " · Last cost ${formatMoney(cost)}",
            ),
          ],
        ),
      ),
      trailing: inOrder
          ? Text(
              "In order",
              style: TextStyle(
                color: colors.primary,
                fontWeight: FontWeight.bold,
              ),
            )
          : null,
      onTap: () => Navigator.pop(context, product),
    );
  }

  /// The EAN with the typed digits in bold. A 12-digit search matches the
  /// stored 13 digits after their leading 0.
  InlineSpan eanSpan(String ean, String query) {
    if (!eanStartsWith(ean, query)) return TextSpan(text: ean);
    final digits = eanDigits(query);
    final start = ean.startsWith(digits) ? 0 : 1;
    return highlightedSpan(ean, [(start, digits.length)]);
  }

  /// [text] with each (start, length) range in bold.
  InlineSpan highlightedSpan(String text, List<(int, int)> ranges) {
    final bold = List.filled(text.length, false);
    for (final (start, length) in ranges) {
      for (var i = start; i < start + length && i < text.length; i++) {
        bold[i] = true;
      }
    }
    final spans = <TextSpan>[];
    var from = 0;
    for (var i = 1; i <= text.length; i++) {
      if (i == text.length || bold[i] != bold[from]) {
        spans.add(
          TextSpan(
            text: text.substring(from, i),
            style: bold[from] ? TextStyle(fontWeight: FontWeight.bold) : null,
          ),
        );
        from = i;
      }
    }
    return TextSpan(children: spans);
  }

  /// Always the last row, so a new product can be made even when the
  /// suggestions are close but not the right one.
  Widget createTile(String query) {
    final colors = Theme.of(context).colorScheme;
    final trimmed = query.trim();
    return ListTile(
      leading: Icon(Icons.add_circle_outline, color: colors.primary),
      title: Text(
        "Create product",
        style: TextStyle(color: colors.primary, fontWeight: FontWeight.bold),
      ),
      subtitle: trimmed.isEmpty ? null : Text("With \"$trimmed\""),
      onTap: () {
        FocusScope.of(context).unfocus();
        creating = true;
        setState(() {});
      },
    );
  }
}

/// Short form to create a product without leaving the order. The cost is
/// this order's cost and is also saved as the distributor price.
/// Collection, release date and image can be added later in A04.
class _QuickProductForm extends StatefulWidget {
  const _QuickProductForm({
    required this.initialName,
    required this.initialEan,
    required this.onBack,
  });

  final String initialName;
  final String initialEan;
  final VoidCallback onBack;

  @override
  State<_QuickProductForm> createState() => _QuickProductFormState();
}

class _QuickProductFormState extends State<_QuickProductForm> {
  final formKey = GlobalKey<FormState>();
  String? categoryId;
  String? type;
  late final nameController = TextEditingController(text: widget.initialName);
  late final eanController = TextEditingController(text: widget.initialEan);
  final sellingPriceController = TextEditingController();
  final costController = TextEditingController();

  @override
  void dispose() {
    nameController.dispose();
    eanController.dispose();
    sellingPriceController.dispose();
    costController.dispose();
    super.dispose();
  }

  String? validatePrice(String? text) {
    if (text == null || text.trim().isEmpty) return "Required";
    final price = parsePrice(text);
    if (price == null) return "Not a valid price";
    if (price < 0) return "Can't be negative";
    return null;
  }

  String? validateEan(String? text) {
    final error = eanError(text ?? "");
    if (error != null) return error;
    final ean = normalizeEan(text ?? "");
    if (ean.isEmpty) return null;
    final other = productByEan(ean);
    return other == null ? null : "Already used by ${other.name}";
  }

  /// True while waiting for Firestore.
  bool saving = false;

  Future<void> save() async {
    if (!formKey.currentState!.validate()) return;
    final ean = normalizeEan(eanController.text);
    final product = Product(
      id: "p${DateTime.now().millisecondsSinceEpoch}",
      name: nameController.text.trim(),
      categoryId: categoryId!,
      type: type!,
      ean: ean.isEmpty ? null : ean,
      sellingPrice: parsePrice(sellingPriceController.text)!,
      distributorPrice: parsePrice(costController.text)!,
    );
    saving = true;
    setState(() {});
    try {
      await Catalog.saveProduct(product);
    } catch (e) {
      debugPrint("Product not created: $e");
      if (!mounted) return;
      saving = false;
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Couldn't create the product"),
          action: SnackBarAction(label: "RETRY", onPressed: save),
        ),
      );
      return;
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("${product.name} created")),
    );
    Navigator.pop(context, product);
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: ListView(
        padding: EdgeInsets.fromLTRB(
          16,
          0,
          16,
          MediaQuery.viewInsetsOf(context).bottom + 16,
        ),
        children: [
          Row(
            children: [
              IconButton(
                tooltip: "Back to search",
                icon: Icon(Icons.arrow_back),
                onPressed: widget.onBack,
              ),
              Text("New product", style: AppStyles.sectionTitle),
            ],
          ),
          DropdownButtonFormField<String>(
            initialValue: categoryId,
            decoration: InputDecoration(labelText: "Category *"),
            items: [
              for (final category in Catalog.categories)
                DropdownMenuItem(
                  value: category.id,
                  child: Text(category.name),
                ),
            ],
            validator: (value) => value == null ? "Required" : null,
            onChanged: (value) => categoryId = value,
          ),
          AppStyles.smallSeparator,
          DropdownButtonFormField<String>(
            initialValue: type,
            decoration: InputDecoration(labelText: "Type *"),
            items: [
              for (final t in productTypes)
                DropdownMenuItem(value: t, child: Text(t)),
            ],
            validator: (value) => value == null ? "Required" : null,
            onChanged: (value) => type = value,
          ),
          AppStyles.smallSeparator,
          TextFormField(
            controller: nameController,
            decoration: InputDecoration(labelText: "Name *"),
            textCapitalization: TextCapitalization.sentences,
            validator: (value) =>
                value == null || value.trim().isEmpty ? "Required" : null,
          ),
          AppStyles.smallSeparator,
          TextFormField(
            controller: eanController,
            decoration: InputDecoration(labelText: "EAN"),
            keyboardType: TextInputType.number,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            validator: validateEan,
          ),
          AppStyles.smallSeparator,
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextFormField(
                  controller: sellingPriceController,
                  decoration: InputDecoration(
                    labelText: "Selling price *",
                    suffixText: "€",
                  ),
                  keyboardType: TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validator: validatePrice,
                ),
              ),
              AppStyles.mediumSeparator,
              Expanded(
                child: TextFormField(
                  controller: costController,
                  decoration: InputDecoration(
                    labelText: "Cost *",
                    suffixText: "€",
                    helperText: "This order's cost",
                  ),
                  keyboardType: TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validator: validatePrice,
                ),
              ),
            ],
          ),
          AppStyles.mediumSeparator,
          FilledButton(
            onPressed: saving ? null : save,
            child: saving
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text("CREATE AND ADD"),
          ),
        ],
      ),
    );
  }
}
