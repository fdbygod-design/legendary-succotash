import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb, defaultTargetPlatform, TargetPlatform;

/// RevenueCat public SDK keys per platform.
///
/// These are PLACEHOLDER values pending real project keys from the
/// RevenueCat dashboard. Replace both constants with the live public
/// SDK keys before shipping.
class RevenueCatConfig {
  const RevenueCatConfig._();

  /// Entitlement identifier configured in the RevenueCat dashboard that
  /// represents the CloakScan premium ($9.99/year) plan.
  static const String premiumEntitlementId = 'cloakscan_premium';

  static const String _iosKey = 'appl_PLACEHOLDER_REVENUECAT_IOS_KEY';
  static const String _androidKey = 'goog_PLACEHOLDER_REVENUECAT_ANDROID_KEY';

  /// Resolves the correct public SDK key for the running platform.
  /// Returns an empty string on unsupported platforms so the caller can
  /// guard configuration.
  static String get currentApiKey {
    if (kIsWeb) {
      return '';
    }
    if (defaultTargetPlatform == TargetPlatform.android) {
      return _androidKey;
    }
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      return _iosKey;
    }
    if (Platform.isMacOS) {
      return _iosKey;
    }
    return '';
  }

  static bool get isConfigured =>
      currentApiKey.isNotEmpty && !currentApiKey.contains('PLACEHOLDER');
}
