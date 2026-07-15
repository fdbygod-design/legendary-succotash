import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import '../services/purchase_service.dart';

final purchaseServiceProvider =
    Provider<PurchaseService>((ref) => PurchaseService());

/// Premium entitlement state. Mirrors [PurchaseService.isPremium] and is
/// only flipped to true after a verified successful purchase/restore.
class IsPremiumNotifier extends Notifier<bool> {
  @override
  bool build() => ref.read(purchaseServiceProvider).isPremium;

  Future<void> refresh() async {
    final service = ref.read(purchaseServiceProvider);
    await service.refreshEntitlement();
    state = service.isPremium;
  }

  Future<bool> purchase(Package package) async {
    final service = ref.read(purchaseServiceProvider);
    final ok = await service.purchasePackage(package);
    state = service.isPremium;
    return ok;
  }

  Future<bool> restore() async {
    final service = ref.read(purchaseServiceProvider);
    final ok = await service.restorePurchases();
    state = service.isPremium;
    return ok;
  }
}

final isPremiumProvider =
    NotifierProvider<IsPremiumNotifier, bool>(IsPremiumNotifier.new);

/// Available RevenueCat packages for the paywall.
final offeringsProvider =
    FutureProvider.autoDispose<List<Package>>((ref) async {
  final service = ref.read(purchaseServiceProvider);
  if (service.packages.isEmpty) {
    await service.fetchOfferings();
  }
  return service.packages;
});

/// Convenience selector for the annual (premium) package to surface the
/// $9.99/year + 3-day-trial pricing card.
final premiumPackageProvider = Provider<Package?>((ref) {
  final packages = ref.watch(offeringsProvider).value ?? const [];
  if (packages.isEmpty) return null;
  for (final p in packages) {
    if (p.packageType == PackageType.annual) return p;
  }
  return packages.first;
});

/// Number of free-tier exports used before the paywall triggers. Generous
/// free tier per the PRD: unlimited basic scans, but PDF export is capped to
/// encourage the low-cost annual upgrade.
const int freeExportLimit = 3;

class FreeExportCountNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void increment() => state++;

  void reset() => state = 0;
}

final freeExportCountProvider =
    NotifierProvider<FreeExportCountNotifier, int>(FreeExportCountNotifier.new);
