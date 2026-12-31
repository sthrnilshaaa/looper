import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show PointerDeviceKind, lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:looper_player/core/services/haptics/app_haptics.dart';
import 'package:looper_player/core/services/storage/local_json_store.dart';
import 'package:looper_player/core/theme/app_fonts.dart';
import 'package:looper_player/core/theme/app_tokens.dart';
import 'package:looper_player/core/utils/l10n.dart';
import 'package:looper_player/core/utils/logger_helper.dart';
import 'package:looper_player/core/utils/motion.dart';
import 'package:looper_player/features/playback/presentation/providers/playback/playback_notifier.dart';
import 'package:looper_player/ui/widgets/common/optimized_image.dart';
import 'package:looper_player/core/utils/ui_utils.dart';
import 'package:looper_player/ui/widgets/sheets/app_bottom_sheet.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:looper_player/ui/widgets/sheets/sheet_backdrop.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../connect_chat_notification.dart';
import '../connect_profile.dart';
import '../connect_room.dart';
import '../connect_runtime.dart';
import 'connect_group_map.dart';
import 'connect_how_sheet.dart';
import 'connect_ui.dart';
import 'desktop_connect_state.dart';

/// The group chat of all connected devices, with what everybody did in
/// between.
Future<void> showConnectChatSheet(BuildContext context) async {
  if (UiUtils.isDesktop) {
    final container = ProviderScope.containerOf(context, listen: false);
    container.read(desktopConnectChatProvider.notifier).show(true);
    container.read(desktopConnectOpenProvider.notifier).open();
    return;
  }
  await showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    // Its own drag: the sheet stays where it is let go.
    enableDrag: false,
    backgroundColor: Colors.transparent,
    routeSettings: const RouteSettings(name: SheetBackdrop.holdStill),
    builder: (_) => ConnectChatSheet(room: ConnectRuntime.instance.room),
  );
}

class ConnectChatSheet extends StatefulWidget {
  const ConnectChatSheet({
    super.key,
    required this.room,
    this.inDesktopPane = false,
  });

  final ConnectRoom room;

  /// Fills the desktop side pane instead of being a sheet of its own.
  final bool inDesktopPane;

  @override
  State<ConnectChatSheet> createState() => _ConnectChatSheetState();
}

class _ConnectChatSheetState extends State<ConnectChatSheet> {
  static _ConnectChatSheetState? _shown;
  final _scroll = ScrollController();
  final _reply = ValueNotifier<ConnectChatMessage?>(null);

  /// The note about how the chat works goes away once it has been read.
  static const _howReadKey = 'connect_chat_how_read_v1';
  bool _showHow = LocalJsonStore.readSync(_howReadKey) != true;

  Future<void> _howRead() async {
    await showConnectHowSheet(context);
    await LocalJsonStore.write(_howReadKey, true);
    if (mounted) setState(() => _showHow = false);
  }

  // Kept, so the keyboard sliding in doesn't rebuild the messages each frame.
  late final _feed = _Feed(
    room: widget.room,
    scroll: _scroll,
    onReply: (message) => _reply.value = message,
  );
  late final _typing = _Typing(room: widget.room);
  late final _members = _TopCard(room: widget.room);
  late final _composer = _Composer(
    room: widget.room,
    reply: _reply,
    onSent: _toNewest,
  );

  /// Behind another app or with the screen off nobody reads, or is here.
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onHide: () => widget.room.isOnScreen = false,
      onShow: () {
        widget.room
          ..isOnScreen = true
          ..markRead();
        ConnectChatNotification.hide();
      },
    );
    _shown = this;
    widget.room.isOnScreen = true;
    ConnectChatNotification.hide();
    unawaited(widget.room.load());
    // Tells its listeners, which can't rebuild during this build.
    WidgetsBinding.instance.addPostFrameCallback((_) => widget.room.markRead());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    // Switching tabs back quickly builds the new one before this one goes.
    if (_shown == this) {
      _shown = null;
      widget.room.isOnScreen = false;
    }
    _scroll.dispose();
    super.dispose();
  }

  void _toNewest() {
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  /// Where the user left the sheet, as a part of the screen. The keyboard
  /// moves the sheet, but not this.
  double _size = 0.8;
  bool _dragging = false;

  void _onDragStart(DragStartDetails _) {
    _dragging = MediaQuery.viewInsetsOf(context).bottom == 0;
    if (!_dragging) FocusManager.instance.primaryFocus?.unfocus();
  }

  void _onDrag(double dy, {required double screen, required double top}) {
    if (!_dragging) return;
    setState(() => _size = (_size - dy / screen).clamp(0, 1 - top / screen));
  }

  void _onDragEnd(double velocity, {required double screen, double min = 0}) {
    if (!_dragging) return;
    _dragging = false;
    // Let go too low, or flicked there: closed.
    final height = _size * screen;
    if (math.min(height, height - velocity * 0.15) < min &&
        (ModalRoute.of(context)?.isCurrent ?? false)) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.inDesktopPane) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.s16,
          AppSpacing.s6,
          AppSpacing.s16,
          AppSpacing.s16,
        ),
        child: LayoutBuilder(
          builder: (context, box) => _content(box.maxHeight),
        ),
      );
    }
    final screen = MediaQuery.sizeOf(context).height;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    // From the view: a bottom sheet's own MediaQuery says there is no status
    // bar, and the sheet went up to the edge of the screen.
    final top =
        MediaQueryData.fromView(View.of(context)).viewPadding.top +
        AppSpacing.s8;
    final room = math.max(0.0, screen - keyboard - top);
    // Over the keyboard always right below the status bar, moving there as the
    // keyboard slides in; otherwise where the user dragged it.
    final shown = math.min(
      room,
      lerpDouble(_size * screen, room, (keyboard / (screen / 4)).clamp(0, 1))!,
    );
    // Dragged lower than this the chat slides off the screen, not squeezed.
    final lowest = math.min(room, math.max(screen * 0.4, 360.0));
    final height = math.max(shown, lowest);
    return Padding(
      padding: EdgeInsets.only(bottom: keyboard),
      child: GestureDetector(
        onVerticalDragStart: _onDragStart,
        onVerticalDragUpdate: (d) =>
            _onDrag(d.delta.dy, screen: screen, top: top),
        onVerticalDragEnd: (d) =>
            _onDragEnd(d.primaryVelocity ?? 0, screen: screen, min: lowest),
        onVerticalDragCancel: () => _dragging = false,
        child: SizedBox(
          height: shown,
          child: OverflowBox(
            alignment: Alignment.topCenter,
            minHeight: height,
            maxHeight: height,
            child: _sheet(context, height: height, keyboard: keyboard),
          ),
        ),
      ),
    );
  }

  Widget _sheet(
    BuildContext context, {
    required double height,
    required double keyboard,
  }) => AppBottomSheetContainer(
    overrideUseBlur: false,
    color: ConnectColors.sheet,
    handleColor: ConnectColors.handle,
    height: height,
    padding: EdgeInsets.fromLTRB(
      19,
      AppSpacing.s15,
      18,
      // As in the device sheet: 27 below, the system bar included.
      keyboard > 0
          ? AppSpacing.s12
          : (27 - MediaQuery.paddingOf(context).bottom)
                .clamp(AppSpacing.s8, 27)
                .toDouble(),
    ),
    child: _content(height, keyboard: keyboard),
  );

  Widget _content(double height, {double keyboard = 0}) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      // No room for it over a keyboard in landscape.
      if (height > 340) _members,
      // Makes room for the messages as the keyboard slides in.
      ClipRect(
        child: Align(
          alignment: Alignment.topCenter,
          heightFactor: (1 - keyboard / 120).clamp(0, 1),
          child: _showHow ? _HowNote(onRead: _howRead) : null,
        ),
      ),
      Expanded(child: _feed),
      _typing,
      const SizedBox(height: AppSpacing.s10),
      _composer,
    ],
  );
}

/// Under the card: where the messages go, and the way to the rest of it.
class _HowNote extends StatelessWidget {
  const _HowNote({required this.onRead});

  final Future<void> Function() onRead;

  @override
  Widget build(BuildContext context) {
    final style = connectSubtitleStyle.copyWith(
      fontSize: 13,
      color: Colors.white.withValues(alpha: 0.6),
      height: 18 / 13,
    );
    return Semantics(
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: () {
          AppHaptics.light();
          unawaited(onRead());
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s20,
            vertical: AppSpacing.s10,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(LucideIcons.link2, size: 17, color: style.color),
              const SizedBox(width: AppSpacing.s10),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    text: '${context.l10n.connectChatNote} ',
                    children: [
                      TextSpan(
                        text: context.l10n.connectAboutHowTitle,
                        style: const TextStyle(
                          color: Colors.white,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ],
                  ),
                  style: style,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The card over the chat: who is in it, and a swipe away how they are all
/// linked. It grows with the swipe.
class _TopCard extends StatefulWidget {
  const _TopCard({required this.room});

  final ConnectRoom room;

  @override
  State<_TopCard> createState() => _TopCardState();
}

class _TopCardState extends State<_TopCard> {
  static const _heights = [70.0, 190.0];
  final _pages = PageController();

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final group = ConnectRuntime.instance.group;
    final pages = [
      _Members(room: widget.room),
      Semantics(
        container: true,
        label: context.l10n.connectMap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.s12,
            AppSpacing.s14,
            AppSpacing.s12,
            AppSpacing.s20,
          ),
          child: ListenableBuilder(
            listenable: Listenable.merge([group, ConnectProfiles.instance]),
            builder: (context, _) => ConnectGroupMap(group: group),
          ),
        ),
      ),
    ];
    return DecoratedBox(
      decoration: BoxDecoration(
        color: ConnectColors.card,
        borderRadius: BorderRadius.circular(15),
      ),
      child: AnimatedBuilder(
        animation: _pages,
        builder: (context, child) => SizedBox(
          height: lerpDouble(_heights[0], _heights[1], _page.clamp(0, 1)),
          child: child,
        ),
        child: Stack(
          children: [
            PageView(
              controller: _pages,
              // The mouse too: on desktop it doesn't drag pages by default.
              scrollBehavior: ScrollConfiguration.of(
                context,
              ).copyWith(dragDevices: PointerDeviceKind.values.toSet()),
              children: [
                for (final (i, page) in pages.indexed)
                  // Each keeps its own height while the card changes.
                  ClipRect(
                    child: OverflowBox(
                      alignment: Alignment.topCenter,
                      minHeight: _heights[i],
                      maxHeight: _heights[i],
                      child: page,
                    ),
                  ),
              ],
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: AppSpacing.s6,
              child: AnimatedBuilder(
                animation: _pages,
                builder: (context, _) => Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < pages.length; i++)
                      Container(
                        width: 5,
                        height: 5,
                        margin: const EdgeInsets.symmetric(horizontal: 2.5),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _page.round() == i
                              ? Colors.white
                              : ConnectColors.ring,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  double get _page => _pages.hasClients && _pages.position.hasContentDimensions
      ? _pages.page ?? 0
      : 0;
}

/// Who is in the chat right now: their pictures and names.
class _Members extends StatelessWidget {
  const _Members({required this.room});

  final ConnectRoom room;
  static const _step = 22.0;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([
      room,
      ConnectRuntime.instance,
      ConnectRuntime.instance.group,
      ConnectProfiles.instance,
      room.here,
    ]),
    builder: (context, _) {
      final group = ConnectRuntime.instance.group;
      final here = {for (final t in room.here.value) t.id};
      // Also those only linked with someone else in the group.
      final ids = {
        ...room.linked(),
        // Further away: never Live with this device.
        if (ConnectChatNotification.online.value)
          for (final m in group.members.skip(1)) m.id,
        ...here,
      }.toList();
      // Those in the chat first, so theirs are the faces that show.
      ids.sort((a, b) {
        final first = (here.contains(b) ? 1 : 0) - (here.contains(a) ? 1 : 0);
        return first != 0 ? first : a.compareTo(b);
      });
      String name(String id) => group.member(id) == null
          ? room.nameOf(id, 'Looper')
          : connectMemberName(group, id);
      final faces = <String?>[null, ...ids.take(3)];
      return Container(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.s20,
          AppSpacing.s13,
          AppSpacing.s20,
          AppSpacing.s13,
        ),
        child: Row(
          children: [
            SizedBox(
              width: ConnectFace.size + _step * (faces.length - 1),
              height: ConnectFace.size,
              child: Stack(
                children: [
                  for (final (i, id) in faces.indexed)
                    PositionedDirectional(
                      start: _step * i,
                      child: ConnectOnlineDot(
                        online: here.contains(id),
                        child: ConnectFace(
                          deviceId: id,
                          fallbackIcon: LucideIcons.smartphone,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.s14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.connectChat,
                    style: connectTitleStyle.copyWith(height: 18 / 16),
                  ),
                  Text(
                    ids.isEmpty
                        ? context.l10n.connectChatNobody
                        : here.isEmpty
                        ? ids.map(name).join(', ')
                        : context.l10n.connectChatHere(
                            ids.where(here.contains).map(name).join(', '),
                          ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: connectSubtitleStyle.copyWith(height: 20 / 14),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
}

/// Midnight of the day the messages after it are from.
class _Day {
  const _Day(this.date);
  final DateTime date;
}

/// What was done between two messages, oldest first.
class _Run {
  _Run(this.activities);
  final List<ConnectActivity> activities;

  /// More than this fold into one chip.
  static const most = 4;
}

/// Messages and activity in one list, newest at the bottom.
class _Feed extends StatefulWidget {
  const _Feed({
    required this.room,
    required this.scroll,
    required this.onReply,
  });

  final ConnectRoom room;
  final ScrollController scroll;
  final ValueChanged<ConnectChatMessage> onReply;

  @override
  State<_Feed> createState() => _FeedState();
}

class _FeedState extends State<_Feed> {
  final _openedAt = DateTime.now();

  /// What already came in, so scrolling back to it doesn't play it again.
  final _entered = <String>{};
  final _spots = <String, GlobalKey>{};

  /// Since when the newest messages are out of sight; null while they aren't.
  final _awaySince = ValueNotifier<DateTime?>(null);

  /// Runs of activity the user unfolded.
  final _openRuns = <String>{};
  String? _selected;
  String? _flashing;
  Timer? _flashTimer;

  @override
  void initState() {
    super.initState();
    widget.scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    widget.scroll.removeListener(_onScroll);
    _flashTimer?.cancel();
    _awaySince.dispose();
    super.dispose();
  }

  void _onScroll() {
    final away = widget.scroll.offset > 240;
    if (away == (_awaySince.value != null)) return;
    _awaySince.value = away ? DateTime.now() : null;
  }

  static DateTime _at(Object item) => switch (item) {
    ConnectChatMessage m => m.at,
    ConnectActivity a => a.at,
    _Run r => r.activities.last.at,
    _ => (item as _Day).date,
  };

  static String _id(Object item) => switch (item) {
    ConnectChatMessage m => 'm:${m.id}',
    ConnectActivity a => 'a:${a.id}',
    // By its first one: it stays the same run while more is added.
    _Run r => 'r:${r.activities.first.id}',
    _ => 'd:${(item as _Day).date.millisecondsSinceEpoch}',
  };

  /// Newest first, with a day over the first thing of each.
  List<Object> _items() {
    final all = <Object>[...widget.room.messages, ...widget.room.activity]
      ..sort((a, b) => _at(b).compareTo(_at(a)));
    final items = <Object>[];
    for (final (i, item) in all.indexed) {
      final run = items.lastOrNull;
      if (item is! ConnectActivity) {
        items.add(item);
      } else if (run is _Run) {
        run.activities.insert(0, item);
      } else {
        items.add(_Run([item]));
      }
      final day = DateUtils.dateOnly(_at(item));
      if (i + 1 == all.length || DateUtils.dateOnly(_at(all[i + 1])) != day) {
        items.add(_Day(day));
      }
    }
    return items;
  }

  void _select(String? id) {
    if (id != null) AppHaptics.medium();
    setState(() => _selected = id == _selected ? null : id);
  }

  void _reply(ConnectChatMessage message) {
    if (_selected != null) setState(() => _selected = null);
    widget.onReply(message);
  }

  Future<void> _copy(ConnectChatMessage message) async {
    AppHaptics.light();
    setState(() => _selected = null);
    try {
      await Clipboard.setData(ClipboardData(text: message.text));
    } catch (error, stack) {
      LoggerHelper.write('Connect chat: copy failed', error, stack);
    }
  }

  /// Goes to the message a reply answers, and lights it up.
  Future<void> _showOriginal(String id) async {
    if (!widget.room.messages.any((m) => m.id == id)) return;
    BuildContext? spot() => _spots[id]?.currentContext;
    // The list only builds what is near: walk up until it is there.
    while (spot() == null) {
      final position = widget.scroll.position;
      final next = math.min(
        position.pixels + position.viewportDimension * 0.9,
        position.maxScrollExtent,
      );
      if (next <= position.pixels) return;
      position.jumpTo(next);
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted) return;
    }
    final target = spot()!;
    if (!target.mounted) return;
    await Scrollable.ensureVisible(
      target,
      alignment: 0.5,
      duration: Motion.reduced ? Duration.zero : AppDurations.medium3,
      curve: AppCurves.emphasized,
    );
    if (!mounted) return;
    AppHaptics.soft();
    setState(() => _flashing = id);
    _flashTimer?.cancel();
    _flashTimer = Timer(AppDurations.extraLong1, () {
      if (mounted) setState(() => _flashing = null);
    });
  }

  void _toNewest() {
    if (Motion.reduced) return widget.scroll.jumpTo(0);
    unawaited(
      widget.scroll.animateTo(
        0,
        duration: AppDurations.medium4,
        curve: AppCurves.emphasized,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.room,
    builder: (context, _) {
      final items = _items();
      if (items.isEmpty) return const _Empty();
      final places = {for (final (i, item) in items.indexed) _id(item): i};
      return Stack(
        children: [
          GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: _selected == null ? null : () => _select(null),
            child: ListView.builder(
              controller: widget.scroll,
              reverse: true,
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.s14),
              itemCount: items.length,
              // Everything moves up one place with each new message.
              findChildIndexCallback: (key) =>
                  places[(key as ValueKey<String>).value],
              itemBuilder: (context, i) => _item(items, i),
            ),
          ),
          const _EdgeFade(top: true),
          const _EdgeFade(top: false),
          PositionedDirectional(
            end: 0,
            bottom: AppSpacing.s10,
            child: _NewestButton(
              room: widget.room,
              awaySince: _awaySince,
              onTap: _toNewest,
            ),
          ),
        ],
      );
    },
  );

  bool _isNew(Object item) =>
      _entered.add(_id(item)) && _at(item).isAfter(_openedAt);

  Widget _run(_Run run, String id) {
    final all = run.activities;
    final folds = all.length > _Run.most;
    final open = !folds || _openRuns.contains(id);
    // Asked for all, also the folded ones: they don't come in again later.
    final fresh = {for (final a in all) a.id: _isNew(a)};
    Widget chip(ConnectActivity a) => _Enter(
      key: ValueKey(a.id),
      animate: fresh[a.id]!,
      from: AlignmentDirectional.bottomCenter,
      child: _ActivityCard(activity: a),
    );
    return Column(
      children: [
        TweenAnimationBuilder(
          tween: Tween<double>(end: open ? 1 : 0),
          duration: Motion.reduced ? Duration.zero : AppDurations.medium2,
          curve: AppCurves.standard,
          // ponytail: not lazy; the room keeps 200 activities at most.
          builder: (context, t, older) => t == 0
              ? const SizedBox(width: double.infinity)
              : ClipRect(
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    heightFactor: t,
                    child: Opacity(opacity: t, child: older),
                  ),
                ),
          // Built and drawn once, not for every frame of the folding.
          child: RepaintBoundary(
            child: Column(
              children: [for (final a in all.take(all.length - 1)) chip(a)],
            ),
          ),
        ),
        // The newest stays where it is and folds the others in and out.
        if (!folds)
          chip(all.last)
        else
          _ActivityCard(
            activity: all.last,
            more: all.length - 1,
            open: open,
            onTap: () {
              AppHaptics.light();
              setState(() => open ? _openRuns.remove(id) : _openRuns.add(id));
            },
          ),
      ],
    );
  }

  Widget _item(List<Object> items, int i) {
    final item = items[i];
    final id = _id(item);
    // Each activity in a run comes in by itself.
    final isNew = item is! _Run && _isNew(item);
    var side = AlignmentDirectional.bottomCenter;
    Widget child;
    if (item is ConnectChatMessage) {
      final older = i + 1 < items.length ? items[i + 1] : null;
      bool same(Object? other) =>
          other is ConnectChatMessage &&
          other.fromId == item.fromId &&
          other.isMine == item.isMine;
      side = item.isMine
          ? AlignmentDirectional.bottomEnd
          : AlignmentDirectional.bottomStart;
      child = KeyedSubtree(
        key: _spots.putIfAbsent(item.id, GlobalKey.new),
        child: _SwipeToReply(
          onReply: () => _reply(item),
          child: _MessageCard(
            message: item,
            localId: widget.room.localId,
            // Several in a row show the person once.
            first: !same(older),
            selected: _selected == item.id,
            flashing: _flashing == item.id,
            onSelect: () => _select(item.id),
            onReply: () => _reply(item),
            onCopy: () => _copy(item),
            onQuote: _showOriginal,
          ),
        ),
      );
    } else if (item is _Run) {
      child = _run(item, id);
    } else {
      child = _DayLabel(date: (item as _Day).date);
    }
    return _Enter(
      key: ValueKey(id),
      animate: isNew,
      from: side,
      child: AnimatedOpacity(
        // The picked message stands out from the rest.
        opacity: _selected == null || id == 'm:$_selected' ? 1 : 0.35,
        duration: AppDurations.short4,
        child: child,
      ),
    );
  }
}

/// Makes room for something new in the list while it grows out of its corner.
class _Enter extends StatefulWidget {
  const _Enter({
    super.key,
    required this.animate,
    required this.from,
    required this.child,
  });

  final bool animate;
  final AlignmentDirectional from;
  final Widget child;

  @override
  State<_Enter> createState() => _EnterState();
}

class _EnterState extends State<_Enter> with SingleTickerProviderStateMixin {
  late final _in = AnimationController(
    vsync: this,
    duration: AppDurations.medium3,
    value: widget.animate ? 0 : 1,
  );
  late final _size = CurvedAnimation(parent: _in, curve: AppCurves.emphasized);
  late final _scale = Tween(
    begin: 0.7,
    end: 1.0,
  ).animate(CurvedAnimation(parent: _in, curve: AppCurves.overshoot));

  @override
  void initState() {
    super.initState();
    if (widget.animate) _in.forward();
  }

  @override
  void dispose() {
    _size.dispose();
    _in.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = Motion.reducedOf(context);
    return SizeTransition(
      sizeFactor: still ? kAlwaysCompleteAnimation : _size,
      alignment: Alignment.topCenter,
      child: FadeTransition(
        opacity: _in,
        child: ScaleTransition(
          scale: still ? kAlwaysCompleteAnimation : _scale,
          alignment: widget.from.resolve(Directionality.of(context)),
          child: widget.child,
        ),
      ),
    );
  }
}

/// Messages melt into the sheet at both ends instead of being cut off.
class _EdgeFade extends StatelessWidget {
  const _EdgeFade({required this.top});

  final bool top;

  @override
  Widget build(BuildContext context) => Positioned(
    left: 0,
    right: 0,
    top: top ? 0 : null,
    bottom: top ? null : 0,
    height: 18,
    child: IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: top ? Alignment.topCenter : Alignment.bottomCenter,
            end: top ? Alignment.bottomCenter : Alignment.topCenter,
            colors: [
              ConnectColors.sheet,
              ConnectColors.sheet.withValues(alpha: 0),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Back down to the newest message, with how many came in meanwhile.
class _NewestButton extends StatelessWidget {
  const _NewestButton({
    required this.room,
    required this.awaySince,
    required this.onTap,
  });

  final ConnectRoom room;
  final ValueListenable<DateTime?> awaySince;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: awaySince,
    builder: (context, since, _) {
      final missed = since == null
          ? 0
          : room.messages.where((m) => !m.isMine && m.at.isAfter(since)).length;
      return IgnorePointer(
        ignoring: since == null,
        child: AnimatedOpacity(
          opacity: since == null ? 0 : 1,
          duration: AppDurations.short4,
          child: AnimatedScale(
            scale: since == null && !Motion.reducedOf(context) ? 0.6 : 1,
            duration: AppDurations.medium1,
            curve: AppCurves.overshoot,
            child: Tooltip(
              message: context.l10n.connectChatNewest,
              child: Badge(
                isLabelVisible: missed > 0,
                backgroundColor: ConnectColors.online,
                smallSize: 11,
                child: Material(
                  color: missed > 0 ? Colors.white : ConnectColors.track,
                  shape: const StadiumBorder(
                    side: BorderSide(color: ConnectColors.outline),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () {
                      AppHaptics.light();
                      onTap();
                    },
                    child: Container(
                      height: 40,
                      constraints: const BoxConstraints(minWidth: 40),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.s10,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            LucideIcons.chevronDown,
                            size: 18,
                            color: missed > 0 ? Colors.black : Colors.white,
                          ),
                          if (missed > 0) ...[
                            const SizedBox(width: AppSpacing.s4),
                            Text(
                              '$missed',
                              style: connectText(
                                weight: 500,
                                color: Colors.black,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.s2),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: ConnectColors.card,
              shape: BoxShape.circle,
              border: Border.all(color: ConnectColors.track),
            ),
            child: const Icon(
              LucideIcons.messageCircle,
              size: 28,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: AppSpacing.s16),
          Text(
            context.l10n.connectChatEmpty,
            textAlign: TextAlign.center,
            style: connectSubtitleStyle.copyWith(height: 1.4),
          ),
        ],
      ),
    ),
  );
}

class _DayLabel extends StatelessWidget {
  const _DayLabel({required this.date});

  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final today = DateUtils.dateOnly(DateTime.now());
    final label = date == today
        ? context.l10n.connectChatToday
        : date == DateUtils.addDaysToDate(today, -1)
        ? context.l10n.connectChatYesterday
        : MaterialLocalizations.of(context).formatMediumDate(date);
    return Padding(
      padding: const EdgeInsets.only(
        top: AppSpacing.s16,
        bottom: AppSpacing.s4,
      ),
      child: Text(label, textAlign: TextAlign.center, style: _small),
    );
  }
}

String _time(BuildContext context, DateTime at) =>
    MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay.fromDateTime(at),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );

final _small = connectText(
  size: 12,
  color: ConnectColors.secondary,
  height: 1.3,
);

/// Drag a message sideways to answer it: the arrow behind it fills up, and a
/// tick says it is far enough.
class _SwipeToReply extends StatefulWidget {
  const _SwipeToReply({required this.onReply, required this.child});

  final VoidCallback onReply;
  final Widget child;

  @override
  State<_SwipeToReply> createState() => _SwipeToReplyState();
}

class _SwipeToReplyState extends State<_SwipeToReply>
    with SingleTickerProviderStateMixin {
  static const _reach = 90.0;
  static const _enough = 44.0;
  late final _shift = AnimationController(vsync: this, upperBound: _reach);
  double _finger = 0;

  bool get _armed => _shift.value >= _enough;

  @override
  void dispose() {
    _shift.dispose();
    super.dispose();
  }

  void _drag(DragUpdateDetails details) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    _finger = math.max(0, _finger + details.delta.dx * (rtl ? -1 : 1));
    final was = _armed;
    // Gets heavier the further it goes.
    _shift.value = _reach * (1 - math.exp(-_finger / _reach));
    if (_armed && !was) AppHaptics.snap();
  }

  void _release({required bool reply}) {
    _finger = 0;
    unawaited(
      _shift.animateTo(
        0,
        duration: AppDurations.medium1,
        curve: AppCurves.standard,
      ),
    );
    if (reply) widget.onReply();
  }

  @override
  Widget build(BuildContext context) {
    final sign = Directionality.of(context) == TextDirection.rtl ? -1 : 1;
    return GestureDetector(
      onHorizontalDragStart: (_) {
        _shift.stop();
        _finger = 0;
      },
      onHorizontalDragUpdate: _drag,
      onHorizontalDragEnd: (_) => _release(reply: _armed),
      onHorizontalDragCancel: () => _release(reply: false),
      child: AnimatedBuilder(
        animation: _shift,
        child: widget.child,
        builder: (context, child) {
          final pull = (_shift.value / _enough).clamp(0.0, 1.0);
          return Stack(
            children: [
              if (pull > 0)
                PositionedDirectional(
                  start: 0,
                  top: 0,
                  bottom: 0,
                  child: Center(
                    child: Transform.scale(
                      scale: 0.5 + pull * 0.5,
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color.lerp(
                            ConnectColors.sheet,
                            pull == 1 ? Colors.white : ConnectColors.track,
                            pull,
                          ),
                        ),
                        child: Icon(
                          LucideIcons.reply,
                          size: 16,
                          color: pull == 1
                              ? Colors.black
                              : Colors.white.withValues(alpha: pull),
                        ),
                      ),
                    ),
                  ),
                ),
              Transform.translate(
                offset: Offset(_shift.value * sign, 0),
                child: child,
              ),
            ],
          );
        },
      ),
    );
  }
}

/// One to three emoji and nothing else: shown large, without a card.
final _emoji = RegExp(
  // The lint checks it without the unicode flag.
  // ignore: valid_regexps
  r'^[\p{Extended_Pictographic}\p{Emoji_Modifier}\p{Regional_Indicator}\u200d\ufe0f]+$',
  unicode: true,
);
bool _isBigEmoji(String text) =>
    text.length <= 40 && text.characters.length <= 3 && _emoji.hasMatch(text);

class _MessageCard extends StatelessWidget {
  const _MessageCard({
    required this.message,
    required this.localId,
    required this.first,
    required this.selected,
    required this.flashing,
    required this.onSelect,
    required this.onReply,
    required this.onCopy,
    required this.onQuote,
  });

  final ConnectChatMessage message;
  final String localId;
  final bool first;
  final bool selected;
  final bool flashing;
  final VoidCallback onSelect;
  final VoidCallback onReply;
  final VoidCallback onCopy;
  final ValueChanged<String> onQuote;

  @override
  Widget build(BuildContext context) {
    final mine = message.isMine;
    final quote = message.replyTo;
    final lyrics = message.lyrics;
    final big = quote == null && lyrics == null && _isBigEmoji(message.text);
    final still = Motion.reducedOf(context);
    final fill = lyrics == null ? ConnectColors.card : Color(lyrics.background);
    // Readable on whatever colour the sender picked for the card.
    final ink = fill.computeLuminance() > 0.4 ? Colors.black : Colors.white;
    final faint = lyrics == null
        ? ConnectColors.secondary
        : ink.withValues(alpha: 0.6);
    final color = big
        ? (flashing ? ConnectColors.track : ConnectColors.sheet)
        : flashing
        ? Color.lerp(fill, Colors.white, 0.25)!
        : fill;

    final text = lyrics != null
        ? _Lyrics(text: message.text, card: lyrics, ink: ink)
        : Text(
            message.text,
            style: big
                ? const TextStyle(fontSize: 44, height: 1.15)
                : connectText(size: 16, tracking: -3, height: 1.3),
          );
    final meta = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(_time(context, message.at), style: _small.copyWith(color: faint)),
        if (mine) ...[
          const SizedBox(width: AppSpacing.s4),
          AnimatedSwitcher(
            duration: AppDurations.medium1,
            transitionBuilder: (child, animation) => still
                ? FadeTransition(opacity: animation, child: child)
                : ScaleTransition(scale: animation, child: child),
            // One tick: it arrived. Two: it was seen.
            child: Icon(
              message.isSeen
                  ? LucideIcons.checkCheck
                  : message.isDelivered
                  ? LucideIcons.check
                  : LucideIcons.clock,
              key: ValueKey((message.isDelivered, message.isSeen)),
              size: 12,
              color: faint,
            ),
          ),
        ],
      ],
    );
    final Widget body = quote == null
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              text,
              const SizedBox(height: AppSpacing.s4),
              meta,
            ],
          )
        : IntrinsicWidth(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GestureDetector(
                  onTap: () => onQuote(quote.id),
                  child: _Quote(quote: quote, localId: localId),
                ),
                const SizedBox(height: AppSpacing.s6),
                text,
                const SizedBox(height: AppSpacing.s4),
                meta,
              ],
            ),
          );

    final card = GestureDetector(
      onLongPress: onSelect,
      onSecondaryTap: onSelect,
      onTap: selected ? onSelect : null,
      child: AnimatedContainer(
        duration: AppDurations.medium2,
        curve: AppCurves.standard,
        padding: big
            ? const EdgeInsets.symmetric(vertical: AppSpacing.s4)
            : const EdgeInsets.symmetric(
                horizontal: AppSpacing.s10,
                vertical: AppSpacing.s8,
              ),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(15),
        ),
        child: body,
      ),
    );

    // Who wrote it, over their first message in a row.
    final face = ConnectFace(
      deviceId: mine ? null : message.fromId,
      fallbackIcon: LucideIcons.smartphone,
    );
    const gap = SizedBox(width: AppSpacing.s10);
    final name = Flexible(
      child: Text(
        message.fromName,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: _small,
      ),
    );
    // The other side stays free, so it shows whose card it is.
    const free = SizedBox(width: 44);
    final column = Flexible(
      child: Column(
        crossAxisAlignment: mine
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          if (first)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.s5),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: mine ? [name, gap, face] : [face, gap, name],
              ),
            ),
          card,
          AnimatedSize(
            duration: still ? Duration.zero : AppDurations.medium1,
            curve: AppCurves.emphasized,
            alignment: mine ? Alignment.topRight : Alignment.topLeft,
            child: selected
                ? Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.s6),
                    child: Wrap(
                      spacing: AppSpacing.s6,
                      runSpacing: AppSpacing.s6,
                      children: [
                        _Action(
                          icon: LucideIcons.reply,
                          label: context.l10n.connectChatReply,
                          onTap: onReply,
                        ),
                        _Action(
                          icon: LucideIcons.copy,
                          label: MaterialLocalizations.of(
                            context,
                          ).copyButtonLabel,
                          onTap: onCopy,
                        ),
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
    return Padding(
      padding: EdgeInsets.only(top: first ? AppSpacing.s14 : AppSpacing.s5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: mine
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        children: mine ? [free, column] : [column, free],
      ),
    );
  }
}

/// Lines shared from a song, as on the card they were picked on: the song on
/// top, the lines below in the sender's colour.
class _Lyrics extends StatelessWidget {
  const _Lyrics({required this.text, required this.card, required this.ink});

  final String text;
  final ConnectLyricsCard card;

  /// For the song's name, on the card's colour.
  final Color ink;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(LucideIcons.music, size: 14, color: ink),
          const SizedBox(width: AppSpacing.s8),
          Flexible(
            child: Text.rich(
              TextSpan(
                text: card.title,
                style: connectText(size: 13, weight: 500, color: ink),
                children: [
                  if (card.artist.isNotEmpty)
                    TextSpan(
                      text: '  ${card.artist}',
                      style: TextStyle(color: ink.withValues(alpha: 0.6)),
                    ),
                ],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
      const SizedBox(height: AppSpacing.s10),
      Text(
        text,
        style: AppFonts.familyStyle(
          AppFonts.activeFontFamily,
          color: Color(card.ink),
          fontSize: 18,
          fontWeight: FontWeight.w700,
          height: 1.35,
        ),
      ),
      const SizedBox(height: AppSpacing.s4),
    ],
  );
}

/// What can be done with the picked message.
class _Action extends StatelessWidget {
  const _Action({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: ConnectColors.track,
    borderRadius: BorderRadius.circular(20),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s14),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: Colors.white),
            const SizedBox(width: AppSpacing.s8),
            Text(label, style: connectText(weight: 500)),
          ],
        ),
      ),
    ),
  );
}

/// The message a reply answers: a line, who wrote it, and how it starts.
class _Quote extends StatelessWidget {
  const _Quote({required this.quote, required this.localId, this.title});

  final ConnectChatQuote quote;
  final String localId;

  /// Instead of the writer's name.
  final String? title;

  @override
  Widget build(BuildContext context) {
    const ink = Colors.white;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: ink.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(AppRadius.ml),
      ),
      child: Container(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.s10,
          AppSpacing.s6,
          AppSpacing.s12,
          AppSpacing.s6,
        ),
        decoration: BoxDecoration(
          border: BorderDirectional(start: BorderSide(color: ink, width: 3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title ??
                  (quote.fromId == localId
                      ? context.l10n.connectChatYou
                      : quote.fromName),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: connectText(
                size: 12,
                weight: 500,
                height: 1.3,
                color: ink,
              ),
            ),
            Text(
              quote.text,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: connectText(
                size: 13,
                height: 1.3,
                color: ink.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Who is writing right now, under the messages.
class _Typing extends StatelessWidget {
  const _Typing({required this.room});

  final ConnectRoom room;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: room.typing,
    builder: (context, typers, _) {
      final l10n = context.l10n;
      final still = Motion.reducedOf(context);
      return AnimatedSize(
        duration: still ? Duration.zero : AppDurations.medium1,
        curve: AppCurves.emphasized,
        alignment: Alignment.topCenter,
        child: AnimatedSwitcher(
          duration: AppDurations.short4,
          child: typers.isEmpty
              ? const SizedBox(width: double.infinity)
              : Padding(
                  // The same while others join in: no fade for each of them.
                  key: const ValueKey('typing'),
                  padding: const EdgeInsets.only(
                    top: AppSpacing.s4,
                    bottom: AppSpacing.s4,
                  ),
                  child: Row(
                    children: [
                      ConnectFace(
                        deviceId: typers.first.id,
                        fallbackIcon: LucideIcons.smartphone,
                      ),
                      const SizedBox(width: AppSpacing.s10),
                      Expanded(
                        child: Semantics(
                          liveRegion: true,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                typers.map((t) => t.name).join(', '),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: _small,
                              ),
                              Text(
                                l10n.connectChatTyping,
                                style: _small.copyWith(color: Colors.white),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      );
    },
  );
}

/// "Asha paused", with their picture; the plain icon when a song simply
/// followed the last one.
class _ActivityCard extends StatelessWidget {
  const _ActivityCard({
    required this.activity,
    this.more = 0,
    this.open = false,
    this.onTap,
  });

  final ConnectActivity activity;

  /// How many older ones [onTap] folds in or out; none without it.
  final int more;
  final bool open;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final icon = connectActivityIcon(activity.kind);
    final byItself = activity.byId == null;
    final chip = Container(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.s8,
        7,
        AppSpacing.s10,
        7,
      ),
      constraints: const BoxConstraints(minHeight: 44),
      decoration: BoxDecoration(
        color: ConnectColors.card,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (byItself)
            const SizedBox(width: AppSpacing.s4)
          else ...[
            ConnectPeerAvatar(
              deviceId: activity.isMine ? null : activity.byId,
              fallbackIcon: LucideIcons.smartphone,
              size: 30,
            ),
            const SizedBox(width: AppSpacing.s8),
          ],
          Icon(icon, size: 13, color: Colors.white),
          const SizedBox(width: AppSpacing.s6),
          Flexible(
            child: Text(
              connectActivityText(activity),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: _small.copyWith(color: Colors.white70),
            ),
          ),
          const SizedBox(width: AppSpacing.s8),
          Text(_time(context, activity.at), style: _small),
          if (onTap != null) ...[
            const SizedBox(width: AppSpacing.s8),
            if (!open)
              Text('+$more', style: _small.copyWith(color: Colors.white)),
            AnimatedRotation(
              turns: open ? 0.5 : 0,
              duration: Motion.reducedOf(context)
                  ? Duration.zero
                  : AppDurations.medium2,
              child: const Icon(
                LucideIcons.chevronDown,
                size: 14,
                color: Colors.white,
              ),
            ),
          ],
        ],
      ),
    );
    return Semantics(
      button: onTap != null,
      expanded: onTap == null ? null : open,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.only(top: AppSpacing.s8),
          child: Center(heightFactor: 1, child: chip),
        ),
      ),
    );
  }
}

/// The typing pill, and send where the device sheet has its round buttons.
class _Composer extends StatefulWidget {
  const _Composer({
    required this.room,
    required this.reply,
    required this.onSent,
  });

  final ConnectRoom room;

  /// The message being answered.
  final ValueNotifier<ConnectChatMessage?> reply;
  final VoidCallback onSent;

  @override
  State<_Composer> createState() => _ComposerState();
}

class _ComposerState extends State<_Composer> {
  final _text = TextEditingController();
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    widget.reply.addListener(_onReply);
  }

  @override
  void dispose() {
    widget.reply.removeListener(_onReply);
    widget.room.setTyping(false);
    _focus.dispose();
    _text.dispose();
    super.dispose();
  }

  void _onReply() {
    if (widget.reply.value != null) _focus.requestFocus();
  }

  Future<void> _send() async {
    final text = _text.text;
    if (text.trim().isEmpty || widget.room.linked().isEmpty) return;
    final reply = widget.reply.value;
    // Cleared first, so a second tap can't send it twice.
    _text.clear();
    widget.reply.value = null;
    final sent = await widget.room.sendMessage(text, replyTo: reply);
    if (!mounted) return;
    if (sent != null) {
      widget.onSent();
    } else if (_text.text.isEmpty) {
      _text.text = text; // The last device just left: nothing is lost.
      widget.reply.value ??= reply;
    }
  }

  Widget _replying(BuildContext context) {
    final message = widget.reply.value;
    final l10n = context.l10n;
    return AnimatedSize(
      duration: Motion.reducedOf(context)
          ? Duration.zero
          : AppDurations.medium1,
      curve: AppCurves.emphasized,
      alignment: Alignment.topCenter,
      child: message == null
          ? const SizedBox(width: double.infinity)
          : Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.s16,
                AppSpacing.s14,
                AppSpacing.s6,
                0,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _Quote(
                      quote: ConnectChatQuote.of(message),
                      localId: widget.room.localId,
                      title: message.isMine
                          ? null
                          : l10n.connectChatReplyTo(message.fromName),
                    ),
                  ),
                  IconButton(
                    tooltip: MaterialLocalizations.of(
                      context,
                    ).cancelButtonLabel,
                    onPressed: () {
                      AppHaptics.light();
                      widget.reply.value = null;
                    },
                    icon: const Icon(
                      LucideIcons.x,
                      size: 18,
                      color: ConnectColors.secondary,
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([
      _text,
      widget.reply,
      widget.room,
      ConnectRuntime.instance,
    ]),
    builder: (context, _) {
      final l10n = context.l10n;
      final someone = widget.room.linked().isNotEmpty;
      final ready = someone && _text.text.trim().isNotEmpty;
      final style = connectText(size: 16, height: 21 / 16);
      return Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Material(
              color: ConnectColors.card,
              borderRadius: BorderRadius.circular(32.5),
              clipBehavior: Clip.antiAlias,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _replying(context),
                  TextField(
                    controller: _text,
                    focusNode: _focus,
                    onChanged: (text) =>
                        widget.room.setTyping(text.trim().isNotEmpty),
                    minLines: 1,
                    maxLines: 4,
                    keyboardType: TextInputType.text,
                    textInputAction: TextInputAction.send,
                    textCapitalization: TextCapitalization.sentences,
                    inputFormatters: [
                      LengthLimitingTextInputFormatter(
                        ConnectRoom.maxTextLength,
                      ),
                    ],
                    // Instead of onSubmitted, which would close the keyboard.
                    onEditingComplete: _send,
                    style: style,
                    cursorColor: Colors.white,
                    decoration: InputDecoration(
                      isDense: true,
                      filled: false,
                      hintText: someone
                          ? l10n.connectChatHint
                          : l10n.connectChatNobody,
                      hintMaxLines: 1,
                      hintStyle: style.copyWith(color: ConnectColors.secondary),
                      // 65 high with one line, like the buttons.
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.s24,
                        vertical: 22,
                      ),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.s10),
          SizedBox(
            width: 65,
            child: Tooltip(
              message: l10n.connectChatSend,
              // Lights up as soon as there is something to send.
              child: TweenAnimationBuilder(
                tween: Tween<double>(end: ready ? 1 : 0),
                duration: AppDurations.medium1,
                curve: AppCurves.standard,
                builder: (context, lit, _) => ConnectFooterButton(
                  onTap: ready ? _send : null,
                  color: Color.lerp(ConnectColors.card, Colors.white, lit)!,
                  child: Center(
                    child: Transform.scale(
                      scale: Motion.reducedOf(context) ? 1 : 0.88 + 0.12 * lit,
                      child: Icon(
                        LucideIcons.sendHorizontal,
                        size: 22,
                        color: Color.lerp(
                          ConnectColors.secondary,
                          Colors.black,
                          lit,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    },
  );
}
