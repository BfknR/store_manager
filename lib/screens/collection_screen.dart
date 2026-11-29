import 'package:flutter/material.dart';

import '../data/catalog.dart';
import '../models/collection.dart';
import '../models/product.dart';
import '../utils/date_format.dart';
import '../widgets/catalog_dialogs.dart';
import '../widgets/product_grid.dart';
import 'product_details_screen.dart';
import 'product_editing_screen.dart';

/// A06 - CollectionScreen: products of one collection, opened from A02.
/// The edit button renames the collection, changes its release date or
/// deletes it; + adds a product to it.
class CollectionScreen extends StatefulWidget {
  const CollectionScreen({super.key, required this.collection});

  final Collection collection;

  @override
  State<CollectionScreen> createState() => _CollectionScreenState();
}

class _CollectionScreenState extends State<CollectionScreen> {
  /// Read again on every build, so a rename shows straight away.
  Collection get collection =>
      collectionById(widget.collection.id) ?? widget.collection;

  Future<void> openProduct(Product product) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProductDetailsScreen(product: product),
      ),
    );
    // The product may have been edited or deleted.
    if (mounted) setState(() {});
  }

  Future<void> editCollection() async {
    final result = await showDialog(
      context: context,
      builder: (context) => CollectionFormDialog(collection: collection),
    );
    if (!mounted) return;
    if (result == CollectionFormDialog.deleted) {
      Navigator.pop(context);
    } else {
      setState(() {});
    }
  }

  Future<void> addProduct() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProductEditingScreen(
          initialCategoryId: collection.categoryId,
          initialCollectionId: collection.id,
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final collection = this.collection;
    final products = Catalog.products
        .where((p) => p.collectionId == collection.id)
        .toList();
    final release = collection.releaseDate;
    return Scaffold(
      appBar: AppBar(
        title: Column(
          children: [
            Text(collection.name),
            if (release != null)
              Text(
                "Release ${formatLongDate(release)}",
                style: TextStyle(fontSize: 12),
              ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: "Edit collection",
            icon: Icon(Icons.edit_outlined),
            onPressed: editCollection,
          ),
        ],
      ),
      body: products.isEmpty
          ? Center(child: Text("No products in this collection yet"))
          : Padding(
              padding: const EdgeInsets.only(top: 12),
              child: ProductGrid(
                products: products,
                onProductPressed: openProduct,
              ),
            ),
      floatingActionButton: FloatingActionButton(
        tooltip: "Add product",
        onPressed: addProduct,
        child: Icon(Icons.add),
      ),
    );
  }
}
