import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:folio_studio/core/models/chat_message.dart';
import 'package:folio_studio/core/providers.dart';
import 'package:folio_studio/core/services/llm_service.dart';
import 'package:share_plus/share_plus.dart';

/// Resolved context for one cinematic chat scene, threaded from the selector
/// through the router into the chat controller family. Equality is value-based
/// so Riverpod reuses the same controller instance for the same scene.
class ChatSceneConfig {
  const ChatSceneConfig({
    required this.sceneId,
    required this.title,
    required this.setting,
    required this.personaBrief,
    required this.aiSpeaker,
  });

  final String sceneId;
  final String title;
  final String setting;
  final String personaBrief;
  final String aiSpeaker;

  ({String uid, String sceneId}) messagesKey(String uid) =>
      (uid: uid, sceneId: sceneId);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChatSceneConfig &&
          other.sceneId == sceneId &&
          other.title == title &&
          other.setting == setting &&
          other.personaBrief == personaBrief &&
          other.aiSpeaker == aiSpeaker);

  @override
  int get hashCode => Object.hash(sceneId, title, setting, personaBrief, aiSpeaker);
}

class ChatControllerState {
  const ChatControllerState({
    required this.config,
    this.directorPrompts = const [],
    this.isLoadingPrompts = false,
    this.isSending = false,
    this.isExporting = false,
    this.sendError,
    this.exportError,
    this.promptError,
    this.quotaExhausted = false,
  });

  final ChatSceneConfig config;
  final List<String> directorPrompts;
  final bool isLoadingPrompts;
  final bool isSending;
  final bool isExporting;
  final String? sendError;
  final String? exportError;
  final String? promptError;
  final bool quotaExhausted;

  ChatControllerState copyWith({
    List<String>? directorPrompts,
    bool? isLoadingPrompts,
    bool? isSending,
    bool? isExporting,
    String? sendError,
    String? exportError,
    String? promptError,
    bool? quotaExhausted,
    bool clearSendError = false,
    bool clearExportError = false,
    bool clearPromptError = false,
  }) {
    return ChatControllerState(
      config: config,
      directorPrompts: directorPrompts ?? this.directorPrompts,
      isLoadingPrompts: isLoadingPrompts ?? this.isLoadingPrompts,
      isSending: isSending ?? this.isSending,
      isExporting: isExporting ?? this.isExporting,
      sendError: clearSendError ? null : (sendError ?? this.sendError),
      exportError: clearExportError ? null : (exportError ?? this.exportError),
      promptError: clearPromptError ? null : (promptError ?? this.promptError),
      quotaExhausted: quotaExhausted ?? this.quotaExhausted,
    );
  }
}

/// Live message feed for a scene, sourced from Firestore and rendered by the
/// screenplay list. Keyed by (uid, sceneId) so each scene gets its own stream.
final chatMessagesProvider =
    StreamProvider.family<List<ChatMessage>, ({String uid, String sceneId})>(
        (ref, args) {
  return ref
      .watch(chatRepositoryProvider)
      .watchMessages(uid: args.uid, sceneId: args.sceneId);
});

class CinematicChatController
    extends FamilyNotifier<ChatControllerState, ChatSceneConfig> {
  @override
  ChatControllerState build(ChatSceneConfig config) {
    return ChatControllerState(config: config);
  }

  List<ChatMessage> _currentMessages(String uid) {
    final key = state.config.messagesKey(uid);
    return ref.read(chatMessagesProvider(key)).valueOrNull ?? const [];
  }

  /// Sends the user's line, persists it, and requests the AI reply (metered
  /// server-side). Surfaces quota-exhausted and send errors in state.
  Future<void> send(
    String text, {
    MessageBlockType blockType = MessageBlockType.dialogue,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || state.isSending) return;

    state = state.copyWith(
      isSending: true,
      clearSendError: true,
      quotaExhausted: false,
    );
    await HapticFeedback.lightImpact();

    try {
      final uid = await ref.read(authUidProvider.future);
      final history = _currentMessages(uid);
      final result = await ref.read(chatRepositoryProvider).sendMessage(
            uid: uid,
            sceneId: state.config.sceneId,
            speaker: 'YOU',
            aiSpeaker: state.config.aiSpeaker,
            content: trimmed,
            blockType: blockType,
            personaBrief: state.config.personaBrief,
            setting: state.config.setting,
            history: history,
          );
      state = state.copyWith(
        isSending: false,
        directorPrompts: result.directorPrompts,
        clearSendError: true,
      );
      await ref.read(analyticsServiceProvider).trackEvent(
        'chat_send',
        parameters: {'sceneId': state.config.sceneId},
      );
    } on LlmServiceError catch (e) {
      state = state.copyWith(
        isSending: false,
        quotaExhausted: e.kind == LlmServiceErrorKind.quotaExhausted,
        sendError: e.message,
      );
    } catch (e) {
      state = state.copyWith(
        isSending: false,
        sendError: 'Message failed to send: $e',
      );
    }
  }

  /// Fetches three Director's Prompt next-action suggestions for the latest
  /// user beat without persisting a new message.
  Future<void> loadDirectorPrompts(String fromText) async {
    if (state.isLoadingPrompts) return;
    state = state.copyWith(isLoadingPrompts: true, clearPromptError: true);
    try {
      final uid = await ref.read(authUidProvider.future);
      final history = _currentMessages(uid);
      final prompts = await ref.read(chatRepositoryProvider).fetchDirectorPrompts(
            sceneId: state.config.sceneId,
            personaBrief: state.config.personaBrief,
            setting: state.config.setting,
            history: history,
            userMessage: fromText.trim(),
          );
      state = state.copyWith(
        isLoadingPrompts: false,
        directorPrompts: prompts,
        clearPromptError: true,
      );
    } catch (e) {
      state = state.copyWith(
        isLoadingPrompts: false,
        promptError: 'Suggestions unavailable right now.',
      );
    }
  }

  /// Accepts a Director's Prompt suggestion as the user's next action beat.
  Future<void> selectDirectorPrompt(String prompt) async {
    await send(prompt, blockType: MessageBlockType.action);
  }

  /// Builds the screenplay PDF and pushes it into the native share sheet.
  Future<void> exportScript(String pdfFilePath) async {
    if (state.isExporting) return;
    state = state.copyWith(isExporting: true, clearExportError: true);
    try {
      final uid = await ref.read(authUidProvider.future);
      final messages = _currentMessages(uid);
      if (messages.isEmpty) {
        state = state.copyWith(
          isExporting: false,
          exportError: 'Nothing to export yet.',
        );
        return;
      }
      final generatedPath = await ref
          .read(pdfExportServiceProvider)
          .buildScreenplayPdf(
            title: state.config.title,
            messages: messages,
          );
      // ignore: deprecated_member_use
      await Share.shareXFiles([XFile(pdfFilePath.isNotEmpty ? pdfFilePath : generatedPath)]);
      state = state.copyWith(isExporting: false, clearExportError: true);
      await ref.read(analyticsServiceProvider).trackEvent(
        'export_script',
        parameters: {'sceneId': state.config.sceneId},
      );
    } catch (e) {
      state = state.copyWith(
        isExporting: false,
        exportError: 'Export failed: $e',
      );
    }
  }

  void dismissQuotaBanner() {
    state = state.copyWith(quotaExhausted: false);
  }
}

final cinematicChatControllerProvider =
    NotifierProvider.family<CinematicChatController, ChatControllerState,
        ChatSceneConfig>(CinematicChatController.new);
