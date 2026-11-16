import 'package:flutter/material.dart';

import '../styles/app_styles.dart';
import 'image_placeholder.dart';

/// A tall card with a picture on top and a title and subtitle below.
/// Used for both products and collections in the inventory grid.
class InventoryCard extends StatelessWidget {
  const InventoryCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    this.imageUrl,
    this.subtitleColor,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final String? imageUrl;
  final Color? subtitleColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: imageUrl == null
                  ? ImagePlaceholder(icon: icon)
                  : Image.network(
                      imageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          ImagePlaceholder(icon: icon),
                    ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppStyles.cardTitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  AppStyles.tinySeparator,
                  Text(subtitle, style: TextStyle(color: subtitleColor)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
