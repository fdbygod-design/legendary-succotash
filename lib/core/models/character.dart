/// A persisted AI character derived from a Casting Sheet.
///
/// The model layer stays free of Firestore types; repositories convert
/// `Timestamp` values to plain [DateTime]s before constructing a [Character].
class Character {
  final String id;
  final String name;
  final String vocalCadence;
  final String backstory;
  final String secrets;
  final String motivation;
  final String? avatarUrl;
  final DateTime createdAt;

  const Character({
    required this.id,
    required this.name,
    required this.vocalCadence,
    required this.backstory,
    required this.secrets,
    required this.motivation,
    this.avatarUrl,
    required this.createdAt,
  });

  /// Builds a [Character] from a Firestore-style map. `createdAt` may arrive
  /// as an ISO-8601 string, epoch milliseconds, or a pre-converted
  /// [DateTime] (repositories normalize `Timestamp` before calling).
  factory Character.fromMap(String id, Map<String, dynamic> map) {
    return Character(
      id: id,
      name: (map['name'] ?? '') as String,
      vocalCadence: (map['vocalCadence'] ?? '') as String,
      backstory: (map['backstory'] ?? '') as String,
      secrets: (map['secrets'] ?? '') as String,
      motivation: (map['motivation'] ?? '') as String,
      avatarUrl: map['avatarUrl'] as String?,
      createdAt: parseCreatedAt(map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'vocalCadence': vocalCadence,
        'backstory': backstory,
        'secrets': secrets,
        'motivation': motivation,
        if (avatarUrl != null) 'avatarUrl': avatarUrl,
        'createdAt': createdAt.toIso8601String(),
      };

  Character copyWith({
    String? id,
    String? name,
    String? vocalCadence,
    String? backstory,
    String? secrets,
    String? motivation,
    String? avatarUrl,
    DateTime? createdAt,
  }) {
    return Character(
      id: id ?? this.id,
      name: name ?? this.name,
      vocalCadence: vocalCadence ?? this.vocalCadence,
      backstory: backstory ?? this.backstory,
      secrets: secrets ?? this.secrets,
      motivation: motivation ?? this.motivation,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Compact persona block injected into the LLM system framing.
  String get personaBrief {
    final parts = <String>[
      'Name: $name',
      'Vocal cadence: $vocalCadence',
      'Backstory: $backstory',
      'Motivation: $motivation',
    ];
    if (secrets.trim().isNotEmpty) parts.add('Secrets: $secrets');
    return parts.join('\n');
  }

  static DateTime parseCreatedAt(Object? raw) {
    if (raw is DateTime) return raw;
    if (raw is int) return DateTime.fromMillisecondsSinceEpoch(raw);
    if (raw is String && raw.isNotEmpty) {
      return DateTime.tryParse(raw) ?? DateTime.now();
    }
    return DateTime.now();
  }
}
