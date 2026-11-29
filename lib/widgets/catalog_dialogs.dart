import 'package:flutter/material.dart';

import '../data/catalog.dart';
import '../models/collection.dart';
import '../models/product_category.dart';
import '../styles/app_styles.dart';
import '../utils/date_format.dart';
import 'picker_field.dart';

// Dialogs to add, edit or delete categories and collections. Opened from
// the product list (A02: the + menu and the category chip's edit button)
// and from a collection's screen (A06).

/// Shared busy and error handling for the two dialogs, like A12: a
/// spinner while waiting for Firestore and an error line if it fails.
mixin _DialogWrite<T extends StatefulWidget> on State<T> {
  bool busy = false;
  String? errorText;

  Future<bool> runWrite(Future<void> Function() write) async {
    busy = true;
    errorText = null;
    setState(() {});
    try {
      await write();
      return true;
    } catch (e) {
      debugPrint("Catalog not written: $e");
      if (!mounted) return false;
      busy = false;
      errorText = "Couldn't save. Check the connection and try again.";
      setState(() {});
      return false;
    }
  }

  Widget saveButton(VoidCallback onPressed) => FilledButton(
    onPressed: busy ? null : onPressed,
    child: busy
        ? SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : Text("SAVE"),
  );

  /// A line saying what still uses it, when it can't be deleted.
  List<Widget> deleteParts({required String? usedBy, required String what}) => [
    if (usedBy != null) ...[
      AppStyles.smallSeparator,
      Text(
        "Can't delete: $usedBy still use this $what.",
        style: TextStyle(
          fontSize: 12,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    ],
  ];

  /// DELETE when nothing uses it.
  Widget? deleteButton(String? usedBy, VoidCallback onDelete) {
    if (usedBy != null) return null;
    return TextButton(
      style: TextButton.styleFrom(
        foregroundColor: Theme.of(context).colorScheme.error,
      ),
      onPressed: busy ? null : onDelete,
      child: Text("DELETE"),
    );
  }

  Widget? errorLine() => errorText == null
      ? null
      : Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            errorText!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        );
}

/// Add or rename a category.
class CategoryFormDialog extends StatefulWidget {
  const CategoryFormDialog({super.key, this.category});

  /// Popped after a delete.
  static const deleted = "deleted";

  final ProductCategory? category;

  @override
  State<CategoryFormDialog> createState() => _CategoryFormDialogState();
}

class _CategoryFormDialogState extends State<CategoryFormDialog>
    with _DialogWrite {
  final formKey = GlobalKey<FormState>();
  late final ProductCategory? original = widget.category;
  late final nameController = TextEditingController(text: original?.name);

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (!formKey.currentState!.validate()) return;
    final category = ProductCategory(
      id: original?.id ?? "cat${DateTime.now().millisecondsSinceEpoch}",
      name: nameController.text.trim(),
    );
    if (await runWrite(() => Catalog.saveCategory(category)) && mounted) {
      Navigator.pop(context);
    }
  }

  Future<void> delete() async {
    if (await runWrite(() => Catalog.deleteCategory(original!.id)) && mounted) {
      Navigator.pop(context, CategoryFormDialog.deleted);
    }
  }

  @override
  Widget build(BuildContext context) {
    final usedBy = original == null ? null : categoryInUse(original!.id);
    final remove = original == null ? null : deleteButton(usedBy, delete);
    return AlertDialog(
      title: Text(original == null ? "New category" : "Edit category"),
      content: Form(
        key: formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              controller: nameController,
              autofocus: original == null,
              decoration: InputDecoration(
                labelText: "Name *",
                hintText: "e.g. Magic, Accessories",
              ),
              textCapitalization: TextCapitalization.words,
              validator: (value) =>
                  value == null || value.trim().isEmpty ? "Required" : null,
            ),
            if (original != null)
              ...deleteParts(usedBy: usedBy, what: "category"),
            ?errorLine(),
          ],
        ),
      ),
      actions: [
        ?remove,
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text("CANCEL"),
        ),
        saveButton(save),
      ],
    );
  }
}

/// Add or edit a collection. With no [categoryId] (adding while "All" is
/// selected on A02) it asks for the category first.
class CollectionFormDialog extends StatefulWidget {
  const CollectionFormDialog({super.key, this.categoryId, this.collection});

  /// Popped after a delete.
  static const deleted = "deleted";

  final String? categoryId;
  final Collection? collection;

  @override
  State<CollectionFormDialog> createState() => _CollectionFormDialogState();
}

class _CollectionFormDialogState extends State<CollectionFormDialog>
    with _DialogWrite {
  final formKey = GlobalKey<FormState>();
  late final Collection? original = widget.collection;
  late final nameController = TextEditingController(text: original?.name);
  late DateTime? releaseDate = original?.releaseDate;

  /// Given by the caller, or chosen in the dialog when it wasn't.
  late final bool askCategory = widget.categoryId == null && original == null;
  late String? categoryId = original?.categoryId ?? widget.categoryId;

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }

  Future<void> pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: releaseDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035, 12, 31),
    );
    if (picked == null) return;
    releaseDate = picked;
    setState(() {});
  }

  Future<void> save() async {
    if (!formKey.currentState!.validate()) return;
    final collection = Collection(
      id: original?.id ?? "col${DateTime.now().millisecondsSinceEpoch}",
      categoryId: categoryId!,
      name: nameController.text.trim(),
      releaseDate: releaseDate,
    );
    if (await runWrite(() => Catalog.saveCollection(collection)) && mounted) {
      Navigator.pop(context);
    }
  }

  Future<void> delete() async {
    if (await runWrite(() => Catalog.deleteCollection(original!.id)) &&
        mounted) {
      Navigator.pop(context, CollectionFormDialog.deleted);
    }
  }

  @override
  Widget build(BuildContext context) {
    final usedBy = original == null ? null : collectionInUse(original!.id);
    final remove = original == null ? null : deleteButton(usedBy, delete);
    final category = categoryId == null ? null : categoryById(categoryId!);
    return AlertDialog(
      title: Text(original == null ? "New collection" : "Edit collection"),
      content: Form(
        key: formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (askCategory)
              DropdownButtonFormField<String>(
                initialValue: categoryId,
                decoration: InputDecoration(labelText: "Category *"),
                items: [
                  for (final c in Catalog.categories)
                    DropdownMenuItem(value: c.id, child: Text(c.name)),
                ],
                validator: (value) => value == null ? "Required" : null,
                onChanged: (value) {
                  categoryId = value;
                  setState(() {});
                },
              )
            else if (category != null)
              Text(
                category.name,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            TextFormField(
              controller: nameController,
              autofocus: original == null && !askCategory,
              decoration: InputDecoration(
                labelText: "Name *",
                hintText: "e.g. Crown of Embers",
              ),
              textCapitalization: TextCapitalization.words,
              validator: (value) =>
                  value == null || value.trim().isEmpty ? "Required" : null,
            ),
            AppStyles.mediumSeparator,
            PickerField(
              label: "Release date",
              icon: Icons.event,
              text: releaseDate == null ? null : formatLongDate(releaseDate!),
              onTap: pickDate,
              onClear: releaseDate == null
                  ? null
                  : () {
                      releaseDate = null;
                      setState(() {});
                    },
            ),
            AppStyles.smallSeparator,
            Text(
              "The next release of a game ends its tournament reserve window.",
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            if (original != null)
              ...deleteParts(usedBy: usedBy, what: "collection"),
            ?errorLine(),
          ],
        ),
      ),
      actions: [
        ?remove,
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text("CANCEL"),
        ),
        saveButton(save),
      ],
    );
  }
}
