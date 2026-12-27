/// What the search field offers while typing [query], at most [max]: the
/// user's own [recent] searches first, then names from the [library]. No
/// repeats, and never the query itself.
List<({String text, SuggestionSource source})> searchSuggestions({
  required String query,
  List<String> recent = const [],
  Iterable<String> library = const [],
  int max = 7,
}) {
  final typed = query.trim().toLowerCase();
  if (typed.isEmpty) return const [];
  final seen = {typed};
  final out = <({String text, SuggestionSource source})>[];

  void take(Iterable<String> from, SuggestionSource source, int limit) {
    var taken = 0;
    for (final raw in from) {
      if (taken == limit || out.length == max) return;
      final text = raw.trim();
      if (text.isEmpty || !seen.add(text.toLowerCase())) continue;
      out.add((text: text, source: source));
      taken++;
    }
  }

  // Names that start with the query before those that only contain it.
  Iterable<String> matching(Iterable<String> all) {
    final hits = [
      for (final s in all)
        if (s.toLowerCase().contains(typed)) s,
    ];
    bool starts(String s) => s.trim().toLowerCase().startsWith(typed);
    return hits.where(starts).followedBy(hits.where((s) => !starts(s)));
  }

  take(matching(recent), SuggestionSource.recent, 3);
  take(matching(library), SuggestionSource.library, max);
  return out;
}

enum SuggestionSource { recent, library }
