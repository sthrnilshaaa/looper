import 'dart:convert';
import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// A tiny per-key JSON file store for small, non-critical UI state that
/// doesn't belong in the Isar schema - custom EQ presets, excluded scan
/// folders, recent searches. Keeping this data here instead of adding
/// fields to the Isar `AppSettings` collection means it never needs a
/// schema migration; losing a file here (a fresh install, a cleared cache)
/// only costs a small convenience, never library data.
///
/// Mirrors the existing LyricsCache pattern: one file per key under the
/// app's documents directory (or Linux app support if XDG Documents is
/// unavailable), best-effort read/write by default.
class LocalJsonStore {
  static const connectNotificationSkips = 'connect_notification_skips';
  static Directory? _dir;
  static final Map<String, dynamic> _memoryCache = {};
  static final Map<String, Future<void>> _writeChains = {};
  static int _temporaryFileSequence = 0;

  static Future<Directory> _getDir() async {
    if (_dir != null) return _dir!;
    if (Platform.isLinux) {
      try {
        final documents = await getApplicationDocumentsDirectory();
        final dir = Directory(p.join(documents.path, 'local_prefs'));
        await dir.create(recursive: true);
        return _dir = dir;
      } catch (_) {
        // path_provider_linux depends on `xdg-user-dir` for Documents and
        // returns no directory when that utility is unavailable. Use the
        // persistent XDG data directory instead of silently losing writes.
        final support = await getApplicationSupportDirectory();
        final dir = Directory(p.join(support.path, 'local_prefs'));
        await dir.create(recursive: true);
        return _dir = dir;
      }
    }
    final appDir = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(appDir.path, 'local_prefs'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return _dir = dir;
  }

  /// Initializes the store and preloads critical startup keys into memory.
  static Future<void> init([
    List<String> preloadKeys = const [
      'has_completed_setup_v1',
      connectNotificationSkips,
    ],
  ]) async {
    try {
      final dir = await _getDir();
      for (final key in preloadKeys) {
        final file = File(p.join(dir.path, '$key.json'));
        if (await file.exists()) {
          try {
            final content = await file.readAsString();
            _memoryCache[key] = jsonDecode(content);
          } catch (_) {}
        }
      }
    } catch (_) {}
  }

  /// Synchronous read from memory cache if preloaded or previously read/written.
  static dynamic readSync(String key) => _memoryCache[key];

  /// Reads the JSON value stored under [key], or null if it's missing or
  /// unreadable. Checks in-memory cache first.
  static Future<dynamic> read(String key, {bool throwOnError = false}) async {
    if (_memoryCache.containsKey(key)) {
      return _memoryCache[key];
    }
    try {
      final dir = await _getDir();
      final file = File(p.join(dir.path, '$key.json'));
      if (!await file.exists()) return null;
      final val = jsonDecode(await file.readAsString());
      _memoryCache[key] = val;
      return val;
    } catch (e) {
      if (throwOnError) rethrow;
      return null;
    }
  }

  /// Writes [value] (anything `jsonEncode` supports) under [key].
  static Future<void> write(
    String key,
    dynamic value, {
    bool throwOnError = false,
  }) async {
    _memoryCache[key] = value;
    final previous = _writeChains[key] ?? Future<void>.value();
    final write = previous.catchError((Object _) {}).then((_) async {
      File? temporary;
      try {
        final dir = await _getDir();
        final file = File(p.join(dir.path, '$key.json'));
        temporary = File(
          p.join(
            dir.path,
            '.$key.${DateTime.now().microsecondsSinceEpoch}.'
            '${_temporaryFileSequence++}.tmp',
          ),
        );
        await temporary.writeAsString(jsonEncode(value), flush: true);
        // The temporary file lives beside the destination, so rename is an
        // atomic replacement on the app's Android/Linux filesystems.
        await temporary.rename(file.path);
      } catch (_) {
        try {
          if (temporary != null && await temporary.exists()) {
            await temporary.delete();
          }
        } catch (_) {}
        if (throwOnError) rethrow;
        // Best-effort, like LyricsCache - losing a convenience snapshot
        // should not interrupt playback.
      }
    });
    _writeChains[key] = write;
    await write;
    if (identical(_writeChains[key], write)) _writeChains.remove(key);
  }

  /// Deletes the file stored under [key].
  static Future<void> delete(String key) async {
    _memoryCache.remove(key);
    try {
      final dir = await _getDir();
      final file = File(p.join(dir.path, '$key.json'));
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {}
  }
}
