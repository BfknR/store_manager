import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import '../data/app_info.dart';
import '../data/catalog.dart';
import '../data/demo_reset.dart';
import '../data/events.dart';
import '../data/purchases.dart';
import '../data/sign_in_check.dart';
import '../data/store_session.dart';
import '../firebase_options.dart';
import '../styles/app_styles.dart';
import 'home_screen.dart';
import 'join_store_screen.dart';
import 'sign_in_screen.dart';

/// A13 - SplashScreen: starts Firebase, then, if someone is signed in,
/// finds their store (or asks for the store code), loads the store's
/// products, orders and events and opens the app; if not, opens the
/// sign-in screen. In the public demo store it first resets the data when
/// the last reset is a day old (design doc §6, Demo reset). Based on the class project. The sign-in screen comes
/// back here after signing in, so the loading happens in one place.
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
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
      }
    } catch (e) {
      debugPrint(e.toString());
      showFailure("Couldn't connect");
      return;
    }
    if (!mounted) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      open(SignInScreen());
      return;
    }
    status = "Finding your store...";
    setState(() {});
    // A saved sign-in can stop working (the guest account was deleted).
    // Firestore then can't connect and would wait forever, so check the
    // sign-in first: this refreshes the token only if it has expired.
    try {
      await user.getIdToken();
    } on FirebaseAuthException catch (e) {
      if (isRejectedSignIn(e.code)) {
        debugPrint("Saved sign-in rejected: ${e.code} ${e.message}");
        await FirebaseAuth.instance.signOut();
        open(SignInScreen(notice: "Your session has ended. Sign in again."));
        return;
      }
      // Offline: carry on, Firestore can still work from its cache.
    }
    if (!mounted) return;
    try {
      if (!await StoreSession.load()) {
        open(JoinStoreScreen());
        return;
      }
    } catch (e) {
      debugPrint("Store not found: $e");
      showFailure("Couldn't find your store");
      return;
    }
    if (!mounted) return;
    if (isDemoStore) {
      status = "Preparing the demo...";
      setState(() {});
      try {
        await resetDemoStoreIfDue();
      } catch (e) {
        // A failed reset mustn't keep visitors out: open the demo as it is.
        debugPrint("Demo not reset: $e");
      }
      if (!mounted) return;
    }
    status = "Loading the store's data...";
    setState(() {});
    try {
      await Future.wait([Catalog.load(), Purchases.load(), Events.load()]);
    } catch (e) {
      debugPrint("Store data not loaded: $e");
      showFailure("Couldn't load the store's data");
      return;
    }
    open(HomeScreen());
  }

  void showFailure(String message) {
    if (!mounted) return;
    failed = true;
    status = message;
    setState(() {});
  }

  void open(Widget screen) {
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => screen),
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
            Text(appVersion, style: TextStyle(color: AppStyles.background)),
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
