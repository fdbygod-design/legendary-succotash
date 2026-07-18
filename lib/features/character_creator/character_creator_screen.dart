import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:folio_studio/app/theme.dart';
import 'package:folio_studio/core/models/casting_sheet.dart';
import 'package:folio_studio/features/character_creator/character_creator_controller.dart';
import 'package:go_router/go_router.dart';

class CharacterCreatorScreen extends ConsumerWidget {
  const CharacterCreatorScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(characterCreatorControllerProvider);
    final notifier = ref.read(characterCreatorControllerProvider.notifier);
    final sheet = state.sheet;

    return Scaffold(
      appBar: AppBar(title: const Text('New Actor Profile')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _AvatarPicker(
                path: sheet.avatarPath,
                onTap: notifier.pickAvatar,
              ),
              const SizedBox(height: 24),
              _Field(
                label: 'Name',
                hint: 'e.g. Cassius Vale',
                initialValue: sheet.name,
                errorText: state.fieldErrors[CastingSheetField.name.name],
                onChanged: (v) => notifier.updateField(CastingSheetField.name, v),
              ),
              const SizedBox(height: 16),
              _Field(
                label: 'Vocal Cadence',
                hint: 'Describe how they speak — tempo, texture, tells.',
                initialValue: sheet.vocalCadence,
                maxLines: 2,
                errorText: state.fieldErrors[CastingSheetField.vocalCadence.name],
                onChanged: (v) =>
                    notifier.updateField(CastingSheetField.vocalCadence, v),
              ),
              const SizedBox(height: 16),
              _Field(
                label: 'Back-story',
                hint: 'Where do they come from? What shaped them?',
                initialValue: sheet.backstory,
                maxLines: 3,
                errorText: state.fieldErrors[CastingSheetField.backstory.name],
                onChanged: (v) =>
                    notifier.updateField(CastingSheetField.backstory, v),
              ),
              const SizedBox(height: 16),
              _Field(
                label: 'Secrets',
                hint: 'Optional. What are they hiding?',
                initialValue: sheet.secrets,
                maxLines: 2,
                errorText: state.fieldErrors[CastingSheetField.secrets.name],
                onChanged: (v) =>
                    notifier.updateField(CastingSheetField.secrets, v),
              ),
              const SizedBox(height: 16),
              _Field(
                label: 'Motivation',
                hint: 'What do they want in this scene?',
                initialValue: sheet.motivation,
                maxLines: 2,
                errorText: state.fieldErrors[CastingSheetField.motivation.name],
                onChanged: (v) =>
                    notifier.updateField(CastingSheetField.motivation, v),
              ),
              if (state.submitError != null) ...[
                const SizedBox(height: 20),
                _SubmitFailure(message: state.submitError!),
              ],
              const SizedBox(height: 28),
              ElevatedButton(
                onPressed: state.isSubmitting
                    ? null
                    : () async {
                        final ok = await notifier.submit();
                        if (ok && context.mounted) {
                          context.go('/');
                        }
                      },
                child: state.isSubmitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('CAST CHARACTER'),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _AvatarPicker extends StatelessWidget {
  const _AvatarPicker({required this.path, required this.onTap});
  final String? path;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 140,
        decoration: BoxDecoration(
          color: AppTheme.surface,
          border: Border.all(color: AppTheme.text, width: 2),
        ),
        child: path == null
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.add_a_photo, size: 30, color: AppTheme.secondary),
                  const SizedBox(height: 8),
                  Text(
                    'SET AVATAR',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                      color: AppTheme.secondary,
                    ),
                  ),
                ],
              )
            : Center(child: Text('Avatar selected', style: AppTheme.screenplayBody())),
      ),
    );
  }
}

class _Field extends StatefulWidget {
  const _Field({
    required this.label,
    required this.initialValue,
    required this.onChanged,
    this.errorText,
    this.hint,
    this.maxLines = 1,
  });

  final String label;
  final String initialValue;
  final ValueChanged<String> onChanged;
  final String? errorText;
  final String? hint;
  final int maxLines;

  @override
  State<_Field> createState() => _FieldState();
}

class _FieldState extends State<_Field> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initialValue);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      maxLines: widget.maxLines,
      onChanged: widget.onChanged,
      style: const TextStyle(fontSize: 15, color: AppTheme.text),
      decoration: InputDecoration(
        labelText: widget.label,
        hintText: widget.hint,
        errorText: widget.errorText,
      ),
    );
  }
}

class _SubmitFailure extends StatelessWidget {
  const _SubmitFailure({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.error.withValues(alpha: 0.08),
        border: Border.all(color: AppTheme.error, width: 2),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: AppTheme.error, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(fontSize: 13, color: AppTheme.error, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
