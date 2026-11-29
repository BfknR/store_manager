import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../data/catalog.dart';
import '../data/purchases.dart';
import '../models/order.dart';
import '../styles/app_styles.dart';
import '../utils/date_format.dart';
import '../utils/number_format.dart';
import '../utils/stock_calculations.dart';
import '../widgets/number_stepper.dart';
import '../widgets/picker_field.dart';
import '../widgets/product_picker.dart';

/// One product being edited in the order form.
class _LineDraft {
  _LineDraft({
    required this.productId,
    required this.units,
    required double cost,
  }) : costController = TextEditingController(text: cost.toStringAsFixed(2));

  final String productId;
  int units;
  final TextEditingController costController;
}

/// A10 - OrderEditingScreen: create an order (no [order]) or edit one.
/// Same pattern as A04: pinned Save, discard confirmation, delete menu.
class OrderEditingScreen extends StatefulWidget {
  const OrderEditingScreen({super.key, this.order});

  final Order? order;

  /// Returned when the order is deleted, so A09 can close too.
  static const String deleted = "deleted";

  @override
  State<OrderEditingScreen> createState() => _OrderEditingScreenState();
}

class _OrderEditingScreenState extends State<OrderEditingScreen> {
  final formKey = GlobalKey<FormState>();

  late final Order? original = widget.order;
  bool get isNew => original == null;

  late String? distributorId =
      original?.distributorId ??
      (Purchases.distributors.length == 1 ? Purchases.distributors.first.id : null);
  late DateTime orderDate = original?.orderDate ?? DateTime.now();
  late DateTime? expectedDate = original?.expectedDate;
  late final titleController = TextEditingController(text: original?.title);
  late final notesController = TextEditingController(text: original?.notes);
  late final List<_LineDraft> lines = [
    for (final line in original?.lines ?? <OrderLine>[])
      _LineDraft(
        productId: line.productId,
        units: line.orderedUnits,
        cost: line.unitCost,
      ),
  ];

  /// Shown under the products when trying to save an empty order.
  bool showLinesError = false;

  late final Map<String, Object?> initialValues;

  @override
  void initState() {
    super.initState();
    initialValues = currentValues();
  }

  @override
  void dispose() {
    titleController.dispose();
    notesController.dispose();
    for (final line in lines) {
      line.costController.dispose();
    }
    super.dispose();
  }

  Map<String, Object?> currentValues() => {
    "title": titleController.text.trim(),
    "distributorId": distributorId,
    "orderDate": DateTime(orderDate.year, orderDate.month, orderDate.day),
    "expectedDate": expectedDate,
    "notes": notesController.text.trim(),
    "lines": lines
        .map((l) => "${l.productId}:${l.units}:${l.costController.text.trim()}")
        .join(","),
  };

  bool get isDirty => !mapEquals(currentValues(), initialValues);

  /// Units of a product already received in this order. Those lines
  /// can't be removed, so the deliveries keep matching the order.
  int receivedFor(String productId) => original == null
      ? 0
      : receivedUnits(original!.id, productId, Purchases.deliveries);

  /// True while waiting for Firestore, so actions can't run twice.
  bool busy = false;

  /// Runs [write] (a Firestore save or delete). On failure it shows a
  /// SnackBar with Retry and returns false, leaving the screen open.
  Future<bool> runWrite(
    Future<void> Function() write,
    String errorText,
    VoidCallback retry,
  ) async {
    busy = true;
    setState(() {});
    try {
      await write();
      return true;
    } catch (e) {
      debugPrint("Order not written: $e");
      if (!mounted) return false;
      busy = false;
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorText),
          action: SnackBarAction(label: "RETRY", onPressed: retry),
        ),
      );
      return false;
    }
  }

  // ---------- Actions ----------

  Future<void> save() async {
    final formValid = formKey.currentState!.validate();
    showLinesError = lines.isEmpty;
    if (!formValid || showLinesError) {
      setState(() {});
      return;
    }
    final title = titleController.text.trim();
    final notes = notesController.text.trim();
    final order = Order(
      id: original?.id ?? "o${DateTime.now().millisecondsSinceEpoch}",
      title: title.isEmpty ? null : title,
      distributorId: distributorId!,
      orderDate: DateTime(orderDate.year, orderDate.month, orderDate.day),
      expectedDate: expectedDate,
      notes: notes.isEmpty ? null : notes,
      lines: [
        for (final line in lines)
          OrderLine(
            productId: line.productId,
            orderedUnits: line.units,
            unitCost: parsePrice(line.costController.text) ?? 0,
          ),
      ],
    );
    final saved = await runWrite(
      () => Purchases.saveOrder(order),
      "Couldn't save the order",
      save,
    );
    if (!saved || !mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text("Order saved")));
    Navigator.pop(context, order);
  }

  Future<void> confirmDelete() async {
    if (deliveriesOf(original!.id).isNotEmpty) {
      await showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text("Can't delete this order"),
          content: Text(
            "It has deliveries. Delete them first.",
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("OK"),
            ),
          ],
        ),
      );
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Delete order"),
        content: Text("Delete this order? This can't be undone."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text("CANCEL"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text("DELETE"),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final deleted = await runWrite(
      () => Purchases.deleteOrder(original!.id),
      "Couldn't delete the order",
      confirmDelete,
    );
    if (!deleted || !mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text("Order deleted")));
    Navigator.pop(context, OrderEditingScreen.deleted);
  }

  Future<void> confirmDiscard() async {
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Discard changes?"),
        content: Text("Your changes to this order will be lost."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text("KEEP EDITING"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text("DISCARD"),
          ),
        ],
      ),
    );
    if (discard == true && mounted) Navigator.pop(context);
  }

  Future<DateTime?> pickDate(DateTime initial) => showDatePicker(
    context: context,
    initialDate: initial,
    firstDate: DateTime(2020),
    lastDate: DateTime(2035, 12, 31),
  );

  Future<void> addProduct() async {
    final product = await ProductPicker.show(
      context,
      inOrderIds: {for (final line in lines) line.productId},
      allowCreate: true,
    );
    if (product == null) return;
    lines.add(
      _LineDraft(
        productId: product.id,
        units: 1,
        cost: product.distributorPrice,
      ),
    );
    showLinesError = false;
    setState(() {});
  }

  // ---------- UI ----------

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !isDirty,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) confirmDiscard();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: "Close",
            icon: Icon(Icons.close),
            onPressed: () => Navigator.maybePop(context),
          ),
          title: Text(isNew ? "New order" : "Edit order"),
          actions: [
            if (!isNew)
              PopupMenuButton<String>(
                onSelected: (value) => confirmDelete(),
                itemBuilder: (context) => [
                  PopupMenuItem(value: "delete", child: Text("Delete order")),
                ],
              ),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: Form(
                key: formKey,
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    sectionTitle("Order", first: true),
                    ...buildOrderFields(),
                    sectionTitle("Products"),
                    ...buildLines(),
                    sectionTitle("Notes"),
                    TextFormField(
                      controller: notesController,
                      decoration: InputDecoration(
                        hintText: "e.g. order reference",
                        border: OutlineInputBorder(),
                      ),
                      minLines: 2,
                      maxLines: 5,
                      textCapitalization: TextCapitalization.sentences,
                      onChanged: (_) => setState(() {}),
                    ),
                  ],
                ),
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: isDirty && !busy ? save : null,
                    child: busy
                        ? SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text("SAVE"),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget sectionTitle(String text, {bool first = false}) => Padding(
    padding: EdgeInsets.only(top: first ? 0 : 24, bottom: 8),
    child: Text(
      text.toUpperCase(),
      style: TextStyle(
        color: Theme.of(context).colorScheme.primary,
        fontWeight: FontWeight.bold,
        letterSpacing: 1,
      ),
    ),
  );

  List<Widget> buildOrderFields() {
    return [
      TextFormField(
        controller: titleController,
        decoration: InputDecoration(
          labelText: "Title",
          hintText: "e.g. First order of Delta Reign",
        ),
        textCapitalization: TextCapitalization.sentences,
        onChanged: (_) => setState(() {}),
      ),
      AppStyles.mediumSeparator,
      DropdownButtonFormField<String>(
        initialValue: distributorId,
        decoration: InputDecoration(labelText: "Distributor *"),
        isExpanded: true,
        items: [
          for (final distributor in Purchases.distributors)
            DropdownMenuItem(
              value: distributor.id,
              child: Text(distributor.name, overflow: TextOverflow.ellipsis),
            ),
        ],
        validator: (value) => value == null ? "Required" : null,
        onChanged: (value) {
          distributorId = value;
          setState(() {});
        },
      ),
      AppStyles.mediumSeparator,
      PickerField(
        label: "Order date *",
        icon: Icons.event,
        text: formatLongDate(orderDate),
        onTap: () async {
          final picked = await pickDate(orderDate);
          if (picked == null) return;
          orderDate = picked;
          setState(() {});
        },
      ),
      AppStyles.mediumSeparator,
      PickerField(
        label: "Expected date",
        icon: Icons.schedule,
        text: expectedDate == null ? null : formatLongDate(expectedDate!),
        onTap: () async {
          final picked = await pickDate(expectedDate ?? orderDate);
          if (picked == null) return;
          expectedDate = picked;
          setState(() {});
        },
        onClear: () {
          expectedDate = null;
          setState(() {});
        },
      ),
    ];
  }

  List<Widget> buildLines() {
    final colors = Theme.of(context).colorScheme;
    final total = lines.fold(
      0.0,
      (sum, l) => sum + l.units * (parsePrice(l.costController.text) ?? 0),
    );
    return [
      for (var i = 0; i < lines.length; i++) lineCard(i),
      if (showLinesError)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            "Add at least one product",
            style: TextStyle(color: colors.error),
          ),
        ),
      Row(
        children: [
          TextButton.icon(
            icon: Icon(Icons.add),
            label: Text("Add product"),
            onPressed: addProduct,
          ),
          AppStyles.smallSeparator,
          if (lines.isNotEmpty)
            Expanded(
              child: Text(
                "Total ${formatMoney(total)}",
                textAlign: TextAlign.end,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
        ],
      ),
    ];
  }

  Widget lineCard(int index) {
    final line = lines[index];
    final received = receivedFor(line.productId);
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 4, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    productById(line.productId)?.name ?? "Deleted product",
                    style: AppStyles.cardTitle,
                  ),
                ),
                IconButton(
                  tooltip: received > 0
                      ? "Already received, can't be removed"
                      : "Remove",
                  icon: Icon(Icons.close),
                  onPressed: received > 0
                      ? null
                      : () {
                          lines.removeAt(index).costController.dispose();
                          setState(() {});
                        },
                ),
              ],
            ),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: line.costController,
                    decoration: InputDecoration(
                      labelText: "Cost each *",
                      suffixText: "€",
                      isDense: true,
                    ),
                    keyboardType: TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    validator: (text) {
                      final price = parsePrice(text ?? "");
                      if (price == null) return "Not a valid price";
                      if (price < 0) return "Can't be negative";
                      return null;
                    },
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                AppStyles.smallSeparator,
                NumberStepper(
                  value: line.units,
                  min: 1,
                  onChanged: (value) {
                    line.units = value;
                    setState(() {});
                  },
                ),
              ],
            ),
            if (received > 0)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  "$received already received",
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
