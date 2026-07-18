import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:folio_studio/core/models/scenario.dart';

/// Firestore CRUD for built-in + custom scenarios under per-user paths
/// (users/{uid}/scenarios). Built-in scenarios ship in-app; only custom ones
/// round-trip through Firestore.
class ScenarioRepository {
  ScenarioRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _ref(String uid) =>
      _firestore.collection('users/$uid/scenarios');

  Future<List<Scenario>> fetchScenarios(String uid) async {
    final snap = await _ref(uid)
        .orderBy('createdAt', descending: true)
        .get(const GetOptions(source: Source.serverAndCache));
    return snap.docs.map(_toScenario).toList();
  }

  Stream<List<Scenario>> watchScenarios(String uid) {
    return _ref(uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(_toScenario).toList());
  }

  Future<String> createScenario(String uid, Scenario scenario) async {
    final doc = await _ref(uid).add({
      ...scenario.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });
    return doc.id;
  }

  Future<void> deleteScenario(String uid, String scenarioId) async {
    await _ref(uid).doc(scenarioId).delete();
  }

  Scenario _toScenario(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    return Scenario.fromMap(doc.id, doc.data());
  }
}
