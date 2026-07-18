import 'package:folio_studio/core/services/revenue_cat_service.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

/// Thin domain wrapper over [RevenueCatService]. Surfaces entitlement state
/// and resolves the subscription / consumable packages from the current RC
/// offering so the paywall controller never touches the SDK directly.
class PurchaseRepository {
  PurchaseRepository(this._revenueCat);

  final RevenueCatService _revenueCat;

  Stream<bool> get entitlementStream => _revenueCat.entitlementStream;
  bool get hasUnlimitedLines => _revenueCat.hasUnlimitedLines;

  Future<Offerings> fetchOfferings() => _revenueCat.fetchOfferings();

  /// Resolves the monthly subscription package ($9.99/mo) from the current
  /// offering, falling back to the first available package.
  Package? findSubscriptionPackage(Offerings offerings) {
    final packages = offerings.current?.availablePackages ?? const <Package>[];
    if (packages.isEmpty) return null;
    return packages.firstWhere(
      (p) => p.storeProduct.productCategory == ProductCategory.subscription,
      orElse: () => packages.first,
    );
  }

  /// Resolves the consumable Lines top-up package ($2.99 / 100 Lines) from the
  /// current offering, falling back to the last available package.
  Package? findConsumablePackage(Offerings offerings) {
    final packages = offerings.current?.availablePackages ?? const <Package>[];
    if (packages.isEmpty) return null;
    return packages.firstWhere(
      (p) => p.storeProduct.productCategory == ProductCategory.nonSubscription,
      orElse: () => packages.last,
    );
  }

  /// Executes a package purchase. Entitlement is granted only inside the SDK's
  /// verified purchase-success branch (never in an error handler).
  Future<bool> purchase(Package package) =>
      _revenueCat.purchasePackage(package);

  Future<bool> restore() => _revenueCat.restorePurchases();

  Future<bool> refresh() => _revenueCat.refreshEntitlements();
}
