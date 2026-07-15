import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/theme/app_theme.dart';
import '../providers/purchase_providers.dart';

class PaywallScreen extends ConsumerStatefulWidget {
  const PaywallScreen({super.key});

  @override
  ConsumerState<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends ConsumerState<PaywallScreen> {
  bool _purchasing = false;
  bool _restoring = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(isPremiumProvider.notifier).refresh();
    });
  }

  Future<void> _subscribe() async {
    final package = ref.read(premiumPackageProvider);
    if (package == null) {
      setState(() => _error = 'No purchase options available right now.');
      return;
    }
    setState(() {
      _purchasing = true;
      _error = null;
    });
    final ok = await ref.read(isPremiumProvider.notifier).purchase(package);
    if (!mounted) return;
    setState(() => _purchasing = false);
    final isPremium = ref.read(isPremiumProvider);
    if (isPremium && ok) {
      context.pop();
    } else if (!ok) {
      setState(() => _error = 'Purchase incomplete. Try again or restore.');
    }
  }

  Future<void> _restore() async {
    setState(() {
      _restoring = true;
      _error = null;
    });
    final ok = await ref.read(isPremiumProvider.notifier).restore();
    if (!mounted) return;
    setState(() => _restoring = false);
    final isPremium = ref.read(isPremiumProvider);
    if (isPremium && ok) {
      context.pop();
    } else if (!ok) {
      setState(() => _error = 'No active subscription found to restore.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isPremium = ref.watch(isPremiumProvider);
    // If already entitled, surface that state rather than re-charging.
    if (isPremium) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.pop();
      });
    }
    final package = ref.watch(premiumPackageProvider);
    final price = package?.storeProduct.priceString ?? '\$9.99';

    return Scaffold(
      backgroundColor: CloakScanColors.background,
      body: SafeArea(
        child: Stack(
          children: [
            ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    icon: const Icon(Icons.close, color: CloakScanColors.textMuted),
                    onPressed: () => context.pop(),
                  ),
                ),
                const SizedBox(height: 8),
                Icon(
                  Icons.shield_outlined,
                  size: 56,
                  color: CloakScanColors.primary,
                ),
                const SizedBox(height: 16),
                Text(
                  'CloakScan Pro',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: CloakScanColors.text,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    fontFamily: CloakScanTheme.monoFont,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Local-first scanning. Zero cloud leaks.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: CloakScanColors.textMuted,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 28),
                const _ValueRow(
                  icon: Icons.all_inclusive,
                  title: 'Unlimited scans',
                  subtitle: 'No cap on captures or pages.',
                ),
                const _ValueRow(
                  icon: Icons.compress,
                  title: 'Ultra-compressed exports',
                  subtitle: 'Crisp, watermark-free PDFs.',
                ),
                const _ValueRow(
                  icon: Icons.text_fields,
                  title: 'Batch on-device OCR',
                  subtitle: 'Searchable text for every page.',
                ),
                const SizedBox(height: 28),
                _PricingCard(price: price),
                const SizedBox(height: 20),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: CloakScanColors.primary,
                        fontSize: 13,
                      ),
                    ),
                  ),
                _SubscribeButton(
                  label: _purchasing ? 'PROCESSING…' : 'START 3-DAY FREE TRIAL',
                  loading: _purchasing,
                  onPressed: _purchasing || _restoring ? null : _subscribe,
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: _purchasing || _restoring ? null : _restore,
                  child: _restoring
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            color: CloakScanColors.textMuted,
                            strokeWidth: 2,
                          ),
                        )
                      : Text(
                          'Restore Purchases',
                          style: TextStyle(
                            color: CloakScanColors.textMuted,
                            fontSize: 13,
                          ),
                        ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _LegalLink(
                      label: 'Terms',
                      onTap: () {},
                    ),
                    Text(
                      '  •  ',
                      style: TextStyle(color: CloakScanColors.textMuted),
                    ),
                    _LegalLink(
                      label: 'Privacy',
                      onTap: () {},
                    ),
                  ],
                ),
              ],
            ),
            if (_purchasing || _restoring)
              Positioned.fill(
                child: Container(
                  color: CloakScanColors.background.withValues(alpha: 0.4),
                  alignment: Alignment.center,
                  child: const SizedBox(
                    width: 28,
                    height: 28,
                    child: CircularProgressIndicator(
                      color: CloakScanColors.primary,
                      strokeWidth: 2.5,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ValueRow extends StatelessWidget {
  const _ValueRow({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: CloakScanColors.primary.withValues(alpha: 0.12),
              borderRadius: const BorderRadius.all(Radius.circular(4)),
              border: Border.all(
                color: CloakScanColors.primary.withValues(alpha: 0.4),
              ),
            ),
            child: Icon(icon, color: CloakScanColors.primary, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: CloakScanColors.text,
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: CloakScanColors.textMuted,
                    fontSize: 12,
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

class _PricingCard extends StatelessWidget {
  const _PricingCard({required this.price});

  final String price;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: CloakScanColors.surface,
        borderRadius: const BorderRadius.all(Radius.circular(4)),
        border: Border.all(
          color: CloakScanColors.primary,
          width: 1.5,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            price,
            style: TextStyle(
              color: CloakScanColors.primary,
              fontSize: 36,
              fontWeight: FontWeight.w800,
              fontFamily: CloakScanTheme.monoFont,
            ),
          ),
          const Text(
            '/year',
            style: TextStyle(
              color: CloakScanColors.textMuted,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }
}

class _SubscribeButton extends StatelessWidget {
  const _SubscribeButton({
    required this.label,
    required this.loading,
    required this.onPressed,
  });

  final String label;
  final bool loading;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: Material(
        color: CloakScanColors.primary,
        borderRadius: const BorderRadius.all(Radius.circular(4)),
        child: InkWell(
          onTap: onPressed,
          borderRadius: const BorderRadius.all(Radius.circular(4)),
          child: Center(
            child: loading
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      color: CloakScanColors.background,
                      strokeWidth: 2.5,
                    ),
                  )
                : Text(
                    label,
                    style: TextStyle(
                      color: CloakScanColors.background,
                      fontFamily: CloakScanTheme.monoFont,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1,
                      fontSize: 15,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

class _LegalLink extends StatelessWidget {
  const _LegalLink({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Text(
        label,
        style: TextStyle(
          color: CloakScanColors.textMuted,
          fontSize: 13,
          decoration: TextDecoration.underline,
        ),
      ),
    );
  }
}
