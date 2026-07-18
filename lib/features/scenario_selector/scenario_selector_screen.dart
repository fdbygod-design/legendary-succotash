import 'dart:math' show pi, cos, sin;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:folio_studio/app/theme.dart';
import 'package:folio_studio/core/models/character.dart';
import 'package:folio_studio/core/models/scenario.dart';
import 'package:folio_studio/features/scenario_selector/scenario_selector_controller.dart';
import 'package:go_router/go_router.dart';

class ScenarioSelectorScreen extends ConsumerStatefulWidget {
  const ScenarioSelectorScreen({super.key});

  @override
  ConsumerState<ScenarioSelectorScreen> createState() =>
      _ScenarioSelectorScreenState();
}

class _ScenarioSelectorScreenState
    extends ConsumerState<ScenarioSelectorScreen> {
  ScenarioGenre? _genre;

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(scenarioSelectorControllerProvider);
    return Scaffold(
      body: SafeArea(
        child: async.when(
          loading: () => _skeleton(),
          error: (e, _) => _ErrorState(
            message: 'Could not load your studio:\n$e',
            onRetry: () => ref
                .read(scenarioSelectorControllerProvider.notifier)
                .refresh(),
          ),
          data: (data) => _Content(
            state: data,
            genre: _genre,
            onGenreChanged: (g) => setState(() => _genre = g),
          ),
        ),
      ),
    );
  }

  Widget _skeleton() {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        _Header(remainingLines: null, hasUnlimited: false),
        const SizedBox(height: 24),
        ...List.generate(4, (_) => const Padding(
              padding: EdgeInsets.only(bottom: 16),
              child: _SkeletonCard(),
            )),
      ],
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({
    required this.state,
    required this.genre,
    required this.onGenreChanged,
  });

  final ScenarioSelectorState state;
  final ScenarioGenre? genre;
  final ValueChanged<ScenarioGenre?> onGenreChanged;

  List<Scenario> get _filteredScenarios => genre == null
      ? state.scenarios
      : state.scenarios.where((s) => s.genre == genre).toList();

  @override
  Widget build(BuildContext context) {
    if (state.isEmpty) {
      return _EmptyState(
        onTap: () => context.go('/creator'),
      );
    }

    final scenarios = _filteredScenarios;
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
            child: _Header(
              remainingLines: state.remainingLines,
              hasUnlimited: state.hasUnlimited,
            ),
          ),
        ),
        SliverToBoxAdapter(child: _GenreFilter(selected: genre, onChanged: onGenreChanged)),
        const SliverToBoxAdapter(child: SizedBox(height: 8)),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 0.82,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final s = scenarios[index];
                return _ScenarioCard(
                  scenario: s,
                  onTap: () => context.go(_chatUrl(s)),
                );
              },
              childCount: scenarios.length,
            ),
          ),
        ),
        if (state.characters.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 8),
              child: Text('YOUR CAST', style: _sectionStyle()),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 0.82,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final c = state.characters[index];
                  return _CharacterCard(
                    character: c,
                    onTap: () => context.go(_chatUrlForCharacter(c)),
                  );
                },
                childCount: state.characters.length,
              ),
            ),
          ),
        ],
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
            child: OutlinedButton.icon(
              onPressed: () => context.go('/creator'),
              icon: const Icon(Icons.add),
              label: const Text('CAST A CUSTOM CHARACTER'),
            ),
          ),
        ),
      ],
    );
  }

  String _chatUrl(Scenario s) {
    return Uri(path: '/chat', queryParameters: {
      'sceneId': s.id,
      'title': s.title,
      'setting': s.setting,
      'aiSpeaker': 'The Lead',
      'persona':
          'An AI character inhabiting "${s.title}". Stay vivid, cinematic, and in character.',
    }).toString();
  }

  String _chatUrlForCharacter(Character c) {
    return Uri(path: '/chat', queryParameters: {
      'sceneId': c.id,
      'title': c.name,
      'setting': 'A cinematic scene.',
      'aiSpeaker': c.name,
      'persona': c.personaBrief,
    }).toString();
  }
}

TextStyle _sectionStyle() => const TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w700,
      letterSpacing: 1.4,
      color: AppTheme.secondary,
    );

class _Header extends StatelessWidget {
  const _Header({required this.remainingLines, required this.hasUnlimited});
  final int? remainingLines;
  final bool hasUnlimited;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const _AsteriskLogo(size: 22),
            const SizedBox(width: 10),
            Text(
              'FOLIO STUDIO',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
                color: AppTheme.text,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'Co-write with absolute clarity.',
          style: TextStyle(
            fontSize: 13,
            color: AppTheme.secondary,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 16),
        _TokenBanner(remainingLines: remainingLines, hasUnlimited: hasUnlimited),
      ],
    );
  }
}

class _TokenBanner extends StatelessWidget {
  const _TokenBanner({required this.remainingLines, required this.hasUnlimited});
  final int? remainingLines;
  final bool hasUnlimited;

  @override
  Widget build(BuildContext context) {
    final label = hasUnlimited
        ? 'Unlimited Lines'
        : (remainingLines == null ? 'Loading Lines…' : '$remainingLines Daily Lines Remaining');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        border: Border.all(color: AppTheme.text, width: 2),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppTheme.text,
              ),
            ),
          ),
          if (!hasUnlimited)
            TextButton(
              style: TextButton.styleFrom(foregroundColor: AppTheme.accent),
              onPressed: () => context.go('/store'),
              child: const Text('UPGRADE'),
            ),
        ],
      ),
    );
  }
}

class _GenreFilter extends StatelessWidget {
  const _GenreFilter({required this.selected, required this.onChanged});
  final ScenarioGenre? selected;
  final ValueChanged<ScenarioGenre?> onChanged;

  @override
  Widget build(BuildContext context) {
    final genres = [null, ...ScenarioGenre.values.where((g) => g != ScenarioGenre.custom)];
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        children: [
          for (final g in genres)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(g == null ? 'All' : g.label),
                selected: selected == g,
                onSelected: (_) => onChanged(g),
              ),
            ),
        ],
      ),
    );
  }
}

class _ScenarioCard extends StatelessWidget {
  const _ScenarioCard({required this.scenario, required this.onTap});
  final Scenario scenario;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.background,
          border: Border.all(color: AppTheme.text, width: 2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(color: AppTheme.text),
              child: Text(
                scenario.genre.label.toUpperCase(),
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                  color: AppTheme.background,
                ),
              ),
            ),
            const Spacer(),
            Text(
              scenario.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                height: 1.15,
                color: AppTheme.text,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              scenario.setting,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, color: AppTheme.secondary, height: 1.35),
            ),
          ],
        ),
      ),
    );
  }
}

class _CharacterCard extends StatelessWidget {
  const _CharacterCard({required this.character, required this.onTap});
  final Character character;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          border: Border.all(color: AppTheme.text, width: 2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: AppTheme.text,
              backgroundImage: character.avatarUrl != null
                  ? NetworkImage(character.avatarUrl!)
                  : null,
              child: character.avatarUrl == null
                  ? const Icon(Icons.person, color: AppTheme.background, size: 20)
                  : null,
            ),
            const Spacer(),
            Text(
              character.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                height: 1.15,
                color: AppTheme.text,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              character.motivation,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, color: AppTheme.secondary),
            ),
          ],
        ),
      ),
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 150,
      decoration: BoxDecoration(
        color: AppTheme.skeleton,
        border: Border.all(color: AppTheme.text, width: 2),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const _AsteriskLogo(size: 40),
            const SizedBox(height: 24),
            Text(
              'Your studio is empty.',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppTheme.text,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Cast a custom AI character to begin co-writing your first scene.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: AppTheme.secondary, height: 1.5),
            ),
            const SizedBox(height: 24),
            ElevatedButton(onPressed: onTap, child: const Text('CAST A CHARACTER')),
          ],
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center, style: AppTheme.screenplayAction(color: AppTheme.error)),
            const SizedBox(height: 20),
            OutlinedButton(onPressed: onRetry, child: const Text('RETRY')),
          ],
        ),
      ),
    );
  }
}

class _AsteriskLogo extends StatelessWidget {
  const _AsteriskLogo({this.size = 20});
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _AsteriskPainter()),
    );
  }
}

class _AsteriskPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppTheme.text
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width / 2;
    for (var i = 0; i < 3; i++) {
      final angle = (i * pi) / 3;
      canvas.drawLine(
        Offset(cx - r * cos(angle), cy - r * sin(angle)),
        Offset(cx + r * cos(angle), cy + r * sin(angle)),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
