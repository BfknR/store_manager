import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../data/app_info.dart';
import '../data/catalog.dart';
import '../data/demo_reset.dart';
import '../data/events.dart';
import '../data/purchases.dart';
import '../data/sample_data_loader.dart';
import '../data/store_session.dart';
import '../styles/app_styles.dart';
import 'distributors_screen.dart';
import 'inventory_screen.dart';
import 'sign_in_screen.dart';

/// A05 - SettingsScreen: the third tab. The user's account, the store,
/// and links to the store's lists. Replaced the Stats screen.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  /// Which sample-data button is loading, if any.
  String? loadingSample;

  /// Whether the demo is being reset.
  bool resettingDemo = false;

  // Each "open" waits for the screen to close and rebuilds, so the counts
  // stay right.
  Future<void> open(Widget screen) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => screen),
    );
    if (mounted) setState(() {});
  }

  Future<void> confirmSignOut() async {
    final isGuest = FirebaseAuth.instance.currentUser?.isAnonymous ?? true;
    final signOut = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Sign out"),
        content: Text(
          isGuest
              ? "You're using the app as a guest. If you sign out, this guest "
                    "account can't be recovered and you'll need the store "
                    "code again."
              : "Sign out of Store Manager on this device?",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text("CANCEL"),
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
    StoreSession.clear();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => SignInScreen()),
      (route) => false,
    );
  }

  /// Puts the demo store back to the sample data, after asking, then
  /// reloads the data so every tab shows it (design doc §6, Demo reset).
  Future<void> confirmDemoReset() async {
    final reset = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Reset the demo"),
        content: Text(
          "Everything added or changed in the demo store will be replaced "
          "with the sample products, orders and events. This can't be undone.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text("CANCEL"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text("RESET"),
          ),
        ],
      ),
    );
    if (reset != true || !mounted) return;
    resettingDemo = true;
    setState(() {});
    try {
      await resetDemoStore();
      await Future.wait([Catalog.load(), Purchases.load(), Events.load()]);
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text("Demo reset")));
      }
    } catch (e) {
      debugPrint("Demo not reset: $e");
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text("Couldn't reset the demo")));
      }
    }
    resettingDemo = false;
    if (mounted) setState(() {});
  }

  // TEMPORARY (see sample_data_loader.dart).
  Future<void> loadSample(String which, Future<void> Function() load) async {
    loadingSample = which;
    setState(() {});
    try {
      await load();
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text("Sample $which loaded")));
      }
    } catch (e) {
      debugPrint("Sample $which not loaded: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Couldn't load the sample $which")),
        );
      }
    }
    loadingSample = null;
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final membership = StoreSession.membership;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            Text(
              membership?.storeName ?? "",
              style: TextStyle(
                fontSize: 16,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            Text("SETTINGS", style: AppStyles.screenTitle),
            sectionTitle("Account"),
            Card(
              margin: EdgeInsets.zero,
              child: Column(
                children: [
                  ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppStyles.primary,
                      foregroundColor: AppStyles.background,
                      child: Icon(Icons.person),
                    ),
                    title: Text(accountName(), style: AppStyles.cardTitle),
                    subtitle: Text(
                      membership?.isOwner == true ? "Owner" : "Staff",
                    ),
                  ),
                  Divider(height: 1),
                  ListTile(
                    leading: Icon(
                      Icons.logout,
                      color: Theme.of(context).colorScheme.error,
                    ),
                    title: Text(
                      "Sign out",
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                    onTap: confirmSignOut,
                  ),
                ],
              ),
            ),
            sectionTitle("Store"),
            Card(
              margin: EdgeInsets.zero,
              child: Column(
                children: [
                  linkTile(
                    Icons.category_outlined,
                    "Products",
                    // Categories and collections are managed in the
                    // product list too.
                    "${count(Catalog.products.length, "product", "products")}"
                        " · "
                        "${count(Catalog.categories.length, "category", "categories")}",
                    () => open(InventoryScreen()),
                  ),
                  Divider(height: 1),
                  linkTile(
                    Icons.local_shipping_outlined,
                    "Distributors",
                    count(
                      Purchases.distributors.length,
                      "distributor",
                      "distributors",
                    ),
                    () => open(DistributorsScreen()),
                  ),
                ],
              ),
            ),
            if (isDemoStore) ...[
              sectionTitle("Demo"),
              Card(
                margin: EdgeInsets.zero,
                child: ListTile(
                  enabled: !resettingDemo,
                  leading: resettingDemo
                      ? SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(Icons.restart_alt),
                  title: Text("Reset demo"),
                  subtitle: Text(
                    "Put back the sample data. It also resets itself "
                    "once a day.",
                  ),
                  onTap: confirmDemoReset,
                ),
              ),
            ],
            sectionTitle("About"),
            Card(
              margin: EdgeInsets.zero,
              child: ListTile(
                leading: Icon(Icons.info_outline),
                title: Text("Store Manager"),
                subtitle: Text("Version $appVersion"),
              ),
            ),
            sectionTitle("Temporary · Sample data"),
            Card(
              margin: EdgeInsets.zero,
              child: Column(
                children: [
                  sampleTile(
                    "products",
                    "Categories, collections and products",
                    hasData: !Catalog.isEmpty,
                    load: loadSampleCatalog,
                  ),
                  Divider(height: 1),
                  sampleTile(
                    "orders",
                    "Distributors, orders and deliveries",
                    hasData: !Purchases.isEmpty,
                    load: loadSamplePurchases,
                  ),
                  Divider(height: 1),
                  sampleTile(
                    "events",
                    "Tournaments and other events",
                    hasData: Events.stored.isNotEmpty,
                    load: loadSampleEvents,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String accountName() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || user.isAnonymous) return "Guest";
    return user.email ?? "Signed in";
  }

  String count(int n, String one, String many) =>
      n == 1 ? "1 $one" : "$n $many";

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

  Widget linkTile(
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap,
  ) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }

  /// Enabled only while that part of the database is empty. Orders and
  /// events use the sample product ids, so load the products first.
  Widget sampleTile(
    String which,
    String description, {
    required bool hasData,
    required Future<void> Function() load,
  }) {
    final loading = loadingSample == which;
    return ListTile(
      enabled: !hasData && loadingSample == null,
      leading: loading
          ? SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Icon(Icons.download),
      title: Text("Load sample $which"),
      subtitle: Text(hasData ? "Already has data" : description),
      onTap: () => loadSample(which, load),
    );
  }
}
