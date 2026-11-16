import 'package:flutter/material.dart';

/// A01 - CalendarScreen. Empty for now.
class CalendarScreen extends StatelessWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Calendar")),
      body: Center(child: Text("Calendar screen")),
    );
  }
}
