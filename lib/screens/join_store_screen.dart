import 'package:flutter/material.dart';

import '../data/store_session.dart';
import '../styles/app_styles.dart';
import 'splash_screen.dart';

/// A15 - JoinStoreScreen: asks once for the store code. The code links
/// the signed-in user to their store, and only members can see a store's
/// data. Shown after signing in while the user hasn't joined a store.
class JoinStoreScreen extends StatefulWidget {
  const JoinStoreScreen({super.key});

  @override
  State<JoinStoreScreen> createState() => _JoinStoreScreenState();
}

class _JoinStoreScreenState extends State<JoinStoreScreen> {
  final codeController = TextEditingController();
  bool joining = false;
  String? errorText;

  @override
  void dispose() {
    codeController.dispose();
    super.dispose();
  }

  Future<void> join() async {
    if (codeController.text.trim().isEmpty) {
      errorText = "Enter the store code";
      setState(() {});
      return;
    }
    joining = true;
    errorText = null;
    setState(() {});
    try {
      final joined = await StoreSession.join(codeController.text);
      if (!mounted) return;
      if (!joined) {
        joining = false;
        errorText = "Wrong code. Check it with the store's owner.";
        setState(() {});
        return;
      }
    } catch (e) {
      debugPrint("Couldn't join the store: $e");
      if (!mounted) return;
      joining = false;
      errorText = "Couldn't join. Check the connection and try again.";
      setState(() {});
      return;
    }
    // The splash screen loads the store's data, then opens the app.
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => SplashScreen()),
    );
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
              Icon(Icons.storefront, size: 96, color: AppStyles.primary),
              AppStyles.smallSeparator,
              Text("JOIN YOUR STORE", style: AppStyles.screenTitle),
              Text(
                "Enter the code your store gave you. You only need to do "
                "this once on this device.",
                textAlign: TextAlign.center,
                style: TextStyle(color: colors.onSurfaceVariant),
              ),
              AppStyles.bigSeparator,
              TextField(
                controller: codeController,
                autocorrect: false,
                textCapitalization: TextCapitalization.characters,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => joining ? null : join(),
                decoration: InputDecoration(
                  labelText: "Store code",
                  hintText: "e.g. ABCD-1234",
                  errorText: errorText,
                  border: OutlineInputBorder(),
                ),
              ),
              Spacer(),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: joining ? null : join,
                  child: joining
                      ? SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text("JOIN STORE"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
