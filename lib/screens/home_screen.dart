import 'package:flutter/material.dart';

import 'calendar_screen.dart';
import 'inventory_screen.dart';
import 'stats_screen.dart';

/// A00 - Main Scaffold: holds the three tabs and the bottom navigation bar.
/// Calendar is the main screen, so it sits in the middle and opens first.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const int calendarIndex = 1;
  int selectedIndex = calendarIndex;

  @override
  Widget build(BuildContext context) {
    final screens = [InventoryScreen(), CalendarScreen(), StatsScreen()];
    return PopScope(
      // Back from Inventory or Stats returns to Calendar before leaving the app.
      canPop: selectedIndex == calendarIndex,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          selectedIndex = calendarIndex;
          setState(() {});
        }
      },
      child: Scaffold(
        body: IndexedStack(index: selectedIndex, children: screens),
        bottomNavigationBar: NavigationBar(
          selectedIndex: selectedIndex,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysHide,
          onDestinationSelected: (value) {
            selectedIndex = value;
            setState(() {});
          },
          destinations: [
            NavigationDestination(
              icon: Icon(Icons.category_outlined),
              selectedIcon: Icon(Icons.category),
              label: "Inventory",
            ),
            NavigationDestination(
              icon: Icon(Icons.calendar_today_outlined),
              selectedIcon: Icon(Icons.calendar_today),
              label: "Calendar",
            ),
            NavigationDestination(
              icon: Icon(Icons.pie_chart_outline),
              selectedIcon: Icon(Icons.pie_chart),
              label: "Stats",
            ),
          ],
        ),
      ),
    );
  }
}
