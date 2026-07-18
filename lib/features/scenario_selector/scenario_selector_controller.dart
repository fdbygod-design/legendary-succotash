import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:folio_studio/core/models/character.dart';
import 'package:folio_studio/core/models/scenario.dart';
import 'package:folio_studio/core/providers.dart';

/// Snapshot the ScenarioSelectorScreen renders: built-in + custom scenarios,
/// the user's cast characters, the server-reported daily Lines remaining, and
/// the unlimited-entitlement flag (so the token banner reads "Unlimited").
class ScenarioSelectorState {
  const ScenarioSelectorState({
    required this.scenarios,
    required this.characters,
    required this.remainingLines,
    required this.hasUnlimited,
  });

  final List<Scenario> scenarios;
  final List<Character> characters;
  final int remainingLines;
  final bool hasUnlimited;

  bool get isEmpty => scenarios.isEmpty && characters.isEmpty;

  ScenarioSelectorState copyWith({
    List<Scenario>? scenarios,
    List<Character>? characters,
    int? remainingLines,
    bool? hasUnlimited,
  }) {
    return ScenarioSelectorState(
      scenarios: scenarios ?? this.scenarios,
      characters: characters ?? this.characters,
      remainingLines: remainingLines ?? this.remainingLines,
      hasUnlimited: hasUnlimited ?? this.hasUnlimited,
    );
  }
}

class ScenarioSelectorController
    extends AsyncNotifier<ScenarioSelectorState> {
  @override
  Future<ScenarioSelectorState> build() async {
    final uid = await ref.watch(authUidProvider.future);

    final scenarioRepo = ref.read(scenarioRepositoryProvider);
    final characterRepo = ref.read(characterRepositoryProvider);
    final chatRepo = ref.read(chatRepositoryProvider);
    final purchaseRepo = ref.read(purchaseRepositoryProvider);

    final customScenarios = await scenarioRepo.fetchScenarios(uid);
    final characters = await characterRepo.fetchCharacters(uid);
    final remaining = await chatRepo.fetchRemainingLines(uid: uid);
    final hasUnlimited = purchaseRepo.hasUnlimitedLines;

    return ScenarioSelectorState(
      scenarios: [...Scenario.builtIns, ...customScenarios],
      characters: characters,
      remainingLines: remaining,
      hasUnlimited: hasUnlimited,
    );
  }

  Future<void> refresh() async {
    state = const AsyncLoading<ScenarioSelectorState>().copyWithPrevious(state);
    state = await AsyncValue.guard(() => build());
  }
}

final scenarioSelectorControllerProvider =
    AsyncNotifierProvider<ScenarioSelectorController, ScenarioSelectorState>(
  ScenarioSelectorController.new,
);
