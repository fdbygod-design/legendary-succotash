import 'package:flutter/material.dart';
import 'package:folio_studio/app/theme.dart';

/// Horizontal panel of three AI-generated Director's Prompt next-action
/// suggestions. Renders skeletal placeholder chips while the LLM resolves and a
/// dismissible error chip if the request fails.
class DirectorsPromptPanel extends StatelessWidget {
  const DirectorsPromptPanel({
    super.key,
    required this.prompts,
    required this.isLoading,
    this.error,
    required this.onSelect,
    this.onDismissError,
  });

  final List<String> prompts;
  final bool isLoading;
  final String? error;
  final ValueChanged<String> onSelect;
  final VoidCallback? onDismissError;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: const BoxDecoration(
        color: AppTheme.background,
        border: Border(
          top: BorderSide(color: AppTheme.divider, width: 1),
          bottom: BorderSide(color: AppTheme.divider, width: 1),
        ),
      ),
      child: SizedBox(
        height: 40,
        child: _content(context),
      ),
    );
  }

  Widget _content(BuildContext context) {
    if (error != null) {
      return Row(
        children: [
          Expanded(
            child: Text(
              error!,
              style: AppTheme.screenplayAction(color: AppTheme.error),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (onDismissError != null)
            IconButton(
              icon: const Icon(Icons.close, size: 18),
              onPressed: onDismissError,
              visualDensity: VisualDensity.compact,
            ),
        ],
      );
    }

    if (isLoading) {
      return ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: 3,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, _) => _SkeletonChip(),
      );
    }

    if (prompts.isEmpty) {
      return Align(
        alignment: Alignment.centerLeft,
        child: Text(
          'Director’s Prompt appears here',
          style: AppTheme.screenplayAction(),
        ),
      );
    }

    return ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: prompts.length,
      separatorBuilder: (_, _) => const SizedBox(width: 8),
      itemBuilder: (context, index) {
        final prompt = prompts[index];
        return ActionChip(
          label: Text(prompt),
          onPressed: () => onSelect(prompt),
          visualDensity: VisualDensity.compact,
        );
      },
    );
  }
}

class _SkeletonChip extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 120,
      margin: const EdgeInsets.only(right: 0),
      decoration: BoxDecoration(
        color: AppTheme.skeleton,
        border: Border.all(color: AppTheme.text, width: 1.5),
      ),
    );
  }
}
