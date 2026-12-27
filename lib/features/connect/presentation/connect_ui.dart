import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:looper_player/core/motion/pause_when_offscreen.dart';
import 'package:looper_player/core/services/haptics/app_haptics.dart';
import 'package:looper_player/core/theme/app_fonts.dart';
import 'package:looper_player/core/theme/app_icons.dart';
import 'package:looper_player/core/theme/app_tokens.dart';
import 'package:looper_player/core/utils/l10n.dart';
import 'package:looper_player/core/utils/motion.dart';
import 'package:looper_player/core/utils/ui_utils.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'package:looper_player/features/library/domain/models/models.dart';
import 'package:looper_player/ui/widgets/common/selected_avatar.dart';

import '../connect_discovery_service.dart';
import '../connect_profile.dart';
import '../connect_room.dart';
import '../connect_runtime.dart';

/// Shared pieces of the Looper Connect screens, in the settings design:
/// neutral white-on-grey cards, DM Sans, Lucide icons.

/// Colors of the Connect sheets and pill (Figma "Frame 68022" and "68066").
abstract final class ConnectColors {
  static const handle = Color(0xCCFFFFFF);
  static const sheet = Color(0xFF0F0F0F);
  static const card = Color(0xFF1B1B1C);
  static const quiet = Color(0xFF1A1A1A);
  static const track = Color(0xFF262626);
  static const outline = Color(0xFF363636);
  static const ring = Color(0xFF464646);
  static const secondary = Color(0xFF808080);
  static const divider = Color(0x0DFFFFFF);
  static const online = Color(0xFF00BD39);
}

/// The design's text: Stack Sans Headline, [tracking] in percent of the size.
TextStyle connectText({
  double size = 14,
  int weight = 400,
  double tracking = 0,
  Color color = Colors.white,
  double? height,
}) => TextStyle(
  fontFamily: AppFonts.activeFontFamily,
  fontFamilyFallback: AppFonts.scriptFallbackFor(AppFonts.activeFontFamily),
  fontSize: size,
  fontWeight: FontWeight.values[weight ~/ 100 - 1],
  // One variable font file: the weight is an axis.
  fontVariations: [FontVariation('wght', weight.toDouble())],
  letterSpacing: size * tracking / 100,
  height: height,
  color: color,
);

final connectTitleStyle = connectText(size: 16, weight: 500, tracking: -3);
final connectSubtitleStyle = connectText(
  tracking: -1,
  color: ConnectColors.secondary,
);

/// What a mode's arrow looks like; drawn as text, as in the design.
String connectModeArrow(ConnectDirection mode) => switch (mode) {
  ConnectDirection.toThere => '→',
  ConnectDirection.toHere => '←',
  ConnectDirection.bothWays => '← →',
};

String connectModeLabel(ConnectDirection mode) => switch (mode) {
  ConnectDirection.toThere => currentL10n().connectForward,
  ConnectDirection.toHere => currentL10n().connectCurrent,
  ConnectDirection.bothWays => currentL10n().connectBoth,
};

/// A person's picture with the design's thin ring; this phone's own when
/// [deviceId] is null.
class ConnectFace extends StatelessWidget {
  const ConnectFace({super.key, this.deviceId, required this.fallbackIcon});

  static const size = 35.0;
  final String? deviceId;
  final IconData fallbackIcon;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    clipBehavior: Clip.antiAlias,
    decoration: const BoxDecoration(
      color: ConnectColors.track,
      shape: BoxShape.circle,
    ),
    foregroundDecoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(color: ConnectColors.ring),
    ),
    child: ConnectPeerAvatar(
      deviceId: deviceId,
      fallbackIcon: fallbackIcon,
      size: size,
    ),
  );
}

IconData connectPlatformIcon(String platform) {
  final p = platform.toLowerCase();
  if (p.contains('android') || p.contains('ios') || p.contains('phone')) {
    return LucideIcons.smartphone;
  }
  if (p.contains('mac') || p.contains('windows') || p.contains('linux')) {
    return LucideIcons.monitor;
  }
  return LucideIcons.speaker;
}

/// Round grey badge holding a device icon.
class ConnectDeviceBadge extends StatelessWidget {
  const ConnectDeviceBadge({
    super.key,
    required this.icon,
    this.active = false,
    this.size = 40,
  });

  final IconData icon;
  final bool active;
  final double size;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: const Duration(milliseconds: 200),
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: active ? Colors.white : Colors.white.withValues(alpha: 0.08),
      shape: BoxShape.circle,
    ),
    child: Icon(
      icon,
      size: size * 0.48,
      color: active ? Colors.black : Colors.white,
    ),
  );
}

/// A paired device shown as its owner: their profile photo, else their
/// avatar style (in their theme color when they use dynamic color), else
/// the device-type badge. Updates as profiles arrive.
class ConnectPeerAvatar extends StatelessWidget {
  const ConnectPeerAvatar({
    super.key,
    required this.deviceId,
    required this.fallbackIcon,
    this.active = false,
    this.size = 40,
  });

  /// Null for this device's own profile.
  final String? deviceId;
  final IconData fallbackIcon;
  final bool active;
  final double size;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: ConnectProfiles.instance,
    builder: (context, _) {
      final profiles = ConnectProfiles.instance;
      final id = deviceId;
      final profile = id == null ? profiles.local : profiles.peer(id);
      final path = profile?.photoPath;
      final own = id == null ? profiles.localPhoto : null;
      final ImageProvider? photo = own != null
          ? MemoryImage(own)
          : path != null
          ? FileImage(File(path))
          : null;
      final avatar = profile?.avatar;
      if (profile == null ||
          (photo == null && (avatar == null || avatar.isEmpty))) {
        return ConnectDeviceBadge(
          icon: fallbackIcon,
          active: active,
          size: size,
        );
      }
      final accent = profile.avatarDynamicColor && profile.accentArgb != null
          ? Color(profile.accentArgb!)
          : null;
      final Widget inner = photo != null
          ? Image(
              image: ResizeImage(photo, width: (size * 3).round()),
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) =>
                  Icon(fallbackIcon, size: size * 0.48, color: Colors.white),
            )
          : Center(
              child: AvatarIcon(
                assetFileName: avatar!,
                accent: accent,
                size: size * 0.62,
              ),
            );
      return AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: size,
        height: size,
        padding: EdgeInsets.all(active ? 2 : 0),
        decoration: BoxDecoration(
          color: active ? Colors.white : Colors.white.withValues(alpha: 0.08),
          shape: BoxShape.circle,
        ),
        child: ClipOval(
          child: ColoredBox(color: AppColors.grey11, child: inner),
        ),
      );
    },
  );
}

/// The name to show for a paired device: "Nilshaa's looper" when its owner
/// set an Account name, else "Pixel 9's looper".
String connectPeerTitle(String deviceId, String deviceName) =>
    connectLooperName(ConnectProfiles.instance.peer(deviceId)?.name) ??
    connectLooperName(deviceName) ??
    deviceName;

/// The name of this device, the way the others see it.
String connectLocalTitle(String? deviceName) =>
    connectLooperName(ConnectProfiles.instance.local?.name) ??
    connectLooperName(deviceName) ??
    '';

/// The person behind a paired device: their Account name, else the device's.
String connectUserName(String deviceId, String fallback) {
  final name = ConnectProfiles.instance.peer(deviceId)?.name.trim() ?? '';
  return name.isEmpty ? fallback : name;
}

/// How [target] is linked right now; empty when it isn't.
String connectLinkType(ConnectDeviceTarget target) => !target.isConnected
    ? ''
    : target.isRelayed
    ? 'via mesh (${target.meshHops} ${target.meshHops == 1 ? 'hop' : 'hops'})'
    : currentL10n().connectViaLocal;

/// "Asha paused", in the app's language, for an activity list.
String connectActivityText(ConnectActivity activity) {
  final l10n = currentL10n();
  final name = activity.byName;
  final song = activity.title;
  return switch (activity.kind) {
    ConnectActivityKind.played => l10n.connectEventPlayed(name),
    ConnectActivityKind.paused => l10n.connectEventPaused(name),
    ConnectActivityKind.seeked => l10n.connectEventSeeked(
      name,
      UiUtils.formatPlaybackDuration(activity.position ?? Duration.zero),
    ),
    ConnectActivityKind.next ||
    ConnectActivityKind.previous ||
    ConnectActivityKind.picked =>
      song == null
          ? l10n.connectEventSkipped(name)
          : l10n.connectEventSkippedTo(name, song),
    ConnectActivityKind.restarted => l10n.connectEventRestarted(name),
    ConnectActivityKind.liked => l10n.connectEventLiked(name, song ?? ''),
    ConnectActivityKind.unliked => l10n.connectEventUnliked(name, song ?? ''),
    ConnectActivityKind.queued when song != null => l10n.connectEventQueued(
      name,
      song,
    ),
    ConnectActivityKind.queued ||
    ConnectActivityKind.queueChanged => l10n.connectEventQueueChanged(name),
    ConnectActivityKind.cleared => l10n.connectEventCleared(name),
    ConnectActivityKind.shuffle => l10n.connectEventShuffle(name),
    ConnectActivityKind.repeat => l10n.connectEventRepeat(name),
    ConnectActivityKind.volume => l10n.connectEventVolume(name),
    ConnectActivityKind.connected => l10n.connectDeviceOnline(name),
    ConnectActivityKind.disconnected => l10n.connectEventDisconnected(name),
    ConnectActivityKind.songChanged => l10n.connectEventNowPlaying(song ?? ''),
    ConnectActivityKind.modeChanged => l10n.connectEventMode(name),
  };
}

/// "Paused", for the pill's line under the name. The kinds the pill never
/// shows fall back to the whole sentence.
String connectActivityAction(ConnectActivity activity) {
  final l10n = currentL10n();
  final song = activity.title;
  return switch (activity.kind) {
    ConnectActivityKind.played => l10n.connectDidPlayed,
    ConnectActivityKind.paused => l10n.connectDidPaused,
    ConnectActivityKind.seeked => l10n.connectDidSeeked(
      UiUtils.formatPlaybackDuration(activity.position ?? Duration.zero),
    ),
    ConnectActivityKind.next ||
    ConnectActivityKind.previous ||
    ConnectActivityKind.picked =>
      song == null ? l10n.connectDidSkipped : l10n.connectDidSkippedTo(song),
    ConnectActivityKind.restarted => l10n.connectDidRestarted,
    ConnectActivityKind.liked => l10n.connectDidLiked(song ?? ''),
    ConnectActivityKind.queued =>
      song == null ? l10n.connectDidQueueChanged : l10n.connectDidQueued(song),
    ConnectActivityKind.cleared => l10n.connectDidCleared,
    ConnectActivityKind.disconnected => l10n.connectDidDisconnected,
    _ => connectActivityText(activity),
  };
}

IconData connectActivityIcon(ConnectActivityKind kind) => switch (kind) {
  ConnectActivityKind.played => LucideIcons.play,
  ConnectActivityKind.paused => LucideIcons.pause,
  ConnectActivityKind.seeked => LucideIcons.fastForward,
  ConnectActivityKind.next => LucideIcons.skipForward,
  ConnectActivityKind.previous => LucideIcons.skipBack,
  ConnectActivityKind.restarted => LucideIcons.rotateCcw,
  ConnectActivityKind.picked ||
  ConnectActivityKind.songChanged => LucideIcons.music,
  ConnectActivityKind.liked => LucideIcons.heart,
  ConnectActivityKind.unliked => LucideIcons.heartOff,
  ConnectActivityKind.queued ||
  ConnectActivityKind.queueChanged => LucideIcons.listMusic,
  ConnectActivityKind.cleared => LucideIcons.listX,
  ConnectActivityKind.shuffle => LucideIcons.shuffle,
  ConnectActivityKind.repeat => LucideIcons.repeat,
  ConnectActivityKind.volume => LucideIcons.volume2,
  ConnectActivityKind.connected ||
  ConnectActivityKind.modeChanged => LucideIcons.radio,
  ConnectActivityKind.disconnected => LucideIcons.unplug,
};

/// What a sync mode means here. Both devices show it when either changes the
/// mode; null means the other device ended the session.
String connectModeMessage(ConnectDirection? direction, TrustedDevice device) {
  final l10n = currentL10n();
  final name = connectPeerTitle(device.deviceId, device.deviceName);
  return switch (direction) {
    ConnectDirection.bothWays => l10n.connectModeBoth(name),
    ConnectDirection.toThere => l10n.connectModeThere(name),
    ConnectDirection.toHere => l10n.connectModeHere(name),
    null => l10n.connectModeEnded(name),
  };
}

/// A device's picture, with a green dot while it is [online].
class ConnectOnlineDot extends StatelessWidget {
  const ConnectOnlineDot({
    super.key,
    required this.online,
    required this.child,
  });

  final bool online;
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    children: [
      child,
      if (online)
        Positioned(
          right: -1,
          bottom: -1,
          child: Container(
            width: 13,
            height: 13,
            decoration: BoxDecoration(
              color: AppColors.green,
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFF1C1C1C), width: 2),
            ),
          ),
        ),
    ],
  );
}

/// Pill button: [primary] is white with black text, otherwise a faint
/// white fill with white text.
class ConnectButton extends StatelessWidget {
  const ConnectButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.primary = true,
    this.busy = false,
    this.height = 50,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool primary;
  final bool busy;
  final double height;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !busy;
    final fg = primary ? Colors.black : Colors.white;
    return Opacity(
      opacity: enabled || busy ? 1 : 0.4,
      child: Material(
        color: primary ? Colors.white : Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadius.full),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: enabled
              ? () {
                  AppHaptics.light();
                  onPressed!();
                }
              : null,
          child: SizedBox(
            height: height,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (busy)
                    SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: fg,
                      ),
                    )
                  else if (icon != null)
                    Icon(icon, size: 18, color: fg),
                  if (busy || icon != null)
                    const SizedBox(width: AppSpacing.s8),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppFonts.settingsStyle(
                        color: fg,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The tall round buttons along the bottom of the Connect sheets.
class ConnectFooterButton extends StatelessWidget {
  const ConnectFooterButton({
    super.key,
    required this.onTap,
    required this.child,
    this.color = ConnectColors.card,
  });

  final VoidCallback? onTap;
  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) => Material(
    color: color,
    borderRadius: BorderRadius.circular(32.5),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap == null
          ? null
          : () {
              AppHaptics.light();
              onTap!();
            },
      child: SizedBox(height: 65, child: child),
    ),
  );
}

/// Title over a grey line, as in every row of the Connect sheets.
class ConnectRowText extends StatelessWidget {
  const ConnectRowText({
    super.key,
    required this.title,
    required this.subtitle,
    this.online = false,
    this.subtitleLines = 1,
  });

  final String title;
  final String subtitle;
  final int subtitleLines;

  /// Linked right now, not merely seen nearby: a green dot after the text.
  final bool online;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: connectTitleStyle.copyWith(height: 18 / 16),
      ),
      if (subtitle.isNotEmpty)
        Text.rich(
          TextSpan(
            text: subtitle,
            children: [
              if (online)
                const TextSpan(
                  text: ' •',
                  style: TextStyle(color: ConnectColors.online),
                ),
            ],
          ),
          maxLines: subtitleLines,
          overflow: TextOverflow.ellipsis,
          style: connectSubtitleStyle.copyWith(height: 20 / 14),
        ),
    ],
  );
}

/// The dark pill buttons: "Connect" with its waves, and "Not now".
class ConnectPillButton extends StatelessWidget {
  const ConnectPillButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.color = ConnectColors.track,
    this.textColor = Colors.white,
    this.height = 52,
  });

  final String label;
  final VoidCallback? onTap;
  final String? icon;
  final Color color;
  final Color textColor;
  final double height;

  @override
  Widget build(BuildContext context) => Material(
    color: color,
    borderRadius: BorderRadius.circular(height / 2),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap == null
          ? null
          : () {
              AppHaptics.light();
              onTap!();
            },
      child: SizedBox(
        height: height,
        child: Padding(
          padding: const EdgeInsetsDirectional.only(start: 19, end: 17.5),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: connectText(color: textColor),
                ),
              ),
              if (icon != null) ...[
                const SizedBox(width: AppSpacing.s6),
                SvgPicture.asset(icon!, width: 24, height: 24),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}

/// Small round icon button in the card's look.
class ConnectIconButton extends StatelessWidget {
  const ConnectIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.busy = false,
    this.size = 38,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final double size;

  /// Shows a spinner in place of the icon.
  final bool busy;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: Opacity(
      opacity: onPressed == null ? 0.4 : 1,
      child: Material(
        color: Colors.white.withValues(alpha: 0.08),
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed == null
              ? null
              : () {
                  AppHaptics.selection();
                  onPressed!();
                },
          child: SizedBox(
            width: size,
            height: size,
            child: busy
                ? const Center(
                    child: SizedBox.square(
                      dimension: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    ),
                  )
                : Icon(icon, size: 18, color: Colors.white),
          ),
        ),
      ),
    ),
  );
}

/// One-line notice: an error in soft red, anything else in grey.
class ConnectNotice extends StatelessWidget {
  const ConnectNotice({
    super.key,
    required this.text,
    this.error = false,
    this.success = false,
    this.action,
  });

  final String text;
  final bool error;
  final bool success;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final bg = error
        ? const Color(0xFFFF6B6B).withValues(alpha: 0.12)
        : success
        ? const Color(0xFF4ADE80).withValues(alpha: 0.12)
        : Colors.white.withValues(alpha: 0.05);
    final iconColor = error
        ? const Color(0xFFFF8A8A)
        : success
        ? const Color(0xFF86EFAC)
        : Colors.white70;
    final textColor = error
        ? const Color(0xFFFFB3B3)
        : success
        ? const Color(0xFFBBF7D0)
        : Colors.white70;
    final icon = error
        ? LucideIcons.circleAlert
        : success
        ? LucideIcons.circleCheck
        : LucideIcons.info;
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.s16,
        AppSpacing.s12,
        AppSpacing.s12,
        AppSpacing.s12,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: iconColor),
          const SizedBox(width: AppSpacing.s10),
          Expanded(
            child: Text(
              text,
              style: AppFonts.settingsStyle(color: textColor, fontSize: 13),
            ),
          ),
          // Android stops asking after two refusals; settings is the way back.
          if (error && text.contains(ConnectLocalNetworkDenied.message))
            ConnectIconButton(
              icon: LucideIcons.settings,
              tooltip: context.l10n.accountOpenSettings,
              onPressed: openAppSettings,
            )
          else
            ?action,
        ],
      ),
    );
  }
}

/// Thin indeterminate bar in white, for "searching" / "connecting".
class ConnectProgressBar extends StatelessWidget {
  const ConnectProgressBar({super.key});

  @override
  Widget build(BuildContext context) => PauseWhenOffscreen(
    child: ClipRRect(
      borderRadius: BorderRadius.circular(2),
      child: LinearProgressIndicator(
        minHeight: 3,
        color: Colors.white,
        backgroundColor: Colors.white.withValues(alpha: 0.06),
      ),
    ),
  );
}

/// A pairing QR code on its white card. It is kept as an image of one pixel
/// per square and enlarged by a whole number of screen pixels: otherwise some
/// squares come out wider than others and the white ones shrink, which cameras
/// can't read.
///
/// Until there is a code, a dim made-up one holds its place: an empty white
/// card lit up the dark screen each time it opened.
class ConnectQr extends StatefulWidget {
  const ConnectQr({super.key, required this.data, this.maxSize = 360});

  /// Null while the link is still being made.
  final String? data;

  /// As large as there is room for, up to this.
  final double maxSize;

  /// White squares around the code; the QR standard asks for four.
  static const _margin = 4;

  /// The side for [modules] squares in [room]: whole screen pixels for each.
  static double sideFor(int modules, double room, double pixelRatio) =>
      math.max(1, (room * pixelRatio / modules + 1e-6).floor()) *
      modules /
      pixelRatio;

  @override
  State<ConnectQr> createState() => _ConnectQrState();
}

class _ConnectQrState extends State<ConnectQr> {
  ui.Image? _image;
  bool _tooLong = false;

  @override
  void initState() {
    super.initState();
    unawaited(_render());
  }

  @override
  void didUpdateWidget(ConnectQr oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.data != widget.data) unawaited(_render());
  }

  @override
  void dispose() {
    _image?.dispose();
    super.dispose();
  }

  /// One pixel per square, the white margin included; null when [data] is too
  /// long for a QR code.
  static (Uint8List, int)? _draw(String data) {
    final code = QrValidator.validate(
      data: data,
      version: QrVersions.auto,
      errorCorrectionLevel: QrErrorCorrectLevel.L,
    ).qrCode;
    if (code == null) return null;
    final squares = QrImage(code);
    final count = code.moduleCount;
    final side = count + 2 * ConnectQr._margin;
    final pixels = Uint32List(side * side)
      ..fillRange(0, side * side, 0xFFFFFFFF);
    for (var y = 0; y < count; y++) {
      for (var x = 0; x < count; x++) {
        if (!squares.isDark(y, x)) continue;
        pixels[(y + ConnectQr._margin) * side + x + ConnectQr._margin] =
            Endian.host == Endian.little ? 0xFF000000 : 0x000000FF;
      }
    }
    return (pixels.buffer.asUint8List(), side);
  }

  /// Not on the UI thread: this runs while the screen slides in. By itself, as
  /// a closure in [_render] would take the whole State along, which can't go.
  static Future<(Uint8List, int)?> _drawAside(String data) =>
      Isolate.run(() => _draw(data));

  Future<void> _render() async {
    final data = widget.data;
    ui.Image? image;
    if (data != null) {
      final drawn = await _drawAside(data);
      if (!mounted || data != widget.data) return;
      if (drawn != null) {
        final done = Completer<ui.Image>();
        ui.decodeImageFromPixels(
          drawn.$1,
          drawn.$2,
          drawn.$2,
          ui.PixelFormat.rgba8888,
          done.complete,
        );
        image = await done.future;
      }
    }
    if (!mounted || data != widget.data) return image?.dispose();
    void show() {
      _image?.dispose();
      _image = image;
      _tooLong = data != null && image == null;
    }

    // Without a link this runs inside initState or didUpdateWidget.
    data == null ? show() : setState(show);
  }

  @override
  Widget build(BuildContext context) {
    if (_tooLong) {
      return ColoredBox(
        color: Colors.white,
        child: QrImageView(data: widget.data ?? '', size: 260),
      );
    }
    return LayoutBuilder(
      builder: (context, box) {
        // Also all of it on screen at once when the phone is on its side.
        final room = [
          box.maxWidth,
          widget.maxSize,
          MediaQuery.sizeOf(context).height * 0.75,
        ].reduce(math.min);
        final ratio = MediaQuery.devicePixelRatioOf(context);
        final image = _image;
        final modules = image?.width ?? _DemoQrPainter.modules;
        final side = image == null
            ? room
            : ConnectQr.sideFor(modules, room, ratio);
        // On whole screen pixels, or its squares blur.
        final inset = ((room - side) / 2 * ratio).floor() / ratio;
        final corner = BorderRadius.circular(
          math.min(AppRadius.xxl, 4 * side / modules),
        );
        final fade = Motion.reducedOf(context)
            ? Duration.zero
            : AppDurations.medium4;
        return Center(
          widthFactor: 1,
          heightFactor: 1,
          // The same size with and without a code, so nothing below it jumps.
          child: SizedBox.square(
            dimension: room,
            child: Stack(
              children: [
                Positioned.fill(
                  child: AnimatedOpacity(
                    opacity: image == null ? 1 : 0,
                    duration: fade,
                    child: const RepaintBoundary(
                      child: CustomPaint(painter: _DemoQrPainter()),
                    ),
                  ),
                ),
                Positioned(
                  left: inset,
                  top: inset,
                  width: side,
                  height: side,
                  child: AnimatedOpacity(
                    opacity: image == null ? 0 : 1,
                    duration: fade,
                    curve: AppCurves.standard,
                    child: Semantics(
                      image: true,
                      label: 'QR code',
                      child: ClipRRect(
                        // Only rounds the margin, never the code.
                        borderRadius: corner,
                        child: RawImage(
                          image: image,
                          width: side,
                          height: side,
                          fit: BoxFit.fill,
                          filterQuality: FilterQuality.none,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Looks like a QR code and says nothing: three eyes and scattered squares.
class _DemoQrPainter extends CustomPainter {
  const _DemoQrPainter();

  static const _count = 33;
  static const modules = _count + 2 * ConnectQr._margin;

  @override
  void paint(Canvas canvas, Size size) {
    final each = size.width / modules;
    final ink = Paint()..color = ConnectColors.outline;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Offset.zero & size,
        Radius.circular(math.min(AppRadius.xxl, 4 * each)),
      ),
      Paint()..color = ConnectColors.track,
    );
    Rect at(num x, num y, num side) => Rect.fromLTWH(
      (x + ConnectQr._margin) * each,
      (y + ConnectQr._margin) * each,
      side * each,
      side * each,
    );
    const far = _count - 7;
    for (final (x, y) in [(0, 0), (far, 0), (0, far)]) {
      canvas
        ..drawRect(
          at(x + 0.5, y + 0.5, 6),
          Paint()
            ..color = ink.color
            ..style = PaintingStyle.stroke
            ..strokeWidth = each,
        )
        ..drawRect(at(x + 2, y + 2, 3), ink);
    }
    final random = math.Random(7); // The same every time.
    final dots = Path();
    for (var y = 0; y < _count; y++) {
      for (var x = 0; x < _count; x++) {
        final eye = (x < 8 && (y < 8 || y > far - 2)) || (x > far - 2 && y < 8);
        if (random.nextBool() && !eye) dots.addRect(at(x, y, 1));
      }
    }
    canvas.drawPath(dots, ink);
  }

  @override
  bool shouldRepaint(_DemoQrPainter old) => false;
}

/// Small caps heading above a card.
class ConnectSectionLabel extends StatelessWidget {
  const ConnectSectionLabel(this.text, {super.key, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.s4,
      0,
      AppSpacing.s4,
      AppSpacing.s10,
    ),
    child: Row(
      children: [
        Expanded(
          child: Text(
            text,
            style: AppFonts.settingsStyle(
              color: Colors.white.withValues(alpha: 0.5),
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        ?trailing,
      ],
    ),
  );
}

/// One way to connect, as offered in the device picker and pair screen.
class ConnectDirectionOption {
  const ConnectDirectionOption({
    required this.direction,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final ConnectDirection direction;
  final IconData icon;
  final String title;
  final String subtitle;
}

List<ConnectDirectionOption> connectDirectionOptions(String deviceName) => [
  ConnectDirectionOption(
    direction: ConnectDirection.toThere,
    icon: LucideIcons.arrowRight,
    title: 'Forward · This → $deviceName',
    subtitle: 'Music plays there only. This device is the remote.',
  ),
  ConnectDirectionOption(
    direction: ConnectDirection.toHere,
    icon: LucideIcons.arrowLeft,
    title: 'Current · $deviceName → This',
    subtitle:
        'Bring what\'s playing there to this device. $deviceName becomes '
        'the remote.',
  ),
  ConnectDirectionOption(
    direction: ConnectDirection.bothWays,
    icon: LucideIcons.arrowLeftRight,
    title: 'Both · Listen together',
    subtitle: 'Same song on both, in sync. Either one can pause, skip or seek.',
  ),
];

/// The 3-mode sync selector: Forward, Both, Current.
class ConnectDirectionButtons extends StatelessWidget {
  const ConnectDirectionButtons({
    super.key,
    required this.current,
    required this.onChoose,
    this.enabled = true,
  });

  final ConnectDirection? current;
  final ValueChanged<ConnectDirection> onChoose;
  final bool enabled;

  static String _tooltip(ConnectDirection mode) => switch (mode) {
    ConnectDirection.toThere => 'Play on the other device (this is the remote)',
    ConnectDirection.toHere => 'Bring playback to this device',
    ConnectDirection.bothWays => 'Listen together in sync on both devices',
  };

  Widget _segment(ConnectDirection mode) {
    final selected = current == mode;
    return Tooltip(
      message: _tooltip(mode),
      child: Semantics(
        button: true,
        selected: selected,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.full),
          onTap: enabled
              ? () {
                  AppHaptics.selection();
                  onChoose(mode);
                }
              : null,
          child: SizedBox(
            height: 38,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 9.5),
              child: Center(
                widthFactor: 1,
                child: Text(
                  connectModeLabel(mode),
                  maxLines: 1,
                  style: connectText(
                    color: selected ? Colors.white : ConnectColors.secondary,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// As wide as its labels; smaller when a language needs more than there is.
  @override
  Widget build(BuildContext context) => Opacity(
    opacity: enabled ? 1 : 0.38,
    child: FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: Material(
        color: ConnectColors.track,
        borderRadius: BorderRadius.circular(AppRadius.full),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsetsDirectional.only(
            start: AppSpacing.s12,
            end: AppSpacing.s6,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SvgPicture.asset(AppIcons.connectPeople, width: 24, height: 24),
              const SizedBox(width: 1),
              for (final mode in const [
                ConnectDirection.toThere,
                ConnectDirection.bothWays,
                ConnectDirection.toHere,
              ])
                _segment(mode),
            ],
          ),
        ),
      ),
    ),
  );
}

class ConnectDirectionTile extends StatelessWidget {
  const ConnectDirectionTile({
    super.key,
    required this.option,
    required this.onTap,
    this.selected = false,
  });

  final ConnectDirectionOption option;
  final VoidCallback? onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) => ListTile(
    onTap: onTap == null
        ? null
        : () {
            AppHaptics.selection();
            onTap!();
          },
    enabled: onTap != null,
    leading: ConnectDeviceBadge(icon: option.icon, active: selected, size: 36),
    title: Text(option.title, maxLines: 1, overflow: TextOverflow.ellipsis),
    subtitle: Text(option.subtitle),
    trailing: selected
        ? const Icon(LucideIcons.check, size: 18, color: Colors.white)
        : null,
  );
}

/// What to show for [error], without Dart's "Bad state: " in front.
String connectErrorText(Object error) =>
    error is StateError ? error.message : '$error';
