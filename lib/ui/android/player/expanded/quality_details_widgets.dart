part of 'quality_details_sheet.dart';

// Stream Info sheet pieces, measured off Figma "iPhone 17 - 668".
const Color _cardColor = AppColors.white10; // #1A1A1A over the black sheet
const BorderRadius _cardRadius = BorderRadius.all(
  Radius.circular(AppRadius.md),
);

TextStyle _muted(double size) => AppFonts.jostStyle(
  color: Colors.white54,
  fontSize: size,
  fontWeight: FontWeight.w500,
);

TextStyle _strong(double size) => AppFonts.jostStyle(
  color: Colors.white,
  fontSize: size,
  fontWeight: FontWeight.w600,
);

class _SongRow extends StatelessWidget {
  final Song song;

  const _SongRow({required this.song});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SongArtwork(
          song: song,
          size: 46,
          borderRadius: BorderRadius.circular(AppRadius.md),
          showIndicator: false,
        ),
        const SizedBox(width: AppSpacing.s14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                song.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppFonts.jostStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (song.artist?.isNotEmpty ?? false)
                Text(
                  song.artist!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppFonts.jostStyle(
                    color: Colors.white60,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SourceCard extends StatelessWidget {
  final String label;
  final String value;
  final bool online;

  const _SourceCard({
    required this.label,
    required this.value,
    required this.online,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s15),
      decoration: const BoxDecoration(
        color: _cardColor,
        borderRadius: _cardRadius,
      ),
      child: Row(
        children: [
          Text(label, style: _muted(15)),
          const Spacer(),
          Container(
            width: 18,
            height: 18,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: online ? const Color(0xFFFF0000) : Colors.white24,
            ),
            child: Icon(
              online ? LucideIcons.play : LucideIcons.music,
              size: 10,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: AppSpacing.s10),
          Flexible(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppFonts.jostStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One of the three tiles under the source: label on top, value below.
class _Metric extends StatelessWidget {
  final String label;
  final String value;

  const _Metric(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        height: 78,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s15),
        decoration: const BoxDecoration(
          color: _cardColor,
          borderRadius: _cardRadius,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: _muted(14),
            ),
            const SizedBox(height: AppSpacing.s6),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppFonts.jostStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A carousel column: heading with a rule running to the card's edge, then
/// the card of label/value rows (and any [actions] under them).
class _InfoCard extends StatelessWidget {
  static const double width = 235;

  final String title;
  final List<(String, String)> rows;
  final List<Widget> actions;

  const _InfoCard({
    required this.title,
    required this.rows,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const SizedBox(width: AppSpacing.s3),
              Text(title, style: _strong(16)),
              const SizedBox(width: AppSpacing.s10),
              const Expanded(
                child: Divider(height: 1, thickness: 1, color: _cardColor),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s10),
          Expanded(
            child: Container(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.s15,
                AppSpacing.s10,
                AppSpacing.s17,
                AppSpacing.s10,
              ),
              decoration: const BoxDecoration(
                color: _cardColor,
                borderRadius: _cardRadius,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (label, value) in rows)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.s3,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(label, style: _muted(14.5)),
                          const SizedBox(width: AppSpacing.s12),
                          Expanded(
                            child: Text(
                              value,
                              textAlign: TextAlign.end,
                              style: AppFonts.jostStyle(
                                color: Colors.white,
                                fontSize: 14.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  for (final action in actions)
                    Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.s8),
                      child: action,
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PillButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _PillButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.08),
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s12,
            vertical: AppSpacing.s9,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _strong(13),
          ),
        ),
      ),
    );
  }
}
