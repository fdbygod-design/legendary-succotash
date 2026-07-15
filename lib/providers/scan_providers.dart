import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/scanned_page.dart';
import '../services/scan_service.dart';

final scanServiceProvider = Provider<ScanService>((ref) => ScanService());

enum CaptureMode { auto, manual }

class ScanSessionState {
  const ScanSessionState({
    this.status = ScanStatus.success,
    this.pages = const [],
    this.flashOn = false,
    this.captureMode = CaptureMode.auto,
    this.isScanning = false,
    this.message,
  });

  final ScanStatus status;
  final List<ScannedPage> pages;
  final bool flashOn;
  final CaptureMode captureMode;
  final bool isScanning;
  final String? message;

  ScanSessionState copyWith({
    ScanStatus? status,
    List<ScannedPage>? pages,
    bool? flashOn,
    CaptureMode? captureMode,
    bool? isScanning,
    String? message,
  }) {
    return ScanSessionState(
      status: status ?? this.status,
      pages: pages ?? this.pages,
      flashOn: flashOn ?? this.flashOn,
      captureMode: captureMode ?? this.captureMode,
      isScanning: isScanning ?? this.isScanning,
      message: message,
    );
  }
}

class ScanSessionNotifier extends Notifier<ScanSessionState> {
  @override
  ScanSessionState build() => const ScanSessionState();

  Future<void> startScan() async {
    state = state.copyWith(isScanning: true, message: null);
    final service = ref.read(scanServiceProvider);
    final session = await service.startScan();
    if (session.isSuccess) {
      final combined = [...state.pages, ...session.pages];
      state = ScanSessionState(
        status: ScanStatus.success,
        pages: combined,
        flashOn: state.flashOn,
        captureMode: state.captureMode,
        isScanning: false,
      );
    } else {
      state = state.copyWith(
        status: session.status,
        isScanning: false,
        message: session.message,
      );
    }
  }

  void toggleFlash() =>
      state = state.copyWith(flashOn: !state.flashOn);

  void toggleCaptureMode() {
    final next = state.captureMode == CaptureMode.auto
        ? CaptureMode.manual
        : CaptureMode.auto;
    state = state.copyWith(captureMode: next);
  }

  void removePageAt(int index) {
    final pages = [...state.pages];
    if (index >= 0 && index < pages.length) {
      pages.removeAt(index);
      state = state.copyWith(pages: pages);
    }
  }

  void clearSession() => state = const ScanSessionState();

  void acknowledgeError() =>
      state = state.copyWith(message: null, status: ScanStatus.success);
}

final scanSessionProvider =
    NotifierProvider<ScanSessionNotifier, ScanSessionState>(
        ScanSessionNotifier.new);
