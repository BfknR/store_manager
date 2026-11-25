import 'package:flutter/material.dart';

import '../data/sample_data.dart';
import '../models/collection.dart';
import '../models/product.dart';
import '../widgets/game_chips.dart';
import '../widgets/inventory_card.dart';
import '../widgets/product_grid.dart';
import 'collection_screen.dart';
import 'product_details_screen.dart';
import 'product_editing_screen.dart';

/// A02 - InventoryScreen: products by game, grouped by collection or all.
class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  /// null means "All games".
  String? selectedGameId;

  /// false = grouped by collection (default), true = every product.
  bool showAll = false;

  List<Product> get filteredProducts => sampleProducts
      .where((p) => selectedGameId == null || p.gameId == selectedGameId)
      .toList();

  List<Collection> get filteredCollections => sampleCollections
      .where((c) => selectedGameId == null || c.gameId == selectedGameId)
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

  Future<void> openNewProduct() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            ProductEditingScreen(initialGameId: selectedGameId),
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
            GameChips(
              games: sampleGames,
              selectedGameId: selectedGameId,
              onSelected: (gameId) {
                selectedGameId = gameId;
                setState(() {});
              },
            ),
            Expanded(child: showAll ? buildAllProducts() : buildGrouped()),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: "Add",
        onPressed: openNewProduct,
        child: Icon(Icons.add),
      ),
    );
  }

  /// Product count in small text above "INVENTORY", like the calendar
  /// header, with the show-all toggle where the calendar has its arrows.
  Widget buildHeader() {
    final count = filteredProducts.length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
      child: Row(
        children: [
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
                Text(
                  "INVENTORY",
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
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
      sampleProducts.where((p) => p.collectionId == collection.id).length;
}
