import 'dart:async';
import 'dart:io';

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

  /// Loads the cache index; call once at startup (cheap).
  Future<void> init() async => _directory();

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

  static bool _validKey(String key) => RegExp(r'^[a-f0-9]{16,64}$').hasMatch(key);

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
    if (!_validKey(trackKey) || !_isLanUrl(url)) return;
    if (_ready.containsKey(trackKey) || _fetching.contains(trackKey)) return;
    if (_queue.any((entry) => entry.$1 == trackKey)) return;
    _queue.add((trackKey, url));
    _pump();
  }

  void _pump() {
    while (_fetching.length < _maxConcurrent && _queue.isNotEmpty) {
      final (key, url) = _queue.removeAt(0);
      _fetching.add(key);
      unawaited(
        _download(key, url).whenComplete(() {
          _fetching.remove(key);
          _pump();
        }),
      );
    }
  }

  Future<void> _download(String key, String url) async {
    final dir = await _directory();
    if (dir == null) return;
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
          if (received > _maxFileBytes) throw const FileSystemException('Too large');
          sink.add(chunk);
        }
      } finally {
        await sink.close();
      }
      if (response.contentLength >= 0 && received != response.contentLength) {
        throw const FileSystemException('Incomplete download');
      }
      final target = p.join(dir.path, '$key$safeExt');
      await part.rename(target);
      _ready[key] = target;
      unawaited(_trim(dir));
      onSaved?.call(
        p.basenameWithoutExtension(uri.pathSegments.last),
      );
    } catch (error) {
      LoggerHelper.write('Connect LAN cache: could not cache a song', error);
      try {
        if (part.existsSync()) part.deleteSync();
      } catch (_) {}
    }
  }

  Future<void> _trim(Directory dir) async {
    try {
      final files = dir
          .listSync()
          .whereType<File>()
          .where((file) => !file.path.endsWith('.part'))
          .map((file) => (file, file.statSync()))
          .toList()
        ..sort((a, b) => b.$2.modified.compareTo(a.$2.modified));
      var total = 0;
      for (final (file, stat) in files) {
        total += stat.size;
        if (total <= maxBytes) continue;
        final name = p.basename(file.path);
        final dot = name.indexOf('.');
        _ready.remove(dot < 0 ? name : name.substring(0, dot));
        file.deleteSync();
      }
    } catch (_) {}
  }

  /// Bytes used by cached songs (for the settings screen).
  Future<int> sizeBytes() async {
    final dir = await _directory();
    if (dir == null) return 0;
    var total = 0;
    for (final file in dir.listSync().whereType<File>()) {
      total += file.lengthSync();
    }
    return total;
  }

  Future<void> clear() async {
    final dir = await _directory();
    _queue.clear();
    if (dir == null) return;
    for (final file in dir.listSync().whereType<File>()) {
      final key = p.basenameWithoutExtension(file.path);
      if (_fetching.contains(key)) continue;
      try {
        file.deleteSync();
      } catch (_) {}
    }
    _ready.removeWhere((key, _) => !_fetching.contains(key));
  }
}
