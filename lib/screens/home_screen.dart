import 'package:flutter/material.dart';

import 'calendar_screen.dart';
import 'inventory_screen.dart';
import 'stats_screen.dart';

/// A00 - Main Scaffold: holds the three tabs and the bottom navigation bar.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final screens = [CalendarScreen(), InventoryScreen(), StatsScreen()];
    return PopScope(
      // Back from Inventory or Stats returns to Calendar before leaving the app.
      canPop: selectedIndex == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          selectedIndex = 0;
          setState(() {});
        }
      },
      child: Scaffold(
        body: IndexedStack(index: selectedIndex, children: screens),
        bottomNavigationBar: NavigationBar(
          selectedIndex: selectedIndex,
          onDestinationSelected: (value) {
            selectedIndex = value;
            setState(() {});
          },
          destinations: [
            NavigationDestination(
              icon: Icon(Icons.calendar_month),
              label: "Calendar",
            ),
            NavigationDestination(
              icon: Icon(Icons.inventory_2),
              label: "Inventory",
            ),
            NavigationDestination(icon: Icon(Icons.bar_chart), label: "Stats"),
          ],
        ),
      ),
    );
  }
}
