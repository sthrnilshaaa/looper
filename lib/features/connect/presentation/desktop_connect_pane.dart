import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:looper_player/core/theme/app_tokens.dart';
import 'package:looper_player/core/utils/l10n.dart';
import 'package:looper_player/core/utils/motion.dart';
import 'package:looper_player/ui/desktop/shell/desktop_panel.dart';
import 'package:looper_player/ui/desktop/shell/desktop_transitions.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../connect_room.dart';
import '../connect_runtime.dart';
import 'connect_device_picker.dart';
import 'connect_ui.dart';
import 'desktop_connect_state.dart';

// The page keeps at least this much beside the pane; in a smaller window the
// pane lies over the page instead.
const _minPageWidth = 520.0;
const _minPaneWidth = 300.0;
const _maxPaneWidth = 480.0;

({double pane, bool docked}) _paneLayout(double window, double preferred) {
  final docked = window >= _minPageWidth + _minPaneWidth + kDesktopPanelGap;
  final room = docked ? window - _minPageWidth - kDesktopPanelGap : window;
  final most = math.min(_maxPaneWidth, room);
  return (
    pane: preferred.clamp(math.min(_minPaneWidth, most), most).toDouble(),
    docked: docked,
  );
}

/// How much of the window's width the open Connect pane takes from the page.
double desktopConnectInset(BuildContext context, WidgetRef ref) {
  if (!ref.watch(desktopConnectOpenProvider)) return 0;
  final layout = _paneLayout(
    MediaQuery.sizeOf(context).width - 2 * kDesktopPanelGap,
    ref.watch(desktopConnectWidthProvider),
  );
  return layout.docked ? layout.pane + kDesktopPanelGap : 0;
}

/// Puts the Connect pane beside [child], sliding in from the right edge.
class DesktopConnectHost extends ConsumerStatefulWidget {
  const DesktopConnectHost({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<DesktopConnectHost> createState() => _DesktopConnectHostState();
}

class _DesktopConnectHostState extends ConsumerState<DesktopConnectHost>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppDurations.medium3,
    reverseDuration: AppDurations.medium1,
    value: ref.read(desktopConnectOpenProvider) ? 1 : 0,
  );
  late final Animation<double> _slide = CurvedAnimation(
    parent: _controller,
    curve: AppCurves.emphasized,
    reverseCurve: AppCurves.easeIn,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _setOpen(bool open) {
    if (Motion.reducedOf(context)) {
      _controller.value = open ? 1 : 0;
    } else if (open) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(desktopConnectOpenProvider, (_, open) => _setOpen(open));
    final open = ref.watch(desktopConnectOpenProvider);
    final preferred = ref.watch(desktopConnectWidthProvider);
    final pane = _ConnectPane(
      onClose: ref.read(desktopConnectOpenProvider.notifier).close,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final layout = _paneLayout(constraints.maxWidth, preferred);
        final extent = layout.pane + kDesktopPanelGap;
        void resizeBy(double delta) => ref
            .read(desktopConnectWidthProvider.notifier)
            .set(_paneLayout(constraints.maxWidth, layout.pane + delta).pane);

        return AnimatedBuilder(
          animation: _slide,
          child: widget.child,
          builder: (context, child) {
            final inset = layout.docked ? extent * _slide.value : 0.0;
            return Stack(
              // The pane slides out past the window's edge.
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  right: inset,
                  child: MediaQuery(
                    data: MediaQuery.of(context).copyWith(
                      size: Size(
                        constraints.maxWidth - inset,
                        constraints.maxHeight,
                      ),
                    ),
                    child: child!,
                  ),
                ),
                if (!_controller.isDismissed || open)
                  Positioned(
                    top: 0,
                    bottom: 0,
                    right: -(extent + kDesktopPanelGap) * (1 - _slide.value),
                    width: extent,
                    child: IgnorePointer(
                      ignoring: !open,
                      child: Row(
                        children: [
                          _ResizeHandle(
                            onDrag: layout.docked ? resizeBy : null,
                          ),
                          Expanded(
                            child: layout.docked
                                ? DesktopPanel(child: pane)
                                // Over the page: it needs its own backing.
                                : DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: AppColors.sheet,
                                      borderRadius: BorderRadius.circular(
                                        kDesktopPanelRadius,
                                      ),
                                    ),
                                    child: DesktopPanel(child: pane),
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          },
        );
      },
    );
  }
}

/// The gap between page and pane. Dragging it resizes the pane; a short grip
/// shows while the mouse is on it.
class _ResizeHandle extends StatefulWidget {
  const _ResizeHandle({required this.onDrag});

  final ValueChanged<double>? onDrag;

  @override
  State<_ResizeHandle> createState() => _ResizeHandleState();
}

class _ResizeHandleState extends State<_ResizeHandle> {
  bool _hovered = false;
  bool _dragging = false;

  @override
  Widget build(BuildContext context) {
    final onDrag = widget.onDrag;
    if (onDrag == null) return const SizedBox(width: kDesktopPanelGap);
    void drag(bool on) => setState(() => _dragging = on);
    return Semantics(
      label: context.l10n.desktopPlaybackDevices,
      onIncrease: () => onDrag(16),
      onDecrease: () => onDrag(-16),
      child: MouseRegion(
        cursor: SystemMouseCursors.resizeLeftRight,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onHorizontalDragStart: (_) => drag(true),
          onHorizontalDragEnd: (_) => drag(false),
          onHorizontalDragCancel: () => drag(false),
          onHorizontalDragUpdate: (event) => onDrag(-event.delta.dx),
          child: SizedBox(
            width: kDesktopPanelGap,
            height: double.infinity,
            child: Center(
              child: AnimatedOpacity(
                opacity: _hovered || _dragging ? 1 : 0,
                duration: AppDurations.short3,
                child: Container(
                  width: 4,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.white54,
                    borderRadius: BorderRadius.circular(AppRadius.xxs),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ConnectPane extends StatefulWidget {
  const _ConnectPane({required this.onClose});

  final VoidCallback onClose;

  @override
  State<_ConnectPane> createState() => _ConnectPaneState();
}

class _ConnectPaneState extends State<_ConnectPane> {
  bool _chat = false;

  void _show({required bool chat}) {
    if (_chat == chat) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _chat = chat);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpacing.s24,
            AppSpacing.s14,
            AppSpacing.s14,
            AppSpacing.s10,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Looper Connect',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: connectText(size: 20, weight: 600, tracking: -3),
                ),
              ),
              IconButton(
                onPressed: widget.onClose,
                icon: const Icon(LucideIcons.x, size: 18),
                color: Colors.white70,
                tooltip: l10n.close,
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
          child: _PaneTabs(
            labels: [l10n.desktopPlaybackDevices, l10n.connectChat],
            selected: _chat ? 1 : 0,
            onSelect: (index) => _show(chat: index == 1),
          ),
        ),
        const SizedBox(height: AppSpacing.s8),
        Expanded(
          child: DesktopPageSwitcher(
            child: _chat
                ? _ConnectChat(
                    key: const ValueKey('chat'),
                    room: ConnectRuntime.instance.room,
                  )
                : const Align(
                    key: ValueKey('devices'),
                    alignment: Alignment.topCenter,
                    child: ConnectDevicePicker(inDesktopPane: true),
                  ),
          ),
        ),
      ],
    );
  }
}

/// Two equal tabs with a highlight that slides to the picked one, in the
/// navigation bar's accent tint.
class _PaneTabs extends StatelessWidget {
  const _PaneTabs({
    required this.labels,
    required this.selected,
    required this.onSelect,
  });

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    final duration = Motion.reducedOf(context)
        ? Duration.zero
        : AppDurations.medium1;
    return Container(
      height: 48,
      padding: const EdgeInsets.all(AppSpacing.s4),
      decoration: const ShapeDecoration(
        color: AppColors.white6,
        shape: StadiumBorder(),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: duration,
            curve: AppCurves.standard,
            alignment: AlignmentDirectional(
              -1 + 2 * selected / (labels.length - 1),
              0,
            ),
            child: FractionallySizedBox(
              widthFactor: 1 / labels.length,
              heightFactor: 1,
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  color: accent.withValues(alpha: 0.18),
                  shape: const StadiumBorder(),
                ),
              ),
            ),
          ),
          Row(
            children: [
              for (final (index, label) in labels.indexed)
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: index == selected,
                    child: InkWell(
                      customBorder: const StadiumBorder(),
                      onTap: () => onSelect(index),
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.s8,
                          ),
                          child: AnimatedDefaultTextStyle(
                            duration: duration,
                            style: connectText(
                              weight: 500,
                              color: index == selected
                                  ? accent
                                  : Colors.white70,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            child: Text(label),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ConnectChat extends StatefulWidget {
  const _ConnectChat({super.key, required this.room});

  final ConnectRoom room;

  @override
  State<_ConnectChat> createState() => _ConnectChatState();
}

class _ConnectChatState extends State<_ConnectChat> {
  final _text = TextEditingController();
  final _scroll = ScrollController();
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    widget.room.addListener(_markRead);
    unawaited(widget.room.load());
    _markRead();
  }

  void _markRead() {
    if (widget.room.unread != 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.room.markRead();
      });
    }
  }

  @override
  void dispose() {
    widget.room.removeListener(_markRead);
    _text.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _text.text;
    if (_sending || text.trim().isEmpty || widget.room.linked().isEmpty) return;
    setState(() => _sending = true);
    try {
      final sent = await widget.room.sendMessage(text);
      if (!mounted || sent == null) return;
      if (_text.text == text) _text.clear();
      if (_scroll.hasClients) _scroll.jumpTo(0);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListenableBuilder(
      listenable: Listenable.merge([
        widget.room,
        ConnectRuntime.instance,
        _text,
      ]),
      builder: (context, _) {
        final messages = widget.room.messages;
        final linked = widget.room.linked().isNotEmpty;
        final ready = !_sending && linked && _text.text.trim().isNotEmpty;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: messages.isEmpty
                  ? _ChatEmpty(text: l10n.connectChatEmpty)
                  : ListView.builder(
                      controller: _scroll,
                      reverse: true,
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.s16,
                        AppSpacing.s4,
                        AppSpacing.s16,
                        AppSpacing.s4,
                      ),
                      itemCount: messages.length,
                      itemBuilder: (context, index) {
                        final at = messages.length - index - 1;
                        final message = messages[at];
                        return _ChatMessage(
                          message: message,
                          startsGroup:
                              at == 0 || !_sameGroup(messages[at - 1], message),
                          endsGroup:
                              index == 0 ||
                              !_sameGroup(message, messages[at + 1]),
                        );
                      },
                    ),
            ),
            _composer(context, linked: linked, ready: ready),
          ],
        );
      },
    );
  }

  /// One pill holding the text field and its send button.
  Widget _composer(
    BuildContext context, {
    required bool linked,
    required bool ready,
  }) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.s12),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.white8,
          borderRadius: BorderRadius.circular(AppRadius.xxxl),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: TextField(
                controller: _text,
                minLines: 1,
                maxLines: 4,
                textInputAction: TextInputAction.send,
                onEditingComplete: _send,
                inputFormatters: [
                  LengthLimitingTextInputFormatter(ConnectRoom.maxTextLength),
                ],
                cursorColor: colors.primary,
                style: connectText(size: 15, height: 20 / 15),
                decoration: InputDecoration(
                  isDense: true,
                  hintText: linked
                      ? l10n.connectChatHint
                      : l10n.connectChatNobody,
                  hintStyle: connectText(size: 15, color: Colors.white54),
                  hintMaxLines: 1,
                  contentPadding: const EdgeInsetsDirectional.fromSTEB(
                    AppSpacing.s20,
                    AppSpacing.s14,
                    AppSpacing.s8,
                    AppSpacing.s14,
                  ),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.s4),
              child: IconButton(
                tooltip: l10n.connectChatSend,
                style: IconButton.styleFrom(
                  fixedSize: const Size.square(40),
                  minimumSize: const Size.square(40),
                  padding: EdgeInsets.zero,
                  backgroundColor: colors.primary,
                  foregroundColor: colors.onPrimary,
                  disabledBackgroundColor: Colors.transparent,
                  disabledForegroundColor: Colors.white38,
                ),
                onPressed: ready ? _send : null,
                icon: const Icon(LucideIcons.sendHorizontal, size: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Messages by one person, close together, read as one block.
bool _sameGroup(ConnectChatMessage a, ConnectChatMessage b) =>
    a.isMine == b.isMine &&
    a.fromName == b.fromName &&
    b.at.difference(a.at).inMinutes < 5;

class _ChatEmpty extends StatelessWidget {
  const _ChatEmpty({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.s32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            LucideIcons.messageCircle,
            size: 36,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: AppSpacing.s14),
          Text(
            text,
            textAlign: TextAlign.center,
            style: connectText(color: Colors.white60, height: 1.4),
          ),
        ],
      ),
    ),
  );
}

class _ChatMessage extends StatelessWidget {
  const _ChatMessage({
    required this.message,
    required this.startsGroup,
    required this.endsGroup,
  });

  final ConnectChatMessage message;
  final bool startsGroup;
  final bool endsGroup;

  @override
  Widget build(BuildContext context) {
    final mine = message.isMine;
    final accent = Theme.of(context).colorScheme.primary;
    final metaStyle = connectText(size: 12, color: Colors.white54);
    final time = MaterialLocalizations.of(
      context,
    ).formatTimeOfDay(TimeOfDay.fromDateTime(message.at));
    const round = Radius.circular(AppRadius.xxl);
    const tight = Radius.circular(AppRadius.sm);
    return Padding(
      padding: EdgeInsets.only(top: startsGroup ? AppSpacing.s14 : 3),
      child: FractionallySizedBox(
        widthFactor: 0.86,
        alignment: mine
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.centerStart,
        child: Column(
          crossAxisAlignment: mine
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          children: [
            // The side already says which messages are yours.
            if (startsGroup && !mine)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s14,
                  0,
                  AppSpacing.s14,
                  AppSpacing.s5,
                ),
                child: Text(
                  message.fromName,
                  style: metaStyle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            DecoratedBox(
              decoration: BoxDecoration(
                color: mine ? accent.withValues(alpha: 0.24) : AppColors.white8,
                // The corners between bubbles of one block are tight.
                borderRadius: BorderRadiusDirectional.only(
                  topStart: mine || startsGroup ? round : tight,
                  bottomStart: mine || endsGroup ? round : tight,
                  topEnd: !mine || startsGroup ? round : tight,
                  bottomEnd: !mine || endsGroup ? round : tight,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s14,
                  vertical: AppSpacing.s9,
                ),
                child: SelectableText(
                  message.text,
                  style: connectText(size: 15, height: 1.35),
                ),
              ),
            ),
            if (endsGroup)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s14,
                  AppSpacing.s5,
                  AppSpacing.s14,
                  0,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(time, style: metaStyle),
                    if (mine) ...[
                      const SizedBox(width: AppSpacing.s4),
                      Icon(
                        message.isDelivered
                            ? LucideIcons.checkCheck
                            : LucideIcons.clock,
                        size: 12,
                        color: Colors.white54,
                      ),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
