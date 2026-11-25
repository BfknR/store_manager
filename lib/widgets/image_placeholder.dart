import 'package:flutter/material.dart';

import '../styles/app_styles.dart';

/// Shown instead of a product or collection picture until real images exist.
class ImagePlaceholder extends StatelessWidget {
  const ImagePlaceholder({super.key, required this.icon});

  final IconData icon;

  /// Picks an icon that matches a product type.
  static IconData iconForType(String type) {
    switch (type) {
      case "Booster":
        return Icons.style;
      case "Display":
        return Icons.inventory_2;
      case "Deck":
        return Icons.layers;
      case "Bundle":
        return Icons.card_giftcard;
      case "Prerelease":
        return Icons.new_releases;
      case "Accessory":
        return Icons.shield_outlined;
      default:
        return Icons.category;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Navy with a cream icon, like the blue cards of the store's website.
    return Container(
      color: AppStyles.primary,
      alignment: Alignment.center,
      child: Icon(icon, size: 48, color: AppStyles.background),
    );
  }
}
