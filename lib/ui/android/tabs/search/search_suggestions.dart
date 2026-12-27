part of 'android_search_tab.dart';

/// The rows under the field while typing, in the results' place ([child],
/// which shows again when there is nothing to suggest).
class _Suggestions extends ConsumerStatefulWidget {
  const _Suggestions({
    required this.query,
    required this.results,
    required this.onPick,
    required this.onInsert,
    required this.child,
  });

  final String query;
  final SearchResults? results;
  final ValueChanged<String> onPick;

  /// The arrow: puts the text in the field without searching for it yet.
  final ValueChanged<String> onInsert;
  final Widget child;

  @override
  ConsumerState<_Suggestions> createState() => _SuggestionsState();
}

class _SuggestionsState extends ConsumerState<_Suggestions> {
  @override
  Widget build(BuildContext context) {
    final query = widget.query.trim();
    final results = widget.results;
    final items = searchSuggestions(
      query: query,
      recent: ref.watch(recentSearchesProvider),
      library: [
        for (final a in results?.artists ?? const <Artist>[]) a.name,
        for (final a in results?.albums ?? const <Album>[]) a.name,
        for (final s in results?.songs ?? const <Song>[]) s.title,
      ],
    );
    if (items.isEmpty) return widget.child;

    return ListView.builder(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.s16,
        AppSpacing.s8,
        AppSpacing.s16,
        MediaQuery.viewInsetsOf(context).bottom + 200,
      ),
      itemCount: items.length,
      itemBuilder: (context, i) {
        final item = items[i];
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.s8),
          child: Material(
            color: AppColors.sheetCard,
            borderRadius: BorderRadius.circular(AppRadius.ml),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => widget.onPick(item.text),
              child: Row(
                children: [
                  const SizedBox(width: AppSpacing.s16),
                  Icon(
                    switch (item.source) {
                      SuggestionSource.recent => LucideIcons.history,
                      SuggestionSource.library => LucideIcons.music,
                    },
                    size: 16,
                    color: Colors.white.withValues(alpha: 0.5),
                  ),
                  const SizedBox(width: AppSpacing.s12),
                  Expanded(
                    child: Text(
                      item.text,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppFonts.jostStyle(
                        color: Colors.white,
                        fontSize: 15,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: context.l10n.insertSuggestion,
                    icon: Icon(
                      LucideIcons.arrowUpLeft,
                      size: 18,
                      color: Colors.white.withValues(alpha: 0.6),
                    ),
                    onPressed: () => widget.onInsert(item.text),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
