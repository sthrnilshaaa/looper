import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:path/path.dart' as p;

class _SharedUpstream {
  const _SharedUpstream({
    required this.url,
    this.userAgent,
    this.headers = const {},
    this.mime,
  });

  final String url;
  final String? userAgent;
  final Map<String, String> headers;
  final String? mime;
}

/// What an online song plays from: a file here or a stream.
typedef SharedSource = ({
  String path,
  bool streamed,
  String? userAgent,
  Map<String, String> headers,
});

/// Finds a [SharedSource]. [retry] is true when the last one was refused
/// (an expired stream), so a new one is needed.
typedef SharedSourceFinder =
    Future<SharedSource> Function({required bool retry});

/// Serves local song files AND proxied online streams to paired Connect
/// devices over the LAN, so a device without the file or online resolver can
/// stream it at LAN speed with Range seeking.
///
/// Every shared item gets a random 128-bit token; the token is only ever sent
/// inside authenticated Connect messages, and [serve] answers nothing that was
/// not registered here. Turning sharing off forgets every token.
class ConnectMediaShare {
  ConnectMediaShare._();

  static final ConnectMediaShare instance = ConnectMediaShare._();

  static const _maxShared = 5000;
  static const _routePrefix = '/media/';

  final _random = Random.secure();
  final Map<String, String> _tokenByPath = {};
  final Map<String, String> _pathByToken = {};
  final Map<String, String> _tokenByUpstreamKey = {};
  final Map<String, _SharedUpstream> _upstreamByToken = {};
  final Map<String, String> _songPathToToken = {};
  final Map<String, String> _songPathToName = {};
  final Map<String, ({String songPath, String name, SharedSourceFinder find})>
  _onlineByToken = {};
  final Map<String, Future<SharedSource>> _finding = {};
  HttpClient? _proxyClient;

  bool enabled = true;
  int port = 0;
  String? _host;
  Timer? _hostTimer;

  /// Starts sharing on [serverPort]; keeps the LAN address fresh, as it can
  /// change when Wi-Fi reconnects.
  Future<void> start(int serverPort) async {
    port = serverPort;
    await _refreshHost();
    _hostTimer?.cancel();
    _hostTimer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => unawaited(_refreshHost()),
    );
  }

  void stop() {
    _hostTimer?.cancel();
    _hostTimer = null;
    port = 0;
    _host = null;
    _proxyClient?.close(force: true);
    _proxyClient = null;
    clear();
  }

  void clear() {
    _tokenByPath.clear();
    _pathByToken.clear();
    _tokenByUpstreamKey.clear();
    _upstreamByToken.clear();
    _songPathToToken.clear();
    _songPathToName.clear();
    _onlineByToken.clear();
  }

  static bool isRoute(String path) => path.startsWith(_routePrefix);

  String _mintToken() => List.generate(
    16,
    (_) => _random.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ).join();

  String? _lanUrl(String token, String name) {
    final host = _host;
    if (!enabled || port == 0 || host == null) return null;
    return 'http://$host:$port$_routePrefix$token/${Uri.encodeComponent(name)}';
  }

  /// Registers what a song (local file, cached online file, or live online
  /// HTTP stream) resolved to so paired devices can stream it over the LAN.
  String? registerResolved({
    required String songPath,
    required String resolvedPath,
    required bool streamed,
    String? userAgent,
    Map<String, String> headers = const {},
    String? name,
  }) {
    if (!enabled || songPath.isEmpty || resolvedPath.isEmpty) return null;
    if (songPath.startsWith('connect-')) return null;
    if (!streamed) {
      final url = urlFor(resolvedPath);
      final token = _tokenByPath[resolvedPath];
      if (token != null) {
        _songPathToToken[songPath] = token;
        _songPathToName[songPath] = p.basename(
          resolvedPath.replaceAll(r'\', '/'),
        );
      }
      return url;
    }
    final safeName = (name == null || name.trim().isEmpty)
        ? 'track.m4a'
        : name.replaceAll(RegExp(r'[/\\]'), '_');
    final url = urlForUpstream(
      key: songPath,
      url: resolvedPath,
      userAgent: userAgent,
      headers: headers,
      name: safeName,
    );
    final token = _tokenByUpstreamKey[songPath];
    if (token != null) {
      _songPathToToken[songPath] = token;
      _songPathToName[songPath] = safeName;
    }
    return url;
  }

  /// Returns the LAN URL for [songPath] if it is a registered local file or
  /// already-resolved online song (cached file or proxied stream).
  String? urlForSongPath(String songPath) {
    if (!enabled || port == 0 || _host == null) return null;
    final token = _songPathToToken[songPath];
    if (token != null &&
        (_pathByToken.containsKey(token) ||
            _upstreamByToken.containsKey(token))) {
      return _lanUrl(token, _songPathToName[songPath] ?? 'track.m4a');
    }
    return urlFor(songPath);
  }

  /// The URL of an online song that may not have been played yet: [find] runs
  /// when another device first asks for it.
  String? urlForOnline({
    required String songPath,
    required String name,
    required SharedSourceFinder find,
  }) {
    if (!enabled || port == 0 || _host == null) return null;
    final safeName = name.replaceAll(RegExp(r'[/\\]'), '_');
    final token = _tokenFor(songPath);
    _onlineByToken[token] = (songPath: songPath, name: safeName, find: find);
    return _lanUrl(token, safeName);
  }

  String _tokenFor(String key) {
    final known = _tokenByUpstreamKey[key];
    if (known != null) return known;
    final token = _tokenByUpstreamKey[key] = _mintToken();
    if (_tokenByUpstreamKey.length > _maxShared) {
      final removed = _tokenByUpstreamKey.remove(
        _tokenByUpstreamKey.keys.first,
      );
      _upstreamByToken.remove(removed);
      _onlineByToken.remove(removed);
    }
    return token;
  }

  /// Serves an online song from wherever it plays from right now.
  Future<void> _serveOnline(
    HttpRequest request,
    String token, {
    bool retry = false,
  }) async {
    final online = _onlineByToken[token]!;
    final SharedSource source;
    try {
      // The player and the cache ask at the same moment: look it up once.
      source = await (_finding[token] ??= online
          .find(retry: retry)
          // A block body: returning the removed future would wait on itself.
          .whenComplete(() {
            _finding.remove(token);
          }));
    } catch (_) {
      request.response.statusCode = HttpStatus.badGateway;
      await request.response.close();
      return;
    }
    if (!source.streamed) return _serveFile(request, source.path);
    urlForUpstream(
      key: online.songPath,
      url: source.path,
      userAgent: source.userAgent,
      headers: source.headers,
      name: online.name,
    );
    final upstream = _upstreamByToken[token];
    if (upstream == null) {
      request.response.statusCode = HttpStatus.notFound;
      await request.response.close();
      return;
    }
    return _serveUpstream(request, upstream, token: token, retried: retry);
  }

  /// Registers or updates a proxied HTTP stream URL for [key], reusing the
  /// same token when [key] is re-resolved (e.g. after an expired stream URL).
  String? urlForUpstream({
    required String key,
    required String url,
    String? userAgent,
    Map<String, String> headers = const {},
    String? mime,
    String name = 'track.m4a',
  }) {
    if (!enabled || port == 0 || _host == null) return null;
    final uri = Uri.tryParse(url);
    if (uri == null || (uri.scheme != 'http' && uri.scheme != 'https')) {
      return null;
    }
    final token = _tokenFor(key);
    _pathByToken.remove(token);
    _upstreamByToken[token] = _SharedUpstream(
      url: url,
      userAgent: userAgent,
      headers: Map<String, String>.from(headers),
      mime: mime,
    );
    return _lanUrl(token, name);
  }

  /// The URL a paired device can stream [filePath] from, or null when sharing
  /// is off, the server is down, or the path is not a local file.
  String? urlFor(String filePath) {
    if (!enabled || port == 0 || _host == null) return null;
    if (filePath.isEmpty ||
        filePath.contains('://') ||
        isRemoteLike(filePath)) {
      return null;
    }
    var token = _tokenByPath[filePath];
    if (token == null) {
      token = _mintToken();
      _tokenByPath[filePath] = token;
      _pathByToken[token] = filePath;
      if (_tokenByPath.length > _maxShared) {
        final oldest = _tokenByPath.keys.first;
        _pathByToken.remove(_tokenByPath.remove(oldest));
      }
    }
    return _lanUrl(token, p.basename(filePath.replaceAll(r'\', '/')));
  }

  static bool isRemoteLike(String path) =>
      path.startsWith('yt:') ||
      path.startsWith('src:') ||
      path.startsWith('connect-');

  /// Answers a GET/HEAD for a shared local file or proxied upstream stream,
  /// with Range support so the player can seek and buffer at LAN speed.
  Future<void> serve(HttpRequest request) async {
    final response = request.response;
    response.bufferOutput = false;
    Future<void> fail(int status) async {
      response.statusCode = status;
      await response.close();
    }

    if (request.method != 'GET' && request.method != 'HEAD') {
      return fail(HttpStatus.methodNotAllowed);
    }
    final segments = request.uri.pathSegments;
    if (!enabled || segments.length < 2) return fail(HttpStatus.notFound);
    final token = segments[1];
    final upstream = _upstreamByToken[token];
    if (upstream != null) {
      return _serveUpstream(request, upstream, token: token);
    }
    if (_onlineByToken.containsKey(token)) return _serveOnline(request, token);
    final filePath = _pathByToken[token];
    if (filePath == null) return fail(HttpStatus.notFound);
    return _serveFile(request, filePath);
  }

  Future<void> _serveFile(HttpRequest request, String filePath) async {
    final response = request.response;
    Future<void> fail(int status) async {
      response.statusCode = status;
      await response.close();
    }

    final file = File(filePath);
    if (!await file.exists()) return fail(HttpStatus.notFound);

    final length = await file.length();
    var start = 0;
    var end = length - 1;
    final range = request.headers.value(HttpHeaders.rangeHeader);
    final match = range == null
        ? null
        : RegExp(r'^bytes=(\d*)-(\d*)$').firstMatch(range.trim());
    if (match != null) {
      final from = match.group(1)!;
      final to = match.group(2)!;
      if (from.isEmpty && to.isNotEmpty) {
        start = max(0, length - int.parse(to));
      } else {
        start = int.tryParse(from) ?? 0;
        if (to.isNotEmpty) end = min(end, int.parse(to));
      }
      if (start > end || start >= length) {
        response.headers.set(HttpHeaders.contentRangeHeader, 'bytes */$length');
        return fail(HttpStatus.requestedRangeNotSatisfiable);
      }
      response.statusCode = HttpStatus.partialContent;
      response.headers.set(
        HttpHeaders.contentRangeHeader,
        'bytes $start-$end/$length',
      );
    }
    response.headers
      ..set(HttpHeaders.acceptRangesHeader, 'bytes')
      ..set(HttpHeaders.contentTypeHeader, _mimeFor(filePath))
      ..set(HttpHeaders.cacheControlHeader, 'no-store')
      ..contentLength = end - start + 1;
    if (request.method == 'HEAD') {
      await response.close();
      return;
    }
    try {
      await response.addStream(file.openRead(start, end + 1));
    } catch (_) {
      // The player closed the connection mid-stream (seek, track change).
    }
    try {
      await response.close();
    } catch (_) {}
  }

  Future<void> _serveUpstream(
    HttpRequest request,
    _SharedUpstream upstream, {
    required String token,
    bool retried = false,
  }) async {
    final response = request.response;
    final client = _proxyClient ??= HttpClient()
      ..autoUncompress = false
      ..connectionTimeout = const Duration(seconds: 6);
    try {
      final outReq = await client
          .openUrl(request.method, Uri.parse(upstream.url))
          .timeout(const Duration(seconds: 8));
      upstream.headers.forEach((key, value) {
        final lower = key.toLowerCase();
        if (lower == 'host' || lower == 'range' || lower == 'content-length') {
          return;
        }
        outReq.headers.set(key, value);
      });
      if (upstream.userAgent != null && upstream.userAgent!.isNotEmpty) {
        outReq.headers.set(HttpHeaders.userAgentHeader, upstream.userAgent!);
      }
      final range = request.headers.value(HttpHeaders.rangeHeader);
      if (range != null && range.isNotEmpty) {
        outReq.headers.set(HttpHeaders.rangeHeader, range);
      }
      final upRes = await outReq.close().timeout(const Duration(seconds: 10));
      const refused = [
        HttpStatus.unauthorized,
        HttpStatus.forbidden,
        HttpStatus.notFound,
        HttpStatus.gone,
      ];
      if (!retried &&
          refused.contains(upRes.statusCode) &&
          _onlineByToken.containsKey(token)) {
        // The stream's address expired: find a new one and carry on.
        await upRes.drain<void>();
        return await _serveOnline(request, token, retry: true);
      }
      response.statusCode = upRes.statusCode;
      final contentType =
          upRes.headers.value(HttpHeaders.contentTypeHeader) ?? upstream.mime;
      if (contentType != null && contentType.isNotEmpty) {
        response.headers.set(HttpHeaders.contentTypeHeader, contentType);
      }
      final contentRange = upRes.headers.value(HttpHeaders.contentRangeHeader);
      if (contentRange != null && contentRange.isNotEmpty) {
        response.headers.set(HttpHeaders.contentRangeHeader, contentRange);
      }
      final acceptRanges = upRes.headers.value(HttpHeaders.acceptRangesHeader);
      if (acceptRanges != null && acceptRanges.isNotEmpty) {
        response.headers.set(HttpHeaders.acceptRangesHeader, acceptRanges);
      } else {
        response.headers.set(HttpHeaders.acceptRangesHeader, 'bytes');
      }
      response.headers.set(HttpHeaders.cacheControlHeader, 'no-store');
      if (upRes.contentLength >= 0) {
        response.contentLength = upRes.contentLength;
      }
      if (request.method == 'HEAD') {
        await upRes.drain<void>();
        await response.close();
        return;
      }
      await response.addStream(upRes);
    } catch (_) {
      try {
        if (response.statusCode == HttpStatus.ok) {
          response.statusCode = HttpStatus.badGateway;
        }
      } catch (_) {}
    }
    try {
      await response.close();
    } catch (_) {}
  }

  static String _mimeFor(String path) =>
      switch (p.extension(path).toLowerCase()) {
        '.mp3' => 'audio/mpeg',
        '.m4a' || '.aac' || '.mp4' => 'audio/mp4',
        '.flac' => 'audio/flac',
        '.ogg' || '.oga' => 'audio/ogg',
        '.opus' => 'audio/opus',
        '.wav' => 'audio/wav',
        '.webm' => 'audio/webm',
        _ => 'application/octet-stream',
      };

  Future<void> _refreshHost() async {
    try {
      // With no local address (IPv6-only mobile data), internet links still
      // need share URLs: the other phone swaps the host for its own proxy.
      _host = await lanAddress() ?? '127.0.0.1';
    } catch (_) {}
  }

  /// The device's best private IPv4 address on the local network, skipping
  /// loopback/link-local and preferring Wi-Fi/Ethernet over Docker/VPN adapters.
  static Future<String?> lanAddress() async {
    final interfaces = await NetworkInterface.list(
      type: InternetAddressType.IPv4,
      includeLoopback: false,
    );
    return pickBestAddress([
      for (final interface in interfaces)
        for (final address in interface.addresses)
          if (!address.isLoopback)
            (name: interface.name, address: address.address),
    ]);
  }

  /// Scores candidate `(interfaceName, ipv4)` entries and returns the best LAN
  /// address, or `null` if none are available.
  static String? pickBestAddress(
    Iterable<({String name, String address})> candidates,
  ) {
    final virtual = RegExp(
      r'^(docker|br-|veth|virbr|vmnet|vboxnet|tun|tap|wg|tailscale|zt|utun|ppp|lo)',
      caseSensitive: false,
    );
    final physical = RegExp(
      r'^(wlan|wlp|eth|eno|enp|en\d|wi-fi|wifi|ethernet)',
      caseSensitive: false,
    );
    int score(({String name, String address}) c) {
      final addr = c.address;
      if (addr.startsWith('127.') || addr.startsWith('169.254.')) return -1000;
      var s = 0;
      if (virtual.hasMatch(c.name)) s -= 100;
      if (physical.hasMatch(c.name)) s += 40;
      if (addr.startsWith('192.168.')) {
        s += 30;
      } else if (addr.startsWith('10.')) {
        s += 20;
      } else if (isPrivateIPv4(addr)) {
        s += 10;
      }
      return s;
    }

    ({String name, String address})? best;
    var bestScore = -1000;
    for (final c in candidates) {
      final s = score(c);
      if (s > bestScore) {
        bestScore = s;
        best = c;
      }
    }
    return best?.address;
  }

  static bool isPrivateIPv4(String address) {
    if (address.startsWith('192.168.') || address.startsWith('10.')) {
      return true;
    }
    final parts = address.split('.');
    if (parts.length != 4 || parts[0] != '172') return false;
    final second = int.tryParse(parts[1]);
    return second != null && second >= 16 && second <= 31;
  }
}
