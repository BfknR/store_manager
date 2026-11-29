import 'package:flutter/material.dart';

import '../data/catalog.dart';
import '../data/purchases.dart';
import '../models/delivery.dart';
import '../models/order.dart';
import '../styles/app_styles.dart';
import '../utils/date_format.dart';
import '../utils/number_format.dart';
import '../utils/stock_calculations.dart';
import '../widgets/status_chip.dart';
import 'delivery_editing_screen.dart';
import 'order_editing_screen.dart';

/// A09 - OrderDetailsScreen: what was ordered, what arrived in each
/// delivery, and what is still pending.
class OrderDetailsScreen extends StatefulWidget {
  const OrderDetailsScreen({super.key, required this.order});

  final Order order;

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  /// Read again on every build, so edits show straight away.
  Order get order => orderById(widget.order.id) ?? widget.order;

  Future<void> openEditor() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => OrderEditingScreen(order: order)),
    );
    if (!mounted) return;
    if (result == OrderEditingScreen.deleted) {
      Navigator.pop(context);
    } else {
      setState(() {});
    }
  }

  Future<void> openDelivery([Delivery? delivery]) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            DeliveryEditingScreen(order: order, delivery: delivery),
      ),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final order = this.order;
    final colors = Theme.of(context).colorScheme;
    final deliveries = deliveriesOf(order.id);
    final status = orderStatus(order, deliveries);
    final distributorName =
        distributorById(order.distributorId)?.name ?? "Deleted distributor";
    return Scaffold(
      appBar: AppBar(
        title: Text("Order"),
        actions: [
          IconButton(
            tooltip: "Edit order",
            icon: Icon(Icons.edit),
            onPressed: openEditor,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  order.title ?? distributorName,
                  style: AppStyles.sectionTitle,
                ),
              ),
              AppStyles.smallSeparator,
              StatusChip(
                text: status,
                color: AppStyles.orderStatusColor(status),
              ),
            ],
          ),
          AppStyles.smallSeparator,
          if (order.title != null) infoRow(Icons.store, distributorName),
          infoRow(Icons.event, "Ordered ${formatLongDate(order.orderDate)}"),
          if (order.expectedDate != null)
            infoRow(
              Icons.schedule,
              "Expected ${formatLongDate(order.expectedDate!)}",
            ),
          infoRow(Icons.euro, "Total ${formatMoney(order.total)}"),
          if (order.notes != null) infoRow(Icons.notes, order.notes!),
          sectionTitle("Products"),
          for (final line in order.lines) productRow(order, line, deliveries),
          sectionTitle("Deliveries"),
          if (deliveries.isEmpty)
            Text(
              "Nothing has arrived yet.",
              style: TextStyle(color: colors.onSurfaceVariant),
            ),
          for (final delivery in deliveries)
            Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: Icon(Icons.inventory_2_outlined),
                title: Text(formatLongDate(delivery.date)),
                subtitle: Text(
                  "${delivery.receivedUnits} ${delivery.receivedUnits == 1 ? "unit" : "units"}"
                  "${delivery.notes == null ? "" : " · ${delivery.notes}"}",
                ),
                trailing: Icon(Icons.chevron_right),
                onTap: () => openDelivery(delivery),
              ),
            ),
        ],
      ),
      floatingActionButton: status == statusComplete
          ? null
          : FloatingActionButton.extended(
              icon: Icon(Icons.add),
              label: Text("Record delivery"),
              onPressed: () => openDelivery(),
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

  Widget infoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18),
          AppStyles.smallSeparator,
          Expanded(child: Text(text)),
        ],
      ),
    );
  }

  /// Product name, then ordered / received / pending.
  Widget productRow(Order order, OrderLine line, List<Delivery> deliveries) {
    final colors = Theme.of(context).colorScheme;
    final received = receivedUnits(order.id, line.productId, deliveries);
    final pending = pendingUnits(order.id, line, deliveries);
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              productById(line.productId)?.name ?? "Deleted product",
              style: AppStyles.cardTitle,
            ),
            Text(
              "${formatMoney(line.unitCost)} each",
              style: TextStyle(color: colors.onSurfaceVariant),
            ),
            AppStyles.smallSeparator,
            Row(
              children: [
                countColumn("Ordered", line.orderedUnits),
                countColumn("Received", received),
                countColumn(
                  "Pending",
                  pending,
                  color: pending > 0 ? colors.error : Colors.green.shade700,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget countColumn(String label, int value, {Color? color}) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          Text(
            "$value",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
