import 'package:flutter/material.dart';

import '../data/catalog.dart';
import '../styles/app_styles.dart';
import '../models/collection.dart';
import '../models/product.dart';
import '../utils/product_search.dart';
import '../widgets/catalog_dialogs.dart';
import '../widgets/category_chips.dart';
import '../widgets/inventory_card.dart';
import '../widgets/product_grid.dart';
import 'collection_screen.dart';
import 'product_details_screen.dart';
import 'product_editing_screen.dart';

/// A02 - InventoryScreen: products by category, grouped by collection or all,
/// with a search by name, EAN, category or collection. Opened from
/// Settings (A05).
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

  final searchController = TextEditingController();

  /// What's typed in the search box.
  String query = "";

  /// While searching, the grid shows the matching products, flat.
  bool get searching => query.trim().isNotEmpty;

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  List<Product> get filteredProducts => Catalog.products
      .where(
        (p) => selectedCategoryId == null || p.categoryId == selectedCategoryId,
      )
      .toList();

  /// Products of the selected category that match the search, best first
  /// (same ranking as the order picker, plus collection names, no limit).
  List<Product> get searchResults => searchProducts(
    filteredProducts,
    query,
    (p) => categoryById(p.categoryId)?.name ?? "",
    collectionName: (p) => collectionById(p.collectionId)?.name ?? "",
    limit: null,
  );

  void clearSearch() {
    searchController.clear();
    query = "";
    setState(() {});
  }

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

  /// The + menu: a product, a collection or a category. The selected
  /// category chip fills in the category.
  Future<void> openAddMenu() async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.inventory_2_outlined),
              title: Text("Add product"),
              onTap: () => Navigator.pop(context, "product"),
            ),
            ListTile(
              leading: Icon(Icons.collections_bookmark_outlined),
              title: Text("Add collection"),
              subtitle: Text("A set or expansion of a game"),
              onTap: () => Navigator.pop(context, "collection"),
            ),
            ListTile(
              leading: Icon(Icons.label_outline),
              title: Text("Add category"),
              subtitle: Text("A game, or Accessories"),
              onTap: () => Navigator.pop(context, "category"),
            ),
          ],
        ),
      ),
    );
    if (choice == null || !mounted) return;
    switch (choice) {
      case "product":
        await openNewProduct();
      case "collection":
        await showDialog(
          context: context,
          builder: (context) =>
              CollectionFormDialog(categoryId: selectedCategoryId),
        );
      case "category":
        await showDialog(
          context: context,
          builder: (context) => CategoryFormDialog(),
        );
    }
    if (mounted) setState(() {});
  }

  /// Rename or delete the selected category (the chip's edit button).
  Future<void> editSelectedCategory() async {
    final category = categoryById(selectedCategoryId!);
    if (category == null) return;
    final result = await showDialog(
      context: context,
      builder: (context) => CategoryFormDialog(category: category),
    );
    if (result == CategoryFormDialog.deleted) selectedCategoryId = null;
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
            if (!Catalog.isEmpty) buildSearchBox(),
            CategoryChips(
              categories: Catalog.categories,
              selectedCategoryId: selectedCategoryId,
              onSelected: (categoryId) {
                selectedCategoryId = categoryId;
                setState(() {});
              },
              trailing: selectedCategoryId == null
                  ? null
                  : IconButton(
                      tooltip: "Edit category",
                      visualDensity: VisualDensity.compact,
                      icon: Icon(Icons.edit_outlined, size: 20),
                      onPressed: editSelectedCategory,
                    ),
            ),
            Expanded(
              child: Catalog.isEmpty
                  ? buildEmptyCatalog()
                  : RefreshIndicator(
                      onRefresh: reload,
                      child: searching
                          ? buildSearchResults()
                          : showAll
                          ? buildAllProducts()
                          : buildGrouped(),
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: "Add",
        onPressed: openAddMenu,
        child: Icon(Icons.add),
      ),
    );
  }

  /// Back button, then the product count in small text above "INVENTORY",
  /// like the calendar header, with the show-all toggle on the right.
  /// While searching, the count is the number of matches.
  Widget buildHeader() {
    final count = searching ? searchResults.length : filteredProducts.length;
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
            // Search results are always flat, so the toggle waits.
            onPressed: searching
                ? null
                : () {
                    showAll = !showAll;
                    setState(() {});
                  },
          ),
        ],
      ),
    );
  }

  /// Same style as the Orders search box (A08).
  Widget buildSearchBox() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: TextField(
        controller: searchController,
        autocorrect: false,
        onTapOutside: (_) => FocusScope.of(context).unfocus(),
        decoration: InputDecoration(
          hintText: "Search name or EAN",
          prefixIcon: Icon(Icons.search),
          suffixIcon: query.isEmpty
              ? null
              : IconButton(
                  tooltip: "Clear search",
                  icon: Icon(Icons.close),
                  onPressed: clearSearch,
                ),
          border: OutlineInputBorder(),
          isDense: true,
        ),
        onChanged: (text) {
          query = text;
          setState(() {});
        },
      ),
    );
  }

  Widget buildSearchResults() {
    final results = searchResults;
    if (results.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("No products match"),
            TextButton(onPressed: clearSearch, child: Text("CLEAR SEARCH")),
          ],
        ),
      );
    }
    return ProductGrid(
      products: results,
      onProductPressed: (product) => openProduct(product),
    );
  }

  Widget buildAllProducts() {
    return ProductGrid(
      products: filteredProducts,
      onProductPressed: (product) => openProduct(product),
    );
  }

  /// Nothing in Firestore yet.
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
              "Tap + to add a category (a game, or Accessories), then its "
              "collections and products.",
              textAlign: TextAlign.center,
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
