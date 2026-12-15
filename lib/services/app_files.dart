import 'dart:io';

/// The app's documents folder, set when the app starts (null in tests).
String? documentsPath;

/// iOS moves the app's folder when it is updated or reinstalled, so a full
/// path saved earlier may point nowhere although the file is still there.
/// Finds it by name in today's documents folder.
String currentPath(String saved) {
  final dir = documentsPath;
  if (dir == null || saved.startsWith(dir) || File(saved).existsSync()) return saved;
  final here = '$dir/${saved.split('/').last}';
  return File(here).existsSync() ? here : saved;
}
