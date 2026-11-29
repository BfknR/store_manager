import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../data/catalog.dart';
import '../data/purchases.dart';
import '../data/sample_data_loader.dart';
import '../models/order.dart';
import '../styles/app_styles.dart';
import '../utils/date_format.dart';
import '../utils/order_filter.dart';
import '../utils/stock_calculations.dart';
import '../widgets/order_filter_bar.dart';
import '../widgets/status_chip.dart';
import 'distributors_screen.dart';
import 'inventory_screen.dart';
import 'order_details_screen.dart';
import 'order_editing_screen.dart';
import 'sign_in_screen.dart';

/// A08 - OrdersScreen: every order to a distributor, newest first.
/// The first tab of the app.
class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  /// Kept while the app is open, also when switching tabs.
  OrderFilter filter = OrderFilter();
  final searchController = TextEditingController();

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void clearFilters() {
    searchController.clear();
    filter = OrderFilter();
    setState(() {});
  }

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

  Future<void> openProducts() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => InventoryScreen()),
    );
    if (mounted) setState(() {});
  }

  /// Who is signed in, and a way out. A guest who signs out can't get the
  /// same guest account back, so it asks first.
  Future<void> openAccount() async {
    final user = FirebaseAuth.instance.currentUser;
    final signOut = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Account"),
        content: Text(
          user == null || user.isAnonymous
              ? "You're using the app as a guest. If you sign out, this "
                    "guest account can't be recovered."
              : "Signed in as ${user.email ?? "unknown"}.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text("CLOSE"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text("SIGN OUT"),
          ),
        ],
      ),
    );
    if (signOut != true) return;
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => SignInScreen()),
      (route) => false,
    );
  }

  Future<void> openNewOrder() async {
    if (Purchases.distributors.isEmpty) {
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

  /// Reads distributors, orders and deliveries again (pull to refresh).
  Future<void> reload() async {
    try {
      await Purchases.load();
    } catch (e) {
      debugPrint("Orders not loaded: $e");
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Couldn't load the orders"),
          action: SnackBarAction(label: "RETRY", onPressed: reload),
        ),
      );
    }
    if (mounted) setState(() {});
  }

  bool loadingSample = false;

  // TEMPORARY (see sample_data_loader.dart).
  Future<void> loadSample() async {
    loadingSample = true;
    setState(() {});
    try {
      await loadSamplePurchases();
    } catch (e) {
      debugPrint("Sample orders not loaded: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Couldn't load the sample orders")),
        );
      }
    }
    loadingSample = false;
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final orders = filterOrders(
      Purchases.orders,
      Purchases.deliveries,
      filter,
      productById,
      DateTime.now(),
    )..sort((a, b) => b.orderDate.compareTo(a.orderDate));
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            buildHeader(orders.length),
            OrderFilterBar(
              filter: filter,
              searchController: searchController,
              onChanged: (value) {
                filter = value;
                setState(() {});
              },
            ),
            Expanded(
              child: orders.isEmpty
                  ? buildEmpty()
                  : RefreshIndicator(
                      onRefresh: reload,
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                        itemCount: orders.length,
                        separatorBuilder: (context, index) =>
                            AppStyles.smallSeparator,
                        itemBuilder: (context, index) => OrderCard(
                          order: orders[index],
                          onTap: () => openOrder(orders[index]),
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        // The tabs stay alive in the IndexedStack, so their buttons
        // can't share the default hero tag.
        heroTag: null,
        tooltip: "New order",
        onPressed: openNewOrder,
        child: Icon(Icons.add),
      ),
    );
  }

  Widget buildEmpty() {
    if (Purchases.orders.isEmpty) return buildNoOrders();
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text("No orders match these filters"),
          AppStyles.smallSeparator,
          OutlinedButton(onPressed: clearFilters, child: Text("CLEAR FILTERS")),
        ],
      ),
    );
  }

  /// Nothing in Firestore yet. The sample-data button is temporary, like
  /// the one on the product list.
  Widget buildNoOrders() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("No orders yet", style: AppStyles.sectionTitle),
            AppStyles.smallSeparator,
            Text(
              "Create one with +, or load the sample orders to try the app.",
              textAlign: TextAlign.center,
            ),
            if (Purchases.isEmpty) ...[
              AppStyles.mediumSeparator,
              OutlinedButton.icon(
                onPressed: loadingSample ? null : loadSample,
                icon: loadingSample
                    ? SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Icon(Icons.download),
                label: Text("LOAD SAMPLE ORDERS"),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Order count in small text above "ORDERS", like the calendar header,
  /// with the Products and Distributors buttons on the right. While a
  /// filter is on it says "2 of 4 orders".
  Widget buildHeader(int count) {
    final total = Purchases.orders.length;
    final countText = filter.isActive
        ? "$count of $total orders"
        : (count == 1 ? "1 order" : "$count orders");
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  countText,
                  style: TextStyle(
                    fontSize: 16,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                Text("ORDERS", style: AppStyles.screenTitle),
              ],
            ),
          ),
          IconButton(
            tooltip: "Products",
            icon: Icon(Icons.category_outlined),
            onPressed: openProducts,
          ),
          IconButton(
            tooltip: "Distributors",
            icon: Icon(Icons.local_shipping_outlined),
            onPressed: openDistributors,
          ),
          IconButton(
            tooltip: "Account",
            icon: Icon(Icons.account_circle_outlined),
            onPressed: openAccount,
          ),
        ],
      ),
    );
  }
}

/// One order: title (or distributor), dates, status and how much has
/// arrived. A titled order also shows its distributor.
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
    final distributorName =
        distributorById(order.distributorId)?.name ?? "Deleted distributor";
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
                      order.title ?? distributorName,
                      style: AppStyles.cardTitle,
                    ),
                  ),
                  AppStyles.smallSeparator,
                  StatusChip(text: status, color: statusColor),
                ],
              ),
              AppStyles.tinySeparator,
              if (order.title != null) Text(distributorName),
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
