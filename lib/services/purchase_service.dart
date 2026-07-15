import 'package:flutter/foundation.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import '../core/config/revenuecat_config.dart';

/// Configures RevenueCat and derives the premium entitlement strictly
/// from a verified successful purchase/restore response. The entitlement
/// flag is never set to true from within an error handler.
class PurchaseService {
  bool? _isPremium;
  bool get isPremium => _isPremium ?? false;

  List<Package> packages = const [];
  Offerings? offerings;

  bool _bootstrapped = false;

  /// Performs post-configure setup: registers the customer-info listener,
  /// fetches offerings, and reads the current entitlement. Must be called
  /// after [Purchases.configure] has run (see main.dart).
  Future<void> bootstrap() async {
    if (_bootstrapped) return;
    _bootstrapped = true;
    Purchases.addCustomerInfoUpdateListener(_onCustomerInfo);
    await fetchOfferings();
    await refreshEntitlement();
  }

  void _onCustomerInfo(CustomerInfo info) {
    final wasPremium = isPremium;
    _isPremium = info.entitlements.active
        .containsKey(RevenueCatConfig.premiumEntitlementId);
    if (wasPremium != isPremium) {
      debugPrint('CloakScan: premium entitlement is now $isPremium.');
    }
  }

  Future<void> fetchOfferings() async {
    try {
      offerings = await Purchases.getOfferings();
      packages = offerings?.current?.availablePackages ?? const [];
    } catch (_) {
      packages = const [];
    }
  }

  /// Reads the current entitlement from RevenueCat without purchasing.
  Future<void> refreshEntitlement() async {
    try {
      final customerInfo = await Purchases.getCustomerInfo();
      _isPremium = customerInfo.entitlements.active
          .containsKey(RevenueCatConfig.premiumEntitlementId);
    } catch (_) {
      // Entitlement unchanged on error — never grant on failure.
    }
  }

  /// Initiates a purchase for [package]. Sets [isPremium] to true only
  /// when the returned CustomerInfo confirms the premium entitlement is
  /// active, never inside an error handler.
  Future<bool> purchasePackage(Package package) async {
    try {
      final result =
          await Purchases.purchase(PurchaseParams.package(package));
      final customerInfo = result.customerInfo;
      if (customerInfo.entitlements.active
          .containsKey(RevenueCatConfig.premiumEntitlementId)) {
        _isPremium = true;
        return true;
      }
      _isPremium = false;
      return false;
    } catch (_) {
      return false;
    }
  }

  /// Restores prior purchases. Sets [isPremium] to true only when the
  /// restored CustomerInfo confirms the active entitlement.
  Future<bool> restorePurchases() async {
    try {
      final customerInfo = await Purchases.restorePurchases();
      if (customerInfo.entitlements.active
          .containsKey(RevenueCatConfig.premiumEntitlementId)) {
        _isPremium = true;
        return true;
      }
      _isPremium = false;
      return false;
    } catch (_) {
      return false;
    }
  }

  Package? get annualPackage {
    for (final p in packages) {
      if (p.packageType == PackageType.annual) return p;
    }
    return packages.isEmpty ? null : packages.first;
  }
}
