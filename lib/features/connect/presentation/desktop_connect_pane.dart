import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:looper_player/core/theme/app_tokens.dart';
import 'package:looper_player/core/utils/l10n.dart';
import 'package:looper_player/core/utils/motion.dart';
import 'package:looper_player/ui/desktop/shell/desktop_panel.dart';
import 'package:looper_player/ui/desktop/shell/desktop_transitions.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../connect_runtime.dart';
import 'connect_chat_sheet.dart';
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

class _ConnectPane extends ConsumerWidget {
  const _ConnectPane({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chat = ref.watch(desktopConnectChatProvider);
    final l10n = context.l10n;
    return ColoredBox(
      // The chat and device cards are drawn for this grey.
      color: ConnectColors.sheet,
      child: Column(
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
                  onPressed: onClose,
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
              selected: chat ? 1 : 0,
              onSelect: (index) {
                FocusManager.instance.primaryFocus?.unfocus();
                ref.read(desktopConnectChatProvider.notifier).show(index == 1);
              },
            ),
          ),
          const SizedBox(height: AppSpacing.s8),
          Expanded(
            child: DesktopPageSwitcher(
              child: chat
                  ? ConnectChatSheet(
                      key: const ValueKey('chat'),
                      room: ConnectRuntime.instance.room,
                      inDesktopPane: true,
                    )
                  : const Align(
                      key: ValueKey('devices'),
                      alignment: Alignment.topCenter,
                      child: ConnectDevicePicker(inDesktopPane: true),
                    ),
            ),
          ),
        ],
      ),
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
