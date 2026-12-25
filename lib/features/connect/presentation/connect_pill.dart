import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:looper_player/core/providers/providers.dart';
import 'package:looper_player/core/services/haptics/app_haptics.dart';
import 'package:looper_player/core/theme/app_tokens.dart';
import 'package:looper_player/core/utils/activity_log.dart';
import 'package:looper_player/core/utils/l10n.dart';
import 'package:looper_player/core/utils/motion.dart';
import 'package:looper_player/features/library/domain/models/models.dart'
    show TrustedDevice;

import '../connect_playback_protocol.dart';
import '../connect_runtime.dart';
import 'connect_ui.dart';

/// Looper Connect's messages: a small pill at the top of the screen with
/// the pictures of the people it is about (Figma "iPhone 17 - 688"), instead
/// of a snackbar over the player bar.
///
/// One at a time: a new message changes the pill on screen in place, so a run
/// of them (pause, seek, next) is one calm pill, not several flying in.
/// Touches pass through it, unless a tap on it opens something.
abstract final class ConnectPill {
  static OverlayEntry? _entry;
  static ValueNotifier<ConnectPillContent>? _content;
  static DateTime _shownAt = DateTime(0);

  /// [title] is a first line above the message: whoever did it, with what they
  /// did under it. [detail] is a grey second line under a message without one,
  /// [withFace] puts this phone's picture behind the other one, and [deviceId] the paired device it is
  /// about (shown with its owner's photo). A [isMinor] message doesn't push
  /// away an error or a chat message still being read, and a [isPrivate] one
  /// is not written into the log.
  static void show(
    String message, {
    String? title,
    String? detail,
    IconData icon = Icons.check_rounded,
    bool isError = false,
    String? deviceId,
    bool isMinor = false,
    bool isPrivate = false,
    bool withFace = false,
    VoidCallback? onTap,
  }) {
    // An overlay can't be changed while a frame is being built.
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback(
        (_) => show(
          message,
          title: title,
          detail: detail,
          icon: icon,
          isError: isError,
          deviceId: deviceId,
          isMinor: isMinor,
          isPrivate: isPrivate,
          withFace: withFace,
          onTap: onTap,
        ),
      );
      return;
    }
    final overlay = rootNavigatorKey.currentState?.overlay;
    if (overlay == null) return;
    final current = _content;
    if (isMinor &&
        current != null &&
        !current.value.isMinor &&
        DateTime.now().difference(_shownAt) < current.value.hold) {
      return;
    }
    ActivityLog.log(
      '[pill] ${isError ? 'error: ' : ''}'
      '${isPrivate ? 'a chat message' : [?title, message].join(': ')}',
    );
    _shownAt = DateTime.now();
    final content = ConnectPillContent(
      message: message,
      title: title,
      detail: detail,
      icon: isError ? Icons.priority_high_rounded : icon,
      isError: isError,
      deviceId: deviceId,
      isMinor: isMinor,
      withFace: withFace,
      onTap: onTap,
    );
    _present(content);
  }

  /// A sync mode was picked, here or on the other device: "Listening
  /// together", the mode under it, and who is in it.
  static void showMode(ConnectDirection? mode, TrustedDevice device) {
    if (mode == null) {
      return show(
        currentL10n().connectDidModeEnded,
        title: connectUserName(device.deviceId, device.deviceName),
        icon: LucideIcons.unplug,
        deviceId: device.deviceId,
      );
    }
    final together = mode == ConnectDirection.bothWays;
    final message = together
        ? currentL10n().connectTogether
        : connectModeMessage(mode, device);
    if (rootNavigatorKey.currentState?.overlay == null) return;
    ActivityLog.log('[pill] ${connectModeMessage(mode, device)}');
    _shownAt = DateTime.now();
    final others = ConnectRuntime.instance.zoneMembers.difference({
      device.deviceId,
    });
    _present(
      ConnectPillContent(
        message: message,
        detail: connectModeLabel(mode),
        mode: mode,
        icon: connectPlatformIcon(device.platform),
        deviceId: device.deviceId,
        withFace: together,
        secondId: others.firstOrNull,
      ),
    );
  }

  static void _present(ConnectPillContent content) {
    final overlay = rootNavigatorKey.currentState?.overlay;
    if (overlay == null) return;
    final current = _content;
    if (current != null && _entry?.mounted == true) {
      current.value = content;
      return;
    }
    _remove(_entry);
    final notifier = _content = ValueNotifier(content);
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) =>
          ConnectPillView(content: notifier, onDone: () => _remove(entry)),
    );
    _entry = entry;
    overlay.insert(entry);
  }

  static void _remove(OverlayEntry? entry) {
    if (entry == null || !identical(entry, _entry)) return;
    _entry = null;
    _content = null;
    entry
      ..remove()
      ..dispose();
  }
}

class ConnectPillContent {
  const ConnectPillContent({
    required this.message,
    required this.icon,
    this.title,
    this.detail,
    this.mode,
    this.withFace = false,
    this.secondId,
    this.isError = false,
    this.deviceId,
    this.isMinor = false,
    this.onTap,
  });

  final String message;
  final String? title;
  final String? detail;

  /// Its arrows stand before [detail] instead of [icon].
  final ConnectDirection? mode;

  /// A second picture behind the first: [secondId]'s, or this phone's own.
  final bool withFace;
  final String? secondId;
  final IconData icon;
  final bool isError;
  final String? deviceId;
  final bool isMinor;
  final VoidCallback? onTap;

  /// Longer texts stay longer: 2.6 s at first, up to 6 s.
  Duration get hold => Duration(
    milliseconds: isError
        ? 4500
        : (2600 + (message.length - 40).clamp(0, 100) * 34),
  );
}

class ConnectPillView extends StatefulWidget {
  const ConnectPillView({
    super.key,
    required this.content,
    required this.onDone,
  });

  final ValueNotifier<ConnectPillContent> content;
  final VoidCallback onDone;

  @override
  State<ConnectPillView> createState() => _ConnectPillViewState();
}

class _ConnectPillViewState extends State<ConnectPillView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppDurations.medium4,
    reverseDuration: AppDurations.short4,
  );
  Timer? _hold;

  late final CurvedAnimation _fade = CurvedAnimation(
    parent: _controller,
    curve: AppCurves.standard,
    reverseCurve: AppCurves.exit,
  );

  @override
  void initState() {
    super.initState();
    widget.content.addListener(_onContent);
    _present();
  }

  void _onContent() {
    setState(() {});
    _present();
  }

  /// Comes in (or stays, or turns around while leaving), then holds.
  void _present() {
    _controller.forward();
    _hold?.cancel();
    _hold = Timer(widget.content.value.hold, () {
      _leave();
    });
  }

  void _leave() {
    _hold?.cancel();
    _controller.reverse().whenComplete(() {
      if (mounted) widget.onDone();
    });
  }

  void _tap(VoidCallback onTap) {
    AppHaptics.light();
    _leave();
    onTap();
  }

  @override
  void dispose() {
    widget.content.removeListener(_onContent);
    _hold?.cancel();
    _fade.dispose();
    _controller.dispose();
    super.dispose();
  }

  /// The people it is about, overlapping; the plain icon when it is about
  /// nobody in particular.
  Widget _badge(ConnectPillContent content) {
    final id = content.deviceId;
    if (id == null || content.isError) {
      return Container(
        width: ConnectFace.size,
        height: ConnectFace.size,
        decoration: BoxDecoration(
          color: ConnectColors.track,
          shape: BoxShape.circle,
          border: Border.all(color: ConnectColors.ring),
        ),
        child: Icon(
          content.icon,
          size: 17,
          color: content.isError ? const Color(0xFFFF8A8A) : Colors.white,
        ),
      );
    }
    final face = ConnectFace(
      deviceId: id,
      fallbackIcon: LucideIcons.smartphone,
    );
    if (!content.withFace) return face;
    return SizedBox(
      width: ConnectFace.size + 20,
      height: ConnectFace.size,
      child: Stack(
        children: [
          PositionedDirectional(
            start: 20,
            child: ConnectFace(
              deviceId: content.secondId,
              fallbackIcon: LucideIcons.smartphone,
            ),
          ),
          PositionedDirectional(start: 0, child: face),
        ],
      ),
    );
  }

  Widget _text(ConnectPillContent content) {
    final second = content.title == null ? content.detail : content.message;
    final grey = connectText(
      size: 12,
      color: ConnectColors.secondary,
      height: 1.25,
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          content.title ?? content.message,
          maxLines: second != null ? 1 : (content.isError ? 3 : 2),
          overflow: TextOverflow.ellipsis,
          style: connectText(height: 1.25),
        ),
        if (second != null)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (content.mode case final mode?)
                Text(
                  connectModeArrow(mode).replaceAll(' ', ''),
                  textDirection: TextDirection.ltr,
                  style: grey,
                )
              else
                Icon(content.icon, size: 12, color: ConnectColors.secondary),
              const SizedBox(width: AppSpacing.s2),
              Flexible(
                child: Text(
                  second,
                  maxLines: content.title == null ? 1 : 2,
                  overflow: TextOverflow.ellipsis,
                  style: grey,
                ),
              ),
            ],
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final content = widget.content.value;
    final reduced = Motion.reducedOf(context);
    final isDesktop =
        Platform.isLinux || Platform.isWindows || Platform.isMacOS;

    final row = Row(
      key: ObjectKey(content),
      mainAxisSize: MainAxisSize.min,
      children: [
        _badge(content),
        const SizedBox(width: AppSpacing.s7),
        Flexible(child: _text(content)),
      ],
    );

    final box = Material(
      type: MaterialType.transparency,
      child: AnimatedContainer(
        duration: AppDurations.medium2,
        constraints: const BoxConstraints(maxWidth: 420, minHeight: 47),
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.s10,
          AppSpacing.s6,
          AppSpacing.s32,
          AppSpacing.s6,
        ),
        decoration: BoxDecoration(
          color: ConnectColors.card,
          borderRadius: BorderRadius.circular(23.5),
          boxShadow: const [
            BoxShadow(
              color: Color(0x40000000),
              blurRadius: 15,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: AnimatedSize(
          duration: reduced ? Duration.zero : AppDurations.medium2,
          curve: AppCurves.standard,
          clipBehavior: Clip.none,
          child: AnimatedSwitcher(
            duration: AppDurations.short4,
            // Only the new text sets the size; the old one fades on top.
            layoutBuilder: (current, previous) => Stack(
              alignment: Alignment.centerLeft,
              children: [
                for (final old in previous)
                  Positioned.fill(
                    child: ClipRect(
                      child: OverflowBox(
                        alignment: Alignment.centerLeft,
                        maxHeight: double.infinity,
                        child: old,
                      ),
                    ),
                  ),
                ?current,
              ],
            ),
            child: row,
          ),
        ),
      ),
    );

    final onTap = content.onTap;
    final pill = onTap == null
        ? box
        : Semantics(
            button: true,
            child: GestureDetector(onTap: () => _tap(onTap), child: box),
          );
    return IgnorePointer(
      ignoring: onTap == null,
      child: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: Padding(
            // Below the desktop window's own title bar.
            padding: EdgeInsets.fromLTRB(16, isDesktop ? 44 : 8, 16, 0),
            child: Semantics(
              liveRegion: true,
              child: FadeTransition(
                opacity: _fade,
                child: reduced
                    ? pill
                    : SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0, -0.8),
                          end: Offset.zero,
                        ).animate(_fade),
                        child: pill,
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
