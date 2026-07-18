import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

/// Wraps the RevenueCat SDK for the $9.99/mo subscription and $2.99 consumable
/// Line top-ups. The unlimited-Lines entitlement is derived strictly from a
/// verified purchase/restore result — never granted speculatively or from an
/// error path.
class RevenueCatService {
  RevenueCatService();

  final _entitlementController = StreamController<bool>.broadcast();

  /// Emits the latest entitlement state. The public API key is injected via
  /// --dart-define at build time (REVENUECAT_API_KEY) per the architect's notes.
  Stream<bool> get entitlementStream => _entitlementController.stream;

  bool _hasUnlimitedLines = false;
  bool get hasUnlimitedLines {
    return _hasUnlimitedLines;
  }
  set hasUnlimitedLines(bool value) {
    _hasUnlimitedLines = value;
  }

  /// Fetches the current RC offerings (subscription + consumable packages).
  Future<Offerings> fetchOfferings() => Purchases.getOfferings();

  /// Executes a package purchase. The unlimited-Lines flag is set ONLY from the
  /// verified purchase result's active entitlements — never in a catch arm.
  Future<bool> purchasePackage(Package pkg) async {
    // ignore: deprecated_member_use
    final result = await Purchases.purchasePackage(pkg);
    if (result.customerInfo.entitlements.active.isNotEmpty) {
      hasUnlimitedLines = true;
    }
    final entitled = result.customerInfo.entitlements.active.isNotEmpty;
    _hasUnlimitedLines = entitled;
    _entitlementController.add(entitled);
    return entitled;
  }

  /// Restores prior purchases; grants entitlement only if an active entitlement
  /// is present on the restored customer info.
  Future<bool> restorePurchases() async {
    final customerInfo = await Purchases.restorePurchases();
    final entitled = customerInfo.entitlements.active.isNotEmpty;
    _hasUnlimitedLines = entitled;
    _entitlementController.add(entitled);
    return entitled;
  }

  /// Re-reads entitlement state without a purchase (e.g. on app launch).
  Future<bool> refreshEntitlements() async {
    final customerInfo = await Purchases.getCustomerInfo();
    final entitled = customerInfo.entitlements.active.isNotEmpty;
    _hasUnlimitedLines = entitled;
    _entitlementController.add(entitled);
    return entitled;
  }

  void dispose() {
    _entitlementController.close();
  }

  /// Warns (does not throw) when the SDK was configured without a public API
  /// key; the paywall simply reports no offerings until one is supplied.
  static String get configuredApiKey =>
      const String.fromEnvironment('REVENUECAT_API_KEY');

  static bool get isConfigured => configuredApiKey.isNotEmpty;

  static void warnIfUnconfigured() {
    if (!isConfigured) {
      debugPrint(
        '═══════════════════════════════════════════════════════════════\n'
        'FOLIO STUDIO — RevenueCat API key not set.\n'
        'Pass REVENUECAT_API_KEY via --dart-define at build time. Purchases\n'
        'and offerings will be unavailable until then.\n'
        '═══════════════════════════════════════════════════════════════',
      );
    }
  }
}
