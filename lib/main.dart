import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import 'app_router.dart';
import 'core/config/revenuecat_config.dart';
import 'core/theme/app_theme.dart';
import 'data/local/app_database.dart';
import 'providers/database_provider.dart';
import 'providers/purchase_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  AppDatabase? database;
  if (!kIsWeb) {
    database = AppDatabase();
  }

  final container = ProviderContainer(
    overrides: [
      if (database != null) appDatabaseProvider.overrideWithValue(database),
    ],
  );

  if (RevenueCatConfig.isConfigured) {
    await Purchases.configure(
      PurchasesConfiguration(RevenueCatConfig.currentApiKey),
    );
    await container.read(purchaseServiceProvider).bootstrap();
  } else {
    debugPrint(
      'CloakScan: RevenueCat is not configured — placeholder SDK keys present. '
      'Subscriptions/paywall will be unavailable until real keys are set in '
      'lib/core/config/revenuecat_config.dart.',
    );
  }

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const CloakScanApp(),
    ),
  );
}

class CloakScanApp extends StatelessWidget {
  const CloakScanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'CloakScan',
      debugShowCheckedModeBanner: false,
      theme: CloakScanTheme.dark,
      routerConfig: buildAppRouter(),
    );
  }
}
