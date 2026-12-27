import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:isar_community/isar.dart';
import 'package:looper_player/core/services/storage/db_service.dart';
import 'package:looper_player/features/library/data/scanner/scanner.dart';
import 'package:looper_player/core/services/storage/local_json_store.dart';
import 'package:looper_player/core/utils/logger_helper.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Keeps a copy of songs streamed from another device's Wi-Fi share
/// (Looper Music <-> Looper Player, phone or Linux), so a song plays from
/// this device's own storage the next time: no re-buffering, and it still
/// plays if the other device leaves the network.
///
/// While a song first streams, the whole file is fetched once in the
/// background over the local network; later plays and seeks use the copy.
/// Only private-network share URLs are cached (never internet links), and
/// the cache is trimmed oldest-first past [maxBytes].
class ConnectLanCache {
  ConnectLanCache._();

  static final ConnectLanCache instance = ConnectLanCache._();

  static const maxBytes = 1024 * 1024 * 1024;
  static const _maxConcurrent = 2;
  static const _maxFileBytes = 400 * 1024 * 1024;

  /// Called with the song's file name once its copy is saved here.
  void Function(String fileName)? onSaved;

  Directory? _dir;
  Future<Directory?>? _dirFuture;
  final Map<String, String> _ready = {};
  final Set<String> _fetching = {};
  final List<(String, String)> _queue = [];
  HttpClient? _client;
  // The peer may send cover art before local playback starts.
  (String, List<int>)? _lastCover;

  void rememberCover(String key, List<int> bytes) {
    _lastCover = (key, bytes);
    final path = _ready[key];
    if (path != null) unawaited(_attachCover(key, path, bytes));
  }

  Future<void> _attachCover(String key, String path, List<int> bytes) async {
    try {
      if (await _index(key, path) != path) return;
      final db = DbService.isar;
      final row = await db.songs.getByPath(path);
      if (row == null || File(row.artPath ?? '').existsSync()) return;
      final art = await LibraryScanner().saveAlbumArt('connect_$key', bytes);
      if (art == null) return;
      await db.writeTxn(() async {
        final current = await db.songs.getByPath(path);
        if (current == null) return;
        current.artPath = art;
        await db.songs.put(current);
      });
    } catch (error) {
      LoggerHelper.write('Connect artwork update failed', error);
    }
  }

  final _tags = <String, Song>{};
  final _downloads = <String, Completer<void>>{};
  final _indexing = <String, Future<String?>>{};

  static String? keyForPath(String path) {
    if (p.basename(p.dirname(path)) != 'connect_lan_cache') return null;
    final key = p.basenameWithoutExtension(path);
    return _validKey(key) ? key : null;
  }

  void remember(String key, Song tags) {
    _tags.remove(key);
    _tags[key] = tags;
    if (_tags.length > 5000) _tags.remove(_tags.keys.first);
  }

  Future<void> restoreLibrary() async {
    await init();
    await _removeMissing();
    for (final entry in _ready.entries.toList()) {
      if (keyForPath(entry.value) == entry.key) {
        await _index(entry.key, entry.value);
      }
    }
  }

  Future<void> _removeMissing() async {
    final dir = _dir;
    if (dir == null) return;
    try {
      final db = DbService.isar;
      final prefix = dir.path + p.separator;
      await db.writeTxn(() async {
        final rows = await db.songs.filter().pathStartsWith(prefix).findAll();
        final missing = [
          for (final row in rows)
            if (!File(row.path).existsSync()) row.id,
        ];
        if (missing.isNotEmpty) await db.songs.deleteAll(missing);
      });
    } catch (error) {
      LoggerHelper.write('Connect cache cleanup failed', error);
    }
  }

  /// A stream can start before its complete local copy is available.
  Future<String?> libraryPath(String key) async {
    await init();
    final download = _downloads[key];
    if (download != null) await download.future;
    final path = cachedPath(key);
    if (path == null) return null;
    return _index(key, path);
  }

  Future<String?> _index(String key, String path) => _indexing.putIfAbsent(
    path,
    () => _insert(key, path).whenComplete(() {
      _indexing.remove(path);
    }),
  );

  Future<String?> _insert(String key, String path) async {
    try {
      final db = DbService.isar;
      if (_ready[key] != path) return null;
      if (await db.songs.getByPath(path) != null) return path;
      final scanned = await LibraryScanner().readCachedSong(File(path));
      final tags = _tags[key];
      final song =
          scanned ??
          (Song()
            ..path = path
            ..title = 'Shared song'
            ..dateAdded = DateTime.now());
      if (tags != null) {
        song.title = tags.title;
        song.artist = tags.artist ?? song.artist;
        song.album = tags.album ?? song.album;
        song.duration = tags.duration ?? song.duration;
        song.artPath ??= tags.artPath;
      } else if (song.title == key) {
        song.title = 'Shared song ${key.substring(0, 6)}';
      }
      return await db.writeTxn<String?>(() async {
        if (_ready[key] != path || !File(path).existsSync()) return null;
        if (await db.songs.getByPath(path) != null) return path;
        final matches = await db.songs
            .filter()
            .titleEqualTo(song.title, caseSensitive: false)
            .findAll();
        for (final other in matches) {
          if (song.duration != null &&
              other.duration != null &&
              (other.duration! - song.duration!).abs() <= 2000 &&
              other.artist?.toLowerCase() == song.artist?.toLowerCase() &&
              File(other.path).existsSync()) {
            return other.path;
          }
        }
        await db.songs.put(song);
        return path;
      });
    } catch (error) {
      LoggerHelper.write('Connect cache indexing failed', error);
      return null;
    }
  }

  Future<Directory?> _directory() => _dirFuture ??= () async {
    try {
      final base = await getApplicationCacheDirectory();
      final dir = Directory(p.join(base.path, 'connect_lan_cache'));
      await dir.create(recursive: true);
      for (final entity in dir.listSync()) {
        if (entity is! File) continue;
        final name = p.basename(entity.path);
        if (name.endsWith('.part')) {
          try {
            entity.deleteSync();
          } catch (_) {}
          continue;
        }
        final dot = name.indexOf('.');
        _ready[dot < 0 ? name : name.substring(0, dot)] = entity.path;
      }
      return _dir = dir;
    } catch (error) {
      LoggerHelper.write('Connect LAN cache unavailable', error);
      return null;
    }
  }();

  static const _pref = 'connect_cache_songs_v1';
  final enabled = ValueNotifier(true);
  final usage = ValueNotifier<(int, int)?>(null);
  Future<void>? _initialization;
  int _generation = 0;

  Future<void> init() => _initialization ??= _load();

  Future<void> _load() async {
    enabled.value = await LocalJsonStore.read(_pref) != false;
    await _directory();
    refreshUsage();
  }

  Future<void> setEnabled(bool value) async {
    await init();
    enabled.value = value;
    if (!value) _cancelPending();
    await LocalJsonStore.write(_pref, value);
  }

  void _cancelPending() {
    _generation++;
    for (final entry in _queue) {
      _downloads.remove(entry.$1)?.complete();
    }
    _queue.clear();
    _client?.close(force: true);
    _client = null;
  }

  void refreshUsage() {
    var bytes = 0;
    _ready.removeWhere((_, path) {
      final stat = File(path).statSync();
      if (stat.type != FileSystemEntityType.file) return true;
      bytes += stat.size;
      return false;
    });
    usage.value = (_ready.length, bytes);
  }

  static bool _isLanUrl(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null || uri.scheme != 'http') return false;
    final host = uri.host;
    if (host.startsWith('192.168.') || host.startsWith('10.')) return true;
    final parts = host.split('.');
    final second = parts.length == 4 && parts[0] == '172'
        ? int.tryParse(parts[1])
        : null;
    return second != null && second >= 16 && second <= 31;
  }

  static bool _validKey(String key) =>
      RegExp(r'^[a-f0-9]{16,64}$').hasMatch(key);

  /// The local copy of [trackKey], if it was cached already.
  String? cachedPath(String trackKey) {
    final path = _ready[trackKey];
    if (path == null) return null;
    if (File(path).existsSync()) {
      // Touch it so trimming keeps recently played songs.
      unawaited(
        File(path).setLastModified(DateTime.now()).catchError((Object _) {}),
      );
      return path;
    }
    _ready.remove(trackKey);
    unawaited(_removeMissing());
    return null;
  }

  /// What to open for a song shared by another device: the cached copy, or
  /// [url] while the copy downloads in the background.
  String? sourceFor(String trackKey, String? url) {
    final cached = cachedPath(trackKey);
    if (cached != null) return cached;
    if (url != null) fetch(trackKey, url);
    return url;
  }

  /// Starts caching [url] as [trackKey] (no-op if cached or not on the LAN).
  void fetch(String trackKey, String url) {
    unawaited(_enqueue(trackKey, url));
  }

  Future<void> _enqueue(String trackKey, String url) async {
    await init();
    if (!enabled.value) return;
    if (!_validKey(trackKey) || !_isLanUrl(url)) return;
    if (_ready.containsKey(trackKey) || _fetching.contains(trackKey)) return;
    if (_queue.any((entry) => entry.$1 == trackKey)) return;
    _downloads[trackKey] = Completer<void>();
    _queue.add((trackKey, url));
    _pump();
  }

  void _pump() {
    while (_fetching.length < _maxConcurrent && _queue.isNotEmpty) {
      final (key, url) = _queue.removeAt(0);
      _fetching.add(key);
      unawaited(
        _download(key, url).whenComplete(() {
          _downloads.remove(key)?.complete();
          _fetching.remove(key);
          _pump();
        }),
      );
    }
  }

  Future<void> _download(String key, String url) async {
    final generation = _generation;
    final dir = await _directory();
    if (dir == null || generation != _generation) return;
    final uri = Uri.parse(url);
    final ext = p.extension(uri.pathSegments.last);
    final safeExt = RegExp(r'^\.[A-Za-z0-9]{1,5}$').hasMatch(ext) ? ext : '';
    final part = File(p.join(dir.path, '$key.part'));
    final client = _client ??= HttpClient()
      ..connectionTimeout = const Duration(seconds: 8);
    try {
      final request = await client.getUrl(uri);
      final response = await request.close().timeout(
        const Duration(seconds: 15),
      );
      if (response.statusCode != HttpStatus.ok ||
          response.contentLength > _maxFileBytes) {
        await response.drain<void>();
        return;
      }
      final sink = part.openWrite();
      var received = 0;
      try {
        await for (final chunk in response.timeout(
          const Duration(seconds: 30),
        )) {
          received += chunk.length;
          if (received > _maxFileBytes)
            throw const FileSystemException('Too large');
          sink.add(chunk);
        }
      } finally {
        await sink.close();
      }
      if (response.contentLength >= 0 && received != response.contentLength) {
        throw const FileSystemException('Incomplete download');
      }
      final target = p.join(dir.path, '$key$safeExt');
      if (generation != _generation) {
        await part.delete();
        return;
      }
      part.renameSync(target);
      _ready[key] = target;
      await _trim(dir);
      refreshUsage();
      final cover = _lastCover;
      if (cover != null && cover.$1 == key) {
        unawaited(_attachCover(key, target, cover.$2));
      } else {
        unawaited(_index(key, target));
      }
      onSaved?.call(p.basenameWithoutExtension(uri.pathSegments.last));
    } catch (error) {
      LoggerHelper.write('Connect LAN cache: could not cache a song', error);
      try {
        if (part.existsSync()) part.deleteSync();
      } catch (_) {}
    }
  }

  Future<void> _trim(Directory dir) async {
    try {
      final files =
          dir
              .listSync()
              .whereType<File>()
              .where((file) => !file.path.endsWith('.part'))
              .map((file) => (file, file.statSync()))
              .toList()
            ..sort((a, b) => b.$2.modified.compareTo(a.$2.modified));
      var total = 0;
      var removed = false;
      for (final (file, stat) in files) {
        total += stat.size;
        if (total <= maxBytes) continue;
        final name = p.basename(file.path);
        final dot = name.indexOf('.');
        file.deleteSync();
        _ready.remove(dot < 0 ? name : name.substring(0, dot));
        removed = true;
      }
      if (removed) await _removeMissing();
    } catch (_) {}
  }

  Future<void> clear() async {
    await init();
    _cancelPending();
    for (final path in _ready.values) {
      try {
        File(path).deleteSync();
      } on FileSystemException catch (error) {
        LoggerHelper.write('Could not remove cached song', error);
      }
    }
    refreshUsage();
    await _removeMissing();
  }
}
