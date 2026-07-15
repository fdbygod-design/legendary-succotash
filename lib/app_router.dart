import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'data/models/scanned_page.dart';
import 'screens/camera_scan_screen.dart';
import 'screens/document_dashboard_screen.dart';
import 'screens/document_review_screen.dart';
import 'screens/paywall_screen.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'CloakScanRoot');

GoRouter buildAppRouter() {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/',
    routes: <RouteBase>[
      GoRoute(
        path: '/',
        builder: (context, state) => const DocumentDashboardScreen(),
      ),
      GoRoute(
        path: '/scan',
        builder: (context, state) => const CameraScanScreen(),
      ),
      GoRoute(
        path: '/review',
        builder: (context, state) {
          final extra = state.extra;
          List<ScannedPage> pages = const [];
          if (extra is List<ScannedPage>) {
            pages = extra;
          } else if (extra is ScannedPage) {
            pages = [extra];
          }
          return DocumentReviewScreen(initialPages: pages);
        },
      ),
      GoRoute(
        path: '/paywall',
        pageBuilder: (context, state) => MaterialPage(
          key: state.pageKey,
          fullscreenDialog: true,
          child: const PaywallScreen(),
        ),
      ),
    ],
  );
}
