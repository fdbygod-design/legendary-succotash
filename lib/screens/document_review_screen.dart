import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/theme/app_theme.dart';
import '../data/models/scanned_page.dart';
import '../providers/document_providers.dart';
import '../providers/purchase_providers.dart';
import '../services/pdf_service.dart';

final _pdfServiceProvider = Provider<PdfService>((ref) => PdfService());

class DocumentReviewScreen extends ConsumerStatefulWidget {
  const DocumentReviewScreen({super.key, required this.initialPages});

  final List<ScannedPage> initialPages;

  @override
  ConsumerState<DocumentReviewScreen> createState() =>
      _DocumentReviewScreenState();
}

class _DocumentReviewScreenState extends ConsumerState<DocumentReviewScreen> {
  late List<ScannedPage> _pages;
  int _currentIndex = 0;
  PageFilter _activeFilter = PageFilter.original;
  int _rotationTurns = 0;
  final PageController _pageController = PageController();
  bool _ocrDrawerOpen = false;
  bool _isExporting = false;
  bool _isSaving = false;
  final Map<int, String> _ocrTextCache = {};
  bool _ocrLoading = false;
  String _title = '';

  @override
  void initState() {
    super.initState();
    _pages = List<ScannedPage>.from(widget.initialPages);
    _title = _deriveTitle();
    WidgetsBinding.instance.addPostFrameCallback((_) => _runOcrForAll());
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  String _deriveTitle() {
    final stamp =
        DateTime.now().toIso8601String().substring(0, 10).replaceAll('-', '/');
    return 'Scan $stamp';
  }

  Future<void> _runOcrForAll() async {
    setState(() => _ocrLoading = true);
    final ocr = ref.read(ocrServiceProvider);
    for (var i = 0; i < _pages.length; i++) {
      final result = await ocr.extractText(imagePath: _pages[i].imagePath);
      if (!mounted) return;
      setState(() {
        _ocrTextCache[i] = result.text;
        _pages[i] = _pages[i].copyWith(ocrText: result.text);
      });
    }
    if (mounted) {
      final detected = _detectTitleFromOcr();
      if (detected != null) {
        setState(() => _title = detected);
      }
      setState(() => _ocrLoading = false);
    }
  }

  String? _detectTitleFromOcr() {
    final text = _ocrTextCache.values.join('\n');
    if (text.trim().isEmpty) return null;
    final firstLine = text.split('\n').firstWhere(
          (l) => l.trim().isNotEmpty,
          orElse: () => '',
        );
    if (firstLine.isEmpty) return null;
    return firstLine.length > 40 ? firstLine.substring(0, 40) : firstLine;
  }

  Future<void> _applyFilter(PageFilter filter) async {
    if (_activeFilter == filter) return;
    setState(() => _activeFilter = filter);
    final service = ref.read(imageFilterServiceProvider);
    final newPath = await service.process(
      sourcePath: _pages[_currentIndex].imagePath,
      filter: filter,
      rotationTurns: _rotationTurns,
    );
    if (!mounted) return;
    setState(() {
      _pages[_currentIndex] =
          _pages[_currentIndex].copyWith(imagePath: newPath, appliedFilter: filter);
    });
  }

  Future<void> _rotate() async {
    setState(() => _rotationTurns = (_rotationTurns + 1) % 4);
    final service = ref.read(imageFilterServiceProvider);
    final newPath = await service.process(
      sourcePath: _pages[_currentIndex].imagePath,
      filter: _activeFilter,
      rotationTurns: _rotationTurns,
    );
    if (!mounted) return;
    setState(() {
      _pages[_currentIndex] = _pages[_currentIndex].copyWith(imagePath: newPath);
    });
  }

  Future<void> _copyOcrText() async {
    final text = _ocrTextCache[_currentIndex] ?? '';
    if (text.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: CloakScanColors.surface,
        content: Text(
          'OCR text copied to clipboard',
          style: TextStyle(color: CloakScanColors.primary),
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _saveDocument() async {
    setState(() => _isSaving = true);
    final recognizedText =
        _pages.map((p) => p.ocrText).where((t) => t.isNotEmpty).join('\n\n');
    await ref.read(documentSaveProvider.notifier).extractText(
          pages: _pages,
          title: _title,
          recognizedText: recognizedText,
        );
    if (!mounted) return;
    setState(() => _isSaving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: CloakScanColors.surface,
        content: Text(
          'Saved locally',
          style: TextStyle(color: CloakScanColors.primary),
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
    context.go('/');
  }

  Future<void> _exportAndShare() async {
    final isPremium = ref.read(isPremiumProvider);
    final usedExports = ref.read(freeExportCountProvider);
    if (!isPremium && usedExports >= freeExportLimit) {
      context.push('/paywall');
      return;
    }

    setState(() => _isExporting = true);
    final pdf = ref.read(_pdfServiceProvider);
    final result = await pdf.exportAndShare(
      pageImagePaths: _pages.map((p) => p.imagePath).toList(),
      title: _title,
    );
    if (!mounted) return;
    setState(() => _isExporting = false);

    if (result.success) {
      ref.read(freeExportCountProvider.notifier).increment();
    } else if (result.message != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: CloakScanColors.surface,
          content: Text(
            result.message!,
            style: const TextStyle(color: CloakScanColors.textMuted),
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CloakScanColors.background,
      appBar: AppBar(
        backgroundColor: CloakScanColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: CloakScanColors.textMuted),
          onPressed: () => context.pop(),
        ),
        title: const Text(
          'Edit & Export',
          style: TextStyle(
            color: CloakScanColors.text,
            fontFamily: CloakScanTheme.monoFont,
            fontWeight: FontWeight.w700,
            letterSpacing: 1,
          ),
        ),
        actions: [
          TextButton(
            onPressed: _isSaving ? null : _saveDocument,
            child: _isSaving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      color: CloakScanColors.primary,
                      strokeWidth: 2,
                    ),
                  )
                : const Text(
                    'SAVE',
                    style: TextStyle(
                      color: CloakScanColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _PageGallery(
              pages: _pages,
              controller: _pageController,
              onPageChanged: (i) => setState(() => _currentIndex = i),
              currentIndex: _currentIndex,
            ),
          ),
          _QuickActionBar(
            activeFilter: _activeFilter,
            onFilter: _applyFilter,
            onRotate: _rotate,
            onToggleOcr: () => setState(() => _ocrDrawerOpen = !_ocrDrawerOpen),
          ),
          if (_ocrDrawerOpen)
            _OcrTextDrawer(
              text: _ocrTextCache[_currentIndex] ?? '',
              loading: _ocrLoading,
              onCopy: _copyOcrText,
            ),
          _ExportBar(
            isExporting: _isExporting,
            pageLabel: '${_currentIndex + 1} / ${_pages.length}',
            onExport: _exportAndShare,
          ),
        ],
      ),
    );
  }
}

class _PageGallery extends StatelessWidget {
  const _PageGallery({
    required this.pages,
    required this.controller,
    required this.onPageChanged,
    required this.currentIndex,
  });

  final List<ScannedPage> pages;
  final PageController controller;
  final ValueChanged<int> onPageChanged;
  final int currentIndex;

  @override
  Widget build(BuildContext context) {
    return PageView.builder(
      controller: controller,
      itemCount: pages.length,
      onPageChanged: onPageChanged,
      itemBuilder: (context, index) {
        final page = pages[index];
        final file = File(page.imagePath);
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Container(
            decoration: BoxDecoration(
              color: CloakScanColors.surface,
              borderRadius: const BorderRadius.all(Radius.circular(4)),
              border: Border.all(
                color: CloakScanColors.primary.withValues(alpha: 0.3),
              ),
            ),
            child: ClipRRect(
              borderRadius: const BorderRadius.all(Radius.circular(4)),
              child: file.existsSync()
                  ? Image.file(file, fit: BoxFit.contain)
                  : const Center(
                      child: Icon(
                        Icons.broken_image_outlined,
                        color: CloakScanColors.textMuted,
                      ),
                    ),
            ),
          ),
        );
      },
    );
  }
}

class _QuickActionBar extends StatelessWidget {
  const _QuickActionBar({
    required this.activeFilter,
    required this.onFilter,
    required this.onRotate,
    required this.onToggleOcr,
  });

  final PageFilter activeFilter;
  final ValueChanged<PageFilter> onFilter;
  final VoidCallback onRotate;
  final VoidCallback onToggleOcr;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _QuickAction(
            icon: Icons.crop,
            label: 'Crop',
            onTap: () {},
          ),
          _FilterToggle(activeFilter: activeFilter, onFilter: onFilter),
          _QuickAction(
            icon: Icons.rotate_right,
            label: 'Rotate',
            onTap: onRotate,
          ),
          _QuickAction(
            icon: Icons.text_snippet_outlined,
            label: 'OCR',
            onTap: onToggleOcr,
          ),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: CloakScanColors.primary, size: 22),
          const SizedBox(height: 4),
          Text(
            label,
            style: CloakScanTheme.monoLabel.copyWith(
              color: CloakScanColors.textMuted,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterToggle extends StatelessWidget {
  const _FilterToggle({required this.activeFilter, required this.onFilter});

  final PageFilter activeFilter;
  final ValueChanged<PageFilter> onFilter;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _FilterChip(
          label: 'Mono',
          selected: activeFilter == PageFilter.mono,
          onTap: () => onFilter(PageFilter.mono),
        ),
        const SizedBox(width: 4),
        _FilterChip(
          label: 'Gray',
          selected: activeFilter == PageFilter.grayscale,
          onTap: () => onFilter(PageFilter.grayscale),
        ),
        const SizedBox(width: 4),
        _FilterChip(
          label: 'Color',
          selected: activeFilter == PageFilter.original,
          onTap: () => onFilter(PageFilter.original),
        ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: selected ? CloakScanColors.primary : CloakScanColors.surface,
          borderRadius: const BorderRadius.all(Radius.circular(4)),
          border: Border.all(
            color: CloakScanColors.primary.withValues(alpha: 0.4),
          ),
        ),
        child: Text(
          label,
          style: CloakScanTheme.monoLabel.copyWith(
            fontSize: 10,
            color: selected ? CloakScanColors.background : CloakScanColors.textMuted,
          ),
        ),
      ),
    );
  }
}

class _OcrTextDrawer extends StatelessWidget {
  const _OcrTextDrawer({
    required this.text,
    required this.loading,
    required this.onCopy,
  });

  final String text;
  final bool loading;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 180,
      margin: const EdgeInsets.symmetric(horizontal: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: CloakScanColors.surface,
        borderRadius: const BorderRadius.all(Radius.circular(4)),
        border: Border.all(
          color: CloakScanColors.primary.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'EXTRACTED OCR TEXT',
                style: CloakScanTheme.monoLabel.copyWith(
                  color: CloakScanColors.primary,
                ),
              ),
              GestureDetector(
                onTap: onCopy,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.copy,
                      size: 14,
                      color: CloakScanColors.primary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Copy',
                      style: CloakScanTheme.monoLabel.copyWith(
                        color: CloakScanColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(color: CloakScanColors.secondary, height: 16),
          Expanded(
            child: loading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: CloakScanColors.primary,
                      strokeWidth: 2,
                    ),
                  )
                : SingleChildScrollView(
                    child: SelectableText(
                      text.isEmpty ? 'No text detected on this page.' : text,
                      style: const TextStyle(
                        color: CloakScanColors.text,
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _ExportBar extends StatelessWidget {
  const _ExportBar({
    required this.isExporting,
    required this.pageLabel,
    required this.onExport,
  });

  final bool isExporting;
  final String pageLabel;
  final VoidCallback onExport;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
      child: Row(
        children: [
          Text(
            pageLabel,
            style: CloakScanTheme.monoLabel
                .copyWith(color: CloakScanColors.textMuted),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: SizedBox(
              height: 52,
              child: Material(
                color: CloakScanColors.primary,
                borderRadius: const BorderRadius.all(Radius.circular(4)),
                child: InkWell(
                  onTap: isExporting ? null : onExport,
                  borderRadius: const BorderRadius.all(Radius.circular(4)),
                  child: Center(
                    child: isExporting
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              color: CloakScanColors.background,
                              strokeWidth: 2,
                            ),
                          )
                        : Text(
                            'GENERATE & SHARE PDF',
                            style: TextStyle(
                              fontFamily: CloakScanTheme.monoFont,
                              color: CloakScanColors.background,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1,
                            ),
                          ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
