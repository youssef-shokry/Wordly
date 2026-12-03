import 'dart:async';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// Keeps the user's profile photo on the phone (one photo per account).
///
/// [photo] holds the current image file, or null when the user has no photo.
/// Every avatar in the app listens to it, so changing the photo updates the
/// app bar, the drawer, Settings and Edit Profile at once.
class ProfilePhotoService {
  ProfilePhotoService._();
  static final ProfilePhotoService instance = ProfilePhotoService._();

  final ValueNotifier<File?> _photo = ValueNotifier<File?>(null);

  /// The current photo. Reading it also starts the auth listener, so it
  /// works even if [init] was never called from main().
  ValueNotifier<File?> get photo {
    init();
    return _photo;
  }

  StreamSubscription<User?>? _subscription;
  String? _uid;

  /// Call once after Firebase is initialized. Loads the photo of whoever is
  /// signed in and clears it on logout.
  void init() {
    _subscription ??= FirebaseAuth.instance.authStateChanges().listen((user) {
      _uid = user?.uid;
      if (user == null) {
        _photo.value = null;
      } else {
        _load(user.uid);
      }
    });
  }

  Future<Directory> _folder(String uid) async {
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory('${base.path}/profile_photos/$uid');
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  Future<List<File>> _files(Directory dir) async {
    final files = dir.listSync().whereType<File>().toList()
      ..sort((a, b) => a.path.compareTo(b.path));
    return files;
  }

  Future<void> _load(String uid) async {
    final files = await _files(await _folder(uid));
    // The user may have logged out / switched while we were reading.
    if (_uid != uid) return;
    _photo.value = files.isEmpty ? null : files.last;
  }

  /// Copies [source] into the app folder and makes it the profile photo.
  Future<void> save(File source) async {
    init();
    final uid = _uid ?? FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final dir = await _folder(uid);
    // New file name every time, so Flutter never shows a cached old image.
    final dest = File(
      '${dir.path}/photo_${DateTime.now().millisecondsSinceEpoch}.jpg',
    );
    await source.copy(dest.path);
    for (final old in await _files(dir)) {
      if (old.path != dest.path) await old.delete();
    }
    _photo.value = dest;
  }

  /// Deletes the profile photo (the empty avatar is shown again).
  Future<void> remove() async {
    final uid = _uid ?? FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    final dir = await _folder(uid);
    for (final file in await _files(dir)) {
      await file.delete();
    }
    _photo.value = null;
  }
}
