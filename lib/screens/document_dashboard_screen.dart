import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/theme/app_theme.dart';
import '../data/models/scanned_document.dart';
import '../providers/document_providers.dart';
import '../providers/purchase_providers.dart';
import '../widgets/document_grid_tile.dart';

class DocumentDashboardScreen extends ConsumerStatefulWidget {
  const DocumentDashboardScreen({super.key});

  @override
  ConsumerState<DocumentDashboardScreen> createState() =>
      _DocumentDashboardScreenState();
}

class _DocumentDashboardScreenState
    extends ConsumerState<DocumentDashboardScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  String? _activeTag;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(isPremiumProvider.notifier).refresh();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    setState(() => _query = value);
  }

  void _onTagSelected(String tag) {
    setState(() => _activeTag = tag == _activeTag ? null : tag);
  }

  @override
  Widget build(BuildContext context) {
    final docsAsync = ref.watch(documentListProvider);

    return Scaffold(
      backgroundColor: CloakScanColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _DashboardHeader(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: _SearchBar(
                controller: _searchController,
                onChanged: _onSearchChanged,
              ),
            ),
            if (_query.trim().isEmpty)
              _TagStrip(
                activeTag: _activeTag,
                onSelected: _onTagSelected,
              ),
            const SizedBox(height: 8),
            Expanded(
              child: _query.trim().isNotEmpty
                  ? _SearchResults(query: _query)
                  : _DocumentGrid(
                      docsAsync: docsAsync,
                      activeTag: _activeTag,
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/scan'),
        backgroundColor: CloakScanColors.primary,
        foregroundColor: CloakScanColors.background,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(4)),
        ),
        icon: const Icon(Icons.document_scanner_outlined),
        label: const Text(
          'SCAN',
          style: TextStyle(
            fontFamily: CloakScanTheme.monoFont,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
          ),
        ),
      ),
    );
  }
}

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'CLOAKSCAN',
            style: TextStyle(
              fontFamily: CloakScanTheme.monoFont,
              fontSize: 22,
              fontWeight: FontWeight.w800,
              letterSpacing: 4,
              color: CloakScanColors.text,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: CloakScanColors.surface,
              borderRadius: const BorderRadius.all(Radius.circular(4)),
              border: Border.all(
                color: CloakScanColors.primary.withValues(alpha: 0.5),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.shield_outlined,
                  size: 14,
                  color: CloakScanColors.primary,
                ),
                const SizedBox(width: 4),
                Text(
                  'OFFLINE',
                  style: CloakScanTheme.monoLabel.copyWith(
                    color: CloakScanColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: CloakScanColors.surface,
        borderRadius: const BorderRadius.all(Radius.circular(4)),
        border: Border.all(
          color: CloakScanColors.primary.withValues(alpha: 0.6),
          width: 1.5,
        ),
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        style: const TextStyle(color: CloakScanColors.text, fontSize: 15),
        cursorColor: CloakScanColors.primary,
        decoration: InputDecoration(
          hintText: 'Search OCR text & titles',
          hintStyle: TextStyle(
            color: CloakScanColors.textMuted.withValues(alpha: 0.7),
          ),
          prefixIcon: Icon(
            Icons.search,
            color: CloakScanColors.primary,
            size: 20,
          ),
          suffixIcon: ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (_, value, _) {
              if (value.text.isEmpty) return const SizedBox.shrink();
              return IconButton(
                icon: Icon(
                  Icons.close,
                  size: 18,
                  color: CloakScanColors.textMuted,
                ),
                onPressed: () {
                  controller.clear();
                  onChanged('');
                },
              );
            },
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }
}

class _TagStrip extends ConsumerWidget {
  const _TagStrip({required this.activeTag, required this.onSelected});

  final String? activeTag;
  final ValueChanged<String> onSelected;

  static const _tags = <String>['Receipt', 'Contract', 'Note', 'ID', 'Form'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _tags.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final tag = _tags[index];
          final selected = tag == activeTag;
          return GestureDetector(
            onTap: () => onSelected(tag),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: selected
                    ? CloakScanColors.primary
                    : CloakScanColors.surface,
                borderRadius: const BorderRadius.all(Radius.circular(4)),
                border: Border.all(
                  color: CloakScanColors.primary.withValues(alpha: 0.4),
                ),
              ),
              child: Text(
                tag,
                style: CloakScanTheme.monoLabel.copyWith(
                  color: selected
                      ? CloakScanColors.background
                      : CloakScanColors.textMuted,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SearchResults extends ConsumerWidget {
  const _SearchResults({required this.query});

  final String query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Reads the OCR-text search results provider inside the non-empty-query
    // conditional branch so the dashboard only hits the DB index when needed.
    final resultsAsync = ref.watch(searchResultsProvider(query));
    final searchResults = resultsAsync.value;
    if (searchResults != null) {
      if (searchResults.isEmpty) {
        return const _StatusAlert(
          icon: Icons.search_off,
          message: 'No matching text found in local scans.',
        );
      }
      return _DocumentGridView(documents: searchResults, searchQuery: query);
    }
    return resultsAsync.when(
      loading: () => const Center(
        child: CircularProgressIndicator(
          color: CloakScanColors.primary,
          strokeWidth: 2,
        ),
      ),
      error: (e, _) => _StatusAlert(
        icon: Icons.error_outline,
        message: 'Search failed. Check local storage.',
      ),
      data: (docs) {
        if (docs.isEmpty) {
          return const _StatusAlert(
            icon: Icons.search_off,
            message: 'No matching text found in local scans.',
          );
        }
        return _DocumentGridView(documents: docs, searchQuery: query);
      },
    );
  }
}

class _DocumentGrid extends ConsumerWidget {
  const _DocumentGrid({required this.docsAsync, this.activeTag});

  final AsyncValue<List<ScannedDocument>> docsAsync;
  final String? activeTag;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return docsAsync.when(
      loading: () => const Center(
        child: CircularProgressIndicator(
          color: CloakScanColors.primary,
          strokeWidth: 2,
        ),
      ),
      error: (e, _) => const _StatusAlert(
        icon: Icons.storage_outlined,
        message: 'Could not load local documents. Try again.',
      ),
      data: (docs) {
        if (docs.isEmpty) {
          return const _EmptyState();
        }
        final filtered = activeTag == null
            ? docs
            : docs
                .where((d) => d.tags
                    .any((t) => t.toLowerCase() == activeTag!.toLowerCase()))
                .toList();
        if (filtered.isEmpty) {
          return _StatusAlert(
            icon: Icons.filter_alt_off_outlined,
            message: 'No documents tagged "$activeTag".',
          );
        }
        return _DocumentGridView(documents: filtered);
      },
    );
  }
}

class _DocumentGridView extends StatelessWidget {
  const _DocumentGridView({required this.documents, this.searchQuery});

  final List<ScannedDocument> documents;
  final String? searchQuery;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.62,
      ),
      itemCount: documents.length,
      itemBuilder: (context, index) {
        final doc = documents[index];
        return DocumentGridTile(
          document: doc,
          searchQuery: searchQuery,
          onTap: () => context.push('/review', extra: doc),
        );
      },
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomPaint(
              size: const Size(120, 140),
              painter: _ShieldPainter(),
            ),
            const SizedBox(height: 24),
            Text(
              'No local scans yet',
              style: TextStyle(
                color: CloakScanColors.text,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tap SCAN to capture your first\nsecure, on-device PDF.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: CloakScanColors.textMuted,
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusAlert extends StatelessWidget {
  const _StatusAlert({required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: CloakScanColors.textMuted, size: 40),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: CloakScanColors.textMuted,
                fontSize: 14,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShieldPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = CloakScanColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    final fillPaint = Paint()
      ..color = CloakScanColors.primary.withValues(alpha: 0.08)
      ..style = PaintingStyle.fill;

    final w = size.width;
    final h = size.height;
    final path = Path()
      ..moveTo(w / 2, 0)
      ..lineTo(w, h * 0.18)
      ..lineTo(w, h * 0.55)
      ..quadraticBezierTo(w, h * 0.95, w / 2, h)
      ..quadraticBezierTo(0, h * 0.95, 0, h * 0.55)
      ..lineTo(0, h * 0.18)
      ..close();

    canvas.drawPath(path, fillPaint);
    canvas.drawPath(path, paint);

    final lens = Rect.fromCenter(
      center: Offset(w / 2, h * 0.45),
      width: w * 0.4,
      height: w * 0.4,
    );
    canvas.drawOval(lens, paint);
    canvas.drawLine(
      Offset(w / 2 + lens.width / 2 * 0.7, h * 0.45 + lens.height / 2 * 0.7),
      Offset(w * 0.78, h * 0.78),
      paint..strokeWidth = 3,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
