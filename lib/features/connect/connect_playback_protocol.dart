import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:looper_player/features/library/domain/models/models.dart';
import 'package:path/path.dart' as p;
import 'connect_lan_cache.dart';

class ConnectTrackMedia {
  const ConnectTrackMedia({
    required this.trackKey,
    this.artworkBytes,
    this.artworkMime,
    this.lrcText,
    this.plainLyrics,
  });

  static const int maxArtworkBytes = 512 * 1024;
  static const int maxLyricsCharacters = 256 * 1024;

  final String trackKey;
  final Uint8List? artworkBytes;
  final String? artworkMime;
  final String? lrcText;
  final String? plainLyrics;

  factory ConnectTrackMedia.fromJson(Map<String, dynamic> json) {
    final trackKey = json['trackKey'];
    if (trackKey is! String || trackKey.isEmpty || trackKey.length > 256) {
      throw const FormatException('Track media has an invalid track key.');
    }

    Uint8List? artworkBytes;
    final artworkBase64 = json['artworkBase64'];
    if (artworkBase64 is String && artworkBase64.isNotEmpty) {
      if (artworkBase64.length > maxArtworkBytes * 2) {
        throw const FormatException('Track artwork is too large.');
      }
      try {
        artworkBytes = Uint8List.fromList(base64Decode(artworkBase64));
      } on FormatException {
        throw const FormatException('Track artwork is invalid.');
      }
      if (artworkBytes.length > maxArtworkBytes) {
        throw const FormatException('Track artwork is too large.');
      }
      if (artworkBytes.isEmpty) artworkBytes = null;
    }

    String? readLyrics(String key) {
      final value = json[key];
      if (value is! String || value.isEmpty) return null;
      if (value.length > maxLyricsCharacters) {
        throw const FormatException('Track lyrics are too large.');
      }
      return value;
    }

    final mime = json['artworkMime'];
    return ConnectTrackMedia(
      trackKey: trackKey,
      artworkBytes: artworkBytes,
      artworkMime: mime is String && mime.startsWith('image/') ? mime : null,
      lrcText: readLyrics('lrcText'),
      plainLyrics: readLyrics('plainLyrics'),
    );
  }

  Map<String, Object?> toJson() => {
    'trackKey': trackKey,
    if (artworkBytes != null) 'artworkBase64': base64Encode(artworkBytes!),
    if (artworkMime != null) 'artworkMime': artworkMime,
    if (lrcText != null) 'lrcText': lrcText,
    if (plainLyrics != null) 'plainLyrics': plainLyrics,
  };
}

/// Wire representation of a track. Local filesystem paths are never sent;
/// remote URIs are included only when the source itself is a stream URL.
class ConnectTrackDescriptor {
  const ConnectTrackDescriptor({
    required this.trackKey,
    required this.title,
    required this.durationMs,
    this.artist,
    this.album,
    this.filename,
    this.uri,
    this.videoId,
    this.artworkUrl,
    this.lanUrl,
  });

  final String trackKey;
  final String title;
  final String? artist;
  final String? album;
  final int? durationMs;
  final String? filename;
  final String? uri;

  /// YouTube video id of an online song: the other device resolves its own
  /// stream from it (stream URLs are bound to the device that asked).
  final String? videoId;

  /// Remote artwork (online songs), shown before track media arrives.
  final String? artworkUrl;

  /// Where a paired device can stream this local file over the LAN.
  /// Not part of [trackKey]: it changes per session.
  final String? lanUrl;

  /// A shareable link for an online song.
  String? get link =>
      videoId == null ? null : 'https://music.youtube.com/watch?v=$videoId';

  factory ConnectTrackDescriptor.fromSong(Song song, {String? lanUrl}) {
    final path = song.path;
    final remoteKey =
        ConnectLanCache.keyForPath(path) ?? _trackKeyFromSyntheticPath(path);
    final parsedUri = Uri.tryParse(path);
    final remoteUri =
        parsedUri != null &&
            (parsedUri.scheme == 'http' || parsedUri.scheme == 'https')
        ? parsedUri.toString()
        : null;
    final filename = path.startsWith('connect-')
        ? null
        : remoteUri == null
        ? p.basename(path.replaceAll(r'\', '/'))
        : Uri.parse(remoteUri).pathSegments.lastOrNull;
    return ConnectTrackDescriptor(
      trackKey:
          remoteKey ??
          _trackKey(
            title: song.title,
            artist: song.artist,
            album: song.album,
            durationMs: song.duration,
            filename: filename,
            uri: remoteUri,
          ),
      title: song.title,
      artist: song.artist,
      album: song.album,
      durationMs: song.duration,
      filename: filename,
      uri: remoteUri,
      videoId: path.startsWith('yt:') ? _validVideoId(path.substring(3)) : null,
      artworkUrl: _isStreamUri(song.artPath ?? '') ? song.artPath : null,
      lanUrl: lanUrl,
    );
  }

  factory ConnectTrackDescriptor.fromJson(Object? value) {
    if (value is! Map) {
      throw const FormatException('Track descriptor must be an object.');
    }
    final map = Map<String, dynamic>.from(value);
    final title = map['title'];
    if (title is! String || title.trim().isEmpty) {
      throw const FormatException('Track descriptor has no title.');
    }
    final artist = map['artist'];
    final album = map['album'];
    final filename = map['filename'];
    final uri = map['uri'];
    final duration = map['durationMs'];
    final suppliedKey = map['trackKey'];
    final durationMs = duration is num
        ? duration.toInt().clamp(0, 1 << 60).toInt()
        : null;
    final validUri = uri is String && _isStreamUri(uri) ? uri : null;
    final validFilename = filename is String ? filename : null;
    final trackKey = suppliedKey is String && suppliedKey.isNotEmpty
        ? suppliedKey
        : _trackKey(
            title: title,
            artist: artist is String ? artist : null,
            album: album is String ? album : null,
            durationMs: durationMs,
            filename: validFilename,
            uri: validUri,
          );
    return ConnectTrackDescriptor(
      trackKey: trackKey,
      title: title,
      artist: artist is String ? artist : null,
      album: album is String ? album : null,
      durationMs: durationMs,
      filename: validFilename,
      uri: validUri,
      videoId: _validVideoId(map['videoId']),
      artworkUrl:
          map['artworkUrl'] is String &&
              _isStreamUri(map['artworkUrl'] as String)
          ? map['artworkUrl'] as String
          : null,
      lanUrl: map['lanUrl'] is String && isLanMediaUrl(map['lanUrl'] as String)
          ? map['lanUrl'] as String
          : null,
    );
  }

  /// Whether [song] is this track. Tags can differ across libraries, so
  /// filename+duration and then normalized metadata+duration also count.
  bool matches(Song song) {
    if (ConnectTrackDescriptor.fromSong(song).trackKey == trackKey) return true;
    final sameLength =
        durationMs != null &&
        song.duration != null &&
        (song.duration! - durationMs!).abs() <= 2000;
    if (!sameLength) return false;
    if (filename != null && filename!.toLowerCase() == _fileNameOf(song)) {
      return true;
    }
    bool same(String? wanted, String? has) =>
        wanted == null ||
        wanted.trim().isEmpty ||
        (has != null && _normalize(has) == _normalize(wanted));
    return _normalize(song.title) == _normalize(title) &&
        same(artist, song.artist) &&
        same(album, song.album);
  }

  static String _fileNameOf(Song song) =>
      p.basename(song.path.replaceAll(r'\', '/')).toLowerCase();

  Map<String, Object?> toJson() => {
    'trackKey': trackKey,
    'title': title,
    if (artist != null) 'artist': artist,
    if (album != null) 'album': album,
    if (durationMs != null) 'durationMs': durationMs,
    if (filename != null) 'filename': filename,
    if (uri != null) 'uri': uri,
    if (videoId != null) 'videoId': videoId,
    if (link != null) 'link': link,
    if (artworkUrl != null) 'artworkUrl': artworkUrl,
    if (lanUrl != null) 'lanUrl': lanUrl,
  };

  /// Makes a UI-safe Song placeholder when the receiving library has no
  /// matching local file. Playback checks the synthetic path before opening it.
  Song toPlaceholderSong() {
    if (videoId != null && !canPlayOnline) {
      videoIds.remove(trackKey);
      videoIds[trackKey] = videoId!;
      if (videoIds.length > 5000) videoIds.remove(videoIds.keys.first);
    }
    if ((videoId == null || !canPlayOnline) && uri == null && lanUrl != null) {
      rememberForCache();
      lanUrls.remove(trackKey);
      lanUrls[trackKey] = lanUrl!;
      if (lanUrls.length > 5000) lanUrls.remove(lanUrls.keys.first);
    }
    return Song()
      ..path = videoId != null && canPlayOnline
          ? 'yt:$videoId'
          : uri ??
                (lanUrl != null
                    ? '$lanPathPrefix$trackKey'
                    : 'connect-missing://$trackKey')
      ..artPath = artworkUrl
      ..title = title
      ..artist = artist
      ..album = album
      ..duration = durationMs
      ..dateAdded = DateTime.now();
  }

  /// Video id of each placeholder that is another device's online song.
  static final Map<String, String> videoIds = {};

  /// The video id behind a placeholder [path], if it is an online song.
  static String? videoIdForPath(String path) =>
      videoIds[_trackKeyFromSyntheticPath(path)];

  static final Map<String, String> _keyMemo = {};

  /// LAN stream URL of each `connect-lan://<trackKey>` placeholder.
  static final Map<String, String> lanUrls = {};

  void rememberForCache() {
    if (lanUrl == null) return;
    ConnectLanCache.instance.remember(
      trackKey,
      Song()
        ..title = title
        ..artist = artist
        ..album = album
        ..duration = durationMs
        ..artPath = artworkUrl,
    );
  }

  /// What to open for a `connect-lan://` placeholder: this device's cached
  /// copy if it has one, else the other device's share URL (which starts
  /// caching it in the background). Null for any other path.
  static String? lanSourceForPath(String path) {
    if (!path.startsWith(lanPathPrefix)) return null;
    final key = path.substring(lanPathPrefix.length);
    return ConnectLanCache.instance.sourceFor(key, lanUrls[key]);
  }

  /// The URL a `connect-lan://` placeholder streams from, if known.
  static String? lanUrlForPath(String path) => path.startsWith(lanPathPrefix)
      ? lanUrls[path.substring(lanPathPrefix.length)]
      : null;

  static String _trackKey({
    required String title,
    required String? artist,
    required String? album,
    required int? durationMs,
    required String? filename,
    required String? uri,
  }) {
    final material = uri != null
        ? 'uri:${Uri.parse(uri).normalizePath()}'
        : [
            'metadata',
            _normalize(title),
            _normalize(artist ?? ''),
            _normalize(album ?? ''),
            durationMs?.toString() ?? '',
            _normalize(filename ?? ''),
          ].join('\u001f');
    // The queue's keys are asked for with every snapshot and queue change:
    // hashing hundreds of songs each time stalled the UI.
    if (_keyMemo.length > 5000) _keyMemo.clear();
    return _keyMemo[material] ??= sha256
        .convert(utf8.encode(material))
        .toString();
  }

  /// Whether this app can stream an online song from its video id. When it
  /// can't, an online song from another device plays from that device's
  /// Wi-Fi share if offered, else shows as unavailable.
  static bool canPlayOnline = false;

  /// Path of a placeholder song that streams from another device's LAN share.
  static const lanPathPrefix = 'connect-lan://';

  static String? _validVideoId(Object? value) =>
      value is String && RegExp(r'^[A-Za-z0-9_-]{6,32}$').hasMatch(value)
      ? value
      : null;

  /// Only a private-network `/media/` URL from a Connect share is accepted,
  /// so a peer can't point this device at arbitrary hosts.
  static bool isLanMediaUrl(String value) {
    final uri = Uri.tryParse(value);
    if (uri == null || uri.scheme != 'http' || uri.port == 0) return false;
    if (!uri.path.startsWith('/media/')) return false;
    final host = uri.host;
    if (host.startsWith('192.168.') || host.startsWith('10.')) return true;
    final parts = host.split('.');
    final second = parts.length == 4 && parts[0] == '172'
        ? int.tryParse(parts[1])
        : null;
    return second != null && second >= 16 && second <= 31;
  }

  static String? _trackKeyFromSyntheticPath(String path) {
    for (final prefix in [
      'connect-missing://',
      'connect-remote://',
      lanPathPrefix,
    ]) {
      if (path.startsWith(prefix)) return path.substring(prefix.length);
    }
    return null;
  }

  static String _normalize(String value) => value.trim().toLowerCase();

  static bool _isStreamUri(String value) {
    final uri = Uri.tryParse(value);
    return uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }
}

class ConnectPlaybackSnapshot {
  const ConnectPlaybackSnapshot({
    required this.track,
    required this.isPlaying,
    required this.positionMs,
    required this.volume,
    required this.shuffleEnabled,
    required this.repeatMode,
    required this.queueSummary,
    this.queueIndex = -1,
    this.sentAtMs,
    this.features = const {},
  });

  /// Sender's wall clock when the snapshot was built (epoch ms), so a
  /// listener can work out where playback is *now*.
  final int? sentAtMs;

  /// Optional protocol features the sender understands, e.g. `clock`.
  final Set<String> features;

  final ConnectTrackDescriptor? track;
  final bool isPlaying;
  final int positionMs;
  final double volume;
  final bool shuffleEnabled;
  final String repeatMode;
  final List<ConnectTrackDescriptor> queueSummary;
  final int queueIndex;

  factory ConnectPlaybackSnapshot.fromJson(Map<String, dynamic> json) {
    final rawQueue = json['queueSummary'];
    return ConnectPlaybackSnapshot(
      track: json['track'] == null
          ? null
          : ConnectTrackDescriptor.fromJson(json['track']),
      isPlaying: json['isPlaying'] == true,
      positionMs:
          (json['positionMs'] as num?)?.toInt().clamp(0, 1 << 60).toInt() ?? 0,
      volume: ((json['volume'] as num?)?.toDouble() ?? 1.0).clamp(0.0, 1.0),
      shuffleEnabled: json['shuffleEnabled'] == true,
      repeatMode: switch (json['repeatMode']) {
        'one' => 'one',
        'all' => 'all',
        _ => 'off',
      },
      queueSummary: _parseQueue(rawQueue),
      queueIndex: (json['queueIndex'] as num?)?.toInt() ?? -1,
      sentAtMs: (json['sentAtMs'] as num?)?.toInt(),
      features: json['features'] is List
          ? (json['features'] as List).whereType<String>().toSet()
          : const {},
    );
  }

  Map<String, Object?> toJson() => {
    'type': 'state_snapshot',
    'track': track?.toJson(),
    'isPlaying': isPlaying,
    'positionMs': positionMs,
    'volume': volume,
    'shuffleEnabled': shuffleEnabled,
    'repeatMode': repeatMode,
    'queueSummary': queueSummary.map((track) => track.toJson()).toList(),
    'queueIndex': queueIndex,
    if (sentAtMs != null) 'sentAtMs': sentAtMs,
    if (features.isNotEmpty) 'features': features.toList(),
  };

  static List<ConnectTrackDescriptor> _parseQueue(Object? value) {
    if (value is! List) return const [];
    final tracks = <ConnectTrackDescriptor>[];
    for (final item in value) {
      try {
        tracks.add(ConnectTrackDescriptor.fromJson(item));
      } on FormatException {
        continue;
      }
    }
    return tracks;
  }
}

/// The library, ready to look up tracks of another device. Comparing every
/// queued track with every song here froze the app for 7.7 s on "Play here",
/// long enough for Android to offer to close it (log of 2026-12-24).
class ConnectLibraryIndex {
  ConnectLibraryIndex._(this._songs);

  final List<Song> _songs;
  final Map<String, Song> _byKey = {};
  final Map<String, List<int>> _byFileName = {};
  final Map<String, List<int>> _byTitle = {};

  int get length => _songs.length;

  static Future<ConnectLibraryIndex> of(List<Song> songs) async {
    final index = ConnectLibraryIndex._(songs);
    for (final (i, song) in songs.indexed) {
      // Lets frames and touches through in a large library.
      if (i % 200 == 199) await Future<void>.delayed(Duration.zero);
      index._byKey.putIfAbsent(
        ConnectTrackDescriptor.fromSong(song).trackKey,
        () => song,
      );
      (index._byFileName[ConnectTrackDescriptor._fileNameOf(song)] ??= []).add(
        i,
      );
      (index._byTitle[ConnectTrackDescriptor._normalize(song.title)] ??= [])
          .add(i);
    }
    return index;
  }

  /// The same song here, else the first in the library that
  /// [ConnectTrackDescriptor.matches].
  Song? find(ConnectTrackDescriptor track) {
    final exact = _byKey[track.trackKey];
    if (exact != null) return exact;
    final near = [
      ...?_byFileName[track.filename?.toLowerCase()],
      ...?_byTitle[ConnectTrackDescriptor._normalize(track.title)],
    ]..sort();
    for (final i in near) {
      if (track.matches(_songs[i])) return _songs[i];
    }
    return null;
  }
}
