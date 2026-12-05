import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:looper_player/core/services/haptics/app_haptics.dart';
import 'package:looper_player/core/services/support_prompt.dart';
import 'package:looper_player/core/theme/app_fonts.dart';
import 'package:looper_player/core/utils/app_links.dart';
import 'package:looper_player/core/utils/motion.dart';
import 'package:looper_player/features/settings/presentation/screens/settings_view/settings_view.dart';
import 'package:looper_player/l10n/app_localizations.dart';
import 'package:looper_player/ui/widgets/sheets/sheet_drag_handle.dart';

import 'package:looper_player/core/theme/app_tokens.dart';

/// Opens the "Support Looper's development!" sheet (Figma Frame 68020) and
/// records the showing for [SupportPrompt]'s schedule.
Future<void> showSupportUsSheet(
  BuildContext context,
  WidgetRef ref, {
  SupportSchedule? schedule,
}) async {
  final visible = ref.read(supportUsSheetVisibleProvider.notifier);
  visible.set(true);
  await SupportPrompt.markShown(
    waitDays: schedule?.noThanksDays ?? SupportPrompt.defaultDays,
  );
  if (!context.mounted) {
    visible.set(false);
    return;
  }
  await showModalBottomSheet<void>(
    context: context,
    // Root: over the shell's navbar and its fade (Settings opens it from the
    // tab navigator, under them), and the page zooms out behind it.
    useRootNavigator: true,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    barrierColor: Colors.black54,
    builder: (_) => _SupportUsSheet(
      schedule: schedule,
    ),
  );
  visible.set(false);
}

/// Opens a remote alert from `media/messages.json` in the same sheet style as
/// Support Us and marks [message.id] as seen.
Future<void> showRemoteMessageSheet(
  BuildContext context,
  WidgetRef ref, {
  required RemoteMessage message,
}) async {
  final visible = ref.read(supportUsSheetVisibleProvider.notifier);
  visible.set(true);
  await RemoteMessagePrompt.markSeen(message.id);
  if (!context.mounted) {
    visible.set(false);
    return;
  }
  await showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    barrierColor: Colors.black54,
    builder: (_) => _RemoteMessageSheet(message: message),
  );
  visible.set(false);
}

Future<void> _launchExternal(String url) async {
  try {
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  } catch (_) {}
}

class _SupportUsSheet extends StatelessWidget {
  const _SupportUsSheet({this.schedule});

  final SupportSchedule? schedule;

  Future<void> _open(BuildContext context, String url, int waitDays) async {
    AppHaptics.medium();
    await SupportPrompt.extendTo(waitDays);
    await _launchExternal(url);
    if (context.mounted) Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return _SupportSheetFrame(
      backdrop: l10n.supportSheetBackdrop,
      title: l10n.supportSheetTitle,
      body: l10n.supportDevelopmentDesc,
      actions: [
        _SheetButton(
          height: 68,
          icon: SvgPicture.asset(
            'assets/icons/app/coffee.svg',
            height: 20,
            colorFilter: const ColorFilter.mode(
              Colors.white,
              BlendMode.srcIn,
            ),
          ),
          label: l10n.supportOnKofi,
          onTap: () => _open(
            context,
            AppLinks.koFi,
            schedule?.kofiDays ?? SupportPrompt.kofiDays,
          ),
        ),
        const SizedBox(height: AppSpacing.s10),
        _SheetButton(
          icon: const Icon(
            Icons.star_rounded,
            size: 22,
            color: Colors.white,
          ),
          label: l10n.supportSheetStarGithub,
          onTap: () => _open(
            context,
            AppLinks.githubRepo,
            schedule?.starDays ?? SupportPrompt.starDays,
          ),
        ),
        const SizedBox(height: AppSpacing.s10),
        _SheetButton(
          label: l10n.supportSheetNoThanks,
          dim: true,
          onTap: () {
            AppHaptics.light();
            Navigator.of(context).maybePop();
          },
        ),
      ],
    );
  }
}

class _RemoteMessageSheet extends StatelessWidget {
  const _RemoteMessageSheet({required this.message});

  final RemoteMessage message;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final url = message.url;
    final button = message.button;

    return _SupportSheetFrame(
      backdrop: message.backdrop ?? l10n.supportSheetBackdrop,
      title: message.title,
      body: message.body,
      actions: [
        if (url != null && button != null) ...[
          _SheetButton(
            height: 68,
            label: button,
            onTap: () async {
              AppHaptics.medium();
              await _launchExternal(url);
              if (context.mounted) Navigator.of(context).maybePop();
            },
          ),
          const SizedBox(height: AppSpacing.s10),
        ],
        _SheetButton(
          label: l10n.close,
          dim: true,
          onTap: () {
            AppHaptics.light();
            Navigator.of(context).maybePop();
          },
        ),
      ],
    );
  }
}

class _SupportSheetFrame extends StatelessWidget {
  const _SupportSheetFrame({
    required this.backdrop,
    required this.title,
    required this.body,
    required this.actions,
  });

  final String backdrop;
  final String title;
  final String body;
  final List<Widget> actions;

  static const _bandHeight = 134.0;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: AppRadius.sheetTop,
      child: ColoredBox(
        color: AppColors.grey0D,
        child: SingleChildScrollView(
          child: Stack(
            children: [
              _MarqueeBand(
                text: backdrop,
                height: _bandHeight,
              ),
              const Positioned(
                top: 15,
                left: 0,
                right: 0,
                child: Center(child: SheetDragHandle()),
              ),
              const Positioned(top: 98, left: -62, child: _BlinkingMascot()),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  19,
                  156,
                  19,
                  MediaQuery.paddingOf(context).bottom + 29,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(
                        left: 90,
                        right: AppSpacing.s6,
                      ),
                      child: Text(
                        title,
                        textAlign: TextAlign.right,
                        style: AppFonts.settingsStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w700,
                          height: 1.12,
                          color: Colors.white,
                          // Figma -4 %.
                        ).copyWith(letterSpacing: 30 * -0.04),
                      ),
                    ),
                    const SizedBox(height: 34),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.s6,
                      ),
                      child: Text(
                        body,
                        style: AppFonts.settingsStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          height: 1.43,
                          color: Colors.white.withValues(alpha: 0.5),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s40),
                    ...actions,
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SheetButton extends StatelessWidget {
  const _SheetButton({
    required this.label,
    required this.onTap,
    this.icon,
    this.height = 65,
    this.dim = false,
  });

  final String label;
  final VoidCallback onTap;
  final Widget? icon;
  final double height;
  final bool dim;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.grey18,
      borderRadius: BorderRadius.circular(AppRadius.xl),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: height,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                icon!,
                const SizedBox(width: AppSpacing.s10),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppFonts.settingsStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w500,
                    color: dim
                        ? Colors.white.withValues(alpha: 0.5)
                        : Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The grey band's two rows of backdrop words, scrolling sideways in
/// opposite directions (held still under reduced motion).
class _MarqueeBand extends StatefulWidget {
  const _MarqueeBand({required this.text, required this.height});

  final String text;
  final double height;

  @override
  State<_MarqueeBand> createState() => _MarqueeBandState();
}

class _MarqueeBandState extends State<_MarqueeBand>
    with SingleTickerProviderStateMixin {
  late final AnimationController _scroll = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 14),
  );

  static final _style = AppFonts.settingsStyle(
    fontSize: 64,
    fontWeight: FontWeight.w600,
    height: 1.0,
    color: const Color(0xFF2E2E2E),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Motion.reducedOf(context)) {
      _scroll.stop();
    } else if (!_scroll.isAnimating) {
      _scroll.repeat();
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final phrase = '${widget.text}   ';
    final painter = TextPainter(
      text: TextSpan(text: phrase, style: _style),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    final w = painter.width;
    painter.dispose();
    // Enough copies to cover the band while one copy's width scrolls by.
    final copies = (MediaQuery.sizeOf(context).width / w).ceil() + 3;
    Widget row(double dx, double dy) => Transform.translate(
      offset: Offset(dx, dy),
      child: Text(phrase * copies, softWrap: false, style: _style),
    );

    return Container(
      height: widget.height,
      color: AppColors.grey23,
      child: ExcludeSemantics(
        child: RepaintBoundary(
          child: OverflowBox(
            alignment: Alignment.topLeft,
            maxWidth: double.infinity,
            child: AnimatedBuilder(
              animation: _scroll,
              builder: (context, _) {
                final shift = _scroll.value * w;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    row(-shift - 113 % w, -10), // leftwards
                    row(shift - 2 * w + 31 % w, -2), // rightwards
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// The mascot from the frame, blinking like a person: the eyes squeeze shut
/// fast and open a little slower, after gaps of 1.5, 1.5, 3, 1 and 3 s, looped.
class _BlinkingMascot extends StatefulWidget {
  const _BlinkingMascot();

  @override
  State<_BlinkingMascot> createState() => _BlinkingMascotState();
}

class _BlinkingMascotState extends State<_BlinkingMascot>
    with SingleTickerProviderStateMixin {
  static const _gapsMs = [1500, 1500, 3000, 1000, 3000];
  static const _closeMs = 70, _openMs = 110;

  late final AnimationController _blink = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: _gapsMs.fold(0, (a, b) => a + b)),
  );

  // Each gap ends in a blink: open, ~70 ms to close, ~110 ms to open again.
  static final _eyeScale = TweenSequence<double>([
    for (final gap in _gapsMs) ...[
      TweenSequenceItem(
        tween: ConstantTween(1.0),
        weight: (gap - _closeMs - _openMs).toDouble(),
      ),
      TweenSequenceItem(
        tween: Tween(
          begin: 1.0,
          end: 0.08,
        ).chain(CurveTween(curve: AppCurves.easeIn)),
        weight: _closeMs.toDouble(),
      ),
      TweenSequenceItem(
        tween: Tween(
          begin: 0.08,
          end: 1.0,
        ).chain(CurveTween(curve: AppCurves.easeOut)),
        weight: _openMs.toDouble(),
      ),
    ],
  ]);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Motion.reducedOf(context)) {
      _blink.stop();
      _blink.value = 0;
    } else if (!_blink.isAnimating) {
      _blink.repeat();
    }
  }

  @override
  void dispose() {
    _blink.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 164,
      height: 143,
      child: Stack(
        children: [
          SvgPicture.asset('assets/icons/app/support_mascot_body.svg'),
          AnimatedBuilder(
            animation: _blink,
            builder: (context, child) => Transform(
              // The eyes' shared centre (x 65, y 127.5 in the frame).
              alignment: const Alignment(0.549, -0.587),
              transform: Matrix4.diagonal3Values(
                1,
                _eyeScale.transform(_blink.value),
                1,
              ),
              child: child,
            ),
            child: SvgPicture.asset('assets/icons/app/support_mascot_eyes.svg'),
          ),
        ],
      ),
    );
  }
}
