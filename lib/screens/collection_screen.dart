import 'package:flutter/material.dart';

import '../data/sample_data.dart';
import '../models/collection.dart';
import '../models/product.dart';
import '../widgets/product_grid.dart';
import 'product_details_screen.dart';

/// A06 - CollectionScreen: products of one collection, opened from A02.
class CollectionScreen extends StatefulWidget {
  const CollectionScreen({super.key, required this.collection});

  final Collection collection;

  @override
  State<CollectionScreen> createState() => _CollectionScreenState();
}

class _CollectionScreenState extends State<CollectionScreen> {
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

  @override
  Widget build(BuildContext context) {
    final products = sampleProducts
        .where((p) => p.collectionId == widget.collection.id)
        .toList();
    return Scaffold(
      appBar: AppBar(title: Text(widget.collection.name)),
      body: Padding(
        padding: const EdgeInsets.only(top: 12),
        child: ProductGrid(products: products, onProductPressed: openProduct),
      ),
    );
  }
}
