import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:store_manager/screens/home_screen.dart';

import 'firebase_options.dart';
import 'styles/app_styles.dart';

Future<void> main() async {
  // Firebase needs the Flutter engine ready before it starts.
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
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
