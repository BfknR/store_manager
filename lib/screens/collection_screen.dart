import 'package:flutter/material.dart';

import '../data/sample_data.dart';
import '../models/collection.dart';
import '../widgets/product_grid.dart';
import 'product_details_screen.dart';

/// Products of one collection, opened from a collection card on A02.
class CollectionScreen extends StatelessWidget {
  const CollectionScreen({super.key, required this.collection});

  final Collection collection;

  @override
  Widget build(BuildContext context) {
    final products = sampleProducts
        .where((p) => p.collectionId == collection.id)
        .toList();
    return Scaffold(
      appBar: AppBar(title: Text(collection.name)),
      body: Padding(
        padding: const EdgeInsets.only(top: 12),
        child: ProductGrid(
          products: products,
          onProductPressed: (product) => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ProductDetailsScreen(product: product),
            ),
          ),
        ),
      ),
    );
  }
}
