import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Where small app files (preferences, lyrics cache, imported fonts) live.
/// On macOS the documents folder is the user's own ~/Documents, which also
/// asks for permission, so Application Support is used there.
Future<Directory> appFilesDirectory() => Platform.isMacOS
    ? getApplicationSupportDirectory()
    : getApplicationDocumentsDirectory();

/// The user's Music folder on Windows, from the process environment.
String windowsMusicFolder(Map<String, String> env) {
  final profile = env['USERPROFILE'];
  if (profile != null && profile.isNotEmpty) return '$profile\\Music';
  return '${env['HOMEDRIVE'] ?? 'C:'}${env['HOMEPATH'] ?? ''}\\Music';
}

/// The last part of [path] for display. Windows paths use `\` and drive
/// letters; everywhere else this keeps the original `split('/')` behaviour.
String displayFileName(String path, {bool? windows}) {
  if (!(windows ?? Platform.isWindows)) return path.split('/').last;
  final name = p.windows.basename(path);
  return name.isEmpty || name == p.windows.rootPrefix(path) ? path : name;
}

/// The user's Music folder on Linux, Windows or macOS. On Linux this
/// asks `xdg-user-dir`, so a renamed or translated folder is still found.
Future<String> desktopMusicFolder() async {
  if (Platform.isWindows) return windowsMusicFolder(Platform.environment);
  var path = '${Platform.environment['HOME']}/Music';
  // Finder only translates the name it shows; on disk it is always Music.
  if (Platform.isMacOS) return path;
  try {
    final result = await Process.run('xdg-user-dir', ['MUSIC']);
    final out = result.stdout.toString().trim();
    if (result.exitCode == 0 && out.isNotEmpty) path = out;
  } catch (_) {}
  return path;
}
