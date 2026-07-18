import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:folio_studio/core/providers.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

class StorePaywallState {
  const StorePaywallState({
    this.offerings,
    this.isLoading = true,
    this.isPurchasing = false,
    this.entitled = false,
    this.billingStatus,
    this.error,
  });

  final Offerings? offerings;
  final bool isLoading;
  final bool isPurchasing;
  final bool entitled;
  final String? billingStatus;
  final String? error;

  StorePaywallState copyWith({
    Offerings? offerings,
    bool? isLoading,
    bool? isPurchasing,
    bool? entitled,
    String? billingStatus,
    String? error,
    bool clearError = false,
  }) {
    return StorePaywallState(
      offerings: offerings ?? this.offerings,
      isLoading: isLoading ?? this.isLoading,
      isPurchasing: isPurchasing ?? this.isPurchasing,
      entitled: entitled ?? this.entitled,
      billingStatus: billingStatus ?? this.billingStatus,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class StorePaywallController extends Notifier<StorePaywallState> {
  @override
  StorePaywallState build() {
    _loadOfferings();
    return const StorePaywallState();
  }

  Future<void> _loadOfferings() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final repo = ref.read(purchaseRepositoryProvider);
      final offerings = await repo.fetchOfferings();
      final entitled = repo.hasUnlimitedLines;
      state = state.copyWith(
        isLoading: false,
        offerings: offerings,
        entitled: entitled,
        billingStatus: entitled ? 'Unlimited Lines active' : 'Free tier',
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Could not load purchase options: $e',
      );
    }
  }

  /// Executes a package purchase. Entitlement is granted ONLY from the verified
  /// purchase-success branch — never inside an error handler. Returns true when
  /// the purchase yielded an active entitlement.
  Future<bool> purchase(Package package) async {
    if (state.isPurchasing) return false;
    state = state.copyWith(isPurchasing: true, clearError: true);
    try {
      final repo = ref.read(purchaseRepositoryProvider);
      final granted = await repo.purchase(package);
      state = state.copyWith(
        isPurchasing: false,
        entitled: granted,
        billingStatus: granted
            ? 'Unlimited Lines active'
            : 'Purchase recorded — no active entitlement found',
      );
      if (granted) {
        await ref
            .read(analyticsServiceProvider)
            .trackEvent('purchase_subscription');
      }
      return granted;
    } on PlatformException catch (e) {
      // A user-initiated cancel is expected, not an error to alarm about.
      final cancelled = e.code == 'purchaseCancelledError' ||
          (e.message?.toLowerCase().contains('cancel') ?? false);
      state = state.copyWith(
        isPurchasing: false,
        error: cancelled ? null : 'Purchase failed: ${e.message ?? e.code}',
        billingStatus: cancelled ? 'Purchase cancelled' : 'Billing error',
      );
      return false;
    } catch (e) {
      state = state.copyWith(
        isPurchasing: false,
        error: 'Purchase failed: $e',
        billingStatus: 'Purchase failed',
      );
      return false;
    }
  }

  Future<bool> restore() async {
    state = state.copyWith(isPurchasing: true, clearError: true);
    try {
      final repo = ref.read(purchaseRepositoryProvider);
      final granted = await repo.restore();
      state = state.copyWith(
        isPurchasing: false,
        entitled: granted,
        billingStatus: granted
            ? 'Subscription restored'
            : 'No prior purchases found to restore',
      );
      return granted;
    } catch (e) {
      state = state.copyWith(
        isPurchasing: false,
        error: 'Restore failed: $e',
      );
      return false;
    }
  }
}

final storePaywallControllerProvider =
    NotifierProvider<StorePaywallController, StorePaywallState>(
  StorePaywallController.new,
);
