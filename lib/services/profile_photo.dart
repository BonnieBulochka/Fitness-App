import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../data/providers.dart';

/// The profile picture: a file in the app's private documents folder. Only
/// its name is stored (the folder path can change between app updates).
/// It stays on this phone; photos sync in phase 2.
class ProfilePhotoNotifier extends Notifier<String?> {
  static const key = 'profile_photo';

  @override
  String? build() => ref.read(localStoreProvider).readObject(key)?['file'] as String?;

  /// Copies [path] into the app and makes it the profile picture.
  Future<void> set(String path) async {
    final dir = await getApplicationDocumentsDirectory();
    final name = 'profile_${DateTime.now().millisecondsSinceEpoch}.jpg';
    await File(path).copy('${dir.path}/$name');
    await _deleteOld(dir);
    ref.read(localStoreProvider).writeObject(key, {'file': name});
    state = name;
  }

  Future<void> clear() async {
    if (state != null) {
      try {
        await _deleteOld(await getApplicationDocumentsDirectory());
      } catch (_) {}
    }
    ref.read(localStoreProvider).writeObject(key, null);
    state = null;
  }

  Future<void> _deleteOld(Directory dir) async {
    final old = state;
    if (old == null) return;
    try {
      await File('${dir.path}/$old').delete();
    } catch (_) {}
  }
}

final profilePhotoProvider = NotifierProvider<ProfilePhotoNotifier, String?>(ProfilePhotoNotifier.new);

/// Full path of the profile picture, or null.
final profilePhotoFileProvider = FutureProvider<String?>((ref) async {
  final name = ref.watch(profilePhotoProvider);
  if (name == null) return null;
  final path = '${(await getApplicationDocumentsDirectory()).path}/$name';
  return File(path).existsSync() ? path : null;
});
