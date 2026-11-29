import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import '../firebase_options.dart';
import '../styles/app_styles.dart';
import 'home_screen.dart';
import 'sign_in_screen.dart';

/// A13 - SplashScreen: starts Firebase, then opens the app if someone is
/// signed in, or the sign-in screen if not. Based on the class project.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  String status = "Starting app";
  bool failed = false;

  @override
  void initState() {
    super.initState();
    init();
  }

  Future<void> init() async {
    failed = false;
    status = "Connecting to the backend...";
    setState(() {});
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    } catch (e) {
      debugPrint(e.toString());
      if (!mounted) return;
      failed = true;
      status = "Couldn't connect";
      setState(() {});
      return;
    }
    if (!mounted) return;
    // Signed in from a previous launch: straight to the app.
    final Widget next = FirebaseAuth.instance.currentUser == null
        ? SignInScreen()
        : HomeScreen();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => next),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppStyles.primary,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.style, size: 128, color: AppStyles.background),
            AppStyles.smallSeparator,
            Text("Store Manager", style: AppStyles.mainTitle),
            Text(
              "1.0.0",
              style: TextStyle(color: AppStyles.background),
            ),
            AppStyles.bigSeparator,
            Text(status, style: TextStyle(color: Colors.white, fontSize: 16)),
            if (failed) ...[
              AppStyles.mediumSeparator,
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppStyles.background,
                  foregroundColor: AppStyles.primary,
                ),
                onPressed: init,
                child: Text("RETRY"),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
