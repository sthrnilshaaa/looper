import 'dart:async';
import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:isar_community/isar.dart';
import 'package:looper_player/core/services/storage/db_service.dart';
import 'package:looper_player/core/services/storage/local_json_store.dart';
import 'package:looper_player/core/utils/logger_helper.dart';
import 'package:looper_player/features/taste/data/taste_profile_engine.dart';
import 'package:looper_player/features/taste/data/not_interested_store.dart';

abstract final class TasteProfileStore {
  static const _cacheKey = 'taste_profile_v2';
  static const _freshDuration = Duration(hours: 6);
  static const _tag = 'TasteProfileStore';

  /// Plays before the profile relearns, so suggestions follow taste as it
  /// changes instead of hours later.
  static const _playsPerRebuild = 3;

  static int _playEventsSinceLastBuild = 0;
  static TasteProfileSnapshot? _cached;
  static Timer? _rebuildTimer;

  static void onPlayEventRecorded() {
    _playEventsSinceLastBuild++;
    if (_playEventsSinceLastBuild >= _playsPerRebuild) {
      invalidate();
      // Late enough for the previous song's listened time to be saved.
      _rebuildTimer?.cancel();
      // Root zone: callers sit inside an Isar writeTxn, whose zone would
      // otherwise make the rebuild's queries reuse that closed transaction.
      _rebuildTimer = Zone.root.run(
        () => Timer(const Duration(seconds: 20), () {
          getOrBuild().then(
            (_) {},
            onError: (Object e) {
              LoggerHelper.write('$_tag: background rebuild failed', e);
            },
          );
        }),
      );
    }
  }

  /// Something changed (library scan, feedback): the next read
  /// rebuilds instead of reusing the memory or the saved copy.
  static void invalidate() {
    _cached = null;
    _dirty = true;
  }

  static bool _dirty = false;

  static Future<TasteProfileSnapshot> getOrBuild({bool force = false}) async {
    final now = DateTime.now();
    if (_dirty) force = true;

    if (!force &&
        _cached != null &&
        now.difference(_cached!.builtAt) < _freshDuration &&
        !_cached!.isStaleAt(now) &&
        _playEventsSinceLastBuild < _playsPerRebuild) {
      return _cached!;
    }

    if (!force && _playEventsSinceLastBuild < _playsPerRebuild) {
      try {
        final raw = await LocalJsonStore.read(_cacheKey);
        if (raw is Map) {
          final snapshot = TasteProfileSnapshot.fromJson(
            raw.cast<String, dynamic>(),
          );
          if (now.difference(snapshot.builtAt) < _freshDuration &&
              !snapshot.isStaleAt(now)) {
            _cached = snapshot;
            return snapshot;
          }
        }
      } catch (e) {
        LoggerHelper.write('$_tag: cache read failed', e);
      }
    }

    return _rebuild();
  }

  static Future<TasteProfileSnapshot> _rebuild() async {
    final isar = DbService.isar;

    final events = await isar.playEvents
        .where()
        .sortByPlayedAtDesc()
        .limit(3000)
        .findAll();

    final songs = await isar.songs.where().findAll();

    await NotInterestedStore.load();
    final searches = await LocalJsonStore.read('recent_searches');
    final now = DateTime.now();

    final eventDTOs = [
      for (final e in events)
        TastePlayEventDTO(
          songPath: e.songPath,
          songTitle: e.songTitle,
          artist: e.artist,
          genre: e.genre,
          durationMs: e.durationMs,
          listenedMs: e.listenedMs,
          playedAt: e.playedAt,
        ),
    ];

    final songDTOs = [
      for (final s in songs)
        TasteSongDTO(
          path: s.path,
          title: s.title,
          artist: s.artist,
          genre: s.genre,
          year: s.year,
          dateAdded: s.dateAdded,
          isFavorite: s.isFavorite,
        ),
    ];
    final tasteDTO = TasteInputDTO(
      recentSearches: [
        ...(searches is List ? searches : const []).whereType<String>().take(5),
      ],
      feedback: NotInterestedStore.feedback,
    );

    TasteProfileSnapshot snapshot;
    if (songDTOs.length > 2000) {
      snapshot = await Isolate.run(
        () => computeTasteProfile(eventDTOs, songDTOs, tasteDTO),
      );
    } else {
      snapshot = computeTasteProfile(eventDTOs, songDTOs, tasteDTO);
    }

    _playEventsSinceLastBuild = 0;
    _dirty = false;
    _cached = snapshot;

    try {
      await LocalJsonStore.write(_cacheKey, snapshot.toJson());
    } catch (e) {
      LoggerHelper.write('$_tag: cache save failed', e);
    }

    return snapshot;
  }

  @visibleForTesting
  static void resetForTesting({TasteProfileSnapshot? snapshot}) {
    _cached = snapshot;
    _playEventsSinceLastBuild = 0;
    _dirty = false;
  }
}
