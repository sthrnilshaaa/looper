import 'package:looper_player/core/services/storage/db_service.dart';

/// Points the play [eventId], logged while its song was streamed from another
/// device, at the saved copy at [path], and counts it on that song. Must be
/// called from within a writeTxn.
Future<void> moveSharedPlay(int eventId, String path) async {
  final db = DbService.isar;
  final song = await db.songs.getByPath(path);
  final event = await db.playEvents.get(eventId);
  if (song == null || event == null) return;
  if (song.lastPlayed == null || song.lastPlayed!.isBefore(event.playedAt)) {
    song.lastPlayed = event.playedAt;
  }
  song.playCount++;
  song.totalListenedMs += event.listenedMs;
  await db.songs.put(song);
  event
    ..songPath = path
    ..songId = song.id
    ..durationMs = song.duration;
  await db.playEvents.put(event);
}

/// Adds [ms] of listening to the song at [path] and to its play [eventId].
/// Must be called from within a writeTxn.
Future<void> addListenedTime(String path, int? eventId, int ms) async {
  final db = DbService.isar;
  final event = eventId == null ? null : await db.playEvents.get(eventId);
  if (event != null) {
    event.listenedMs += ms;
    await db.playEvents.put(event);
  }
  // A streamed song may have moved to its saved copy since (moveSharedPlay).
  final song =
      await db.songs.getByPath(path) ??
      (event == null ? null : await db.songs.getByPath(event.songPath));
  if (song != null) {
    song.totalListenedMs += ms;
    await db.songs.put(song);
  }
}
