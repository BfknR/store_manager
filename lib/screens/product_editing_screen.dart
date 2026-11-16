import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../data/sample_data.dart';
import '../models/product.dart';
import '../styles/app_styles.dart';
import '../widgets/image_placeholder.dart';
import '../widgets/number_stepper.dart';

/// A04 - ProductEditingScreen: create a product (no [product]) or edit one.
///
/// Closes with the saved [Product], or with [ProductEditingScreen.deleted]
/// when the product was deleted.
class ProductEditingScreen extends StatefulWidget {
  const ProductEditingScreen({super.key, this.product, this.initialGameId});

  final Product? product;

  /// Pre-selected game when creating a product.
  final String? initialGameId;

  static const String deleted = "deleted";

  @override
  State<ProductEditingScreen> createState() => _ProductEditingScreenState();
}

class _ProductEditingScreenState extends State<ProductEditingScreen> {
  final formKey = GlobalKey<FormState>();

  late final Product? original = widget.product;
  bool get isNew => original == null;

  late String? gameId = original?.gameId ?? widget.initialGameId;
  late String? collectionId = original?.collectionId;
  late String? type = original?.type;
  late int stock = original?.stock ?? 0;
  late int soldUnits = original?.soldUnits ?? 0;
  late DateTime? releaseDate = original?.releaseDate;

  late final nameController = TextEditingController(text: original?.name);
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
    sellingPriceController.dispose();
    distributorPriceController.dispose();
    super.dispose();
  }

  Map<String, Object?> currentValues() => {
    "gameId": gameId,
    "collectionId": collectionId,
    "type": type,
    "name": nameController.text.trim(),
    "stock": stock,
    "soldUnits": soldUnits,
    "sellingPrice": parsePrice(sellingPriceController.text),
    "distributorPrice": parsePrice(distributorPriceController.text),
    "releaseDate": releaseDate,
  };

  bool get isDirty => !mapEquals(currentValues(), initialValues);

  /// Accepts "6,50" and "6.50". Returns null when empty or invalid.
  double? parsePrice(String text) =>
      double.tryParse(text.trim().replaceAll(",", "."));

  String? validatePrice(String? text, {required bool required}) {
    if (text == null || text.trim().isEmpty) {
      return required ? "Required" : null;
    }
    final price = parsePrice(text);
    if (price == null) return "Not a valid price";
    if (price < 0) return "Can't be negative";
    return null;
  }

  // ---------- Actions ----------

  void save() {
    if (!formKey.currentState!.validate()) return;
    final product = Product(
      id: original?.id ?? "p${DateTime.now().millisecondsSinceEpoch}",
      name: nameController.text.trim(),
      gameId: gameId!,
      collectionId: collectionId,
      type: type!,
      imageUrl: original?.imageUrl,
      releaseDate: releaseDate,
      sellingPrice: parsePrice(sellingPriceController.text)!,
      distributorPrice: parsePrice(distributorPriceController.text) ?? 0,
      stock: stock,
      soldUnits: soldUnits,
    );
    saveProduct(product);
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
    deleteProduct(original!.id);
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
                    sectionTitle("Stock"),
                    ...buildStockFields(),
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
                    onPressed: isDirty ? save : null,
                    child: Text("SAVE"),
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
    final collections = sampleCollections
        .where((c) => c.gameId == gameId)
        .toList();
    return [
      DropdownButtonFormField<String>(
        initialValue: gameId,
        decoration: InputDecoration(labelText: "Game *"),
        items: [
          for (final game in sampleGames)
            DropdownMenuItem(value: game.id, child: Text(game.name)),
        ],
        validator: (value) => value == null ? "Required" : null,
        onChanged: (value) {
          gameId = value;
          collectionId = null;
          setState(() {});
        },
      ),
      AppStyles.mediumSeparator,
      DropdownButtonFormField<String?>(
        // Rebuilt when the game changes so the selection resets.
        key: ValueKey(gameId),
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
        onChanged: gameId == null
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
    ];
  }

  List<Widget> buildStockFields() {
    return [
      stepperRow(
        label: "Stock",
        value: stock,
        originalValue: original?.stock,
        onChanged: (value) {
          stock = value;
          setState(() {});
        },
      ),
      AppStyles.smallSeparator,
      stepperRow(
        label: "Sales",
        value: soldUnits,
        originalValue: original?.soldUnits,
        onChanged: (value) {
          soldUnits = value;
          setState(() {});
        },
      ),
    ];
  }

  Widget stepperRow({
    required String label,
    required int value,
    required int? originalValue,
    required Function(int) onChanged,
  }) {
    final changed = originalValue != null && originalValue != value;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(fontSize: 16)),
              if (changed)
                Text(
                  "was $originalValue",
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
        NumberStepper(value: value, onChanged: onChanged),
      ],
    );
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
