import 'dart:async';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:folio_studio/core/models/chat_message.dart';

/// Client for the Cloud Functions LLM proxy. All model calls go through the
/// `generateDialogue` Callable Function, which holds the model API key
/// server-side and atomically meters the daily "Lines" quota — the client
/// never trusts its own message count.
class LlmService {
  LlmService(this._functions);

  final FirebaseFunctions _functions;

  HttpsCallable get _generateDialogue =>
      _functions.httpsCallable('generateDialogue');

  /// Generates the next AI character beat plus three Director's Prompt
  /// suggestions for the user's next action. Throws [LlmServiceError] on any
  /// failure, including [LlmServiceErrorKind.quotaExhausted] when the daily
  /// Lines quota is depleted.
  Future<DialogueResponse> generateDialogue({
    required String sceneId,
    required String personaBrief,
    required String setting,
    required List<ChatMessage> history,
    required String userMessage,
  }) async {
    final payload = <String, dynamic>{
      'sceneId': sceneId,
      'persona': personaBrief,
      'setting': setting,
      'history': history
          .map((m) => <String, dynamic>{
                'speaker': m.speaker,
                'role': m.role.name,
                'blockType': m.blockType.name,
                'content': m.content,
              })
          .toList(),
      'userMessage': userMessage,
    };

    try {
      final result = await _generateDialogue.call(payload);
      final data = result.data;
      if (data is! Map) {
        throw const LlmServiceError(
          kind: LlmServiceErrorKind.server,
          message: 'Malformed response from generateDialogue.',
        );
      }
      return DialogueResponse.fromMap(Map<String, dynamic>.from(data));
    } on LlmServiceError {
      rethrow;
    } on FirebaseFunctionsException catch (e) {
      // Translate the server's quota signal into a typed error callers branch
      // on; we rethrow rather than ever report failure as success. The function
      // throws the canonical `resource-exhausted` code with a 'quota-exhausted'
      // message when the daily Lines quota is depleted.
      final isQuota = e.code == 'resource-exhausted' ||
          (e.message?.toLowerCase().contains('quota') ?? false);
      if (isQuota) {
        throw LlmServiceError(
          kind: LlmServiceErrorKind.quotaExhausted,
          message: e.message ?? 'Daily Lines exhausted.',
        );
      }
      throw LlmServiceError(
        kind: LlmServiceErrorKind.server,
        message: e.message ?? 'Cloud Function error (${e.code}).',
      );
    } catch (e) {
      throw LlmServiceError(
        kind: LlmServiceErrorKind.network,
        message: 'Unable to reach the dialogue service: $e',
      );
    }
  }

  /// Progressive "typing" reveal of generated dialogue for the cinematic feel.
  Stream<String> revealDialogue(
    String fullText, {
    Duration tick = const Duration(milliseconds: 16),
  }) async* {
    final buffer = StringBuffer();
    for (final codeUnit in fullText.runes) {
      buffer.writeCharCode(codeUnit);
      yield buffer.toString();
      await Future.delayed(tick);
    }
  }
}

/// Parsed response from the dialogue proxy.
class DialogueResponse {
  const DialogueResponse({
    required this.dialogue,
    this.blockType = 'dialogue',
    this.directorPrompts = const [],
  });

  final String dialogue;
  final String blockType;
  final List<String> directorPrompts;

  factory DialogueResponse.fromMap(Map<String, dynamic> map) {
    final raw = map['directorPrompts'];
    final prompts = <String>[];
    if (raw is List) {
      prompts.addAll(
        raw.map((e) => '$e').where((s) => s.isNotEmpty),
      );
    }
    return DialogueResponse(
      dialogue: (map['dialogue'] ?? '') as String,
      blockType: (map['blockType'] ?? 'dialogue') as String,
      directorPrompts: prompts,
    );
  }
}

enum LlmServiceErrorKind { network, quotaExhausted, server }

class LlmServiceError implements Exception {
  const LlmServiceError({required this.kind, required this.message});

  final LlmServiceErrorKind kind;
  final String message;

  @override
  String toString() => 'LlmServiceError($kind): $message';
}
