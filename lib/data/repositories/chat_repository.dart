import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:folio_studio/core/local/app_database.dart';
import 'package:folio_studio/core/models/chat_message.dart';
import 'package:folio_studio/core/services/llm_service.dart';

/// Coordinates Firestore message persistence, the Drift local draft cache, and
/// the server-side LLM call for a cinematic chat scene. Exposes a message
/// stream so the screen can render loading / error / empty states.
class ChatRepository {
  ChatRepository(this._firestore, this._database, this._llm);

  final FirebaseFirestore _firestore;
  final AppDatabase _database;
  final LlmService _llm;

  CollectionReference<Map<String, dynamic>> _messagesRef(
    String uid,
    String sceneId,
  ) =>
      _firestore.collection('users/$uid/chats/$sceneId/messages');

  /// Live stream of persisted messages for a scene, chronologically ordered.
  Stream<List<ChatMessage>> watchMessages({
    required String uid,
    required String sceneId,
  }) {
    return _messagesRef(uid, sceneId)
        .orderBy('timestamp', descending: false)
        .snapshots()
        .map((snap) => snap.docs.map(_toMessage).toList());
  }

  Future<List<ChatMessage>> fetchMessages({
    required String uid,
    required String sceneId,
  }) async {
    final snap = await _messagesRef(uid, sceneId)
        .orderBy('timestamp', descending: false)
        .get(const GetOptions(source: Source.serverAndCache));
    return snap.docs.map(_toMessage).toList();
  }

  /// Reads the server-reported daily Lines remaining. The client only ever
  /// displays this value — it never enforces or computes quota locally.
  Future<int> fetchRemainingLines({required String uid}) async {
    final snap = await _firestore.doc('users/$uid/quota/daily').get();
    if (!snap.exists) return 50;
    final data = snap.data() ?? const <String, dynamic>{};
    final remaining = data['remaining'];
    if (remaining is int) return remaining;
    return 50;
  }

  /// Persists the user's line to Firestore, caches the draft locally, then
  /// requests the AI reply (metered server-side). Returns the persisted user
  /// message, the AI reply, and three Director's Prompt suggestions.
  Future<SendResult> sendMessage({
    required String uid,
    required String sceneId,
    required String speaker,
    required String aiSpeaker,
    required String content,
    required MessageBlockType blockType,
    required String personaBrief,
    required String setting,
    required List<ChatMessage> history,
  }) async {
    final now = DateTime.now();
    final userMessage = ChatMessage(
      id: '',
      sceneId: sceneId,
      speaker: speaker,
      role: MessageRole.user,
      blockType: blockType,
      content: content,
      timestamp: now,
    );

    // Persist the user's line to Firestore (awaited per data-persistence).
    final messagesRef = _messagesRef(uid, sceneId);
    final userDoc = await messagesRef.add({
      ...userMessage.toMap(),
      'timestamp': FieldValue.serverTimestamp(),
    });
    final persistedUser = userMessage.copyWith(id: userDoc.id);
    await _database.cacheDraftMessage(_toDraft(persistedUser));

    // Request the AI reply through the server-side proxy (quota metered there).
    final response = await _llm.generateDialogue(
      sceneId: sceneId,
      personaBrief: personaBrief,
      setting: setting,
      history: [...history, persistedUser],
      userMessage: content,
    );

    final aiBlockType = response.blockType == 'action'
        ? MessageBlockType.action
        : MessageBlockType.dialogue;
    final aiMessage = ChatMessage(
      id: '',
      sceneId: sceneId,
      speaker: aiSpeaker,
      role: MessageRole.assistant,
      blockType: aiBlockType,
      content: response.dialogue,
      timestamp: DateTime.now(),
    );
    final aiDoc = await messagesRef.add({
      ...aiMessage.toMap(),
      'timestamp': FieldValue.serverTimestamp(),
    });
    final persistedAi = aiMessage.copyWith(id: aiDoc.id);
    await _database.cacheDraftMessage(_toDraft(persistedAi));

    return SendResult(
      userMessage: persistedUser,
      aiMessage: persistedAi,
      directorPrompts: response.directorPrompts,
    );
  }

  /// Fetches three next-action Director's Prompt suggestions for the latest
  /// user beat, without persisting a new message.
  Future<List<String>> fetchDirectorPrompts({
    required String sceneId,
    required String personaBrief,
    required String setting,
    required List<ChatMessage> history,
    required String userMessage,
  }) async {
    final response = await _llm.generateDialogue(
      sceneId: sceneId,
      personaBrief: personaBrief,
      setting: setting,
      history: history,
      userMessage: userMessage,
    );
    return response.directorPrompts;
  }

  Future<void> clearScene({required String uid, required String sceneId}) async {
    final snap = await _messagesRef(uid, sceneId).get();
    final batch = _firestore.batch();
    for (final doc in snap.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
    await _database.clearDraftScene(sceneId);
  }

  ChatMessage _toMessage(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = Map<String, dynamic>.from(doc.data());
    data['timestamp'] = _normalizeTimestamp(data['timestamp']);
    return ChatMessage.fromMap(doc.id, data);
  }

  DraftMessage _toDraft(ChatMessage message) {
    final id = message.id.isEmpty
        ? 'draft_${message.timestamp.millisecondsSinceEpoch}'
        : message.id;
    return DraftMessage(
      id: id,
      sceneId: message.sceneId,
      speaker: message.speaker,
      role: message.role.name,
      blockType: message.blockType.name,
      content: message.content,
      createdAt: message.timestamp,
    );
  }

  DateTime _normalizeTimestamp(Object? raw) {
    if (raw is Timestamp) return raw.toDate();
    if (raw is DateTime) return raw;
    if (raw is int) return DateTime.fromMillisecondsSinceEpoch(raw);
    if (raw is String && raw.isNotEmpty) {
      return DateTime.tryParse(raw) ?? DateTime.now();
    }
    return DateTime.now();
  }
}

/// Outcome of a successful send: the persisted user line, the AI reply, and
/// the three Director's Prompt suggestions.
class SendResult {
  const SendResult({
    required this.userMessage,
    required this.aiMessage,
    required this.directorPrompts,
  });

  final ChatMessage userMessage;
  final ChatMessage aiMessage;
  final List<String> directorPrompts;
}
