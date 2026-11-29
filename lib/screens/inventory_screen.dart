import 'package:flutter/material.dart';

import '../data/catalog.dart';
import '../data/sample_catalog_loader.dart';
import '../styles/app_styles.dart';
import '../models/collection.dart';
import '../models/product.dart';
import '../widgets/category_chips.dart';
import '../widgets/inventory_card.dart';
import '../widgets/product_grid.dart';
import 'collection_screen.dart';
import 'product_details_screen.dart';
import 'product_editing_screen.dart';

/// A02 - InventoryScreen: products by category, grouped by collection or all.
/// Opened from the Products button in the A08 header.
class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  /// null means "All".
  String? selectedCategoryId;

  /// false = grouped by collection (default), true = every product.
  bool showAll = false;

  List<Product> get filteredProducts => Catalog.products
      .where(
        (p) => selectedCategoryId == null || p.categoryId == selectedCategoryId,
      )
      .toList();

  List<Collection> get filteredCollections => Catalog.collections
      .where(
        (c) => selectedCategoryId == null || c.categoryId == selectedCategoryId,
      )
      .toList();

  // Each "open" waits for the screen to close and then rebuilds,
  // so edits, new products and deletions show up straight away.

  Future<void> openCollection(Collection collection) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CollectionScreen(collection: collection),
      ),
    );
    if (mounted) setState(() {});
  }

  Future<void> openProduct(Product product) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProductDetailsScreen(product: product),
      ),
    );
    if (mounted) setState(() {});
  }

  /// Reads the products again from Firestore (pull to refresh).
  Future<void> reload() async {
    try {
      await Catalog.load();
    } catch (e) {
      debugPrint("Catalog not loaded: $e");
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Couldn't load the products"),
          action: SnackBarAction(label: "RETRY", onPressed: reload),
        ),
      );
    }
    if (mounted) setState(() {});
  }

  bool loadingSample = false;

  // TEMPORARY (see sample_catalog_loader.dart).
  Future<void> loadSample() async {
    loadingSample = true;
    setState(() {});
    try {
      await loadSampleCatalog();
    } catch (e) {
      debugPrint("Sample data not loaded: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Couldn't load the sample data")),
        );
      }
    }
    loadingSample = false;
    if (mounted) setState(() {});
  }

  Future<void> openNewProduct() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            ProductEditingScreen(initialCategoryId: selectedCategoryId),
      ),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            buildHeader(),
            CategoryChips(
              categories: Catalog.categories,
              selectedCategoryId: selectedCategoryId,
              onSelected: (categoryId) {
                selectedCategoryId = categoryId;
                setState(() {});
              },
            ),
            Expanded(
              child: Catalog.isEmpty
                  ? buildEmptyCatalog()
                  : RefreshIndicator(
                      onRefresh: reload,
                      child: showAll ? buildAllProducts() : buildGrouped(),
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: "Add product",
        onPressed: openNewProduct,
        child: Icon(Icons.add),
      ),
    );
  }

  /// Back button, then the product count in small text above "INVENTORY",
  /// like the calendar header, with the show-all toggle on the right.
  Widget buildHeader() {
    final count = filteredProducts.length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 8, 0),
      child: Row(
        children: [
          IconButton(
            tooltip: "Back",
            icon: Icon(Icons.arrow_back),
            onPressed: () => Navigator.maybePop(context),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  count == 1 ? "1 product" : "$count products",
                  style: TextStyle(
                    fontSize: 16,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                Text("INVENTORY", style: AppStyles.screenTitle),
              ],
            ),
          ),
          IconButton.outlined(
            tooltip: showAll ? "Group by collection" : "Show all products",
            isSelected: showAll,
            icon: Icon(Icons.grid_view),
            onPressed: () {
              showAll = !showAll;
              setState(() {});
            },
          ),
        ],
      ),
    );
  }

  Widget buildAllProducts() {
    return ProductGrid(
      products: filteredProducts,
      onProductPressed: (product) => openProduct(product),
    );
  }

  /// Nothing in Firestore yet. The sample-data button is temporary, so
  /// there's something to work with until the store enters its products.
  Widget buildEmptyCatalog() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("No products yet", style: AppStyles.sectionTitle),
            AppStyles.smallSeparator,
            Text(
              "Add them with +, or load the sample products to try the app.",
              textAlign: TextAlign.center,
            ),
            AppStyles.mediumSeparator,
            OutlinedButton.icon(
              onPressed: loadingSample ? null : loadSample,
              icon: loadingSample
                  ? SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(Icons.download),
              label: Text("LOAD SAMPLE DATA"),
            ),
          ],
        ),
      ),
    );
  }

  /// Collection cards first, then products that don't belong to a collection.
  Widget buildGrouped() {
    final collections = filteredCollections;
    final looseProducts = filteredProducts
        .where((p) => p.collectionId == null)
        .toList();
    if (collections.isEmpty && looseProducts.isEmpty) {
      return Center(child: Text("No products"));
    }
    return GridView(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 88),
      gridDelegate: inventoryGridDelegate,
      children: [
        for (final collection in collections)
          InventoryCard(
            title: collection.name,
            subtitle: productCount(collection) == 1
                ? "1 product"
                : "${productCount(collection)} products",
            icon: Icons.collections_bookmark,
            onTap: () => openCollection(collection),
          ),
        for (final product in looseProducts)
          productCard(context, product, (product) => openProduct(product)),
      ],
    );
  }

  int productCount(Collection collection) =>
      Catalog.products.where((p) => p.collectionId == collection.id).length;
}
