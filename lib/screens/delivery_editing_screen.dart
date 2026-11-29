import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../data/catalog.dart';
import '../data/purchases.dart';
import '../models/delivery.dart';
import '../models/order.dart';
import '../styles/app_styles.dart';
import '../utils/date_format.dart';
import '../utils/stock_calculations.dart';
import '../widgets/number_stepper.dart';
import '../widgets/picker_field.dart';

/// A11 - DeliveryEditingScreen: record what arrived from [order], or edit
/// a delivery. Saving moves the units into stock.
class DeliveryEditingScreen extends StatefulWidget {
  const DeliveryEditingScreen({super.key, required this.order, this.delivery});

  final Order order;
  final Delivery? delivery;

  @override
  State<DeliveryEditingScreen> createState() => _DeliveryEditingScreenState();
}

class _DeliveryEditingScreenState extends State<DeliveryEditingScreen> {
  late final Delivery? original = widget.delivery;
  bool get isNew => original == null;

  Order get order => widget.order;

  /// Deliveries of this order other than the one being edited.
  late final List<Delivery> otherDeliveries = deliveriesOf(order.id)
      .where((d) => d.id != original?.id)
      .toList();

  late DateTime date = original?.date ?? DateTime.now();
  late final notesController = TextEditingController(text: original?.notes);

  /// Received units per product. A new delivery starts with everything
  /// that is still pending, since full deliveries are the usual case.
  late final Map<String, int> received = {
    for (final line in order.lines)
      line.productId: original == null
          ? pendingUnits(order.id, line, otherDeliveries)
          : original!.lines
                .where((l) => l.productId == line.productId)
                .fold(0, (sum, l) => sum + l.receivedUnits),
  };

  bool showEmptyError = false;

  late final Map<String, Object?> initialValues;

  @override
  void initState() {
    super.initState();
    initialValues = currentValues();
  }

  @override
  void dispose() {
    notesController.dispose();
    super.dispose();
  }

  Map<String, Object?> currentValues() => {
    "date": DateTime(date.year, date.month, date.day),
    "notes": notesController.text.trim(),
    "received": received.entries.map((e) => "${e.key}:${e.value}").join(","),
  };

  // A new delivery can be saved as it opens (everything arrived).
  bool get canSave => isNew || !mapEquals(currentValues(), initialValues);
  bool get isDirty => !mapEquals(currentValues(), initialValues);

  int get totalUnits => received.values.fold(0, (sum, units) => sum + units);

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
      debugPrint("Delivery not written: $e");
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
    showEmptyError = totalUnits == 0;
    if (showEmptyError) {
      setState(() {});
      return;
    }
    final notes = notesController.text.trim();
    final delivery = Delivery(
      id: original?.id ?? "dl${DateTime.now().millisecondsSinceEpoch}",
      orderId: order.id,
      date: DateTime(date.year, date.month, date.day),
      notes: notes.isEmpty ? null : notes,
      lines: [
        for (final entry in received.entries)
          if (entry.value > 0)
            DeliveryLine(productId: entry.key, receivedUnits: entry.value),
      ],
    );
    final saved = await runWrite(
      () => Purchases.saveDelivery(delivery),
      "Couldn't save the delivery",
      save,
    );
    if (!saved || !mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text("Delivery saved")));
    Navigator.pop(context, delivery);
  }

  Future<void> confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Delete delivery"),
        content: Text(
          "Delete this delivery? Its ${original!.receivedUnits} units "
          "will be pending again on the order.",
        ),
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
      () => Purchases.deleteDelivery(original!.id),
      "Couldn't delete the delivery",
      confirmDelete,
    );
    if (!deleted || !mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text("Delivery deleted")));
    Navigator.pop(context);
  }

  Future<void> confirmDiscard() async {
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Discard changes?"),
        content: Text("This delivery won't be saved."),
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

  // ---------- UI ----------

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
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
          title: Text(isNew ? "Record delivery" : "Edit delivery"),
          actions: [
            if (!isNew)
              PopupMenuButton<String>(
                onSelected: (value) => confirmDelete(),
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: "delete",
                    child: Text("Delete delivery"),
                  ),
                ],
              ),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(
                    order.title ??
                        distributorById(order.distributorId)?.name ??
                        "",
                    style: AppStyles.sectionTitle,
                  ),
                  Text(
                    order.title == null
                        ? "Order of ${formatLongDate(order.orderDate)}"
                        : "${distributorById(order.distributorId)?.name ?? ""}"
                              " · Order of ${formatLongDate(order.orderDate)}",
                    style: TextStyle(color: colors.onSurfaceVariant),
                  ),
                  AppStyles.mediumSeparator,
                  PickerField(
                    label: "Date *",
                    icon: Icons.event,
                    text: formatLongDate(date),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: date,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2035, 12, 31),
                      );
                      if (picked == null) return;
                      date = picked;
                      setState(() {});
                    },
                  ),
                  sectionTitle("Received"),
                  Text(
                    "Units that arrived in this delivery. Anything not received "
                    "stays pending on the order.",
                    style: TextStyle(color: colors.onSurfaceVariant),
                  ),
                  AppStyles.smallSeparator,
                  for (final line in order.lines) receivedRow(line),
                  if (showEmptyError)
                    Text(
                      "At least one unit must have arrived",
                      style: TextStyle(color: colors.error),
                    ),
                  sectionTitle("Notes"),
                  TextField(
                    controller: notesController,
                    decoration: InputDecoration(
                      hintText: "e.g. 12 boosters missing, not on the invoice",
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
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: canSave && !busy ? save : null,
                    child: busy
                        ? SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text("SAVE · $totalUnits UNITS"),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget sectionTitle(String text) => Padding(
    padding: const EdgeInsets.only(top: 24, bottom: 8),
    child: Text(
      text.toUpperCase(),
      style: TextStyle(
        color: Theme.of(context).colorScheme.primary,
        fontWeight: FontWeight.bold,
        letterSpacing: 1,
      ),
    ),
  );

  /// Product, how many are still pending before this delivery, and a
  /// stepper for what arrived.
  Widget receivedRow(OrderLine line) {
    final colors = Theme.of(context).colorScheme;
    final pendingBefore = pendingUnits(order.id, line, otherDeliveries);
    final units = received[line.productId] ?? 0;
    final stillPending = pendingBefore - units;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(productById(line.productId)?.name ?? "Deleted product"),
                Text(
                  stillPending > 0
                      ? "$stillPending still pending"
                      : "Nothing pending",
                  style: TextStyle(
                    fontSize: 12,
                    color: stillPending > 0
                        ? colors.error
                        : colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          NumberStepper(
            value: units,
            onChanged: (value) {
              received[line.productId] = value;
              showEmptyError = false;
              setState(() {});
            },
          ),
        ],
      ),
    );
  }
}
