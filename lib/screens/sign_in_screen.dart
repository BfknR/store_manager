import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../styles/app_styles.dart';
import 'splash_screen.dart';

/// A14 - SignInScreen: for now only "Continue as guest" (Firebase
/// anonymous sign-in). A guest account can later be linked to an email
/// and password, keeping the same user, so a proper login can be added
/// here without losing anything.
class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key, this.notice});

  /// Shown in a SnackBar on opening, e.g. why the user was signed out.
  final String? notice;

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  bool signingIn = false;

  @override
  void initState() {
    super.initState();
    final notice = widget.notice;
    if (notice != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(notice)));
      });
    }
  }

  Future<void> continueAsGuest() async {
    signingIn = true;
    setState(() {});
    try {
      await FirebaseAuth.instance.signInAnonymously();
      if (!mounted) return;
      // The splash screen loads the store's data, then opens the app.
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => SplashScreen()),
      );
    } on FirebaseAuthException catch (e) {
      debugPrint("Guest sign-in failed: ${e.code} ${e.message}");
      if (!mounted) return;
      signingIn = false;
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            // Newer Firebase versions use the second code for the same thing.
            e.code == "operation-not-allowed" ||
                    e.code == "admin-restricted-operation"
                ? "Guest sign-in isn't enabled in Firebase yet"
                : "Couldn't sign in. Check the connection.",
          ),
          action: SnackBarAction(label: "RETRY", onPressed: continueAsGuest),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Spacer(),
              Icon(Icons.style, size: 96, color: AppStyles.primary),
              AppStyles.smallSeparator,
              Text("STORE MANAGER", style: AppStyles.screenTitle),
              Text(
                "Orders, deliveries and events for your store",
                textAlign: TextAlign.center,
                style: TextStyle(color: colors.onSurfaceVariant),
              ),
              Spacer(),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: signingIn ? null : continueAsGuest,
                  icon: signingIn
                      ? SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(Icons.person_outline),
                  label: Text("CONTINUE AS GUEST"),
                ),
              ),
              AppStyles.smallSeparator,
              Text(
                "Accounts with email and password are coming soon.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
