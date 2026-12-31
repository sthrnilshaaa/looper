import 'package:flutter/material.dart';
import 'package:looper_player/core/motion/tab_jelly.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:looper_player/core/services/haptics/app_haptics.dart';
import 'package:looper_player/ui/widgets/common/premium_section.dart';
import 'package:looper_player/core/services/support_payments.dart';
import 'package:looper_player/core/services/support_prompt.dart';
import 'package:looper_player/core/theme/app_fonts.dart';
import 'package:looper_player/core/utils/app_links.dart';
import 'package:looper_player/core/utils/logger_helper.dart';
import 'package:looper_player/core/utils/motion.dart';
import 'package:looper_player/features/settings/presentation/providers/settings_notifier.dart';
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
  final allowInternet = ref.read(settingsProvider).enableInternet;
  Map<String, dynamic>? config;
  String? country;
  await _showSheet(
    context,
    ref,
    before: () async {
      await SupportPrompt.markShown(
        waitDays: schedule?.noThanksDays ?? SupportPrompt.defaultDays,
      );
      config = await SupportPrompt.config(allowInternet: false);
      country = await SupportPayments.country();
    },
    builder: () => _SupportUsSheet(
      schedule: schedule,
      config: config,
      country: country,
      allowInternet: allowInternet,
    ),
  );
}

/// Asks "Enjoying using Looper?" (see [SupportMoments]).
Future<void> showEnjoyingSheet(BuildContext context, WidgetRef ref) =>
    _showSheet(
      context,
      ref,
      before: SupportMoments.markEnjoyAsked,
      builder: _EnjoyingSheet.new,
    );

/// Says that Looper turned [months] old (see [SupportMoments]).
Future<void> showLooperAgeSheet(
  BuildContext context,
  WidgetRef ref, {
  required int months,
}) {
  var kofi = true;
  return _showSheet(
    context,
    ref,
    before: () async {
      await SupportMoments.markAge(months);
      final config = await SupportPrompt.config(allowInternet: false);
      kofi = SupportPayments.ways(
        country: null,
        switches: config?['payments'],
      ).contains(SupportWay.kofi);
    },
    builder: () => _AgeSheet(months: months, kofi: kofi),
  );
}

/// [before] records the showing, so a sheet that is swiped away or killed with
/// the app doesn't come straight back.
Future<void> _showSheet(
  BuildContext context,
  WidgetRef ref, {
  required Future<void> Function() before,
  required Widget Function() builder,
}) async {
  final visible = ref.read(supportUsSheetVisibleProvider.notifier);
  visible.set(true);
  try {
    await before();
    await SupportMoments.noteSheet();
    if (!context.mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      // Root: over the shell's navbar and its fade (Settings opens it from the
      // tab navigator, under them), and the page zooms out behind it.
      useRootNavigator: true,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      barrierColor: Colors.black54,
      builder: (_) => SheetJelly(child: builder()),
    );
  } finally {
    visible.set(false);
  }
}

/// Opens a remote alert from `media/messages.json` in the same sheet style as
/// Support Us and marks [message.id] as seen.
Future<void> showRemoteMessageSheet(
  BuildContext context,
  WidgetRef ref, {
  required RemoteMessage message,
}) => _showSheet(
  context,
  ref,
  before: () => RemoteMessagePrompt.markSeen(message.id),
  builder: () => _RemoteMessageSheet(message: message),
);

Future<void> _launchExternal(String url) async {
  try {
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  } catch (_) {}
}

Widget get _coffee => SvgPicture.asset(
  'assets/icons/app/coffee.svg',
  height: 20,
  colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
);
const _star = Icon(Icons.star_rounded, size: 22, color: Colors.white);
const _share = Icon(LucideIcons.share2, size: 20, color: Colors.white);

Future<void> _openAndClose(BuildContext context, String url) async {
  AppHaptics.medium();
  await _launchExternal(url);
  if (context.mounted) Navigator.of(context).maybePop();
}

Future<void> _shareLooper(BuildContext context) async {
  AppHaptics.medium();
  final text = AppLocalizations.of(
    context,
  )!.shareLooperText(AppLinks.githubRepo);
  try {
    await SharePlus.instance.share(ShareParams(text: text));
  } catch (error, stack) {
    LoggerHelper.write('Looper could not be shared', error, stack);
  }
}

class _CloseButton extends StatelessWidget {
  const _CloseButton(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => _SheetButton(
    label: label,
    dim: true,
    onTap: () {
      AppHaptics.light();
      Navigator.of(context).maybePop();
    },
  );
}

/// Fades from one page of a sheet to the next, both standing on its bottom.
Widget _swap(Widget page) => AnimatedSwitcher(
  duration: AppDurations.medium2,
  layoutBuilder: (current, previous) => Stack(
    alignment: Alignment.bottomCenter,
    children: [...previous, ?current],
  ),
  child: page,
);

/// The question, and after "Yes" the thanks in the same sheet.
class _EnjoyingSheet extends StatefulWidget {
  const _EnjoyingSheet();

  @override
  State<_EnjoyingSheet> createState() => _EnjoyingSheetState();
}

class _EnjoyingSheetState extends State<_EnjoyingSheet> {
  bool _loved = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    const gap = SizedBox(height: AppSpacing.s10);
    return _swap(
      _loved
          ? _SupportSheetFrame(
              key: const ValueKey(true),
              backdrop: l10n.enjoyThanksBackdrop,
              title: l10n.enjoyThanksTitle,
              body: l10n.enjoyThanksBody,
              actions: [
                _SheetButton(
                  height: 68,
                  icon: _star,
                  label: l10n.supportSheetStarGithub,
                  onTap: () => _openAndClose(context, AppLinks.githubRepo),
                ),
                gap,
                _SheetButton(
                  icon: _share,
                  label: l10n.shareLooper,
                  onTap: () => _shareLooper(context),
                ),
                gap,
                _CloseButton(l10n.close),
              ],
            )
          : _SupportSheetFrame(
              key: const ValueKey(false),
              backdrop: l10n.enjoyBackdrop,
              title: l10n.enjoyTitle,
              body: l10n.enjoyBody,
              actions: [
                _SheetButton(
                  height: 68,
                  icon: const Icon(
                    Icons.favorite_rounded,
                    size: 20,
                    color: Colors.white,
                  ),
                  label: l10n.enjoyYes,
                  onTap: () {
                    AppHaptics.medium();
                    SupportMoments.markEnjoyDone();
                    setState(() => _loved = true);
                  },
                ),
                gap,
                _SheetButton(
                  label: l10n.enjoyBetter,
                  onTap: () {
                    SupportMoments.markEnjoyDone();
                    _openAndClose(context, AppLinks.socialTelegram);
                  },
                ),
                gap,
                _CloseButton(l10n.enjoyLater),
              ],
            ),
    );
  }
}

class _AgeSheet extends StatelessWidget {
  const _AgeSheet({required this.months, required this.kofi});

  final int months;

  /// Ko-fi is switched on.
  final bool kofi;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final age = months % 12 == 0
        ? l10n.looperAgeYears(months ~/ 12)
        : l10n.looperAgeMonths(months);
    final since = DateFormat.yMMMMd(
      Localizations.localeOf(context).toString(),
    ).format(SupportMoments.birthday);
    return _SupportSheetFrame(
      backdrop: l10n.looperAgeBackdrop(age),
      title: l10n.looperAgeTitle(age),
      body: l10n.looperAgeBody(since),
      actions: [
        _SheetButton(
          height: 68,
          icon: _share,
          label: l10n.shareLooper,
          onTap: () => _shareLooper(context),
        ),
        const SizedBox(height: AppSpacing.s10),
        if (kofi) ...[
          _SheetButton(
            icon: _coffee,
            label: l10n.supportOnKofi,
            onTap: () => _openAndClose(context, AppLinks.koFi),
          ),
          const SizedBox(height: AppSpacing.s10),
        ],
        _CloseButton(l10n.close),
      ],
    );
  }
}

/// How far the donation goal is.
class _GoalCard extends StatelessWidget {
  const _GoalCard(this.goal);

  final SupportGoal goal;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    String money(num n) =>
        '${goal.currency}${NumberFormat.decimalPattern(locale).format(n)}';
    final updated = goal.updated;
    final now = DateTime.now();
    final small = AppFonts.settingsStyle(
      fontSize: 13,
      fontWeight: FontWeight.w400,
      color: Colors.white.withValues(alpha: 0.5),
    );
    final big = AppFonts.settingsStyle(
      fontSize: 15,
      fontWeight: FontWeight.w500,
      color: Colors.white,
    );
    return Container(
      margin: const EdgeInsets.only(top: AppSpacing.s24),
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: BoxDecoration(
        color: AppColors.grey18,
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(goal.title, style: big)),
              const SizedBox(width: AppSpacing.s10),
              Text(
                NumberFormat.percentPattern(locale).format(goal.progress),
                style: big,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s12),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.full),
            child: LinearProgressIndicator(
              value: goal.progress,
              minHeight: 8,
              color: Colors.white,
              backgroundColor: const Color(0xFF2E2E2E),
            ),
          ),
          const SizedBox(height: AppSpacing.s10),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: AppSpacing.s10,
            children: [
              Text(
                l10n.supportGoalOf(money(goal.raised), money(goal.target)),
                style: small,
              ),
              if (updated != null)
                Text(
                  DateUtils.isSameDay(updated, now)
                      ? l10n.supportGoalUpdatedToday
                      : l10n.supportGoalUpdated(
                          DateFormat.yMMMd(locale).format(updated),
                        ),
                  style: small,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A round white badge with a letter, for ways to pay without an icon.
class _PayBadge extends StatelessWidget {
  const _PayBadge(this.letter);

  final String letter;

  @override
  Widget build(BuildContext context) => Container(
    width: 24,
    height: 24,
    alignment: Alignment.center,
    decoration: const BoxDecoration(
      color: Colors.white,
      shape: BoxShape.circle,
    ),
    child: ExcludeSemantics(
      child: Text(
        letter,
        textScaler: TextScaler.noScaling,
        style: AppFonts.settingsStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: Colors.black,
        ),
      ),
    ),
  );
}

/// One of the ways to pay, side by side.
class _PayTile extends StatelessWidget {
  const _PayTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final Widget icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => BouncyTap(
    pressedScale: 0.97,
    onTap: onTap,
    child: Container(
      height: 84,
      decoration: BoxDecoration(
        color: AppColors.grey18,
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(height: 24, child: Center(child: icon)),
          const SizedBox(height: AppSpacing.s6),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppFonts.settingsStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ),
        ],
      ),
    ),
  );
}

class _SupportUsSheet extends StatefulWidget {
  const _SupportUsSheet({
    this.schedule,
    this.config,
    this.country,
    this.allowInternet = false,
  });

  final SupportSchedule? schedule;

  /// The config fetched last; today's is looked up while the sheet is open.
  final Map<String, dynamic>? config;
  final String? country;
  final bool allowInternet;

  @override
  State<_SupportUsSheet> createState() => _SupportUsSheetState();
}

class _SupportUsSheetState extends State<_SupportUsSheet> {
  late var _config = widget.config;
  bool _upi = false;

  int get _paidDays => widget.schedule?.kofiDays ?? SupportPrompt.kofiDays;

  @override
  void initState() {
    super.initState();
    if (widget.allowInternet) _refresh();
  }

  Future<void> _refresh() async {
    final config = await SupportPrompt.config(allowInternet: true);
    if (mounted) setState(() => _config = config);
  }

  Future<void> _open(BuildContext context, String url, int waitDays) async {
    await SupportPrompt.extendTo(waitDays);
    if (context.mounted) await _openAndClose(context, url);
  }

  void _pay(SupportWay way) => switch (way) {
    SupportWay.upi => setState(() {
      AppHaptics.medium();
      _upi = true;
    }),
    SupportWay.paypal => _open(context, SupportPayments.paypalUrl, _paidDays),
    SupportWay.kofi => _open(context, AppLinks.koFi, _paidDays),
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final goal = SupportGoal.fromJson(_config?['goal']);
    final ways = SupportPayments.ways(
      country: widget.country,
      switches: _config?['payments'],
    );
    const gap = SizedBox(height: AppSpacing.s10);
    return PopScope(
      canPop: !_upi,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) setState(() => _upi = false);
      },
      child: _swap(
        _upi
            ? _UpiPage(
                key: const ValueKey(true),
                onPaid: () => SupportPrompt.extendTo(_paidDays),
                onBack: () => setState(() => _upi = false),
              )
            : _SupportSheetFrame(
                key: const ValueKey(false),
                backdrop: l10n.supportSheetBackdrop,
                title: l10n.supportSheetTitle,
                body: l10n.supportDevelopmentDesc,
                extra: AnimatedSize(
                  duration: Motion.reducedOf(context)
                      ? Duration.zero
                      : AppDurations.medium2,
                  curve: AppCurves.standard,
                  alignment: Alignment.topCenter,
                  child: goal == null
                      ? const SizedBox(width: double.infinity)
                      : _GoalCard(goal),
                ),
                actions: [
                  // Alone, Ko-fi keeps its wide button.
                  if (ways.length == 1 && ways.single == SupportWay.kofi) ...[
                    _SheetButton(
                      height: 68,
                      icon: _coffee,
                      label: l10n.supportOnKofi,
                      onTap: () => _pay(SupportWay.kofi),
                    ),
                    gap,
                  ] else if (ways.isNotEmpty) ...[
                    Row(
                      children: [
                        for (final (i, way) in ways.indexed) ...[
                          if (i > 0) const SizedBox(width: AppSpacing.s10),
                          Expanded(
                            child: _PayTile(
                              icon: switch (way) {
                                SupportWay.upi => const _PayBadge('₹'),
                                SupportWay.paypal => const _PayBadge('P'),
                                SupportWay.kofi => _coffee,
                              },
                              label: switch (way) {
                                SupportWay.upi => 'UPI',
                                SupportWay.paypal => 'PayPal',
                                SupportWay.kofi => 'Ko-fi',
                              },
                              onTap: () => _pay(way),
                            ),
                          ),
                        ],
                      ],
                    ),
                    gap,
                  ],
                  _SheetButton(
                    icon: _star,
                    label: l10n.supportSheetStarGithub,
                    onTap: () => _open(
                      context,
                      AppLinks.githubRepo,
                      widget.schedule?.starDays ?? SupportPrompt.starDays,
                    ),
                  ),
                  gap,
                  _CloseButton(l10n.supportSheetNoThanks),
                ],
              ),
      ),
    );
  }
}

/// Opens a UPI app, or shows the code and ID to pay from anywhere else.
class _UpiPage extends StatefulWidget {
  const _UpiPage({super.key, required this.onPaid, required this.onBack});

  /// A UPI app was opened, or the ID copied.
  final VoidCallback onPaid;
  final VoidCallback onBack;

  @override
  State<_UpiPage> createState() => _UpiPageState();
}

class _UpiPageState extends State<_UpiPage> {
  bool _copied = false;
  bool _noApp = false;

  Future<void> _openApp() async {
    AppHaptics.medium();
    var opened = false;
    try {
      opened = await launchUrl(
        Uri.parse(SupportPayments.upiLink),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      // No app takes UPI links.
    }
    if (opened) widget.onPaid();
    if (mounted) setState(() => _noApp = !opened);
  }

  Future<void> _copy() async {
    AppHaptics.medium();
    await Clipboard.setData(ClipboardData(text: SupportPayments.upiId));
    widget.onPaid();
    if (mounted) setState(() => _copied = true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    const gap = SizedBox(height: AppSpacing.s10);
    return _SupportSheetFrame(
      backdrop: l10n.payUpiTitle,
      title: l10n.payUpiTitle,
      body: _noApp ? l10n.payUpiNoApp : l10n.payUpiBody,
      extra: Padding(
        padding: const EdgeInsets.only(top: AppSpacing.s24),
        child: Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.xl),
              child: ColoredBox(
                color: Colors.white,
                child: QrImageView(data: SupportPayments.upiLink, size: 164),
              ),
            ),
            gap,
            Text(
              SupportPayments.upiId,
              textAlign: TextAlign.center,
              style: AppFonts.settingsStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Colors.white.withValues(alpha: 0.5),
              ),
            ),
          ],
        ),
      ),
      actions: [
        _SheetButton(
          height: 68,
          icon: const _PayBadge('₹'),
          label: l10n.payUpiOpen,
          onTap: _openApp,
        ),
        gap,
        _SheetButton(
          label: _copied ? l10n.payUpiCopied : l10n.payUpiCopy,
          onTap: _copy,
        ),
        gap,
        _SheetButton(
          label: l10n.back,
          dim: true,
          onTap: () {
            AppHaptics.light();
            widget.onBack();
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
        _CloseButton(l10n.close),
      ],
    );
  }
}

class _SupportSheetFrame extends StatelessWidget {
  const _SupportSheetFrame({
    super.key,
    required this.backdrop,
    required this.title,
    required this.body,
    required this.actions,
    this.extra,
  });

  final String backdrop;
  final String title;
  final String body;
  final List<Widget> actions;

  /// Between the text and the buttons.
  final Widget? extra;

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
              _MarqueeBand(text: backdrop, height: _bandHeight),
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
                    ?extra,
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
