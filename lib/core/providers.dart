import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:folio_studio/core/local/app_database.dart';
import 'package:folio_studio/core/services/analytics_service.dart';
import 'package:folio_studio/core/services/auth_service.dart';
import 'package:folio_studio/core/services/llm_service.dart';
import 'package:folio_studio/core/services/pdf_export_service.dart';
import 'package:folio_studio/core/services/revenue_cat_service.dart';
import 'package:folio_studio/core/services/storage_service.dart';
import 'package:folio_studio/data/repositories/character_repository.dart';
import 'package:folio_studio/data/repositories/chat_repository.dart';
import 'package:folio_studio/data/repositories/purchase_repository.dart';
import 'package:folio_studio/data/repositories/scenario_repository.dart';

/// Central dependency wiring. Services are constructed from the Firebase
/// singletons; repositories compose the services they need. Keeping every
/// provider here lets controllers depend on stable identifiers instead of
/// constructing collaborators inline.

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final authServiceProvider = Provider<AuthService>(
  (ref) => AuthService(FirebaseAuth.instance),
);

final analyticsServiceProvider = Provider<AnalyticsService>(
  (ref) => AnalyticsService(FirebaseAnalytics.instance),
);

final llmServiceProvider = Provider<LlmService>(
  (ref) => LlmService(FirebaseFunctions.instance),
);

final storageServiceProvider = Provider<StorageService>(
  (ref) => StorageService(FirebaseStorage.instance),
);

final pdfExportServiceProvider = Provider<PdfExportService>(
  (ref) => PdfExportService(),
);

final revenueCatServiceProvider = Provider<RevenueCatService>((ref) {
  final service = RevenueCatService();
  ref.onDispose(service.dispose);
  return service;
});

/// Emits the active uid (or null) as the anonymous session resolves.
final authUidStreamProvider = StreamProvider<String?>((ref) {
  return ref.watch(authServiceProvider).authState.map((user) => user?.uid);
});

/// A guaranteed uid for repository writes; signs in anonymously if needed.
final authUidProvider = FutureProvider<String>((ref) async {
  return ref.watch(authServiceProvider).requireUid();
});

final scenarioRepositoryProvider = Provider<ScenarioRepository>(
  (ref) => ScenarioRepository(FirebaseFirestore.instance),
);

final characterRepositoryProvider = Provider<CharacterRepository>(
  (ref) => CharacterRepository(
    FirebaseFirestore.instance,
    ref.watch(storageServiceProvider),
  ),
);

final chatRepositoryProvider = Provider<ChatRepository>(
  (ref) => ChatRepository(
    FirebaseFirestore.instance,
    ref.watch(appDatabaseProvider),
    ref.watch(llmServiceProvider),
  ),
);

final purchaseRepositoryProvider = Provider<PurchaseRepository>(
  (ref) => PurchaseRepository(ref.watch(revenueCatServiceProvider)),
);
