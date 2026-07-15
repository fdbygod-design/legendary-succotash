import 'dart:io';

import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../data/models/scanned_document.dart';

class DocumentGridTile extends StatelessWidget {
  const DocumentGridTile({
    super.key,
    required this.document,
    this.searchQuery,
    this.onTap,
  });

  final ScannedDocument document;
  final String? searchQuery;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final thumbnailPath = document.pages.isNotEmpty
        ? document.pages.first.imagePath
        : null;
    return Material(
      color: CloakScanColors.surface,
      borderRadius: const BorderRadius.all(Radius.circular(4)),
      child: InkWell(
        onTap: onTap,
        borderRadius: const BorderRadius.all(Radius.circular(4)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 3 / 4,
              child: ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(4)),
                child: thumbnailPath != null && File(thumbnailPath).existsSync()
                    ? Image.file(
                        File(thumbnailPath),
                        fit: BoxFit.cover,
                        color: CloakScanColors.background,
                        colorBlendMode: BlendMode.multiply,
                      )
                    : _PlaceholderThumbnail(document: document),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          document.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: CloakScanColors.text,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${document.pageCount}',
                        style: CloakScanTheme.monoLabel.copyWith(
                          color: CloakScanColors.primary,
                        ),
                      ),
                    ],
                  ),
                  if (document.ocrSnippet.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    _HighlightedText(
                      text: document.ocrSnippet,
                      highlight: searchQuery,
                      maxLines: 2,
                    ),
                  ],
                  if (document.tags.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 4,
                      runSpacing: 4,
                      children: document.tags
                          .take(3)
                          .map((t) => _TagPill(label: t))
                          .toList(),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlaceholderThumbnail extends StatelessWidget {
  const _PlaceholderThumbnail({required this.document});

  final ScannedDocument document;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: CloakScanColors.secondary,
      child: Center(
        child: Icon(
          Icons.description_outlined,
          color: CloakScanColors.primary.withValues(alpha: 0.6),
          size: 40,
        ),
      ),
    );
  }
}

class _TagPill extends StatelessWidget {
  const _TagPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: CloakScanColors.primary.withValues(alpha: 0.12),
        borderRadius: const BorderRadius.all(Radius.circular(4)),
        border: Border.all(
          color: CloakScanColors.primary.withValues(alpha: 0.4),
        ),
      ),
      child: Text(
        label,
        style: CloakScanTheme.monoLabel.copyWith(
          color: CloakScanColors.primary,
        ),
      ),
    );
  }
}

class _HighlightedText extends StatelessWidget {
  const _HighlightedText({
    required this.text,
    this.highlight,
    this.maxLines,
  });

  final String text;
  final String? highlight;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    final query = highlight?.trim() ?? '';
    if (query.isEmpty) {
      return Text(
        text,
        maxLines: maxLines,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: CloakScanColors.textMuted,
          fontSize: 12,
          height: 1.3,
        ),
      );
    }

    final spans = <TextSpan>[];
    final lowerText = text.toLowerCase();
    final lowerQuery = query.toLowerCase();
    var start = 0;
    while (start < text.length) {
      final index = lowerText.indexOf(lowerQuery, start);
      if (index == -1) {
        spans.add(TextSpan(text: text.substring(start)));
        break;
      }
      if (index > start) {
        spans.add(TextSpan(text: text.substring(start, index)));
      }
      spans.add(TextSpan(
        text: text.substring(index, index + query.length),
        style: const TextStyle(
          color: CloakScanColors.background,
          backgroundColor: CloakScanColors.primary,
          fontWeight: FontWeight.w700,
        ),
      ));
      start = index + query.length;
    }

    return RichText(
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
      text: TextSpan(
        style: const TextStyle(
          color: CloakScanColors.textMuted,
          fontSize: 12,
          height: 1.3,
        ),
        children: spans,
      ),
    );
  }
}
