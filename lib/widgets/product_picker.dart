import 'package:flutter/material.dart';

import '../data/sample_data.dart';
import '../models/product.dart';
import 'image_placeholder.dart';

/// Bottom sheet to choose a product, with a search box.
/// Products in [excludeIds] (already added) are left out.
class ProductPicker extends StatefulWidget {
  const ProductPicker({super.key, this.excludeIds = const {}});

  final Set<String> excludeIds;

  /// Completes with the chosen product, or null if closed.
  static Future<Product?> show(
    BuildContext context, {
    Set<String> excludeIds = const {},
  }) {
    return showModalBottomSheet<Product>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => FractionallySizedBox(
        heightFactor: 0.85,
        child: ProductPicker(excludeIds: excludeIds),
      ),
    );
  }

  @override
  State<ProductPicker> createState() => _ProductPickerState();
}

class _ProductPickerState extends State<ProductPicker> {
  String search = "";

  /// Searches the product name and its category ("lorcana" finds every
  /// Lorcana product).
  bool matches(Product product, String query) {
    final category = categoryById(product.categoryId)?.name ?? "";
    return product.name.toLowerCase().contains(query) ||
        category.toLowerCase().contains(query);
  }

  @override
  Widget build(BuildContext context) {
    final query = search.trim().toLowerCase();
    final products =
        sampleProducts
            .where((p) => !widget.excludeIds.contains(p.id))
            .where((p) => query.isEmpty || matches(p, query))
            .toList()
          ..sort((a, b) => a.name.compareTo(b.name));
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: TextField(
            autofocus: false,
            decoration: InputDecoration(
              hintText: "Search by name or category",
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
              isDense: true,
            ),
            onChanged: (text) {
              search = text;
              setState(() {});
            },
          ),
        ),
        Expanded(
          child: products.isEmpty
              ? Center(child: Text("No products"))
              : ListView.builder(
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    final product = products[index];
                    return ListTile(
                      leading: Icon(ImagePlaceholder.iconForType(product.type)),
                      title: Text(product.name),
                      subtitle: Text(
                        "${categoryById(product.categoryId)?.name ?? ""}"
                        " · Stock ${product.stock}",
                      ),
                      onTap: () => Navigator.pop(context, product),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
