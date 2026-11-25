import 'package:flutter/material.dart';

import '../data/sample_data.dart';
import '../models/order.dart';
import '../styles/app_styles.dart';
import '../utils/date_format.dart';
import '../utils/stock_calculations.dart';
import '../widgets/status_chip.dart';
import 'distributors_screen.dart';
import 'order_details_screen.dart';
import 'order_editing_screen.dart';

/// A08 - OrdersScreen: every order to a distributor, newest first.
/// Opened from the A02 header.
class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  // Each "open" waits for the screen to close and then rebuilds.

  Future<void> openOrder(Order order) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => OrderDetailsScreen(order: order)),
    );
    if (mounted) setState(() {});
  }

  Future<void> openDistributors() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => DistributorsScreen()),
    );
    if (mounted) setState(() {});
  }

  Future<void> openNewOrder() async {
    if (sampleDistributors.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Add a distributor first"),
          action: SnackBarAction(
            label: "DISTRIBUTORS",
            onPressed: openDistributors,
          ),
        ),
      );
      return;
    }
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => OrderEditingScreen()),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final orders = [...sampleOrders]
      ..sort((a, b) => b.orderDate.compareTo(a.orderDate));
    return Scaffold(
      appBar: AppBar(
        title: Text("Orders"),
        actions: [
          IconButton(
            tooltip: "Distributors",
            icon: Icon(Icons.local_shipping_outlined),
            onPressed: openDistributors,
          ),
        ],
      ),
      body: orders.isEmpty
          ? Center(child: Text("No orders yet"))
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
              itemCount: orders.length,
              separatorBuilder: (context, index) => AppStyles.smallSeparator,
              itemBuilder: (context, index) => OrderCard(
                order: orders[index],
                onTap: () => openOrder(orders[index]),
              ),
            ),
      floatingActionButton: FloatingActionButton(
        tooltip: "New order",
        onPressed: openNewOrder,
        child: Icon(Icons.add),
      ),
    );
  }
}

/// One order: distributor, dates, status and how much has arrived.
class OrderCard extends StatelessWidget {
  const OrderCard({super.key, required this.order, required this.onTap});

  final Order order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final deliveries = deliveriesOf(order.id);
    final status = orderStatus(order, deliveries);
    final pending = orderPendingUnits(order, deliveries);
    final ordered = order.orderedUnits;
    final received = ordered - pending;
    final statusColor = AppStyles.orderStatusColor(status);
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      distributorById(order.distributorId)?.name ??
                          "Deleted distributor",
                      style: AppStyles.cardTitle,
                    ),
                  ),
                  AppStyles.smallSeparator,
                  StatusChip(text: status, color: statusColor),
                ],
              ),
              AppStyles.tinySeparator,
              Text(
                "Ordered ${formatLongDate(order.orderDate)}"
                "${order.expectedDate == null ? "" : " · Expected ${formatShortDate(order.expectedDate!)}"}",
                style: TextStyle(color: colors.onSurfaceVariant),
              ),
              AppStyles.smallSeparator,
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: ordered == 0 ? 0 : received / ordered,
                  minHeight: 6,
                  color: statusColor,
                  backgroundColor: colors.surfaceContainerHighest,
                ),
              ),
              AppStyles.tinySeparator,
              Text(
                "$received of $ordered units received"
                "${pending > 0 ? " · $pending pending" : ""}",
              ),
            ],
          ),
        ),
      ),
    );
  }
}
