import 'package:flutter/material.dart';

import '../data/sample_data.dart';
import '../models/collection.dart';
import '../widgets/product_grid.dart';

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
          // A03 is not built yet.
          onProductPressed: (product) => ScaffoldMessenger.of(context)
              .showSnackBar(
                SnackBar(content: Text("Product details coming soon")),
              ),
        ),
      ),
    );
  }
}
