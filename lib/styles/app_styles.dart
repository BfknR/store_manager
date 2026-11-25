import 'package:flutter/material.dart';

class AppStyles {
  static final Color primary = Colors.deepPurple;
  static final Color onPrimary = Colors.white;

  static final mainTitle = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: Colors.white,
  );
  static final sectionTitle = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.bold,
  );
  static final TextStyle cardTitle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.bold,
  );

  /// Event colour by type: Tournament purple, Release orange, Other grey.
  static Color eventColor(String type) {
    switch (type) {
      case "Tournament":
        return primary;
      case "Release":
        return Colors.orange.shade800;
      default:
        return Colors.blueGrey;
    }
  }

  /// Order status colour: Pending grey, Partial orange, Complete green.
  static Color orderStatusColor(String status) {
    switch (status) {
      case "Complete":
        return Colors.green.shade700;
      case "Partial":
        return Colors.orange.shade800;
      default:
        return Colors.blueGrey;
    }
  }

  /// Colours for chart series (one per category in the pie chart).
  static final List<Color> chartColors = [
    Colors.deepPurple,
    Colors.orange.shade700,
    Colors.teal,
    Colors.pink.shade400,
    Colors.blue,
    Colors.brown,
  ];

  static final Widget tinySeparator = SizedBox(height: 4, width: 4);
  static final Widget smallSeparator = SizedBox(height: 8, width: 8);
  static final Widget mediumSeparator = SizedBox(height: 16, width: 16);
  static final Widget bigSeparator = SizedBox(height: 24, width: 24);
}
