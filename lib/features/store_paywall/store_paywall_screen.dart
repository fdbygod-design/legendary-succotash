import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:folio_studio/app/theme.dart';
import 'package:folio_studio/core/providers.dart';
import 'package:folio_studio/features/store_paywall/store_paywall_controller.dart';
import 'package:go_router/go_router.dart';

class StorePaywallScreen extends ConsumerWidget {
  const StorePaywallScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(storePaywallControllerProvider);
    final notifier = ref.read(storePaywallControllerProvider.notifier);
    final repo = ref.read(purchaseRepositoryProvider);

    ref.listen<StorePaywallState>(storePaywallControllerProvider, (prev, next) {
      if (next.error != null && next.error != prev?.error) {
        showDialog<void>(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text('Purchase issue'),
            content: Text(next.error!),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    });

    final offerings = state.offerings;
    final subPackage = offerings == null ? null : repo.findSubscriptionPackage(offerings);
    final consumablePackage = offerings == null ? null : repo.findConsumablePackage(offerings);

    return Scaffold(
      appBar: AppBar(title: const Text('Folio Studio Pro')),
      body: SafeArea(
        child: state.isLoading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const _ValueChecklist(),
                    const SizedBox(height: 28),
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: _PurchaseCard(
                              title: 'Unlimited',
                              priceLabel: subPackage?.storeProduct.priceString ?? '\$9.99/mo',
                              description: subPackage?.storeProduct.description ??
                                  'Unlimited chat, high-fidelity logic, and PDF exports.',
                              highlight: true,
                              loading: state.isPurchasing,
                              enabled: subPackage != null,
                              cta: 'SUBSCRIBE',
                              onTap: subPackage == null
                                  ? null
                                  : () => notifier.purchase(subPackage),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _PurchaseCard(
                              title: 'Line Pack',
                              priceLabel: consumablePackage?.storeProduct.priceString ?? '\$2.99',
                              description: consumablePackage?.storeProduct.description ??
                                  '100 extra Lines to finish your scene.',
                              highlight: false,
                              loading: state.isPurchasing,
                              enabled: consumablePackage != null,
                              cta: 'BUY',
                              onTap: consumablePackage == null
                                  ? null
                                  : () => notifier.purchase(consumablePackage),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (subPackage == null && consumablePackage == null) ...[
                      const SizedBox(height: 16),
                      Text(
                        'Store options will appear here once RevenueCat products are configured.',
                        textAlign: TextAlign.center,
                        style: AppTheme.screenplayAction(),
                      ),
                    ],
                    const SizedBox(height: 24),
                    if (state.billingStatus != null)
                      _BillingIndicator(status: state.billingStatus!),
                    const SizedBox(height: 20),
                    OutlinedButton(
                      onPressed: state.isPurchasing ? null : notifier.restore,
                      child: const Text('RESTORE PURCHASES'),
                    ),
                    const SizedBox(height: 24),
                    TextButton(
                      onPressed: () => context.go('/'),
                      child: const Text('Maybe later'),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

class _ValueChecklist extends StatelessWidget {
  const _ValueChecklist();

  static const _items = [
    'Unlimited chat messages',
    'High-fidelity narrative logic',
    'Unlimited PDF script exports',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        border: Border.all(color: AppTheme.text, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'WHAT YOU UNLOCK',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.4,
              color: AppTheme.secondary,
            ),
          ),
          const SizedBox(height: 12),
          for (final item in _items)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  const Icon(Icons.check, size: 18, color: AppTheme.accent),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      item,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.text,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _PurchaseCard extends StatelessWidget {
  const _PurchaseCard({
    required this.title,
    required this.priceLabel,
    required this.description,
    required this.highlight,
    required this.loading,
    required this.enabled,
    required this.cta,
    required this.onTap,
  });

  final String title;
  final String priceLabel;
  final String description;
  final bool highlight;
  final bool loading;
  final bool enabled;
  final String cta;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: highlight ? AppTheme.text : AppTheme.background,
        border: Border.all(color: AppTheme.text, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: highlight ? AppTheme.background : AppTheme.text,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            priceLabel,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: highlight ? AppTheme.background : AppTheme.text,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            description,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              height: 1.4,
              color: highlight ? AppTheme.background : AppTheme.secondary,
            ),
          ),
          const Spacer(),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: highlight ? AppTheme.background : AppTheme.accent,
                foregroundColor: highlight ? AppTheme.text : AppTheme.background,
                minimumSize: const Size.fromHeight(44),
              ),
              onPressed: enabled && !loading ? onTap : null,
              child: loading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(cta),
            ),
          ),
        ],
      ),
    );
  }
}

class _BillingIndicator extends StatelessWidget {
  const _BillingIndicator({required this.status});
  final String status;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        border: Border.all(color: AppTheme.divider, width: 1),
      ),
      child: Row(
        children: [
          const Icon(Icons.receipt_long_outlined, size: 18, color: AppTheme.secondary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              status,
              style: const TextStyle(fontSize: 13, color: AppTheme.secondary),
            ),
          ),
        ],
      ),
    );
  }
}
