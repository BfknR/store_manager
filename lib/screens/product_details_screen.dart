import 'package:flutter/material.dart';

import '../data/sample_data.dart';
import '../models/product.dart';
import '../styles/app_styles.dart';
import '../utils/date_format.dart';
import '../utils/stock_calculations.dart';
import '../widgets/image_placeholder.dart';
import 'product_editing_screen.dart';

/// A03 - ProductDetailsScreen: data of one product.
/// Opens over the whole app (no bottom bar).
class ProductDetailsScreen extends StatefulWidget {
  const ProductDetailsScreen({super.key, required this.product});

  final Product product;

  static const double imageHeight = 300;

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  /// Replaced after a save in A04.
  late Product product = widget.product;

  Future<void> openEditor() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProductEditingScreen(product: product),
      ),
    );
    if (!mounted) return;
    if (result == ProductEditingScreen.deleted) {
      Navigator.pop(context);
    } else if (result is Product) {
      product = result;
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    const imageHeight = ProductDetailsScreen.imageHeight;
    final colors = Theme.of(context).colorScheme;
    final category = categoryById(product.categoryId);
    final collection = collectionById(product.collectionId);
    final today = DateTime.now();
    final reserved = reservedUnits(
      product,
      sampleEvents,
      sampleCollections,
      today,
    );
    final available = product.stock - reserved;
    final reserveEnd = reserveWindowEnd(product, sampleCollections, today);
    final onOrder = onOrderUnits(product.id, sampleOrders, sampleDeliveries);

    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          Stack(
            children: [
              SizedBox(
                height: imageHeight,
                width: double.infinity,
                child: buildImage(),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: IconButton.filledTonal(
                    tooltip: "Back",
                    icon: Icon(Icons.arrow_back),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (category != null)
                  Text(
                    category.name,
                    style: TextStyle(
                      color: colors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                AppStyles.tinySeparator,
                Text(product.name, style: AppStyles.sectionTitle),
                AppStyles.mediumSeparator,
                detailRow(
                  "Stock",
                  "${product.stock}",
                  valueColor: product.stock == 0 ? colors.error : null,
                ),
                detailRow(
                  "Reserved until ${formatShortDate(reserveEnd)}",
                  "$reserved",
                ),
                detailRow(
                  "Available",
                  "$available",
                  valueColor: available <= 0 ? colors.error : null,
                ),
                detailRow("On order", "$onOrder"),
                detailRow("Sales", "${soldUnitsOf(product.id)}"),
                Divider(height: 32),
                detailRow("Selling price", formatPrice(product.sellingPrice)),
                detailRow(
                  "Distributor price",
                  formatPrice(product.distributorPrice),
                ),
                Divider(height: 32),
                detailRow("Release date", formatDate(product.releaseDate)),
                detailRow("Collection", collection?.name ?? "-"),
                detailRow("Type", product.type),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: "Edit",
        onPressed: openEditor,
        child: Icon(Icons.edit),
      ),
    );
  }

  Widget buildImage() {
    final placeholder = ImagePlaceholder(
      icon: ImagePlaceholder.iconForType(product.type),
    );
    if (product.imageUrl == null) return placeholder;
    return Image.network(
      product.imageUrl!,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => placeholder,
    );
  }

  Widget detailRow(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: TextStyle(fontSize: 16))),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }

  String formatPrice(double price) => "${price.toStringAsFixed(2)} €";

  String formatDate(DateTime? date) {
    if (date == null) return "-";
    final day = date.day.toString().padLeft(2, "0");
    final month = date.month.toString().padLeft(2, "0");
    return "$day/$month/${date.year}";
  }
}
