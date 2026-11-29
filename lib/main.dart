import 'package:flutter/material.dart';

import 'screens/splash_screen.dart';
import 'styles/app_styles.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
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
      // Firebase starts in the splash screen, which then opens the app or
      // the sign-in screen.
      home: SplashScreen(),
    );
  }
}
