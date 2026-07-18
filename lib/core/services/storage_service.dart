import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:path/path.dart' as p;

/// Uploads character avatars and exported PDF screenplays to Firebase Storage
/// under per-user paths (users/{uid}/avatars|exports), gated by storage.rules.
class StorageService {
  StorageService(this._storage);

  final FirebaseStorage _storage;

  /// Uploads a character avatar and returns its download URL.
  Future<String> uploadAvatar({
    required String uid,
    required File file,
  }) async {
    final ext = p.extension(file.path).toLowerCase();
    final ref = _storage.ref().child('users/$uid/avatars/avatar$ext');
    final snapshot = await ref.putFile(file);
    return snapshot.ref.getDownloadURL();
  }

  /// Uploads an exported screenplay PDF and returns its download URL.
  Future<String> uploadExport({
    required String uid,
    required File file,
    required String fileName,
  }) async {
    final ref = _storage.ref().child('users/$uid/exports/$fileName');
    final snapshot = await ref.putFile(file);
    return snapshot.ref.getDownloadURL();
  }
}
