import 'package:flutter/material.dart';

class AppStyles {
  // Colours of the store's website (elencuentro.infrecuentes.es).

  /// Navy of the website header and blue cards.
  static const Color primary = Color(0xFF1C406D);
  static const Color onPrimary = Colors.white;

  /// Red of the website buttons and red cards.
  static const Color accent = Color(0xFFCA0013);

  /// Cream page background.
  static const Color background = Color(0xFFF4E9C9);

  /// Lighter cream for cards and sheets.
  static const Color card = Color(0xFFFFF9E9);

  /// Other website accents, used for events and charts.
  static const Color orange = Color(0xFFEA8724);
  static const Color teal = Color(0xFF3F707C);
  static const Color lightBlue = Color(0xFF62C4F8);
  static const Color yellow = Color(0xFFC99A00);

  /// App theme built from the website colours.
  static ThemeData get theme {
    final scheme = ColorScheme.fromSeed(
      seedColor: primary,
      primary: primary,
      onPrimary: onPrimary,
      secondary: accent,
      onSecondary: Colors.white,
      surface: background,
      surfaceContainerLowest: Colors.white,
      surfaceContainerLow: card,
      surfaceContainer: card,
      surfaceContainerHigh: card,
      surfaceContainerHighest: Color(0xFFEADDB8),
      // Tinted buttons and selections: darker cream with navy, instead of
      // the light blue Material would make from the seed.
      primaryContainer: Color(0xFFEADDB8),
      onPrimaryContainer: primary,
      secondaryContainer: Color(0xFFEADDB8),
      onSecondaryContainer: primary,
    );
    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      appBarTheme: AppBarTheme(
        backgroundColor: primary,
        foregroundColor: onPrimary,
      ),
      cardTheme: CardThemeData(color: card),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          selectedBackgroundColor: primary,
          selectedForegroundColor: onPrimary,
          foregroundColor: primary,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: accent,
        foregroundColor: Colors.white,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: primary,
        indicatorColor: accent,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? Colors.white
                : Colors.white70,
          ),
        ),
      ),
    );
  }

  /// Big title of the main screens ("INVENTORY", "STATS", month name).
  static const TextStyle screenTitle = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.bold,
    letterSpacing: 1,
    color: primary,
  );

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

  /// Event colour by type: Tournament navy, Release orange, Other teal.
  static Color eventColor(String type) {
    switch (type) {
      case "Tournament":
        return primary;
      case "Release":
        return orange;
      default:
        return teal;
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
    primary,
    accent,
    orange,
    teal,
    lightBlue,
    yellow,
  ];

  static final Widget tinySeparator = SizedBox(height: 4, width: 4);
  static final Widget smallSeparator = SizedBox(height: 8, width: 8);
  static final Widget mediumSeparator = SizedBox(height: 16, width: 16);
  static final Widget bigSeparator = SizedBox(height: 24, width: 24);
}
