import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:folio_studio/core/models/casting_sheet.dart';
import 'package:folio_studio/core/models/character.dart';
import 'package:folio_studio/core/services/storage_service.dart';

/// Firestore CRUD for custom cast characters (users/{uid}/characters).
/// Validates the casting sheet before write and uploads the avatar via
/// [StorageService], surfacing field-level errors when validation fails.
class CharacterRepository {
  CharacterRepository(this._firestore, this._storage);

  final FirebaseFirestore _firestore;
  final StorageService _storage;

  CollectionReference<Map<String, dynamic>> _ref(String uid) =>
      _firestore.collection('users/$uid/characters');

  Future<List<Character>> fetchCharacters(String uid) async {
    final snap = await _ref(uid)
        .orderBy('createdAt', descending: true)
        .get(const GetOptions(source: Source.serverAndCache));
    return snap.docs.map(_toCharacter).toList();
  }

  Stream<List<Character>> watchCharacters(String uid) {
    return _ref(uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(_toCharacter).toList());
  }

  /// Validates the casting sheet, uploads the avatar (if selected), and
  /// persists the character. Throws [InvalidCastingSheet] carrying field-level
  /// error strings if validation fails.
  Future<String> saveCharacter({
    required String uid,
    required CastingSheet sheet,
  }) async {
    final errors = sheet.validate();
    if (errors.values.any((e) => e != null)) {
      throw InvalidCastingSheet(errors);
    }

    String? avatarUrl;
    final avatarPath = sheet.avatarPath;
    if (avatarPath != null && avatarPath.isNotEmpty) {
      final file = File(avatarPath);
      if (await file.exists()) {
        avatarUrl = await _storage.uploadAvatar(uid: uid, file: file);
      }
    }

    final character = sheet.toCharacter(id: '', avatarUrl: avatarUrl);
    final doc = await _ref(uid).add({
      ...character.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });
    return doc.id;
  }

  Future<void> deleteCharacter(String uid, String characterId) async {
    await _ref(uid).doc(characterId).delete();
  }

  Character _toCharacter(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = Map<String, dynamic>.from(doc.data());
    data['createdAt'] = _normalizeTimestamp(data['createdAt']);
    return Character.fromMap(doc.id, data);
  }

  DateTime _normalizeTimestamp(Object? raw) {
    if (raw is Timestamp) return raw.toDate();
    return Character.parseCreatedAt(raw);
  }
}

/// Thrown when a casting sheet fails validation; carries the per-field error
/// map so the screen can render red text under each invalid input.
class InvalidCastingSheet implements Exception {
  const InvalidCastingSheet(this.errors);

  final Map<String, String?> errors;

  @override
  String toString() => 'InvalidCastingSheet: $errors';
}
