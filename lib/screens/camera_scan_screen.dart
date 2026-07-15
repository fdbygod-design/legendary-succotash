import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/theme/app_theme.dart';
import '../data/models/scanned_page.dart';
import '../providers/scan_providers.dart';
import '../services/scan_service.dart';
import '../widgets/scan_edge_overlay.dart';

class CameraScanScreen extends ConsumerStatefulWidget {
  const CameraScanScreen({super.key});

  @override
  ConsumerState<CameraScanScreen> createState() => _CameraScanScreenState();
}

class _CameraScanScreenState extends ConsumerState<CameraScanScreen> {
  EdgeDetectionState _edgeState = EdgeDetectionState.searching;
  double _progress = 0;
  Timer? _simulateTimer;

  @override
  void dispose() {
    _simulateTimer?.cancel();
    super.dispose();
  }

  Future<void> _triggerScan() async {
    if (ref.read(scanSessionProvider).isScanning) return;
    setState(() {
      _edgeState = EdgeDetectionState.locked;
      _progress = 0;
    });
    _simulateTimer?.cancel();
    var ticks = 0;
    _simulateTimer = Timer.periodic(const Duration(milliseconds: 60), (t) {
      ticks++;
      setState(() {
        _progress = (ticks / 16).clamp(0.0, 1.0);
        _edgeState = EdgeDetectionState.capturing;
      });
      if (_progress >= 1) {
        t.cancel();
      }
    });

    await ref.read(scanSessionProvider.notifier).startScan();

    _simulateTimer?.cancel();
    if (mounted) {
      setState(() {
        _edgeState = EdgeDetectionState.searching;
        _progress = 0;
      });
      final status = ref.read(scanSessionProvider).status;
      if (status == ScanStatus.permissionDenied) {
        _showPermissionDialog();
      }
    }
  }

  void _showPermissionDialog() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: CloakScanColors.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(4)),
        ),
        title: const Text(
          'Camera access denied',
          style: TextStyle(color: CloakScanColors.text),
        ),
        content: const Text(
          'CloakScan needs camera access to capture documents. '
          'Enable it in your device settings.',
          style: TextStyle(color: CloakScanColors.textMuted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text(
              'DISMISS',
              style: TextStyle(color: CloakScanColors.primary),
            ),
          ),
        ],
      ),
    );
  }

  void _goToReview() {
    final pages = ref.read(scanSessionProvider).pages;
    if (pages.isEmpty) return;
    ref.read(scanSessionProvider.notifier).clearSession();
    context.pushReplacement('/review', extra: pages);
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(scanSessionProvider);
    return Scaffold(
      backgroundColor: CloakScanColors.background,
      body: SafeArea(
        child: Stack(
          children: [
            _ViewfinderBackground(),
            Positioned.fill(
              child: ScanEdgeOverlay(
                state: _edgeState,
                progress: _progress,
              ),
            ),
            Positioned(
              top: 8,
              left: 0,
              right: 0,
              child: _TopBar(
                flashOn: session.flashOn,
                captureMode: session.captureMode,
                onToggleFlash: () => ref
                    .read(scanSessionProvider.notifier)
                    .toggleFlash(),
                onToggleMode: () => ref
                    .read(scanSessionProvider.notifier)
                    .toggleCaptureMode(),
                onClose: () => context.pop(),
              ),
            ),
            if (session.status == ScanStatus.permissionDenied &&
                session.pages.isEmpty)
              const Positioned.fill(
                child: _PermissionDeniedState(),
              ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: _BottomControls(
                pageCount: session.pages.length,
                isScanning: session.isScanning,
                pages: session.pages,
                onShutter: _triggerScan,
                onReview: _goToReview,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ViewfinderBackground extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            CloakScanColors.secondary,
            CloakScanColors.background,
          ],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.document_scanner,
              size: 64,
              color: CloakScanColors.primary.withValues(alpha: 0.3),
            ),
            const SizedBox(height: 16),
            Text(
              'Align document within the frame',
              style: CloakScanTheme.monoLabel.copyWith(
                color: CloakScanColors.textMuted,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Auto edge-detection active',
              style: TextStyle(
                color: CloakScanColors.primary.withValues(alpha: 0.7),
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.flashOn,
    required this.captureMode,
    required this.onToggleFlash,
    required this.onToggleMode,
    required this.onClose,
  });

  final bool flashOn;
  final CaptureMode captureMode;
  final VoidCallback onToggleFlash;
  final VoidCallback onToggleMode;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _CircleButton(
            icon: flashOn ? Icons.flash_on : Icons.flash_off,
            label: flashOn ? 'ON' : 'OFF',
            onTap: onToggleFlash,
          ),
          _CircleButton(
            icon: captureMode == CaptureMode.auto
                ? Icons.center_focus_strong
                : Icons.pan_tool,
            label: captureMode == CaptureMode.auto ? 'AUTO' : 'MANUAL',
            onTap: onToggleMode,
          ),
          _CircleButton(
            icon: Icons.close,
            label: 'EXIT',
            onTap: onClose,
          ),
        ],
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  const _CircleButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: CloakScanColors.background.withValues(alpha: 0.6),
          borderRadius: const BorderRadius.all(Radius.circular(4)),
          border: Border.all(
            color: CloakScanColors.primary.withValues(alpha: 0.3),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: CloakScanColors.primary, size: 20),
            const SizedBox(height: 2),
            Text(
              label,
              style: CloakScanTheme.monoLabel.copyWith(
                color: CloakScanColors.primary,
                fontSize: 9,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomControls extends StatelessWidget {
  const _BottomControls({
    required this.pageCount,
    required this.isScanning,
    required this.pages,
    required this.onShutter,
    required this.onReview,
  });

  final int pageCount;
  final bool isScanning;
  final List<ScannedPage> pages;
  final VoidCallback onShutter;
  final VoidCallback onReview;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            CloakScanColors.background.withValues(alpha: 0.95),
          ],
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (pageCount > 0)
            SizedBox(
              height: 64,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: pageCount,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  return Container(
                    width: 48,
                    decoration: BoxDecoration(
                      color: CloakScanColors.surface,
                      borderRadius:
                          const BorderRadius.all(Radius.circular(4)),
                      border: Border.all(
                        color: CloakScanColors.primary.withValues(alpha: 0.5),
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '${index + 1}',
                      style: CloakScanTheme.monoLabel
                          .copyWith(color: CloakScanColors.primary),
                    ),
                  );
                },
              ),
            ),
          if (pageCount > 0) const SizedBox(height: 12),
          Row(
            children: [
              const Spacer(),
              GestureDetector(
                onTap: isScanning ? null : onShutter,
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: CloakScanColors.background,
                    border: Border.all(
                      color: CloakScanColors.primary,
                      width: 4,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isScanning
                          ? CloakScanColors.primary.withValues(alpha: 0.4)
                          : CloakScanColors.primary,
                    ),
                    child: isScanning
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              color: CloakScanColors.background,
                              strokeWidth: 2,
                            ),
                          )
                        : Icon(
                            Icons.camera_alt,
                            color: CloakScanColors.background,
                            size: 28,
                          ),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 16),
                  child: pageCount > 0
                      ? _ActionButton(
                          label: 'REVIEW ($pageCount)',
                          onPressed: onReview,
                        )
                      : const SizedBox(height: 72),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: Material(
        color: CloakScanColors.primary,
        borderRadius: const BorderRadius.all(Radius.circular(4)),
        child: InkWell(
          onTap: onPressed,
          borderRadius: const BorderRadius.all(Radius.circular(4)),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontFamily: CloakScanTheme.monoFont,
                color: CloakScanColors.background,
                fontWeight: FontWeight.w700,
                letterSpacing: 1,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PermissionDeniedState extends StatelessWidget {
  const _PermissionDeniedState();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: CloakScanColors.background.withValues(alpha: 0.92),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.no_photography,
                size: 56,
                color: CloakScanColors.primary,
              ),
              const SizedBox(height: 16),
              Text(
                'Camera access required',
                style: TextStyle(
                  color: CloakScanColors.text,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'CloakScan processes every scan on-device. '
                'Grant camera access to continue.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: CloakScanColors.textMuted,
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
