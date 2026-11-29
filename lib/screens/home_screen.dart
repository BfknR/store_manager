import 'package:flutter/material.dart';

import 'calendar_screen.dart';
import 'orders_screen.dart';
import 'settings_screen.dart';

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
    final screens = [OrdersScreen(), CalendarScreen(), SettingsScreen()];
    return PopScope(
      // Back from Orders or Settings returns to Calendar before leaving the app.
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
              icon: Icon(Icons.receipt_long_outlined),
              selectedIcon: Icon(Icons.receipt_long),
              label: "Orders",
            ),
            NavigationDestination(
              icon: Icon(Icons.calendar_today_outlined),
              selectedIcon: Icon(Icons.calendar_today),
              label: "Calendar",
            ),
            NavigationDestination(
              icon: Icon(Icons.settings_outlined),
              selectedIcon: Icon(Icons.settings),
              label: "Settings",
            ),
          ],
        ),
      ),
    );
  }
}
