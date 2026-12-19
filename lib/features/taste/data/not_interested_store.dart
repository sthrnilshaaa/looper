import 'package:flutter/foundation.dart';
import 'package:looper_player/core/services/storage/local_json_store.dart';
import 'package:looper_player/features/library/domain/models/models.dart';
import 'package:looper_player/features/taste/data/taste_profile_engine.dart';
import 'package:looper_player/features/taste/data/taste_profile_store.dart';

/// What the user said about songs (interested, not interested, dislike).
/// Filters the auto-queue and teaches the taste profile.
abstract final class NotInterestedStore {
  static const _key = 'not_interested';

  /// By song path.
  static Map<String, TasteFeedback> _songs = {};
  static bool _loaded = false;

  static Future<void> load() async {
    if (_loaded) return;
    final raw = await LocalJsonStore.read(_key);
    if (raw is Map) {
      _songs = {
        for (final j in (raw['feedback'] as List? ?? const []))
          if (j is Map)
            if (TasteFeedback.fromJson(j.cast<String, dynamic>()) case final f?)
              f.path: f,
      };
    }
    _loaded = true;
  }

  static List<TasteFeedback> get feedback => _songs.values.toList();

  static SongFeedback? kindOf(String path) => _songs[path]?.kind;

  /// Sets what the user thinks of [song]; null takes it back.
  static Future<void> rate(Song song, SongFeedback? kind) async {
    await load();
    if (kind == null) return clear(song.path);
    _songs[song.path] = TasteFeedback(
      path: song.path,
      kind: kind,
      title: song.title,
      artist: song.artist,
      genre: song.genre,
      at: DateTime.now(),
    );
    await _persist();
  }

  static Future<void> clear(String path) async {
    await load();
    if (_songs.remove(path) != null) await _persist();
  }

  static bool isPathHidden(String path) => _songs[path]?.kind.hides ?? false;

  static Future<void> _persist() async {
    TasteProfileStore.invalidate();
    await LocalJsonStore.write(_key, {
      'feedback': [for (final f in _songs.values) f.toJson()],
    });
  }

  @visibleForTesting
  static void resetForTesting() {
    _songs = {};
    _loaded = true;
  }
}
