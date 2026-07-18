import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

/// Requests notification permission and registers the FCM device token on
/// launch to power Day-7 re-engagement pushes (the PRD's stated retention
/// lever). Foreground and background message handlers are wired here.
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  String? _token;
  String? get token => _token;

  StreamSubscription<String>? _tokenRefreshSubscription;

  /// Called once from main() after Firebase is initialized. Requests
  /// permission, fetches the token, and binds message handlers.
  Future<void> initNotifications() async {
    final messaging = FirebaseMessaging.instance;

    try {
      await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      final token = await messaging.getToken();
      if (token != null) {
        _token = token;
        debugPrint('FCM device token registered: $token');
        await _saveTokenToFirestore(token);
      }

      _tokenRefreshSubscription?.cancel();
      _tokenRefreshSubscription = messaging.onTokenRefresh.listen((token) async {
        _token = token;
        debugPrint('FCM token refreshed: $token');
        await _saveTokenToFirestore(token);
      });

      FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
      FirebaseMessaging.onBackgroundMessage(_backgroundHandler);
    } catch (e) {
      // Notifications are a Day-7 retention lever, not a launch blocker; a
      // missing Firebase config or denied permission must not crash the app.
      debugPrint('Notification initialization failed: $e');
    }
  }

  /// Explicitly registers/updates the FCM token for a given user. This is useful
  /// when the user signs in or the session is re-established.
  Future<void> registerTokenForCurrentUser() async {
    if (_token != null) {
      await _saveTokenToFirestore(_token!);
    }
  }

  Future<void> _saveTokenToFirestore(String token) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final uid = user.uid;
        await FirebaseFirestore.instance
            .collection('users')
            .doc(uid)
            .collection('devices')
            .doc(token)
            .set({
          'token': token,
          'updatedAt': FieldValue.serverTimestamp(),
          'platform': defaultTargetPlatform.name,
        });
        debugPrint('FCM token successfully saved to Firestore for user: $uid');
      } else {
        debugPrint('No current Firebase user found. Deferred FCM token saving.');
      }
    } catch (e) {
      // Don't crash the app if firestore write fails
      debugPrint('Failed to save FCM token to Firestore: $e');
    }
  }

  void _handleForegroundMessage(RemoteMessage message) {
    debugPrint(
      'FCM foreground message: ${message.notification?.title ?? '(no title)'}',
    );
  }

  void dispose() {
    _tokenRefreshSubscription?.cancel();
  }
}

/// Top-level background isolate entry point. Must remain top-level and
/// annotated so the Flutter engine can resolve it across isolates.
@pragma('vm:entry-point')
Future<void> _backgroundHandler(RemoteMessage message) async {
  // Day-7 re-engagement notifications are delivered by the server; no
  // background data work is required in v1.
  debugPrint('FCM background message: ${message.messageId}');
}
