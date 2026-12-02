import 'package:flutter/material.dart';

import '../models/product.dart';
import '../utils/number_format.dart';
import 'image_placeholder.dart';
import 'inventory_card.dart';

/// Grid of product cards (2 columns on phones, more on wider screens).
class ProductGrid extends StatelessWidget {
  const ProductGrid({
    super.key,
    required this.products,
    required this.onProductPressed,
  });

  final List<Product> products;
  final Function(Product) onProductPressed;

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) {
      return Center(child: Text("No products"));
    }
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 88),
      gridDelegate: inventoryGridDelegate,
      itemCount: products.length,
      itemBuilder: (context, index) =>
          productCard(context, products[index], onProductPressed),
    );
  }
}

/// Grid layout shared by the inventory screens: tall cards at most 220 px
/// wide, so phones get 2 columns and wider screens (web, tablets) get more.
const inventoryGridDelegate = SliverGridDelegateWithMaxCrossAxisExtent(
  maxCrossAxisExtent: 220,
  childAspectRatio: 0.7,
  crossAxisSpacing: 8,
  mainAxisSpacing: 8,
);

/// Card for a product: name and selling price.
Widget productCard(
  BuildContext context,
  Product product,
  Function(Product) onPressed,
) {
  return InventoryCard(
    title: product.name,
    subtitle: formatMoney(product.sellingPrice),
    icon: ImagePlaceholder.iconForType(product.type),
    imageUrl: product.imageUrl,
    onTap: () => onPressed(product),
  );
}
