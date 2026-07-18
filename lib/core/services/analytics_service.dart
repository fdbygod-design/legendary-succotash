import 'package:firebase_analytics/firebase_analytics.dart';

/// Thin funnel for Firebase Analytics events. The launch success metrics —
/// Day-7 retention (15% target) and free-to-paid conversion (3% target) — are
/// derived from the events logged here, so every meaningful user action flows
/// through [trackEvent].
class AnalyticsService {
  AnalyticsService(this._analytics);

  final FirebaseAnalytics _analytics;

  /// Logs a custom event. Awaited so callers can guarantee the event is
  /// enqueued before navigation continues.
  Future<void> trackEvent(
    String name, {
    Map<String, Object>? parameters,
  }) async {
    await _analytics.logEvent(name: name, parameters: parameters);
  }

  Future<void> setUserId(String? id) =>
      _analytics.setUserId(id: id);

  Future<void> setUserProperty({required String name, String? value}) =>
      _analytics.setUserProperty(name: name, value: value);

  Future<void> logScreenView({required String screenName}) {
    return _analytics.logScreenView(screenName: screenName);
  }
}
