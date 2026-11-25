import 'package:flutter/material.dart';
import 'package:store_manager/screens/home_screen.dart';

import 'styles/app_styles.dart';

void main() {
  runApp(const StoreManagerApp());
}

class StoreManagerApp extends StatelessWidget {
  const StoreManagerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Store Manager',
      debugShowCheckedModeBanner: false,
      theme: AppStyles.theme,
      home: HomeScreen(),
    );
  }
}
