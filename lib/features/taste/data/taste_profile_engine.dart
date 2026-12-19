import 'dart:math' as math;

import 'package:looper_player/features/analyze/domain/analyze_models.dart';
import 'package:looper_player/features/library/domain/models/models.dart';
import 'package:looper_player/features/taste/data/listening_session.dart';
import 'package:looper_player/features/taste/data/song_traits.dart';

enum UnicodeScript {
  devanagari('Devanagari'),
  arabic('Arabic'),
  hangul('Hangul'),
  cjk('Kana/Han'),
  cyrillic('Cyrillic'),
  latin('Latin'),
  other('Other');

  const UnicodeScript(this.label);
  final String label;

  static UnicodeScript detect(String text) {
    for (final rune in text.runes) {
      if (rune >= 0x0900 && rune <= 0x097F) return UnicodeScript.devanagari;
      if ((rune >= 0x0600 && rune <= 0x06FF) ||
          (rune >= 0x0750 && rune <= 0x077F) ||
          (rune >= 0x08A0 && rune <= 0x08FF)) {
        return UnicodeScript.arabic;
      }
      if ((rune >= 0xAC00 && rune <= 0xD7AF) ||
          (rune >= 0x1100 && rune <= 0x11FF) ||
          (rune >= 0x3130 && rune <= 0x318F)) {
        return UnicodeScript.hangul;
      }
      if ((rune >= 0x3040 && rune <= 0x30FF) ||
          (rune >= 0x4E00 && rune <= 0x9FFF)) {
        return UnicodeScript.cjk;
      }
      if (rune >= 0x0400 && rune <= 0x04FF) return UnicodeScript.cyrillic;
    }
    for (final rune in text.runes) {
      if ((rune >= 0x0041 && rune <= 0x005A) ||
          (rune >= 0x0061 && rune <= 0x007A) ||
          (rune >= 0x00C0 && rune <= 0x024F)) {
        return UnicodeScript.latin;
      }
    }
    return UnicodeScript.other;
  }
}

/// What the user said about a song. [weight] is what it adds to its artist,
/// next to 3.0 for a like and up to 1.0 for a play.
enum SongFeedback {
  interested(2.0),
  notInterested(-1.0),
  dislike(-3.0);

  const SongFeedback(this.weight);
  final double weight;

  bool get hides => weight < 0;
}

class TasteFeedback {
  const TasteFeedback({
    required this.path,
    required this.kind,
    required this.title,
    this.artist,
    this.genre,
    required this.at,
  });

  final String path;
  final SongFeedback kind;
  final String title;
  final String? artist;
  final String? genre;
  final DateTime at;

  Map<String, dynamic> toJson() => {
    'p': path,
    'k': kind.name,
    't': title,
    'a': artist,
    'g': genre,
    'at': at.millisecondsSinceEpoch,
  };

  static TasteFeedback? fromJson(Map<String, dynamic> j) {
    final path = j['p'];
    final kind = SongFeedback.values.asNameMap()[j['k']];
    if (path is! String || path.isEmpty || kind == null) return null;
    return TasteFeedback(
      path: path,
      kind: kind,
      title: j['t'] as String? ?? '',
      artist: j['a'] as String?,
      genre: j['g'] as String?,
      at: DateTime.fromMillisecondsSinceEpoch(j['at'] as int? ?? 0),
    );
  }
}

class TastePlayEventDTO {
  const TastePlayEventDTO({
    required this.songPath,
    required this.songTitle,
    this.artist,
    this.genre,
    this.durationMs,
    required this.listenedMs,
    required this.playedAt,
    this.estimated = false,
  });

  final String songPath;
  final String songTitle;
  final String? artist;
  final String? genre;
  final int? durationMs;
  final int listenedMs;
  final DateTime playedAt;

  /// From the YouTube account, which gives neither the time nor how much was
  /// heard: says what is liked, not how the user listens.
  final bool estimated;

  Map<String, dynamic> toJson() => {
    'p': songPath,
    't': songTitle,
    'a': artist,
    'g': genre,
    'd': durationMs,
    'l': listenedMs,
    'at': playedAt.millisecondsSinceEpoch,
    'e': estimated,
  };

  factory TastePlayEventDTO.fromJson(Map<String, dynamic> j) =>
      TastePlayEventDTO(
        songPath: j['p'] as String? ?? '',
        songTitle: j['t'] as String? ?? '',
        artist: j['a'] as String?,
        genre: j['g'] as String?,
        durationMs: j['d'] as int?,
        listenedMs: j['l'] as int? ?? 0,
        playedAt: DateTime.fromMillisecondsSinceEpoch(j['at'] as int? ?? 0),
        estimated: j['e'] as bool? ?? false,
      );
}

class TasteSongDTO {
  const TasteSongDTO({
    required this.path,
    required this.title,
    this.artist,
    this.genre,
    this.year,
    required this.dateAdded,
    this.isFavorite = false,
    this.isDownloaded = false,
  });

  final String path;
  final String title;
  final String? artist;
  final String? genre;
  final int? year;
  final DateTime dateAdded;
  final bool isFavorite;
  final bool isDownloaded;

  Map<String, dynamic> toJson() => {
    'p': path,
    't': title,
    'a': artist,
    'g': genre,
    'y': year,
    'da': dateAdded.millisecondsSinceEpoch,
    'f': isFavorite,
    'dl': isDownloaded,
  };

  factory TasteSongDTO.fromJson(Map<String, dynamic> j) => TasteSongDTO(
    path: j['p'] as String? ?? '',
    title: j['t'] as String? ?? '',
    artist: j['a'] as String?,
    genre: j['g'] as String?,
    year: j['y'] as int?,
    dateAdded: DateTime.fromMillisecondsSinceEpoch(j['da'] as int? ?? 0),
    isFavorite: j['f'] as bool? ?? false,
    isDownloaded: j['dl'] as bool? ?? false,
  );
}

class TasteInputDTO {
  const TasteInputDTO({
    this.artists = const [],
    this.genres = const [],
    this.recentSearches = const [],
    this.hiddenProfileKeys = const {},
    this.moodPicks = const [],
    this.feedback = const [],
  });

  final List<String> artists;
  final List<String> genres;
  final List<String> recentSearches;
  final Set<String> hiddenProfileKeys;

  /// Mood chips the user picked on Home, and when.
  final List<(String, DateTime)> moodPicks;

  /// Songs marked interested, not interested or disliked.
  final List<TasteFeedback> feedback;

  Map<String, dynamic> toJson() => {
    'a': artists,
    'g': genres,
    's': recentSearches,
    'h': hiddenProfileKeys.toList(),
    'm': [
      for (final (mood, at) in moodPicks) [mood, at.millisecondsSinceEpoch],
    ],
    'f': [for (final f in feedback) f.toJson()],
  };

  factory TasteInputDTO.fromJson(Map<String, dynamic> j) => TasteInputDTO(
    artists: [for (final a in (j['a'] as List? ?? const [])) a.toString()],
    genres: [for (final g in (j['g'] as List? ?? const [])) g.toString()],
    recentSearches: [
      for (final s in (j['s'] as List? ?? const [])) s.toString(),
    ],
    hiddenProfileKeys: {
      for (final k in (j['h'] as List? ?? const [])) k.toString(),
    },
    moodPicks: [
      for (final m in (j['m'] as List? ?? const []))
        if (m is List && m.length == 2 && m[1] is int)
          (m[0].toString(), DateTime.fromMillisecondsSinceEpoch(m[1] as int)),
    ],
    feedback: [
      for (final f in (j['f'] as List? ?? const []))
        if (f is Map) ?TasteFeedback.fromJson(f.cast<String, dynamic>()),
    ],
  );
}

class TasteProfileCluster {
  const TasteProfileCluster({
    required this.key,
    required this.dominantGenre,
    required this.script,
    required this.score,
    required this.topArtists,
    required this.topGenres,
    required this.topOnlineSeedIds,
  });

  final String key;
  final String dominantGenre;
  final String script;
  final double score;
  final List<String> topArtists;
  final List<String> topGenres;
  final List<String> topOnlineSeedIds;

  String get displayTitle {
    if (dominantGenre.isNotEmpty &&
        dominantGenre.toLowerCase() != 'general' &&
        dominantGenre.toLowerCase() != 'unknown') {
      return 'Mix: $dominantGenre';
    }
    if (script.isNotEmpty &&
        script.toLowerCase() != 'latin' &&
        script.toLowerCase() != 'other') {
      return 'Mix: $script';
    }
    return 'Mix: Music';
  }

  Map<String, dynamic> toJson() => {
    'k': key,
    'dg': dominantGenre,
    'sc': script,
    's': score,
    'a': topArtists,
    'g': topGenres,
    'o': topOnlineSeedIds,
  };

  factory TasteProfileCluster.fromJson(
    Map<String, dynamic> j,
  ) => TasteProfileCluster(
    key: j['k'] as String? ?? '',
    dominantGenre: j['dg'] as String? ?? '',
    script: j['sc'] as String? ?? '',
    score: (j['s'] as num? ?? 0.0).toDouble(),
    topArtists: [for (final a in (j['a'] as List? ?? const [])) a.toString()],
    topGenres: [for (final g in (j['g'] as List? ?? const [])) g.toString()],
    topOnlineSeedIds: [
      for (final o in (j['o'] as List? ?? const [])) o.toString(),
    ],
  );
}

class TasteProfileSnapshot {
  const TasteProfileSnapshot({
    required this.builtAt,
    required this.topArtists,
    required this.topOnlineIds,
    required this.recentSearches,
    required this.genres,
    required this.profiles,
    required this.artistScores,
    this.risingArtists = const [],
    this.dayPartArtists = const [],
    this.fadingArtists = const [],
    this.traitScores = const {},
    this.risingTraits = const [],
    this.dayPartTraits = const [],
    this.fadingTraits = const [],
    this.artistGenres = const {},
    this.newAppetite = defaultAppetite,
    this.oldAppetite = defaultAppetite,
    this.comebacks = const [],
  });

  static const defaultAppetite = 0.2;

  final DateTime builtAt;
  final List<String> topArtists;
  final List<String> topOnlineIds;
  final List<String> recentSearches;
  final List<String> genres;
  final List<TasteProfileCluster> profiles;
  final Map<String, double> artistScores;

  /// Artists taking a bigger share of the last week than of all time: where
  /// taste is heading right now.
  final List<String> risingArtists;

  /// Artists usually played at this time of day ([builtAt]'s [DayPart]).
  final List<String> dayPartArtists;

  /// Artists the user keeps skipping lately.
  final List<String> fadingArtists;

  /// Learned weight of each song trait (`genre:`, `mood:`, `type:`,
  /// `lang:`; see [songTraits]), like [artistScores].
  final Map<String, double> traitScores;

  /// Traits taking a bigger share of this week, played at this time of day,
  /// and skipped lately - the trait versions of the artist lists.
  final List<String> risingTraits;
  final List<String> dayPartTraits;
  final List<String> fadingTraits;

  /// Each artist's usual genre, to give online songs (which have no tags)
  /// their genre traits.
  final Map<String, String> artistGenres;

  /// How much the user wants songs they never heard, and songs they have not
  /// played for two weeks, at this time of day (0.1 to 0.6). Learned from
  /// what they pick and whether they stay or skip.
  final double newAppetite;
  final double oldAppetite;

  /// Paths of well-loved songs not played for two weeks, best first.
  final List<String> comebacks;

  /// [songTraits] of a song, filling its genre in from its artist.
  Set<String> traitsOf({
    required String title,
    String? artist,
    String? album,
    String? genre,
  }) => songTraits(
    title: title,
    album: album,
    genre: genre,
    artistGenre: splitArtistCredits(
      artist,
      '',
    ).map((a) => artistGenres[a]).nonNulls.firstOrNull,
  );

  /// Rebuild when the time of day moves on: [dayPartArtists] is for then.
  bool isStaleAt(DateTime now) =>
      DayPart.fromHour(now.hour) != DayPart.fromHour(builtAt.hour);

  bool get isEmpty =>
      topArtists.isEmpty &&
      topOnlineIds.isEmpty &&
      recentSearches.isEmpty &&
      genres.isEmpty &&
      profiles.isEmpty;

  Map<String, dynamic> toJson() => {
    'builtAt': builtAt.millisecondsSinceEpoch,
    'topArtists': topArtists,
    'topOnlineIds': topOnlineIds,
    'recentSearches': recentSearches,
    'genres': genres,
    'profiles': [for (final p in profiles) p.toJson()],
    'artistScores': artistScores,
    'rising': risingArtists,
    'dayPart': dayPartArtists,
    'fading': fadingArtists,
    'traits': traitScores,
    'risingTraits': risingTraits,
    'dayPartTraits': dayPartTraits,
    'fadingTraits': fadingTraits,
    'artistGenres': artistGenres,
    'newAppetite': newAppetite,
    'oldAppetite': oldAppetite,
    'comebacks': comebacks,
  };

  factory TasteProfileSnapshot.fromJson(
    Map<String, dynamic> j,
  ) => TasteProfileSnapshot(
    builtAt: DateTime.fromMillisecondsSinceEpoch(j['builtAt'] as int? ?? 0),
    topArtists: [
      for (final a in (j['topArtists'] as List? ?? const [])) a.toString(),
    ],
    topOnlineIds: [
      for (final o in (j['topOnlineIds'] as List? ?? const [])) o.toString(),
    ],
    recentSearches: [
      for (final s in (j['recentSearches'] as List? ?? const [])) s.toString(),
    ],
    genres: [for (final g in (j['genres'] as List? ?? const [])) g.toString()],
    profiles: [
      for (final p in (j['profiles'] as List? ?? const []))
        if (p is Map) TasteProfileCluster.fromJson(p.cast<String, dynamic>()),
    ],
    artistScores: {
      for (final e in ((j['artistScores'] as Map?) ?? const {}).entries)
        e.key.toString(): (e.value as num).toDouble(),
    },
    risingArtists: _strings(j['rising']),
    dayPartArtists: _strings(j['dayPart']),
    fadingArtists: _strings(j['fading']),
    traitScores: {
      for (final e in ((j['traits'] as Map?) ?? const {}).entries)
        e.key.toString(): (e.value as num).toDouble(),
    },
    risingTraits: _strings(j['risingTraits']),
    dayPartTraits: _strings(j['dayPartTraits']),
    fadingTraits: _strings(j['fadingTraits']),
    artistGenres: {
      for (final e in ((j['artistGenres'] as Map?) ?? const {}).entries)
        e.key.toString(): e.value.toString(),
    },
    newAppetite: (j['newAppetite'] as num? ?? defaultAppetite).toDouble(),
    oldAppetite: (j['oldAppetite'] as num? ?? defaultAppetite).toDouble(),
    comebacks: _strings(j['comebacks']),
  );

  static List<String> _strings(Object? raw) => [
    for (final a in (raw is List ? raw : const [])) a.toString(),
  ];
}

final _creditSeparator = RegExp(
  r'\s*[;/\\&,]\s*|\s+(?:feat\.?|ft\.?|featuring|and|with|x)\s+',
  caseSensitive: false,
);

final _titleGuests = RegExp(
  r'[(\[]\s*(?:feat\.?|ft\.?|featuring|with)\s+([^)\]]+)[)\]]'
  r'|\s(?:feat\.?|ft\.?|featuring)\s+(.+)$',
  caseSensitive: false,
);

List<String> _splitCredits(String raw) => raw
    .split(_creditSeparator)
    .map((name) => name.trim())
    .where((name) => name.isNotEmpty)
    .toList();

List<String> splitArtistCredits(String? artist, String title) {
  final a = artist?.trim() ?? '';
  return [
    if (a.isNotEmpty) ...[a, ..._splitCredits(a)],
    for (final match in _titleGuests.allMatches(title))
      ..._splitCredits(match.group(1) ?? match.group(2) ?? ''),
  ];
}

/// Pure taste profile computation.
TasteProfileSnapshot computeTasteProfile(
  List<TastePlayEventDTO> events,
  List<TasteSongDTO> songs,
  TasteInputDTO taste, {
  DateTime? now,
}) {
  final current = now ?? DateTime.now();
  const halfLifeDays = 14.0;
  const likedBonus = 3.0;
  const downloadBonus = 2.0;
  const localSongBase = 0.4;
  const recentLocalBonus = 0.5;
  const artistCapLocal = 8.0;
  // Something said outright holds longer than a play, but fades too.
  const feedbackHalfLifeDays = 60.0;
  const comebackDays = 14;

  final rejected = {
    for (final f in taste.feedback)
      if (f.kind.hides) f.path,
  };

  final songScores = <String, double>{};
  final artistScores = <String, double>{};
  final artistGenres = <String, Map<String, int>>{};
  final artistScripts = <String, Map<UnicodeScript, int>>{};
  final artistOnlineSongs = <String, List<String>>{};

  Iterable<String> creditNames(String? artistName, String title) {
    if (artistName == null || artistName.trim().isEmpty) return const [];
    final names = splitArtistCredits(artistName, title).toSet();
    if (names.length > 1) names.remove(artistName.trim());
    return names.map((n) => n.trim()).where((n) => n.isNotEmpty);
  }

  void creditArtist(String? artistName, String title, double weight) {
    if (weight == 0) return;
    for (final name in creditNames(artistName, title)) {
      artistScores.update(name, (v) => v + weight, ifAbsent: () => weight);
    }
  }

  // Listening patterns: the last week, this time of day, recent skips.
  final nowPart = DayPart.fromHour(current.hour);
  final weekArtists = <String, double>{};
  final weekPlays = <String, int>{};
  final partArtists = <String, double>{};
  final partPlays = <String, int>{};
  final skips = <String, int>{};
  final fullPlays = <String, int>{};
  // The same, per song trait (genre, mood, kind of recording, language).
  final traitScores = <String, double>{};
  final weekTraits = <String, double>{};
  final weekTraitPlays = <String, int>{};
  final partTraits = <String, double>{};
  final partTraitPlays = <String, int>{};
  final traitSkips = <String, int>{};
  final traitFull = <String, int>{};
  void creditTraits(Iterable<String> traits, double w) {
    for (final tr in traits) {
      traitScores.update(tr, (v) => v + w, ifAbsent: () => w);
    }
  }

  // Each artist's usual genre, so untagged (online) plays get one.
  final genreVotes = <String, Map<String, int>>{};
  void voteGenre(String? artist, String? genre) {
    final a = artist?.trim();
    final g = genre?.trim();
    if (a == null || a.isEmpty || g == null || g.isEmpty) return;
    genreVotes
        .putIfAbsent(a, () => {})
        .update(g, (v) => v + 1, ifAbsent: () => 1);
  }

  for (final s in songs) {
    voteGenre(s.artist, s.genre);
  }
  for (final e in events) {
    voteGenre(e.artist, e.genre);
  }
  final artistGenre = {
    for (final MapEntry(key: a, value: votes) in genreVotes.entries)
      a: (votes.entries.toList()..sort((x, y) => y.value.compareTo(x.value)))
          .first
          .key,
  };
  Set<String> traitsFor(String title, String? genre, String? artist) =>
      songTraits(
        title: title,
        genre: genre,
        artistGenre: artistGenre[artist?.trim()],
      );

  void bump<K>(Map<K, int> m, K k) =>
      m.update(k, (v) => v + 1, ifAbsent: () => 1);

  void recordArtistMetadata(
    String? artistName,
    String title,
    String? genre,
    String path,
  ) {
    if (artistName == null || artistName.trim().isEmpty) return;
    final clean = artistName.trim();
    if (genre != null && genre.trim().isNotEmpty) {
      final g = genre.trim();
      artistGenres
          .putIfAbsent(clean, () => {})
          .update(g, (v) => v + 1, ifAbsent: () => 1);
    }
    final script = UnicodeScript.detect(title);
    artistScripts
        .putIfAbsent(clean, () => {})
        .update(script, (v) => v + 1, ifAbsent: () => 1);
    if (path.startsWith('yt:') && !rejected.contains(path)) {
      artistOnlineSongs.putIfAbsent(clean, () => []).add(path.substring(3));
    }
  }

  // New or old: what each play was, and whether the user stayed.
  final added = {for (final s in songs) s.path: s.dateAdded};
  final lastPlayed = <String, DateTime>{};
  final heardCount = <String, int>{};
  final skipCount = <String, int>{};
  final tried = <_Age, double>{};
  final kept = <_Age, double>{};
  var playsSeen = 0;

  // Skips in quick succession are one restless moment, not many verdicts:
  // each artist and trait is blamed once per run.
  var skipRun = 0;
  DateTime? lastSkipAt;
  final blamed = <String>{};
  void blame(Map<String, int> counts, String key) {
    if (blamed.add('$skipRun|$key')) bump(counts, key);
  }

  // 1. Process play events, oldest first
  for (final e
      in events.toList()..sort((a, b) => a.playedAt.compareTo(b.playedAt))) {
    recordArtistMetadata(e.artist, e.songTitle, e.genre, e.songPath);
    final ageDays = current.difference(e.playedAt).inMinutes / 1440.0;
    final dur = e.durationMs ?? 0;
    final listened = e.listenedMs;
    // Still playing (listened time is topped up later): not a skip yet.
    if (listened == 0 && ageDays * 1440 < 15) continue;
    final names = creditNames(e.artist, e.songTitle);
    final traits = traitsFor(e.songTitle, e.genre, e.artist);
    final decay = math.pow(0.5, ageDays / halfLifeDays).toDouble();
    final share = dur > 0 ? listened / dur : 1.0;
    final stayed = share >= 0.5 || listened >= 120000;

    final previous = lastPlayed[e.songPath];
    lastPlayed[e.songPath] = e.playedAt;
    // At first every song is a first play, which says nothing about wanting
    // new ones.
    if (!e.estimated && ++playsSeen > 20) {
      final since = previous ?? added[e.songPath];
      final age =
          since != null && e.playedAt.difference(since).inDays >= comebackDays
          ? _Age.old
          : previous == null
          ? _Age.fresh
          : _Age.recent;
      // Other times of day count a little, so quiet hours still learn.
      final w =
          decay * (DayPart.fromHour(e.playedAt.hour) == nowPart ? 1 : 0.35);
      tried.update(age, (v) => v + w, ifAbsent: () => w);
      if (stayed) kept.update(age, (v) => v + w, ifAbsent: () => w);
    }

    if (!stayed) {
      // Left early. Under 30 s counts against the song, more the sooner it
      // was; later than that says nothing either way. Fades like plays do:
      // "not now" is not "never".
      if (listened >= 30000) continue;
      final w = -0.5 * (1 - listened / 30000) * decay;
      songScores.update(e.songPath, (v) => v + w, ifAbsent: () => w);
      bump(skipCount, e.songPath);
      final gap = lastSkipAt == null ? null : e.playedAt.difference(lastSkipAt);
      if (gap == null || gap > const Duration(seconds: 90)) skipRun++;
      lastSkipAt = e.playedAt;
      if (ageDays < 14) {
        for (final n in names) {
          blame(skips, n);
        }
        for (final tr in traits) {
          blame(traitSkips, tr);
        }
      }
    } else {
      final heard = dur > 0 && listened > 0
          ? (listened / dur).clamp(0.1, 1.0)
          : 0.5;
      final w = decay * heard;
      bump(heardCount, e.songPath);
      songScores.update(e.songPath, (v) => v + w, ifAbsent: () => w);
      creditArtist(e.artist, e.songTitle, w);
      creditTraits(traits, w);
      final inPart = DayPart.fromHour(e.playedAt.hour) == nowPart;
      for (final tr in traits) {
        if (ageDays < 14) bump(traitFull, tr);
        if (ageDays < 7) {
          weekTraits.update(tr, (v) => v + w, ifAbsent: () => w);
          bump(weekTraitPlays, tr);
        }
        if (ageDays < 30 && inPart) {
          partTraits.update(tr, (v) => v + w, ifAbsent: () => w);
          bump(partTraitPlays, tr);
        }
      }
      for (final n in names) {
        if (ageDays < 14) bump(fullPlays, n);
        if (ageDays < 7) {
          weekArtists.update(n, (v) => v + w, ifAbsent: () => w);
          bump(weekPlays, n);
        }
        if (ageDays < 30 && DayPart.fromHour(e.playedAt.hour) == nowPart) {
          partArtists.update(n, (v) => v + w, ifAbsent: () => w);
          bump(partPlays, n);
        }
      }
    }
  }

  // 2. Process songs (favorites, downloads, local collection)
  final localCounts = <String, int>{};
  for (final s in songs) {
    recordArtistMetadata(s.artist, s.title, s.genre, s.path);

    if (s.isFavorite && !rejected.contains(s.path)) {
      songScores.update(
        s.path,
        (v) => v + likedBonus,
        ifAbsent: () => likedBonus,
      );
      creditArtist(s.artist, s.title, likedBonus);
      creditTraits(traitsFor(s.title, s.genre, s.artist), likedBonus);
    }
    if (s.isDownloaded && !rejected.contains(s.path)) {
      songScores.update(
        s.path,
        (v) => v + downloadBonus,
        ifAbsent: () => downloadBonus,
      );
      creditArtist(s.artist, s.title, downloadBonus);
      creditTraits(traitsFor(s.title, s.genre, s.artist), downloadBonus);
    }

    if (!s.path.startsWith('yt:')) {
      var songCredit = localSongBase;
      if (current.difference(s.dateAdded).inDays < 30) {
        songCredit += recentLocalBonus;
      }
      songScores.update(
        s.path,
        (v) => v + songCredit,
        ifAbsent: () => songCredit,
      );

      if (s.artist != null && s.artist!.trim().isNotEmpty) {
        final a = s.artist!.trim();
        localCounts.update(a, (v) => v + 1, ifAbsent: () => 1);
      }
    }
  }

  // 3. Local songs per artist credit (0.4 each, capped at 8.0)
  localCounts.forEach((artist, count) {
    final credit = math.min(count * localSongBase, artistCapLocal);
    creditArtist(artist, '', credit);
  });

  // What the user said outright. It moves the style less than the artist:
  // one bad pop song says little about pop, and nothing about a language.
  for (final f in taste.feedback) {
    final ageDays = current.difference(f.at).inMinutes / 1440.0;
    final w = f.kind.weight * math.pow(0.5, ageDays / feedbackHalfLifeDays);
    if (w.abs() < 0.01) continue;
    if (!f.kind.hides) {
      recordArtistMetadata(f.artist, f.title, f.genre, f.path);
      songScores.update(f.path, (v) => v + w, ifAbsent: () => w);
    }
    creditArtist(f.artist, f.title, w);
    creditTraits(
      traitsFor(
        f.title,
        f.genre,
        f.artist,
      ).where((tr) => !tr.startsWith('lang:')),
      w * 0.3,
    );
  }

  double appetite(_Age age) {
    final keptAll = kept.values.fold<double>(0, (a, v) => a + v);
    final triedAll = tried.values.fold<double>(0, (a, v) => a + v);
    final k = kept[age] ?? 0;
    final t = tried[age] ?? 0;
    // Its share of what was really heard (starting from the default), up or
    // down by how often it is kept compared with everything else.
    final demand =
        (k + 10 * TasteProfileSnapshot.defaultAppetite) / (keptAll + 10);
    final fit = ((k + 1) / (t + 2)) / ((keptAll - k + 1) / (triedAll - t + 2));
    return (demand * fit.clamp(0.5, 2.0)).clamp(0.1, 0.6);
  }

  final favorites = {
    for (final s in songs)
      if (s.isFavorite) s.path,
  };
  int love(String path) =>
      (heardCount[path] ?? 0) + (favorites.contains(path) ? 3 : 0);
  final comebacks = [
    for (final MapEntry(key: path, value: at) in lastPlayed.entries)
      if (current.difference(at).inDays >= comebackDays &&
          love(path) >= 3 &&
          love(path) > 2 * (skipCount[path] ?? 0) &&
          !rejected.contains(path))
        path,
  ]..sort((a, b) => love(b).compareTo(love(a)));

  // 4. Taste over time. Rising: a bigger share of this week's listening
  // than of the all-time score (which includes the library's weight).
  final allTotal = artistScores.values.fold<double>(0, (a, v) => a + v);
  final weekTotal = weekArtists.values.fold<double>(0, (a, v) => a + v);
  final rising =
      weekArtists.entries
          .where(
            (e) =>
                (weekPlays[e.key] ?? 0) >= 2 &&
                e.value / weekTotal >=
                    1.5 * (artistScores[e.key] ?? 0) / math.max(allTotal, 1e-9),
          )
          .toList()
        ..sort((a, b) => b.value.compareTo(a.value));
  final risingArtists = rising.take(5).map((e) => e.key).toList();
  final dayPartArtists =
      (partArtists.entries.where((e) => (partPlays[e.key] ?? 0) >= 2).toList()
            ..sort((a, b) => b.value.compareTo(a.value)))
          .take(5)
          .map((e) => e.key)
          .toList();
  // Skipped at least 3 times in two weeks, and far more than heard.
  final fadingArtists = [
    for (final e in skips.entries)
      if (e.value >= 3 && e.value > 2 * (fullPlays[e.key] ?? 0)) e.key,
  ];
  final fadingLower = {for (final a in fadingArtists) a.toLowerCase()};

  // Mood chips picked on Home count as stated moods, fading like plays.
  for (final (chip, at) in taste.moodPicks) {
    final ageDays = current.difference(at).inMinutes / 1440.0;
    final w = math.pow(0.5, ageDays / halfLifeDays).toDouble();
    final moods = moodsIn(chip);
    creditTraits(
      moods.isEmpty
          ? ['mood:${chip.trim().toLowerCase()}']
          : [for (final m in moods) 'mood:$m'],
      w,
    );
  }

  // Trait trends, as for artists.
  final traitTotal = traitScores.values.fold<double>(0, (a, v) => a + v);
  final weekTraitTotal = weekTraits.values.fold<double>(0, (a, v) => a + v);
  final risingTraits =
      (weekTraits.entries
              .where(
                (e) =>
                    (weekTraitPlays[e.key] ?? 0) >= 2 &&
                    e.value / weekTraitTotal >=
                        1.5 *
                            (traitScores[e.key] ?? 0) /
                            math.max(traitTotal, 1e-9),
              )
              .toList()
            ..sort((a, b) => b.value.compareTo(a.value)))
          .take(6)
          .map((e) => e.key)
          .toList();
  final dayPartTraits =
      (partTraits.entries
              .where((e) => (partTraitPlays[e.key] ?? 0) >= 2)
              .toList()
            ..sort((a, b) => b.value.compareTo(a.value)))
          .take(6)
          .map((e) => e.key)
          .toList();
  final fadingTraits = [
    for (final e in traitSkips.entries)
      if (e.value >= 3 && e.value > 2 * (traitFull[e.key] ?? 0)) e.key,
  ];

  // 5. Stated taste artists; rising ones lead, fading ones drop out.
  final playedArtists =
      <String>[
            ...risingArtists,
            ...(artistScores.entries.toList()
                  ..sort((a, b) => b.value.compareTo(a.value)))
                .map((e) => e.key)
                .where((a) => !risingArtists.contains(a)),
          ]
          .where(
            (a) =>
                !fadingLower.contains(a.toLowerCase()) &&
                (artistScores[a] ?? 0) > 0,
          )
          .take(8)
          .toList();

  final topArtists = <String>[];
  final seenArtists = <String>{};
  final stated = [
    for (final a in taste.artists)
      if ((artistScores[a] ?? 0) >= 0) a,
  ];
  final maxIter = math.max(playedArtists.length, stated.length);
  for (var i = 0; i < maxIter; i++) {
    for (final list in [playedArtists, stated]) {
      if (i < list.length && seenArtists.add(list[i].toLowerCase())) {
        topArtists.add(list[i]);
      }
    }
  }

  // 5. Radio seeds (online songs with positive score only)
  final topOnlineIds =
      (songScores.entries
              .where(
                (e) =>
                    e.key.startsWith('yt:') &&
                    e.value > 0 &&
                    !rejected.contains(e.key),
              )
              .toList()
            ..sort((a, b) => b.value.compareTo(a.value)))
          .take(10)
          .map((e) => e.key.substring(3))
          .toList();

  // 6. Cluster profiles: key = (dominant genre of artist, language script)
  final clusterScores = <String, double>{};
  final clusterArtists = <String, List<String>>{};
  final clusterGenres = <String, Map<String, int>>{};
  final clusterOnlineSongs = <String, Set<String>>{};
  final clusterInfo = <String, ({String genre, String script})>{};

  artistScores.forEach((artist, score) {
    if (score <= 0) return;
    final gMap = artistGenres[artist] ?? {};
    var dominantGenre = 'General';
    if (gMap.isNotEmpty) {
      dominantGenre =
          (gMap.entries.toList()..sort((a, b) => b.value.compareTo(a.value)))
              .first
              .key;
    } else if (taste.genres.isNotEmpty) {
      dominantGenre = taste.genres.first;
    }

    final sMap = artistScripts[artist] ?? {};
    var dominantScript = UnicodeScript.detect(artist);
    if (sMap.isNotEmpty) {
      dominantScript =
          (sMap.entries.toList()..sort((a, b) => b.value.compareTo(a.value)))
              .first
              .key;
    }
    final scriptLabel = dominantScript.label;
    final clusterKey = '$dominantGenre · $scriptLabel';

    clusterScores.update(clusterKey, (v) => v + score, ifAbsent: () => score);
    clusterArtists.putIfAbsent(clusterKey, () => []).add(artist);
    clusterInfo[clusterKey] = (genre: dominantGenre, script: scriptLabel);

    if (gMap.isNotEmpty) {
      final cg = clusterGenres.putIfAbsent(clusterKey, () => {});
      gMap.forEach(
        (g, count) => cg.update(g, (v) => v + count, ifAbsent: () => count),
      );
    }
    final online = artistOnlineSongs[artist];
    if (online != null) {
      clusterOnlineSongs.putIfAbsent(clusterKey, () => {}).addAll(online);
    }
  });

  final sortedClusters = clusterScores.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  final bestScore = sortedClusters.firstOrNull?.value ?? 0.0;
  final threshold = bestScore * 0.1;

  final profiles = <TasteProfileCluster>[];
  for (final entry in sortedClusters) {
    if (entry.value < threshold && profiles.isNotEmpty) break;
    if (taste.hiddenProfileKeys.contains(entry.key)) continue;

    final info = clusterInfo[entry.key]!;
    final artistsInCluster = clusterArtists[entry.key] ?? [];
    artistsInCluster.sort(
      (a, b) => (artistScores[b] ?? 0.0).compareTo(artistScores[a] ?? 0.0),
    );

    final gMap = clusterGenres[entry.key] ?? {};
    final topG =
        (gMap.entries.toList()..sort((a, b) => b.value.compareTo(a.value)))
            .take(5)
            .map((e) => e.key)
            .toList();

    profiles.add(
      TasteProfileCluster(
        key: entry.key,
        dominantGenre: info.genre,
        script: info.script,
        score: entry.value,
        topArtists: artistsInCluster.take(5).toList(),
        topGenres: topG.isNotEmpty ? topG : [info.genre],
        topOnlineSeedIds: (clusterOnlineSongs[entry.key] ?? {})
            .take(5)
            .toList(),
      ),
    );
    if (profiles.length >= 4) break;
  }

  return TasteProfileSnapshot(
    builtAt: current,
    topArtists: topArtists.take(8).toList(),
    topOnlineIds: topOnlineIds,
    recentSearches: taste.recentSearches.take(5).toList(),
    genres: taste.genres,
    profiles: profiles,
    artistScores: artistScores,
    risingArtists: risingArtists,
    dayPartArtists: dayPartArtists,
    fadingArtists: fadingArtists,
    traitScores: traitScores,
    risingTraits: risingTraits,
    dayPartTraits: dayPartTraits,
    fadingTraits: fadingTraits,
    artistGenres: artistGenre,
    newAppetite: appetite(_Age.fresh),
    oldAppetite: appetite(_Age.old),
    comebacks: comebacks.take(40).toList(),
  );
}

/// How long ago a song was played before this play.
enum _Age { fresh, recent, old }

/// How well a song fits [profile], and what the user wants right now.
class TasteScorer {
  TasteScorer(this.profile, {this.mood = const SessionMood()}) {
    profile.artistScores.forEach((name, v) {
      _artists.update(
        name.trim().toLowerCase(),
        (old) => old + v,
        ifAbsent: () => v,
      );
    });
    for (final s in mood.recentSkips) {
      _skippedPaths.add(s.path);
      for (final a in _credits(s.artist, s.title)) {
        _skippedArtists.update(a, (v) => v + 1, ifAbsent: () => 1);
      }
    }
    if (mood.restless) {
      final counts = <String, int>{};
      for (final s in mood.run) {
        for (final tr in profile.traitsOf(
          title: s.title,
          artist: s.artist,
          genre: s.genre,
        )) {
          counts.update(tr, (v) => v + 1, ifAbsent: () => 1);
        }
      }
      _tiredTraits.addAll([
        for (final e in counts.entries)
          if (e.value >= mood.run.length * 0.6) e.key,
      ]);
    }
  }

  final TasteProfileSnapshot profile;
  final SessionMood mood;

  final _artists = <String, double>{};
  final _skippedPaths = <String>{};
  final _skippedArtists = <String, int>{};
  final _tiredTraits = <String>{};

  static Set<String> _lower(Iterable<String> l) => {
    for (final a in l) a.trim().toLowerCase(),
  };
  static Set<String> _credits(String? artist, String title) =>
      _lower(splitArtistCredits(artist, title));

  late final _top = _lower(profile.topArtists);
  late final _rising = _lower(profile.risingArtists);
  late final _dayPart = _lower(profile.dayPartArtists);
  late final _fading = _lower(profile.fadingArtists);
  late final _risingTraits = profile.risingTraits.toSet();
  late final _partTraits = profile.dayPartTraits.toSet();
  late final _fadingTraits = profile.fadingTraits.toSet();
  late final _comebacks = profile.comebacks.toSet();
  late final _maxArtist = _artists.values.fold<double>(1, math.max);
  late final _maxTrait = profile.traitScores.values.fold<double>(1, math.max);

  /// Dislikes are measured on their own scale (one dislike = -1), or they
  /// would mean nothing next to a favourite's hundreds of plays.
  static double _fit(double v, double max) =>
      v < 0 ? math.max(-1.0, v / 3) : math.min(1.0, v / max);

  ({double score, bool isProfileArtist}) score({
    required String path,
    required String title,
    String? artist,
    String? album,
    String? genre,
  }) {
    final names = _credits(artist, title);
    final fits = [
      for (final n in names)
        if (_artists[n] case final v?) _fit(v, _maxArtist),
    ];
    // The best-loved name counts, and so does a disliked one beside it.
    var score = fits.fold<double>(0, math.max) + fits.fold<double>(0, math.min);

    final fading = names.any(_fading.contains);
    final isProfile =
        !fading && names.any((n) => _top.contains(n) || _rising.contains(n));
    if (isProfile) score += 0.5;
    // Where taste is heading now, and what fits this time of day.
    if (names.any(_rising.contains)) score += 0.4;
    if (names.any(_dayPart.contains)) score += 0.25;
    if (fading) score -= 0.6;

    // What the song is: its genre, mood, kind of recording and language,
    // against what the user plays (and lately skips) of each.
    final traits = profile.traitsOf(
      title: title,
      artist: artist,
      album: album,
      genre: genre,
    );
    if (traits.isNotEmpty) {
      // Language is near-universal, so it counts on its own; the rest add
      // up (two strong matches fill it) rather than average, so a song
      // with more of what the user likes outranks one with less.
      var lang = 0.0;
      var other = 0.0;
      for (final tr in traits) {
        final fit = _fit(profile.traitScores[tr] ?? 0, _maxTrait);
        if (tr.startsWith('lang:')) {
          lang = math.max(lang, fit);
        } else {
          other += fit;
        }
      }
      score += 0.25 * lang + 0.5 * (other / 2).clamp(-1.0, 1.0);
      if (traits.any(_risingTraits.contains)) score += 0.2;
      if (traits.any(_partTraits.contains)) score += 0.15;
      if (traits.any(_fadingTraits.contains)) score -= 0.4;
      if (traits.any(_tiredTraits.contains)) score -= 0.4;
    }

    // Right now: less of what was just skipped.
    if (_skippedPaths.contains(path)) score -= 1;
    final skipped = names.fold<int>(
      0,
      (m, n) => math.max(m, _skippedArtists[n] ?? 0),
    );
    score -= 0.4 * math.min(2, skipped);
    if (_comebacks.contains(path)) {
      score += profile.oldAppetite + (mood.wantsFamiliar ? 0.8 : 0);
    }
    return (score: score, isProfileArtist: isProfile);
  }

  /// The share of picks that should reach beyond the user's own artists.
  double get exploreShare => mood.wantsFamiliar
      ? 0.1
      : mood.wantsNew
      ? math.max(0.5, profile.newAppetite)
      : profile.newAppetite;

  /// [score] for picking from the user's own library, where "new" is a song
  /// they own but never played.
  double libraryScore(Song song, DateTime now) {
    var s = score(
      path: song.path,
      title: song.title,
      artist: song.artist,
      album: song.album,
      genre: song.genre,
    ).score;
    final last = song.lastPlayed;
    if (song.playCount == 0) {
      s += 2 * (profile.newAppetite - TasteProfileSnapshot.defaultAppetite);
      if (mood.wantsNew) s += 1;
      if (mood.wantsFamiliar) s -= 1;
    } else if (last != null && now.difference(last).inHours < 24) {
      s -= 1;
    }
    return s;
  }
}

/// One of [songs], better fits more likely but never certain.
Song? pickFromLibrary(
  List<Song> songs,
  TasteScorer scorer, {
  Set<String> exclude = const {},
  math.Random? random,
  DateTime? now,
}) {
  if (songs.isEmpty) return null;
  final rng = random ?? math.Random();
  final at = now ?? DateTime.now();
  // shortcut: scores 60 random songs, not the whole library, to keep skips
  // instant; precompute scores if rare favourites surface too seldom.
  final pool = <Song>{
    for (var i = 0; i < 60; i++) songs[rng.nextInt(songs.length)],
  }.where((s) => !exclude.contains(s.path)).toList();
  if (pool.isEmpty) return null;
  final weights = [
    for (final s in pool) math.exp(1.5 * scorer.libraryScore(s, at)),
  ];
  var roll = rng.nextDouble() * weights.fold<double>(0, (a, w) => a + w);
  for (final (i, w) in weights.indexed) {
    roll -= w;
    if (roll <= 0) return pool[i];
  }
  return pool.last;
}
