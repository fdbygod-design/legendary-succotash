import 'package:flutter/material.dart';
import 'package:folio_studio/app/theme.dart';
import 'package:folio_studio/core/models/chat_message.dart';

/// Scrollable, Courier-styled screenplay transcript. Dialogue blocks render a
/// centered character cue with nested dialogue; action blocks render full-width
/// scene direction — mirroring a physical script page.
class ScreenplayMessageList extends StatelessWidget {
  const ScreenplayMessageList({
    super.key,
    required this.messages,
    this.scrollController,
  });

  final List<ChatMessage> messages;
  final ScrollController? scrollController;

  @override
  Widget build(BuildContext context) {
    if (messages.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            'The page is blank.\nWrite the first line below.',
            textAlign: TextAlign.center,
            style: AppTheme.screenplayAction(),
          ),
        ),
      );
    }

    return ListView.builder(
      controller: scrollController,
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 80),
      itemCount: messages.length,
      itemBuilder: (context, index) =>
          _ScreenplayBlock(message: messages[index]),
    );
  }
}

class _ScreenplayBlock extends StatelessWidget {
  const _ScreenplayBlock({required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    if (message.blockType == MessageBlockType.action) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Text(message.content, style: AppTheme.screenplayAction()),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Text(
              message.speaker.toUpperCase(),
              style: AppTheme.screenplayCue(),
            ),
          ),
          const SizedBox(height: 2),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 48),
            child: Text(
              message.content,
              textAlign: TextAlign.center,
              style: AppTheme.screenplayBody(),
            ),
          ),
        ],
      ),
    );
  }
}
