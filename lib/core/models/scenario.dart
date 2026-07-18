/// A cinematic scenario the user can step into to co-write.
///
/// Built-in scenarios ship with the app; custom scenarios originate from the
/// Character Creator. Both are rendered identically in the selector grid.
class Scenario {
  final String id;
  final String title;
  final ScenarioGenre genre;
  final String setting;
  final String? coverArtRef;
  final bool isBuiltIn;

  const Scenario({
    required this.id,
    required this.title,
    required this.genre,
    required this.setting,
    this.coverArtRef,
    this.isBuiltIn = false,
  });

  factory Scenario.fromMap(String id, Map<String, dynamic> map) {
    return Scenario(
      id: id,
      title: (map['title'] ?? '') as String,
      genre: ScenarioGenre.fromName(map['genre'] as String?),
      setting: (map['setting'] ?? '') as String,
      coverArtRef: map['coverArtRef'] as String?,
      isBuiltIn: (map['isBuiltIn'] ?? false) as bool,
    );
  }

  Map<String, dynamic> toMap() => {
        'title': title,
        'genre': genre.name,
        'setting': setting,
        if (coverArtRef != null) 'coverArtRef': coverArtRef,
        'isBuiltIn': isBuiltIn,
      };

  Scenario copyWith({
    String? id,
    String? title,
    ScenarioGenre? genre,
    String? setting,
    String? coverArtRef,
    bool? isBuiltIn,
  }) {
    return Scenario(
      id: id ?? this.id,
      title: title ?? this.title,
      genre: genre ?? this.genre,
      setting: setting ?? this.setting,
      coverArtRef: coverArtRef ?? this.coverArtRef,
      isBuiltIn: isBuiltIn ?? this.isBuiltIn,
    );
  }

  /// Editorial seed scenarios shipped with the app (PRD examples).
  static const List<Scenario> builtIns = [
    Scenario(
      id: 'builtin_neonoir_detective',
      title: 'Neo-Noir Detective Desk',
      genre: ScenarioGenre.neoNoir,
      setting:
          'A rain-streaked downtown precinct, 2:14 AM. A single desk lamp '
          'carves a cone of amber across case files and a half-drunk cup of '
          'black coffee. The city hums three stories below.',
      isBuiltIn: true,
    ),
    Scenario(
      id: 'builtin_fantasy_tavern',
      title: 'Fantasy Guild Tavern',
      genre: ScenarioGenre.fantasy,
      setting:
          'The Pickled Owlbear, a timber-and-stone guild tavern wedged '
          'between the alchemist quarter and the lower market. Quest boards '
          'line the back wall; the fire crackles under an iron cauldron.',
      isBuiltIn: true,
    ),
    Scenario(
      id: 'builtin_scifi_derelict',
      title: 'Deep Space Derelict',
      genre: ScenarioGenre.sciFi,
      setting:
          'Abandoned survey vessel ISC Meridian, outer rim. Emergency '
          'lighting pulses red across a zero-g cargo bay. The air recycler '
          'ticks, slower than it should.',
      isBuiltIn: true,
    ),
    Scenario(
      id: 'builtin_drama_courtroom',
      title: 'Closing Argument',
      genre: ScenarioGenre.drama,
      setting:
          'A wood-paneled courtroom at the end of a long trial. Late '
          'afternoon light falls in shafts through tall windows. The gallery '
          'holds its breath.',
      isBuiltIn: true,
    ),
  ];
}

/// Genres drive the selector filter bar and seed the LLM system framing.
enum ScenarioGenre {
  neoNoir,
  fantasy,
  sciFi,
  drama,
  horror,
  custom;

  static ScenarioGenre fromName(String? name) {
    return ScenarioGenre.values.firstWhere(
      (g) => g.name == name,
      orElse: () => ScenarioGenre.custom,
    );
  }

  String get label => switch (this) {
        ScenarioGenre.neoNoir => 'Neo-Noir',
        ScenarioGenre.fantasy => 'Fantasy',
        ScenarioGenre.sciFi => 'Sci-Fi',
        ScenarioGenre.drama => 'Drama',
        ScenarioGenre.horror => 'Horror',
        ScenarioGenre.custom => 'Custom',
      };
}
