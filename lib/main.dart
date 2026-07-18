import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:folio_studio/app/router.dart';
import 'package:folio_studio/app/theme.dart';
import 'package:folio_studio/core/services/notification_service.dart';
import 'package:folio_studio/firebase_options.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase and establish the anonymous session that scopes every
  // Firestore path and quota record to a stable uid. Failures are logged, not
  // rethrown, so the app still launches and surfaces per-screen error states.
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    await FirebaseAuth.instance.signInAnonymously();
  } catch (e) {
    debugPrint('Folio Studio bootstrap (Firebase/auth) failed: $e');
  }

  // RevenueCat manages the $9.99/mo subscription and $2.99 consumable top-ups.
  // The public SDK key is injected via --dart-define at build time, never
  // hard-coded; configuration only runs when a key is present.
  const rcApiKey = String.fromEnvironment('REVENUECAT_API_KEY');
  if (rcApiKey.isNotEmpty) {
    await Purchases.configure(PurchasesConfiguration(rcApiKey));
  } else {
    debugPrint(
      'REVENUECAT_API_KEY not set; purchases disabled until configured.',
    );
  }

  // Day-7 re-engagement push notifications.
  await NotificationService.instance.initNotifications();

  runApp(const ProviderScope(child: FolioStudioApp()));
}

class FolioStudioApp extends StatelessWidget {
  const FolioStudioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Folio Studio',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      routerConfig: appRouter,
    );
  }
}
