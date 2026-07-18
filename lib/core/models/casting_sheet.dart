import 'package:folio_studio/core/models/character.dart';

/// Mutable form-state model for the Character Creator "Casting Sheet".
///
/// Holds the in-progress field values and surfaces field-level validation
/// error strings so the screen can render red inline text under each input.
class CastingSheet {
  final String name;
  final String vocalCadence;
  final String backstory;
  final String secrets;
  final String motivation;
  final String? avatarPath;

  const CastingSheet({
    this.name = '',
    this.vocalCadence = '',
    this.backstory = '',
    this.secrets = '',
    this.motivation = '',
    this.avatarPath,
  });

  CastingSheet copyWith({
    String? name,
    String? vocalCadence,
    String? backstory,
    String? secrets,
    String? motivation,
    String? avatarPath,
    bool clearAvatar = false,
  }) {
    return CastingSheet(
      name: name ?? this.name,
      vocalCadence: vocalCadence ?? this.vocalCadence,
      backstory: backstory ?? this.backstory,
      secrets: secrets ?? this.secrets,
      motivation: motivation ?? this.motivation,
      avatarPath: clearAvatar ? null : (avatarPath ?? this.avatarPath),
    );
  }

  /// Field-level validation. Returns a map of field key -> error string, where
  /// a `null` value means the field passes. An empty map means the whole sheet
  /// is valid.
  Map<String, String?> validate() {
    return {
      CastingSheetField.name.name: _validateName(name),
      CastingSheetField.vocalCadence.name: _validateVocalCadence(vocalCadence),
      CastingSheetField.backstory.name: _validateBackstory(backstory),
      CastingSheetField.secrets.name: null,
      CastingSheetField.motivation.name: _validateMotivation(motivation),
    };
  }

  bool get isValid => validate().values.every((e) => e == null);

  Character toCharacter({required String id, String? avatarUrl}) {
    return Character(
      id: id,
      name: name.trim(),
      vocalCadence: vocalCadence.trim(),
      backstory: backstory.trim(),
      secrets: secrets.trim(),
      motivation: motivation.trim(),
      avatarUrl: avatarUrl,
      createdAt: DateTime.now(),
    );
  }

  static String? _validateName(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return 'Name is required.';
    if (trimmed.length < 2) return 'Name must be at least 2 characters.';
    if (trimmed.length > 48) return 'Name must be 48 characters or fewer.';
    return null;
  }

  static String? _validateVocalCadence(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return 'Describe how this character speaks.';
    if (trimmed.length < 4) return 'Add a little more cadence detail.';
    return null;
  }

  static String? _validateBackstory(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return 'Backstory is required.';
    if (trimmed.length < 12) return 'Give the backstory a sentence or two.';
    return null;
  }

  static String? _validateMotivation(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return 'What does this character want?';
    return null;
  }
}

/// Stable keys for field-level error lookups in the screen.
enum CastingSheetField {
  name,
  vocalCadence,
  backstory,
  secrets,
  motivation,
  avatar,
}
