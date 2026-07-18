import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:folio_studio/core/models/casting_sheet.dart';
import 'package:folio_studio/core/providers.dart';

class CharacterCreatorState {
  const CharacterCreatorState({
    required this.sheet,
    required this.fieldErrors,
    this.isSubmitting = false,
    this.submitError,
    this.submitted = false,
  });

  final CastingSheet sheet;
  final Map<String, String?> fieldErrors;
  final bool isSubmitting;
  final String? submitError;
  final bool submitted;

  factory CharacterCreatorState.initial() {
    const sheet = CastingSheet();
    return CharacterCreatorState(sheet: sheet, fieldErrors: sheet.validate());
  }

  CharacterCreatorState copyWith({
    CastingSheet? sheet,
    Map<String, String?>? fieldErrors,
    bool? isSubmitting,
    String? submitError,
    bool? submitted,
    bool clearSubmitError = false,
  }) {
    return CharacterCreatorState(
      sheet: sheet ?? this.sheet,
      fieldErrors: fieldErrors ?? this.fieldErrors,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      submitError: clearSubmitError ? null : (submitError ?? this.submitError),
      submitted: submitted ?? this.submitted,
    );
  }
}

class CharacterCreatorController extends Notifier<CharacterCreatorState> {
  @override
  CharacterCreatorState build() => CharacterCreatorState.initial();

  void updateField(CastingSheetField field, String value) {
    final sheet = _applyField(state.sheet, field, value);
    state = state.copyWith(sheet: sheet, fieldErrors: sheet.validate());
  }

  Future<void> pickAvatar() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.image);
    final path = result?.files.single.path;
    if (path != null && path.isNotEmpty) {
      final sheet = state.sheet.copyWith(avatarPath: path);
      state = state.copyWith(sheet: sheet, fieldErrors: sheet.validate());
    }
  }

  /// Validates, uploads the avatar, and persists the character. Returns true on
  /// success so the screen can navigate back; surfaces field + submit errors.
  Future<bool> submit() async {
    final errors = state.sheet.validate();
    if (errors.values.any((e) => e != null)) {
      state = state.copyWith(
        fieldErrors: errors,
        submitError: 'Please fix the highlighted fields before casting.',
      );
      return false;
    }

    state = state.copyWith(isSubmitting: true, clearSubmitError: true);
    try {
      final uid = await ref.read(authUidProvider.future);
      await ref.read(characterRepositoryProvider).saveCharacter(
            uid: uid,
            sheet: state.sheet,
          );
      await ref
          .read(analyticsServiceProvider)
          .trackEvent('character_created');
      state = state.copyWith(isSubmitting: false, submitted: true);
      return true;
    } catch (e) {
      state = state.copyWith(
        isSubmitting: false,
        submitError: 'Could not save this character: $e',
      );
      return false;
    }
  }

  CastingSheet _applyField(
    CastingSheet sheet,
    CastingSheetField field,
    String value,
  ) {
    switch (field) {
      case CastingSheetField.name:
        return sheet.copyWith(name: value);
      case CastingSheetField.vocalCadence:
        return sheet.copyWith(vocalCadence: value);
      case CastingSheetField.backstory:
        return sheet.copyWith(backstory: value);
      case CastingSheetField.secrets:
        return sheet.copyWith(secrets: value);
      case CastingSheetField.motivation:
        return sheet.copyWith(motivation: value);
      case CastingSheetField.avatar:
        return sheet;
    }
  }
}

final characterCreatorControllerProvider =
    NotifierProvider<CharacterCreatorController, CharacterCreatorState>(
  CharacterCreatorController.new,
);
