import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:looper_player/features/library/domain/models/models.dart';
import 'package:path/path.dart' as p;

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
  });

  final String trackKey;
  final String title;
  final String? artist;
  final String? album;
  final int? durationMs;
  final String? filename;
  final String? uri;

  factory ConnectTrackDescriptor.fromSong(Song song) {
    final path = song.path;
    final remoteKey = _trackKeyFromSyntheticPath(path);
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
    );
  }

  Map<String, Object?> toJson() => {
    'trackKey': trackKey,
    'title': title,
    if (artist != null) 'artist': artist,
    if (album != null) 'album': album,
    if (durationMs != null) 'durationMs': durationMs,
    if (filename != null) 'filename': filename,
    if (uri != null) 'uri': uri,
  };

  /// Makes a UI-safe Song placeholder when the receiving library has no
  /// matching local file. Playback checks the synthetic path before opening it.
  Song toPlaceholderSong() => Song()
    ..path = uri ?? 'connect-missing://$trackKey'
    ..title = title
    ..artist = artist
    ..album = album
    ..duration = durationMs
    ..dateAdded = DateTime.now();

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
    return sha256.convert(utf8.encode(material)).toString();
  }

  static String? _trackKeyFromSyntheticPath(String path) {
    for (final prefix in ['connect-missing://', 'connect-remote://']) {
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
  });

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
