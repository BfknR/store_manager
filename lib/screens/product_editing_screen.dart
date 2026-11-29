import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../data/catalog.dart';
import '../models/product.dart';
import '../styles/app_styles.dart';
import '../utils/ean.dart';
import '../utils/number_format.dart';
import '../widgets/image_placeholder.dart';

/// A04 - ProductEditingScreen: create a product (no [product]) or edit one.
///
/// Closes with the saved [Product], or with [ProductEditingScreen.deleted]
/// when the product was deleted.
class ProductEditingScreen extends StatefulWidget {
  const ProductEditingScreen({
    super.key,
    this.product,
    this.initialCategoryId,
    this.initialCollectionId,
  });

  final Product? product;

  /// Pre-selected category when creating a product.
  final String? initialCategoryId;

  /// Used when adding a product from a collection's screen (A06).
  final String? initialCollectionId;

  static const String deleted = "deleted";

  @override
  State<ProductEditingScreen> createState() => _ProductEditingScreenState();
}

class _ProductEditingScreenState extends State<ProductEditingScreen> {
  final formKey = GlobalKey<FormState>();

  late final Product? original = widget.product;
  bool get isNew => original == null;

  late String? categoryId = original?.categoryId ?? widget.initialCategoryId;
  late String? collectionId =
      original?.collectionId ?? widget.initialCollectionId;
  late String? type = original?.type;
  late DateTime? releaseDate = original?.releaseDate;

  late final nameController = TextEditingController(text: original?.name);
  late final eanController = TextEditingController(text: original?.ean);
  late final sellingPriceController = TextEditingController(
    text: original?.sellingPrice.toStringAsFixed(2),
  );
  late final distributorPriceController = TextEditingController(
    text: original?.distributorPrice.toStringAsFixed(2),
  );

  /// Form values when the screen opened, to know if anything changed.
  late final Map<String, Object?> initialValues;

  @override
  void initState() {
    super.initState();
    initialValues = currentValues();
  }

  @override
  void dispose() {
    nameController.dispose();
    eanController.dispose();
    sellingPriceController.dispose();
    distributorPriceController.dispose();
    super.dispose();
  }

  Map<String, Object?> currentValues() => {
    "categoryId": categoryId,
    "collectionId": collectionId,
    "type": type,
    "name": nameController.text.trim(),
    "ean": normalizeEan(eanController.text),
    "sellingPrice": parsePrice(sellingPriceController.text),
    "distributorPrice": parsePrice(distributorPriceController.text),
    "releaseDate": releaseDate,
  };

  bool get isDirty => !mapEquals(currentValues(), initialValues);

  /// Accepts "6,50" and "6.50". Returns null when empty or invalid.
  String? validatePrice(String? text, {required bool required}) {
    if (text == null || text.trim().isEmpty) {
      return required ? "Required" : null;
    }
    final price = parsePrice(text);
    if (price == null) return "Not a valid price";
    if (price < 0) return "Can't be negative";
    return null;
  }

  /// Format and check digit first, then that no other product has it.
  String? validateEan(String? text) {
    final error = eanError(text ?? "");
    if (error != null) return error;
    final ean = normalizeEan(text ?? "");
    if (ean.isEmpty) return null;
    final other = productByEan(ean, exceptId: original?.id);
    return other == null ? null : "Already used by ${other.name}";
  }

  /// True while waiting for Firestore, so Save and Delete can't run twice.
  bool busy = false;

  void showError(String message, VoidCallback retry) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        action: SnackBarAction(label: "RETRY", onPressed: retry),
      ),
    );
  }

  // ---------- Actions ----------

  Future<void> save() async {
    if (!formKey.currentState!.validate()) return;
    final product = Product(
      id: original?.id ?? "p${DateTime.now().millisecondsSinceEpoch}",
      name: nameController.text.trim(),
      categoryId: categoryId!,
      collectionId: collectionId,
      type: type!,
      ean: normalizeEan(eanController.text).isEmpty
          ? null
          : normalizeEan(eanController.text),
      imageUrl: original?.imageUrl,
      releaseDate: releaseDate,
      sellingPrice: parsePrice(sellingPriceController.text)!,
      distributorPrice: parsePrice(distributorPriceController.text) ?? 0,
    );
    busy = true;
    setState(() {});
    try {
      await Catalog.saveProduct(product);
    } catch (e) {
      debugPrint("Product not saved: $e");
      if (!mounted) return;
      busy = false;
      setState(() {});
      showError("Couldn't save the product", save);
      return;
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text("Product saved")));
    Navigator.pop(context, product);
  }

  Future<void> confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Delete product"),
        content: Text("Delete ${original!.name}? This can't be undone."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text("CANCEL"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text("DELETE"),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    busy = true;
    setState(() {});
    try {
      await Catalog.deleteProduct(original!.id);
    } catch (e) {
      debugPrint("Product not deleted: $e");
      if (!mounted) return;
      busy = false;
      setState(() {});
      showError("Couldn't delete the product", confirmDelete);
      return;
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text("Product deleted")));
    Navigator.pop(context, ProductEditingScreen.deleted);
  }

  Future<void> confirmDiscard() async {
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Discard changes?"),
        content: Text("Your changes to this product will be lost."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text("KEEP EDITING"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text("DISCARD"),
          ),
        ],
      ),
    );
    if (discard == true && mounted) Navigator.pop(context);
  }

  Future<void> pickReleaseDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: releaseDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      releaseDate = picked;
      setState(() {});
    }
  }

  // ---------- UI ----------

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !isDirty,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) confirmDiscard();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: "Close",
            icon: Icon(Icons.close),
            onPressed: () => Navigator.maybePop(context),
          ),
          title: Text(isNew ? "New product" : "Edit product"),
          actions: [
            if (!isNew)
              PopupMenuButton<String>(
                onSelected: (value) => confirmDelete(),
                itemBuilder: (context) => [
                  PopupMenuItem(value: "delete", child: Text("Delete product")),
                ],
              ),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: Form(
                key: formKey,
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    buildImageBox(),
                    sectionTitle("Product"),
                    ...buildProductFields(),
                    sectionTitle("Prices"),
                    ...buildPriceFields(),
                    sectionTitle("Dates"),
                    buildReleaseDateField(),
                  ],
                ),
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: isDirty && !busy ? save : null,
                    child: busy
                        ? SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text("SAVE"),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget sectionTitle(String text) => Padding(
    padding: const EdgeInsets.only(top: 24, bottom: 8),
    child: Text(
      text.toUpperCase(),
      style: TextStyle(
        color: Theme.of(context).colorScheme.primary,
        fontWeight: FontWeight.bold,
        letterSpacing: 1,
      ),
    ),
  );

  Widget buildImageBox() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        height: 160,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ImagePlaceholder(icon: ImagePlaceholder.iconForType(type ?? "")),
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: FilledButton.tonalIcon(
                  // Needs Firebase Storage (Phase 5).
                  onPressed: null,
                  icon: Icon(Icons.photo_camera),
                  label: Text("Add image"),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> buildProductFields() {
    final collections = Catalog.collections
        .where((c) => c.categoryId == categoryId)
        .toList();
    return [
      DropdownButtonFormField<String>(
        initialValue: categoryId,
        decoration: InputDecoration(labelText: "Category *"),
        items: [
          for (final category in Catalog.categories)
            DropdownMenuItem(value: category.id, child: Text(category.name)),
        ],
        validator: (value) => value == null ? "Required" : null,
        onChanged: (value) {
          categoryId = value;
          collectionId = null;
          setState(() {});
        },
      ),
      AppStyles.mediumSeparator,
      DropdownButtonFormField<String?>(
        // Rebuilt when the category changes so the selection resets.
        key: ValueKey(categoryId),
        initialValue: collectionId,
        decoration: InputDecoration(labelText: "Collection"),
        items: [
          DropdownMenuItem(value: null, child: Text("None")),
          for (final collection in collections)
            DropdownMenuItem(
              value: collection.id,
              child: Text(collection.name),
            ),
        ],
        onChanged: categoryId == null
            ? null
            : (value) {
                collectionId = value;
                setState(() {});
              },
      ),
      AppStyles.mediumSeparator,
      DropdownButtonFormField<String>(
        initialValue: type,
        decoration: InputDecoration(labelText: "Type *"),
        items: [
          for (final t in productTypes)
            DropdownMenuItem(value: t, child: Text(t)),
        ],
        validator: (value) => value == null ? "Required" : null,
        onChanged: (value) {
          type = value;
          setState(() {});
        },
      ),
      AppStyles.mediumSeparator,
      TextFormField(
        controller: nameController,
        decoration: InputDecoration(labelText: "Name *"),
        textCapitalization: TextCapitalization.sentences,
        validator: (value) =>
            value == null || value.trim().isEmpty ? "Required" : null,
        onChanged: (_) => setState(() {}),
      ),
      AppStyles.mediumSeparator,
      TextFormField(
        controller: eanController,
        decoration: InputDecoration(
          labelText: "EAN",
          hintText: "The number under the barcode",
        ),
        keyboardType: TextInputType.number,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        validator: validateEan,
        onChanged: (_) => setState(() {}),
      ),
    ];
  }

  List<Widget> buildPriceFields() {
    return [
      TextFormField(
        controller: sellingPriceController,
        decoration: InputDecoration(
          labelText: "Selling price *",
          suffixText: "€",
        ),
        keyboardType: TextInputType.numberWithOptions(decimal: true),
        validator: (text) => validatePrice(text, required: true),
        onChanged: (_) => setState(() {}),
      ),
      AppStyles.mediumSeparator,
      TextFormField(
        controller: distributorPriceController,
        decoration: InputDecoration(
          labelText: "Distributor price",
          suffixText: "€",
        ),
        keyboardType: TextInputType.numberWithOptions(decimal: true),
        validator: (text) => validatePrice(text, required: false),
        onChanged: (_) => setState(() {}),
      ),
      AppStyles.smallSeparator,
      buildMargin(),
    ];
  }

  Widget buildMargin() {
    final selling = parsePrice(sellingPriceController.text);
    final distributor = parsePrice(distributorPriceController.text);
    if (selling == null || distributor == null || selling <= 0) {
      return SizedBox.shrink();
    }
    final margin = selling - distributor;
    final percent = margin / selling * 100;
    return Text(
      "Margin: ${margin.toStringAsFixed(2)} € (${percent.round()} %)",
      style: TextStyle(
        fontWeight: FontWeight.bold,
        color: margin < 0 ? Theme.of(context).colorScheme.error : null,
      ),
    );
  }

  Widget buildReleaseDateField() {
    final text = releaseDate == null
        ? "No date"
        : "${releaseDate!.day.toString().padLeft(2, "0")}/"
              "${releaseDate!.month.toString().padLeft(2, "0")}/"
              "${releaseDate!.year}";
    return InkWell(
      onTap: pickReleaseDate,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: "Release date",
          prefixIcon: Icon(Icons.calendar_today),
          suffixIcon: releaseDate == null
              ? null
              : IconButton(
                  tooltip: "Clear date",
                  icon: Icon(Icons.clear),
                  onPressed: () {
                    releaseDate = null;
                    setState(() {});
                  },
                ),
        ),
        child: Text(text),
      ),
    );
  }
}
