import 'package:flutter/material.dart';

import '../data/catalog.dart';
import '../data/events.dart';
import '../data/purchases.dart';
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
  /// The latest version from Firestore (starts with the one passed in).
  late Product product = widget.product;

  /// Firestore sends the product again whenever it changes, like the
  /// recipe detail screen in the class project.
  late final Stream<Product?> productStream = Catalog.productRepository
      .watchProduct(widget.product.id);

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
    return StreamBuilder<Product?>(
      stream: productStream,
      builder: (context, snapshot) {
        if (snapshot.data != null) product = snapshot.data!;
        return buildScreen(context);
      },
    );
  }

  Widget buildScreen(BuildContext context) {
    const imageHeight = ProductDetailsScreen.imageHeight;
    final colors = Theme.of(context).colorScheme;
    final category = categoryById(product.categoryId);
    final collection = collectionById(product.collectionId);
    final today = DateTime.now();
    final needed = neededUnits(
      product,
      Events.stored,
      Catalog.collections,
      today,
    );
    final reserveEnd = reserveWindowEnd(product, Catalog.collections, today);
    final onOrder = onOrderUnits(product.id, Purchases.orders, Purchases.deliveries);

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
                  "Needed for tournaments until ${formatShortDate(reserveEnd)}",
                  "$needed",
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
                detailRow("EAN", product.ean ?? "-"),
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
