import 'package:flutter/material.dart';

import '../models/product_category.dart';

/// Horizontal list of category chips. The first chip is "All" (null id).
class CategoryChips extends StatelessWidget {
  const CategoryChips({
    super.key,
    required this.categories,
    required this.selectedCategoryId,
    required this.onSelected,
  });

  final List<ProductCategory> categories;
  final String? selectedCategoryId;
  final Function(String?) onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        children: [
          _chip("All", null),
          for (final category in categories) _chip(category.name, category.id),
        ],
      ),
    );
  }

  Widget _chip(String label, String? categoryId) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selectedCategoryId == categoryId,
        showCheckmark: false,
        onSelected: (_) => onSelected(categoryId),
      ),
    );
  }
}
