import 'package:looper_player/features/library/domain/models/models.dart';

/// A song the user left early with Next.
class SkipNote {
  const SkipNote({
    required this.path,
    required this.title,
    this.artist,
    this.genre,
    this.wasNew = false,
    required this.at,
  });

  final String path;
  final String title;
  final String? artist;
  final String? genre;

  /// Never played before this time.
  final bool wasNew;
  final DateTime at;
}

/// What skipping says the user wants right now. Never saved: it is about
/// this moment, not about their taste.
class SessionMood {
  const SessionMood({this.recentSkips = const [], this.run = const []});

  /// Reads [skips] (oldest first) as of [now].
  factory SessionMood.read(List<SkipNote> skips, DateTime now) {
    final recent = [
      for (final s in skips)
        if (now.difference(s.at) < const Duration(minutes: 45)) s,
    ];
    // Next, next, next: skips close enough together that nothing was really
    // listened to in between, and only while that is still fresh.
    final run = <SkipNote>[];
    var after = now;
    var gap = const Duration(minutes: 10);
    for (final s in recent.reversed) {
      if (after.difference(s.at) > gap) break;
      run.insert(0, s);
      after = s.at;
      gap = const Duration(seconds: 90);
    }
    return SessionMood(recentSkips: recent, run: run);
  }

  final List<SkipNote> recentSkips;
  final List<SkipNote> run;

  bool get restless => run.length >= 3;

  /// Only unheard songs were skipped: discovery is what is not working, so
  /// go back to songs they know. Any other run asks for something new.
  bool get wantsFamiliar => restless && run.every((s) => s.wasNew);
  bool get wantsNew => restless && !wantsFamiliar;
}

/// The skips of this app run.
abstract final class ListeningSession {
  static final _skips = <SkipNote>[];

  static SessionMood get mood => SessionMood.read(_skips, DateTime.now());

  /// Call when the user presses Next. Songs mostly heard are not skips.
  static void onNext(Song song, Duration position, Duration duration) {
    if (position >= const Duration(minutes: 2)) return;
    if (duration > Duration.zero && position * 2 >= duration) return;
    _skips.add(
      SkipNote(
        path: song.path,
        title: song.title,
        artist: song.artist,
        genre: song.genre,
        wasNew: song.playCount <= 1,
        at: DateTime.now(),
      ),
    );
    if (_skips.length > 50) _skips.removeAt(0);
  }
}
