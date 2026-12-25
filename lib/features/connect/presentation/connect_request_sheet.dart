import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:looper_player/core/theme/app_icons.dart';
import 'package:looper_player/core/theme/app_tokens.dart';
import 'package:looper_player/core/utils/l10n.dart';
import 'package:looper_player/ui/widgets/sheets/app_bottom_sheet.dart';

import '../connect_requests.dart';
import '../connect_runtime.dart';
import 'connect_ui.dart';

/// Shows [ConnectRequests.incoming] as a sheet, one at a time: someone
/// invites this device, or it was listening together before a restart.
abstract final class ConnectRequestPrompt {
  static GlobalKey<NavigatorState>? _navigator;
  static bool _open = false;

  static void start(GlobalKey<NavigatorState> navigator) {
    if (_navigator == null) ConnectRuntime.instance.addListener(_check);
    _navigator = navigator;
    _check();
  }

  static void _check() {
    if (_open || ConnectRuntime.instance.requests.incoming == null) return;
    _open = true;
    // May be called while a frame is being built.
    WidgetsBinding.instance
      ..addPostFrameCallback((_) => unawaited(_show()))
      ..ensureVisualUpdate();
  }

  static Future<void> _show() async {
    final requests = ConnectRuntime.instance.requests;
    try {
      while (true) {
        final request = requests.incoming;
        final context = _navigator?.currentContext;
        if (request == null || context == null || !context.mounted) return;
        final accept = await showModalBottomSheet<bool>(
          context: context,
          useRootNavigator: true,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (_) => ConnectRequestSheet(request: request),
        );
        // Swiped away counts as "Not now"; one that ended is ignored.
        await requests.answer(request, accept: accept ?? false);
      }
    } finally {
      _open = false;
    }
  }
}

/// Who wants to listen together, with "Not now" and "Connect" (Figma "Frame
/// 68066"). Closes by itself when the invite ends.
class ConnectRequestSheet extends StatelessWidget {
  const ConnectRequestSheet({super.key, required this.request});

  final ConnectRequest request;

  @override
  Widget build(BuildContext context) => ConnectPromptSheet(
    deviceId: request.deviceId,
    subtitle: request.isRejoin
        ? context.l10n.connectRejoinText
        : context.l10n.connectInviteText,
    accept: context.l10n.connectConnect,
    acceptIcon: AppIcons.connectWaves,
    stillOpen: () => ConnectRuntime.instance.requests.isOpen(request),
  );
}

/// A question about a device that waits for an answer: true for [accept],
/// false for "Not now", null when it was swiped away or is no longer
/// [stillOpen].
class ConnectPromptSheet extends StatefulWidget {
  const ConnectPromptSheet({
    super.key,
    required this.deviceId,
    required this.subtitle,
    required this.accept,
    required this.stillOpen,
    this.title,
    this.acceptIcon,
  });

  final String deviceId;

  /// Instead of the device's own name.
  final String? title;
  final String subtitle;
  final String accept;
  final String? acceptIcon;
  final bool Function() stillOpen;

  @override
  State<ConnectPromptSheet> createState() => _ConnectPromptSheetState();
}

class _ConnectPromptSheetState extends State<ConnectPromptSheet> {
  final _runtime = ConnectRuntime.instance;
  bool _closed = false;

  @override
  void initState() {
    super.initState();
    _runtime.addListener(_closeIfEnded);
  }

  @override
  void dispose() {
    _runtime.removeListener(_closeIfEnded);
    super.dispose();
  }

  void _closeIfEnded() {
    if (widget.stillOpen()) return;
    WidgetsBinding.instance
      ..addPostFrameCallback((_) => _close(null))
      ..ensureVisualUpdate();
  }

  void _close(bool? accept) {
    if (_closed || !mounted) return;
    final route = ModalRoute.of(context);
    if (route == null || !route.isActive) return;
    _closed = true;
    final navigator = Navigator.of(context);
    // Something may have opened over it; that must not be closed instead.
    route.isCurrent ? navigator.pop(accept) : navigator.removeRoute(route);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final id = widget.deviceId;
    final device = _runtime.availableTargets
        .where((t) => t.device.deviceId == id)
        .firstOrNull
        ?.device;
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    return AppBottomSheetContainer(
      overrideUseBlur: false,
      color: ConnectColors.sheet,
      handleColor: ConnectColors.handle,
      padding: EdgeInsets.fromLTRB(
        19,
        AppSpacing.s15,
        18,
        math.max(AppSpacing.s8, 34 - bottomInset),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 9),
          ListenableBuilder(
            listenable: _runtime,
            builder: (context, _) => Container(
              constraints: const BoxConstraints(minHeight: 73),
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.s24,
                AppSpacing.s10,
                25,
                AppSpacing.s10,
              ),
              decoration: BoxDecoration(
                color: ConnectColors.card,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Row(
                children: [
                  ConnectFace(
                    deviceId: id,
                    fallbackIcon: connectPlatformIcon(device?.platform ?? ''),
                  ),
                  const SizedBox(width: AppSpacing.s17),
                  Expanded(
                    child: ConnectRowText(
                      title:
                          widget.title ??
                          connectPeerTitle(id, device?.deviceName ?? ''),
                      subtitle: widget.subtitle,
                      subtitleLines: 2,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s10),
                  SvgPicture.asset(AppIcons.connectInUse, width: 24),
                ],
              ),
            ),
          ),
          const SizedBox(height: 19),
          Row(
            children: [
              Expanded(
                flex: 117,
                child: ConnectPillButton(
                  label: l10n.connectNotNow,
                  color: ConnectColors.quiet,
                  textColor: ConnectColors.secondary,
                  onTap: () => _close(false),
                ),
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                flex: 236,
                child: ConnectPillButton(
                  label: widget.accept,
                  icon: widget.acceptIcon,
                  onTap: () => _close(true),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
