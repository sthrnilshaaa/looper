part of 'android_search_tab.dart';

/// The tab title over a pill search field, in Looper Analyze's header type.
class _SearchHeader extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onClear;

  const _SearchHeader({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onSubmitted,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // The two-line header of the other tabs ("All / Songs").
        LargeTabHeader(
          eyebrow: l10n.searchEyebrow,
          title: l10n.searchHeaderTitle,
          showSearch: false,
          titleChild: _TypingTitle(query: controller),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
          child: Container(
            height: 58,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.055),
              borderRadius: BorderRadius.circular(29), // a full pill
            ),
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              textInputAction: TextInputAction.search,
              onChanged: onChanged,
              onSubmitted: onSubmitted,
              style: AppFonts.jostStyle(color: Colors.white, fontSize: 15),
              cursorColor: Theme.of(context).colorScheme.primary,
              decoration: InputDecoration(
                hintText: l10n.searchLibraryHint,
                hintStyle: AppFonts.jostStyle(
                  color: Colors.white.withValues(alpha: 0.45),
                  fontSize: 15,
                ),
                prefixIcon: Icon(
                  LucideIcons.search,
                  size: 18,
                  color: Colors.white.withValues(alpha: 0.6),
                ),
                suffixIcon: ValueListenableBuilder<TextEditingValue>(
                  valueListenable: controller,
                  builder: (context, value, _) => value.text.isEmpty
                      ? const SizedBox.shrink()
                      : IconButton(
                          icon: const Icon(LucideIcons.x, size: 18),
                          color: Colors.white70,
                          tooltip: l10n.clear,
                          onPressed: onClear,
                        ),
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 18),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The header's second line, typed out letter by letter, held, erased, then
/// the next: what you can search, a greeting for the time of day, and your
/// own music (most played artist and song, latest search).
class _TypingTitle extends ConsumerStatefulWidget {
  /// While it holds text, the line cycles words from the library related to
  /// it (matching artists, albums, titles) instead.
  final TextEditingController query;
  const _TypingTitle({required this.query});

  @override
  ConsumerState<_TypingTitle> createState() => _TypingTitleState();
}

enum _Typing { typing, holding, erasing }

class _TypingTitleState extends ConsumerState<_TypingTitle> {
  static const _typeLetter = Duration(milliseconds: 95);
  static const _eraseLetter = Duration(milliseconds: 45);
  static const _hold = Duration(milliseconds: 3800);
  static const _beat = Duration(milliseconds: 450);

  Timer? _timer;

  /// Position in [_phrases]: the line on screen, or the one coming up.
  int _phrase = 0;

  /// The line being typed, held or erased; null until the first build.
  String? _current;
  int _shown = 0;
  _Typing _mode = _Typing.holding;
  String _lastQuery = '';

  @override
  void initState() {
    super.initState();
    widget.query.addListener(_onQuery);
    _schedule(_hold);
  }

  @override
  void dispose() {
    widget.query.removeListener(_onQuery);
    _timer?.cancel();
    super.dispose();
  }

  // A new query shows its first related word: erased and typed only when it
  // differs from the line already up, so typing "oli" -> "olivia" keeps
  // "Olivia Rodrigo" still instead of retyping it on every letter.
  void _onQuery() {
    final q = widget.query.text.trim();
    if (q == _lastQuery) return;
    _lastQuery = q;
    _phrase = 0;
    if (_phrases().first == _current) {
      if (_mode == _Typing.erasing) _mode = _Typing.typing;
      return;
    }
    if (_mode != _Typing.erasing) {
      _mode = _Typing.erasing;
      _schedule(_eraseLetter);
    }
  }

  /// Distinct artists, albums and titles in the library containing [q].
  String? _relatedFor;
  List<String> _relatedCache = const [];

  List<String> _related(String q) {
    if (q == _relatedFor) return _relatedCache;
    _relatedFor = q;
    return _relatedCache = _scan(q);
  }

  List<String> _scan(String q) {
    final needle = q.toLowerCase();
    final songs = ref.read(libraryProvider).songs;
    final seen = <String>{};
    final out = <String>[];
    void add(String? v) {
      if (v == null || v.isEmpty || out.length >= 6) return;
      if (v.toLowerCase().contains(needle) && seen.add(v.toLowerCase())) {
        out.add(v);
      }
    }

    for (final s in songs) {
      add(s.artist);
      add(s.album);
      add(s.title);
      if (out.length >= 6) break;
    }
    return out;
  }

  void _schedule(Duration wait) {
    _timer?.cancel();
    _timer = Timer(wait, _step);
  }

  List<String> _phrases() {
    final l10n = context.l10n;
    final q = widget.query.text.trim();
    if (q.isNotEmpty) {
      final related = _related(q);
      return related.isEmpty ? [q] : related;
    }
    final hour = DateTime.now().hour;
    final greeting = hour >= 5 && hour < 12
        ? l10n.goodMorning
        : hour >= 12 && hour < 17
        ? l10n.goodAfternoon
        : hour >= 17 && hour < 22
        ? l10n.goodEvening
        : l10n.lateNight;
    final top = ref.read(topSongsProvider).asData?.value ?? const <Song>[];
    final played = top.where((s) => s.playCount > 0).toList();
    final artist = played.firstOrNull?.artist;
    final recent = ref.read(recentSearchesProvider).firstOrNull;
    // Static, dynamic and personal lines take turns.
    return [
      l10n.searchHeaderTitle,
      greeting,
      l10n.lyrics,
      if (artist != null && artist.isNotEmpty) artist,
      l10n.albums,
      if (played.isNotEmpty) played.first.title,
      l10n.artists,
      if (recent != null && recent.isNotEmpty) recent,
      l10n.playlists,
    ];
  }

  void _step() {
    if (!mounted) return;
    // Hidden tab: check back later instead of animating offscreen.
    if (!TickerMode.valuesOf(context).enabled) {
      return _schedule(const Duration(seconds: 1));
    }
    final phrases = _phrases();
    final current = _current ??= phrases.first;
    switch (_mode) {
      case _Typing.holding:
        final next = phrases[(_phrase + 1) % phrases.length];
        _phrase = (_phrase + 1) % phrases.length;
        // The same word again (one related word, a repeat): just stay.
        if (next == current) return _schedule(_hold);
        _mode = _Typing.erasing;
        _schedule(_eraseLetter);
      case _Typing.erasing:
        setState(() => _shown = (_shown - 1).clamp(0, typingLength(current)));
        if (_shown > 0) return _schedule(_eraseLetter);
        setState(() {
          _current = phrases[_phrase % phrases.length];
          _mode = _Typing.typing;
        });
        _schedule(_beat);
      case _Typing.typing:
        setState(() => _shown = (_shown + 1).clamp(0, typingLength(current)));
        if (_shown < typingLength(current)) return _schedule(_typeLetter);
        _mode = _Typing.holding;
        _schedule(_hold);
    }
  }

  @override
  Widget build(BuildContext context) {
    final style = LargeTabHeader.titleStyle;
    if (Motion.reducedOf(context)) {
      return Text(context.l10n.searchHeaderTitle, style: style);
    }
    // Opens on the first line already typed.
    final current = _current ??= _phrases().first;
    if (_shown == 0 && _mode == _Typing.holding) {
      _shown = typingLength(current);
    }
    return Row(
      children: [
        Flexible(
          child: Text(
            typingPrefix(current, _shown),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: style,
          ),
        ),
        // Caret.
        Container(
          width: 3,
          height: 28,
          margin: const EdgeInsets.only(left: 3),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ],
    );
  }
}

/// A rounded pill button: [accent] filled with black text (Analyze's
/// selected pill), otherwise the quiet white-6% pill.
class _Pill extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final bool accent;
  final IconData? icon;

  const _Pill({
    required this.label,
    this.onTap,
    this.accent = false,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final accentColor = Theme.of(context).colorScheme.primary;
    final foreground = accent
        ? Colors.black
        : Colors.white.withValues(alpha: 0.85);
    return Material(
      color: accent ? accentColor : Colors.white.withValues(alpha: 0.06),
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap == null
            ? null
            : () {
                AppHaptics.selection();
                onTap!();
              },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: AppFonts.jostStyle(
                  color: foreground,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (icon != null) ...[
                const SizedBox(width: 4),
                Icon(icon, size: 14, color: foreground),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Replaces the search field while songs are selected.
class _SelectionBar extends StatelessWidget {
  final int count;
  final VoidCallback onCancel;
  final VoidCallback onSelectAll;
  final VoidCallback onAddToPlaylist;

  const _SelectionBar({
    super.key,
    required this.count,
    required this.onCancel,
    required this.onSelectAll,
    required this.onAddToPlaylist,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
      child: SizedBox(
        height: 48,
        child: Row(
          children: [
            Tooltip(
              message: l10n.cancel,
              child: Material(
                color: Colors.white.withValues(alpha: 0.055),
                shape: const CircleBorder(),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: onCancel,
                  child: const SizedBox.square(
                    dimension: 48,
                    child: Icon(LucideIcons.x, size: 20, color: Colors.white),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                l10n.selectedCount(count),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppFonts.jostStyle(
                  color: Colors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.3,
                ),
              ),
            ),
            _Pill(label: l10n.selectAll, onTap: onSelectAll),
            const SizedBox(width: 6),
            // Short label so the selection count keeps its room; the
            // tooltip carries the full name.
            Tooltip(
              message: l10n.addToPlaylists,
              child: _Pill(
                label: l10n.add,
                icon: LucideIcons.listPlus,
                accent: true,
                onTap: onAddToPlaylist,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The row of result-kind filters under the search field.
class _KindChips extends StatelessWidget {
  final Map<_SearchKind, int> counts;
  final _SearchKind selected;
  final ValueChanged<_SearchKind> onSelected;

  const _KindChips({
    required this.counts,
    required this.selected,
    required this.onSelected,
  });

  String _label(AppLocalizations l10n, _SearchKind kind) => switch (kind) {
    _SearchKind.all => l10n.searchFilterAll,
    _SearchKind.songs => l10n.songs,
    _SearchKind.artists => l10n.artists,
    _SearchKind.albums => l10n.albums,
    _SearchKind.playlists => l10n.playlists,
    _SearchKind.genres => l10n.genres,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;
    final kinds = counts.keys.toList();
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
        itemCount: kinds.length,
        separatorBuilder: (_, _) => const SizedBox(width: 6),
        itemBuilder: (context, index) {
          final kind = kinds[index];
          final isSelected = kind == selected;
          final foreground = isSelected
              ? Colors.black
              : Colors.white.withValues(alpha: 0.6);
          return GestureDetector(
            onTap: isSelected ? null : () => onSelected(kind),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOut,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected
                    ? colorScheme.primary
                    : Colors.white.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _label(l10n, kind),
                    style: AppFonts.jostStyle(
                      color: foreground,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (kind != _SearchKind.all) ...[
                    const SizedBox(width: 6),
                    Text(
                      '${counts[kind]}',
                      style: AppFonts.jostStyle(
                        color: foreground.withValues(alpha: 0.65),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
