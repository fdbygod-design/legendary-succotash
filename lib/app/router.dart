import 'package:folio_studio/features/character_creator/character_creator_screen.dart';
import 'package:folio_studio/features/cinematic_chat/cinematic_chat_screen.dart';
import 'package:folio_studio/features/scenario_selector/scenario_selector_screen.dart';
import 'package:folio_studio/features/store_paywall/store_paywall_screen.dart';
import 'package:go_router/go_router.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: <RouteBase>[
    GoRoute(
      path: '/',
      builder: (context, state) => const ScenarioSelectorScreen(),
    ),
    GoRoute(
      path: '/chat',
      builder: (context, state) => const CinematicChatScreen(),
    ),
    GoRoute(
      path: '/creator',
      builder: (context, state) => const CharacterCreatorScreen(),
    ),
    GoRoute(
      path: '/store',
      builder: (context, state) => const StorePaywallScreen(),
    ),
  ],
);
