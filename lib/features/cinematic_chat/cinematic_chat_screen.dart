import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:folio_studio/app/theme.dart';
import 'package:folio_studio/core/models/chat_message.dart';
import 'package:folio_studio/core/providers.dart';
import 'package:folio_studio/features/cinematic_chat/cinematic_chat_controller.dart';
import 'package:folio_studio/features/cinematic_chat/widgets/directors_prompt_panel.dart';
import 'package:folio_studio/features/cinematic_chat/widgets/screenplay_message_list.dart';
import 'package:go_router/go_router.dart';

class CinematicChatScreen extends ConsumerWidget {
  const CinematicChatScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final q = GoRouterState.of(context).uri.queryParameters;
    final config = ChatSceneConfig(
      sceneId: q['sceneId'] ?? '',
      title: q['title'] ?? 'Untitled Scene',
      setting: q['setting'] ?? '',
      aiSpeaker: q['aiSpeaker'] ?? 'Character',
      personaBrief: q['persona'] ?? '',
    );

    final uidAsync = ref.watch(authUidProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(config.title),
        actions: [ExportPdfButton(config: config)],
      ),
      body: uidAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => _Message(
          text: 'Unable to start session:\n$e',
          color: AppTheme.error,
        ),
        data: (uid) => _ChatView(uid: uid, config: config),
      ),
    );
  }
}

class _ChatView extends ConsumerStatefulWidget {
  const _ChatView({required this.uid, required this.config});

  final String uid;
  final ChatSceneConfig config;

  @override
  ConsumerState<_ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends ConsumerState<_ChatView> {
  final TextEditingController _input = TextEditingController();
  final ScrollController _scroll = ScrollController();
  MessageBlockType _mode = MessageBlockType.dialogue;

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  ({String uid, String sceneId}) get _key =>
      (uid: widget.uid, sceneId: widget.config.sceneId);

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _send() {
    final text = _input.text;
    if (text.trim().isEmpty) return;
    ref
        .read(cinematicChatControllerProvider(widget.config).notifier)
        .send(text, blockType: _mode);
    _input.clear();
  }

  @override
  Widget build(BuildContext context) {
    final config = widget.config;
    final chatState = ref.watch(cinematicChatControllerProvider(config));
    final messagesAsync = ref.watch(chatMessagesProvider(_key));

    ref.listen<ChatControllerState>(
      cinematicChatControllerProvider(config),
      (prev, next) {
        if (next.sendError != null && next.sendError != prev?.sendError) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(next.sendError!)));
        }
        if (next.exportError != null && next.exportError != prev?.exportError) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(next.exportError!)));
        }
      },
    );

    ref.listen<AsyncValue<List<ChatMessage>>>(
      chatMessagesProvider(_key),
      (prev, next) => next.whenData((list) {
        if (list.isNotEmpty) _scrollToBottom();
      }),
    );

    return Column(
      children: [
        if (chatState.quotaExhausted) _QuotaBanner(config: config),
        Expanded(
          child: messagesAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) =>
                _Message(text: 'Failed to load transcript:\n$e', color: AppTheme.error),
            data: (messages) =>
                ScreenplayMessageList(messages: messages, scrollController: _scroll),
          ),
        ),
        DirectorsPromptPanel(
          prompts: chatState.directorPrompts,
          isLoading: chatState.isLoadingPrompts,
          error: chatState.promptError,
          onSelect: (prompt) => ref
              .read(cinematicChatControllerProvider(config).notifier)
              .selectDirectorPrompt(prompt),
        ),
        _Composer(
          controller: _input,
          mode: _mode,
          sending: chatState.isSending,
          onModeToggle: () => setState(() {
            _mode = _mode == MessageBlockType.dialogue
                ? MessageBlockType.action
                : MessageBlockType.dialogue;
          }),
          onSuggest: () => ref
              .read(cinematicChatControllerProvider(config).notifier)
              .loadDirectorPrompts(_input.text),
          onSend: _send,
        ),
      ],
    );
  }
}

/// The Export PDF trigger. Watches the controller's exporting flag and pipes
/// the generated screenplay file path into the native share sheet.
class ExportPdfButton extends ConsumerWidget {
  const ExportPdfButton({super.key, required this.config});

  final ChatSceneConfig config;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(cinematicChatControllerProvider(config));
    return IconButton(
      tooltip: 'Export PDF',
      icon: state.isExporting
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.picture_as_pdf_outlined),
      onPressed: state.isExporting
          ? null
          : () => ref
              .read(cinematicChatControllerProvider(config).notifier)
              .exportScript(''),
    );
  }
}

class _QuotaBanner extends StatelessWidget {
  const _QuotaBanner({required this.config});
  final ChatSceneConfig config;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.primary,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            const Expanded(
              child: Text(
                'Daily Lines exhausted.',
                style: TextStyle(color: AppTheme.background, fontWeight: FontWeight.w600),
              ),
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: AppTheme.background),
              onPressed: () => context.go('/store'),
              child: const Text('GET UNLIMITED'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Composer extends StatelessWidget {
  const _Composer({
    required this.controller,
    required this.mode,
    required this.sending,
    required this.onModeToggle,
    required this.onSuggest,
    required this.onSend,
  });

  final TextEditingController controller;
  final MessageBlockType mode;
  final bool sending;
  final VoidCallback onModeToggle;
  final VoidCallback onSuggest;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final isAction = mode == MessageBlockType.action;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 8, 12),
      decoration: const BoxDecoration(
        color: AppTheme.background,
        border: Border(top: BorderSide(color: AppTheme.text, width: 2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          IconButton(
            tooltip: isAction ? 'Mode: Action' : 'Mode: Dialogue',
            icon: Icon(isAction ? Icons.view_headline : Icons.format_quote),
            onPressed: onModeToggle,
          ),
          IconButton(
            tooltip: 'Director’s Prompt',
            icon: const Icon(Icons.lightbulb_outline),
            onPressed: onSuggest,
          ),
          const SizedBox(width: 4),
          Expanded(
            child: TextField(
              controller: controller,
              minLines: 1,
              maxLines: 4,
              textInputAction: TextInputAction.send,
              style: AppTheme.screenplayBody(),
              decoration: InputDecoration(
                hintText: isAction ? 'Action line…' : 'Dialogue…',
                isDense: true,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              ),
              onSubmitted: (_) => onSend(),
            ),
          ),
          const SizedBox(width: 8),
          IconButton.filled(
            icon: sending
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.arrow_upward),
            onPressed: sending ? null : onSend,
          ),
        ],
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text, this.color});
  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: AppTheme.screenplayAction(color: color),
        ),
      ),
    );
  }
}
