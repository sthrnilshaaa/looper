import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:looper_player/core/motion/pause_when_offscreen.dart';
import 'package:looper_player/core/theme/app_fonts.dart';
import 'package:looper_player/core/theme/app_tokens.dart';
import 'package:looper_player/core/utils/l10n.dart';
import 'package:looper_player/core/utils/motion.dart';
import 'package:looper_player/l10n/app_localizations.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'connect_ui.dart';

/// The top of Looper Connect: how it works, told in four short scenes. Devices
/// sit on a spider web around the Looper mark, and what travels between them
/// travels along its threads. [heading] goes between the picture and the text.
///
/// [compact] is for someone who already has devices: a shorter picture without
/// step bars or story text, so their devices stay on the first screen.
class ConnectHero extends StatefulWidget {
  const ConnectHero({super.key, this.heading, this.compact = false});

  final Widget? heading;
  final bool compact;

  @override
  State<ConnectHero> createState() => _ConnectHeroState();
}

const _scenes = 4;
const _sceneSeconds = 5;
const _loopSeconds = _scenes * _sceneSeconds;

/// With motion off or paused, a scene shows this far in, where it reads.
const _stillSecond = 3;

class _ConnectHeroState extends State<ConnectHero>
    with SingleTickerProviderStateMixin {
  late final _time = AnimationController(
    vsync: this,
    duration: const Duration(seconds: _loopSeconds),
  )..addListener(_followScene);
  final _scene = ValueNotifier(0);
  bool _paused = false;
  bool _reduced = false;

  void _followScene() =>
      _scene.value = (_time.value * _scenes).floor() % _scenes;

  void _sync() {
    if (_paused || _reduced) {
      _time.stop();
    } else if (!_time.isAnimating) {
      _time.repeat();
    }
  }

  void _show(int scene) {
    final at = scene * _sceneSeconds + (_paused || _reduced ? _stillSecond : 0);
    _time.stop();
    _time.value = at / _loopSeconds;
    _sync();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduced = Motion.reducedOf(context);
    if (reduced && !_reduced) _time.value = _stillSecond / _loopSeconds;
    _reduced = reduced;
    _sync();
  }

  @override
  void dispose() {
    _time.dispose();
    _scene.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final copy = [
      (l10n.connectStoryPairTitle, l10n.connectStoryPairText),
      (l10n.connectStoryTogetherTitle, l10n.connectStoryTogetherText),
      (l10n.connectStoryRemoteTitle, l10n.connectStoryRemoteText),
      (l10n.connectStoryShareTitle, l10n.connectStoryShareText),
    ];
    return PauseWhenOffscreen(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            children: [
              ExcludeSemantics(
                child: AspectRatio(
                  aspectRatio: widget.compact
                      ? _WebPainter.compactBox.aspectRatio
                      : _WebPainter.box.aspectRatio,
                  child: CustomPaint(
                    painter: _WebPainter(
                      _time,
                      l10n,
                      AppFonts.activeFontFamily,
                      Directionality.of(context),
                      widget.compact,
                    ),
                  ),
                ),
              ),
              if (!_reduced)
                Positioned(
                  top: AppSpacing.s4,
                  left: AppSpacing.s4,
                  child: IconButton(
                    tooltip: _paused ? l10n.play : l10n.pause,
                    iconSize: 16,
                    color: AppColors.grey88,
                    icon: Icon(_paused ? LucideIcons.play : LucideIcons.pause),
                    onPressed: () => setState(() {
                      _paused = !_paused;
                      _sync();
                    }),
                  ),
                ),
            ],
          ),
          if (widget.heading != null) ...[
            const SizedBox(height: AppSpacing.s20),
            widget.heading!,
          ],
          if (!widget.compact) ...[
            const SizedBox(height: AppSpacing.s8),
            Row(
              children: [
                for (var i = 0; i < _scenes; i++)
                  Expanded(
                    child: Semantics(
                      button: true,
                      label: copy[i].$1,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _show(i),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.s3,
                            vertical: AppSpacing.s10,
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                            child: AnimatedBuilder(
                              animation: _time,
                              builder: (_, _) => LinearProgressIndicator(
                                minHeight: 4,
                                value: (_time.value * _scenes - i).clamp(0, 1),
                                color: Colors.white,
                                backgroundColor: AppColors.grey26,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
              // Stacked, so the tallest text sets the height and nothing below
              // jumps from scene to scene.
              child: ValueListenableBuilder(
                valueListenable: _scene,
                builder: (_, scene, _) => Stack(
                  alignment: Alignment.topCenter,
                  children: [
                    for (final (i, (title, text)) in copy.indexed)
                      AnimatedOpacity(
                        opacity: i == scene ? 1 : 0,
                        duration: AppDurations.medium2,
                        child: Column(
                          children: [
                            Text(
                              title,
                              textAlign: TextAlign.center,
                              style: connectText(size: 18, weight: 600),
                            ),
                            const SizedBox(height: AppSpacing.s6),
                            Text(
                              text,
                              textAlign: TextAlign.center,
                              style: connectText(
                                size: 14,
                                color: AppColors.grey88,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

enum _Device { you, friend, tablet, pc }

/// Something travelling from one device through the middle to another.
typedef _Chip = (
  _Device from,
  _Device to,
  IconData icon,
  double start,
  double length,
);

const _chips = <List<_Chip>>[
  [
    (_Device.you, _Device.pc, LucideIcons.qrCode, .3, 1.2),
    (_Device.you, _Device.friend, LucideIcons.qrCode, 1.2, 1.2),
    (_Device.you, _Device.tablet, LucideIcons.qrCode, 2.1, 1.2),
    (_Device.pc, _Device.you, LucideIcons.check, 1.6, 1.1),
    (_Device.friend, _Device.you, LucideIcons.check, 2.5, 1.1),
    (_Device.tablet, _Device.you, LucideIcons.check, 3.4, 1.1),
  ],
  [
    (_Device.you, _Device.friend, LucideIcons.play, .3, 1.1),
    (_Device.you, _Device.tablet, LucideIcons.play, .3, 1.1),
    (_Device.you, _Device.pc, LucideIcons.play, .3, 1.1),
    (_Device.you, _Device.friend, LucideIcons.music, 2.2, 1.4),
    (_Device.you, _Device.tablet, LucideIcons.music, 2.2, 1.4),
    (_Device.you, _Device.pc, LucideIcons.music, 2.2, 1.4),
  ],
  [
    (_Device.you, _Device.pc, LucideIcons.play, .2, .9),
    (_Device.you, _Device.pc, LucideIcons.pause, 1.7, .9),
    (_Device.you, _Device.pc, LucideIcons.skipForward, 3.1, .9),
  ],
  [
    (_Device.friend, _Device.you, LucideIcons.messageCircle, .2, 1.2),
    (_Device.you, _Device.friend, LucideIcons.messageCircle, 1.2, 1.2),
    (_Device.friend, _Device.you, LucideIcons.heart, 2.2, 1.2),
    (_Device.you, _Device.friend, LucideIcons.music, 3.2, 1.2),
  ],
];

class _WebPainter extends CustomPainter {
  _WebPainter(this.time, this.l10n, this.font, this.direction, this.compact)
    : super(repaint: time);

  final Animation<double> time;
  final AppLocalizations l10n;
  final String font;
  final TextDirection direction;
  final bool compact;

  /// The drawing's own size; it scales to the frame's width.
  static const box = Size(360, 372);
  static const compactBox = Size(360, 224);

  static const _middle = Offset(180, 170);
  Offset get _hub => compact ? const Offset(180, 112) : _middle;
  Map<_Device, Offset> get _at => compact ? _short : _tall;
  static const _tall = {
    _Device.you: Offset(180, 58),
    _Device.friend: Offset(294, 170),
    _Device.tablet: Offset(180, 272),
    _Device.pc: Offset(66, 170),
  };
  static const _short = {
    _Device.you: Offset(180, 34),
    _Device.friend: Offset(294, 112),
    _Device.tablet: Offset(180, 190),
    _Device.pc: Offset(66, 112),
  };
  static const _symbol = {
    _Device.you: LucideIcons.smartphone,
    _Device.friend: LucideIcons.smartphone,
    _Device.tablet: LucideIcons.tablet,
    _Device.pc: LucideIcons.monitor,
  };

  /// Far enough out that the top of the web reaches the screen's corners; the
  /// drawing is not clipped to its own box.
  static const _threads = [
    46.0, 70.0, 94.0, 118.0, 144.0, 170.0, //
    198.0, 228.0, 260.0, 294.0, 330.0,
  ];
  static const _reach = 460.0;

  static Offset _polar(Offset center, double radius, double angle) =>
      center + Offset(math.cos(angle), math.sin(angle)) * radius;

  static Path _hexagon(Offset center, double radius) => Path()
    ..addPolygon([
      for (var i = 0; i < 6; i++)
        _polar(center, radius * 1.08, i * math.pi / 3 - math.pi / 2),
    ], true);

  /// Each thread sags towards the middle, as in a real web.
  static final _web = [
    for (final radius in _threads)
      () {
        const step = math.pi / 8;
        final path = Path()..moveTo(_middle.dx + radius, _middle.dy);
        for (var i = 0; i < 16; i++) {
          final sag = _polar(_middle, radius * .87, (i + .5) * step);
          final end = _polar(_middle, radius, (i + 1) * step);
          path.quadraticBezierTo(sag.dx, sag.dy, end.dx, end.dy);
        }
        return path;
      }(),
  ];

  /// The two halves of the Looper mark (assets/avatars/looper_mark.svg),
  /// around its middle.
  static final _mark = () {
    final left = Path()
      ..moveTo(33, 81)
      ..cubicTo(33, 77.8, 33, 76.2, 33.9, 75.5)
      ..cubicTo(34.2, 75.3, 34.4, 75.2, 34.7, 75.1)
      ..cubicTo(35.9, 74.8, 37.2, 75.7, 40, 77.5)
      ..cubicTo(42.1, 78.9, 43.1, 79.7, 43.3, 80.6)
      ..cubicTo(43.35, 80.9, 43.35, 81.1, 43.3, 81.4)
      ..cubicTo(43.1, 82.3, 42.1, 83.1, 40, 84.5)
      ..cubicTo(37.2, 86.3, 35.9, 87.2, 34.7, 86.9)
      ..cubicTo(34.4, 86.8, 34.2, 86.7, 33.9, 86.5)
      ..cubicTo(33, 85.8, 33, 84.2, 33, 81)
      ..close();
    final right = Path()
      ..moveTo(43.8, 75)
      ..cubicTo(44.8, 74.9, 46.1, 75.9, 48.6, 78)
      ..cubicTo(50, 79.1, 50.8, 79.7, 50.9, 80.5)
      ..cubicTo(51, 80.8, 51, 81.2, 50.9, 81.5)
      ..cubicTo(50.8, 82.3, 50, 82.9, 48.6, 84)
      ..cubicTo(46.1, 86.1, 44.8, 87.1, 43.8, 87)
      ..cubicTo(43.3, 86.9, 42.8, 86.7, 42.4, 86.4)
      ..cubicTo(42, 86, 41.8, 85.2, 41.7, 84)
      ..cubicTo(43.4, 82.7, 44.2, 82, 44.2, 81)
      ..cubicTo(44.2, 80, 43.4, 79.3, 41.7, 78)
      ..cubicTo(41.8, 76.8, 42, 76, 42.4, 75.6)
      ..cubicTo(42.8, 75.3, 43.3, 75.1, 43.8, 75)
      ..close();
    return (left..addPath(right, Offset.zero)).shift(const Offset(-42, -81));
  }();

  @override
  void paint(Canvas canvas, Size size) {
    final view = Offset.zero & (compact ? compactBox : box);
    canvas.scale(size.width / view.width);
    final clock = time.value * _loopSeconds;
    final scene = (clock ~/ _sceneSeconds) % _scenes;
    final t = clock % _sceneSeconds;
    final chips = _chips[scene];

    /// A sine that comes round [turns] times a loop, so the loop has no seam.
    double turning(int turns) => clock / _loopSeconds * turns * 2 * math.pi;

    Paint stroke(Color color, [double width = 1]) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    Paint fill(Color color) => Paint()..color = color;

    // The web, with a glow running outwards over its threads. It fades out
    // above and below the middle, so the title and text stay clear.
    final from = _hub.dy - 230;
    final to = view.bottom;
    double at(double y) => (y - from) / (to - from);
    Paint faded(Color color, double shiftY) {
      final clear = color.withValues(alpha: 0);
      // Opaque paint: its alpha would dim the gradient a second time.
      return stroke(Colors.white)
        ..shader = ui.Gradient.linear(
          Offset(0, from - shiftY),
          Offset(0, to - shiftY),
          [clear, color, color, clear],
          [0, at(_hub.dy - 70), at(_hub.dy + 30), 1],
        );
    }

    for (var i = 0; i < 16; i++) {
      canvas.drawLine(
        _hub,
        _polar(_hub, _reach, i * math.pi / 8),
        faded(i.isOdd ? const Color(0xFF3C3C3C) : const Color(0xFF484848), 0),
      );
    }
    final shift = _hub - _middle;
    canvas
      ..save()
      ..translate(shift.dx, shift.dy);
    for (final (i, thread) in _web.indexed) {
      final wave = math.cos(turning(10) - i / _threads.length * 2 * math.pi);
      final glow = math.pow(math.max(0, wave), 6);
      canvas.drawPath(
        thread,
        faded(
          Colors.white.withValues(alpha: (.15 + glow * .25) * (1 - i * .035)),
          shift.dy,
        ),
      );
    }
    canvas.restore();

    for (final device in _Device.values) {
      final on = _linked(device, scene, t);
      final busy = chips.any(
        (c) =>
            (c.$1 == device || c.$2 == device) && t > c.$4 && t < c.$4 + c.$5,
      );
      _spoke(
        canvas,
        _at[device]!,
        stroke(
          busy
              ? Colors.white
              : on
              ? const Color(0xFF6A6A6A)
              : AppColors.grey26,
          1.5,
        ),
        dash: !on ? const (3.0, 5.0) : null,
        shift: clock * 15.84,
      );
    }

    canvas
      ..drawPath(_hexagon(_hub, 32), fill(AppColors.grey16))
      ..drawPath(_hexagon(_hub, 32), stroke(const Color(0xFF6A6A6A), 1.5))
      ..save()
      ..translate(_hub.dx, _hub.dy)
      ..scale(1.9 + .07 * math.sin(turning(12)))
      ..drawPath(_mark, fill(Colors.white))
      ..restore();

    for (final device in _Device.values) {
      final center = _at[device]!;
      final on = _linked(device, scene, t);
      final playing = _playing(device, scene, t);
      var glow = 0.0;
      for (final c in chips) {
        final since = t - (c.$4 + c.$5);
        if (c.$2 == device && since > 0 && since < .8) {
          glow = math.max(glow, 1 - since / .8);
        }
      }
      if (glow > 0) {
        canvas.drawPath(
          _hexagon(center, 33),
          fill(Colors.white.withValues(alpha: glow * .45))
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
        );
      }
      final shade = on ? 1.0 : .35;
      Color dim(Color color) => Color.lerp(AppColors.grey10, color, shade)!;
      canvas
        ..drawPath(_hexagon(center, 27), fill(const Color(0xFF181819)))
        ..drawPath(
          _hexagon(center, 27),
          stroke(
            dim(glow > .1 || playing ? Colors.white : const Color(0xFF3A3A3A)),
            1.5,
          ),
        )
        ..drawPath(_hexagon(center, 22), stroke(dim(const Color(0xFF2E2E2E))));
      if (playing) {
        for (var i = 0; i < 4; i++) {
          final height = 6 + 15 * math.sin(turning(20) * 2 + i * 1.7).abs();
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(
                center.dx - 11 + i * 6.4,
                center.dy + 10 - height,
                3.6,
                height,
              ),
              const Radius.circular(1.8),
            ),
            fill(Colors.white),
          );
        }
      } else {
        _icon(canvas, _symbol[device]!, center, 24, dim(AppColors.grey88));
      }
      if (on) {
        final dot = center + const Offset(20, -20);
        canvas
          ..drawCircle(dot, 6, fill(AppColors.grey10))
          ..drawCircle(dot, 4, fill(AppColors.green));
      }
      // The short picture has no room under the top and bottom devices.
      final beside =
          compact && (device == _Device.you || device == _Device.tablet);
      final under = beside
          ? center + const Offset(36, -14)
          : center + const Offset(0, 33);
      _label(
        canvas,
        _name(device),
        under,
        12,
        dim(const Color(0xFFEEEEEE)),
        weight: FontWeight.w500,
        beside: beside,
      );
      _label(
        canvas,
        _status(device, scene, t),
        under + const Offset(0, 15),
        10.5,
        dim(AppColors.grey88),
        beside: beside,
      );
    }

    if (!compact) _caption(canvas, scene, t);
    _travel(canvas, chips, t);
  }

  /// The shared clock of the song, and what the scene is about.
  void _caption(Canvas canvas, int scene, double t) {
    Paint fill(Color color) => Paint()..color = color;
    final songFrom = scene == 1 ? 1.4 : 0.0;
    final song = (scene == 1 || scene > 2) && t > songFrom;
    if (song) {
      RRect bar(double width) => RRect.fromRectAndRadius(
        Rect.fromLTWH(120, 346, width, 3),
        const Radius.circular(1.5),
      );
      canvas
        ..drawRRect(bar(120), fill(const Color(0xFF2A2A2A)))
        ..drawRRect(
          bar(8 + 112 * (t - songFrom) / _sceneSeconds),
          fill(Colors.white),
        );
    }
    final net = switch (scene) {
      0 => l10n.connectStoryNetPair,
      1 => l10n.connectStoryNetTogether,
      _ => '',
    };
    _label(
      canvas,
      net,
      Offset(_hub.dx, song ? 354 : 346),
      10.5,
      AppColors.grey88,
      width: 300,
    );
  }

  /// What is travelling, each with a short trail behind it.
  void _travel(Canvas canvas, List<_Chip> chips, double t) {
    Paint fill(Color color) => Paint()..color = color;
    for (final (from, to, icon, start, length) in chips) {
      for (var trail = 3; trail >= 0; trail--) {
        final p = (t - start) / length - trail * .045;
        if (p <= 0 || p >= 1) continue;
        final q = Curves.easeInOutCubic.transform(p) * 2;
        final at = q < 1
            ? Offset.lerp(_at[from], _hub, q)!
            : Offset.lerp(_hub, _at[to], q - 1)!;
        final alpha = (math.min(p, 1 - p) * 8).clamp(0.0, 1.0);
        if (trail > 0) {
          canvas.drawCircle(
            at,
            7 - trail * 1.5,
            fill(Colors.white.withValues(alpha: (.28 - trail * .06) * alpha)),
          );
          continue;
        }
        canvas.drawCircle(at, 13, fill(Colors.white.withValues(alpha: alpha)));
        _icon(canvas, icon, at, 15, AppColors.grey0D.withValues(alpha: alpha));
      }
    }
  }

  static bool _linked(_Device device, int scene, double t) => switch (scene) {
    0 => switch (device) {
      _Device.you => true,
      _Device.pc => t > 1.5,
      _Device.friend => t > 2.4,
      _Device.tablet => t > 3.3,
    },
    1 => true,
    2 => device == _Device.you || device == _Device.pc,
    _ => device == _Device.you || device == _Device.friend,
  };

  static bool _playing(_Device device, int scene, double t) => switch (scene) {
    1 => t > (device == _Device.you ? .3 : 1.4),
    2 => device == _Device.pc && t > 1.1 && !(t > 2.6 && t < 4),
    3 => device == _Device.you || device == _Device.friend,
    _ => false,
  };

  String _name(_Device device) => switch (device) {
    _Device.you => l10n.connectStoryNodeYou,
    _Device.friend => l10n.connectStoryNodeFriend,
    _Device.tablet => l10n.connectStoryNodeTablet,
    _Device.pc => l10n.connectStoryNodePc,
  };

  String _status(_Device device, int scene, double t) {
    final on = _linked(device, scene, t);
    return switch (scene) {
      0 => on ? l10n.connectStoryLinked : l10n.connectStoryWaiting,
      1 => l10n.connectStoryInSync,
      2 => switch (device) {
        _Device.you => l10n.connectStoryRemote,
        _Device.pc when t > 2.6 && t < 4 => l10n.connectStoryPaused,
        _Device.pc when t > 1.1 => l10n.connectStoryPlaying,
        _Device.pc => l10n.connectStoryReady,
        _ => '',
      },
      _ => on ? l10n.connectStoryListening : '',
    };
  }

  /// The thread from the middle to [end], dashed and drifting if [dash].
  void _spoke(
    Canvas canvas,
    Offset end,
    Paint paint, {
    (double, double)? dash,
    double shift = 0,
  }) {
    if (dash == null) {
      canvas.drawLine(_hub, end, paint);
      return;
    }
    final (on, off) = dash;
    final whole = (end - _hub).distance;
    final step = (end - _hub) / whole;
    for (var at = shift % (on + off) - (on + off); at < whole; at += on + off) {
      final from = math.max(0.0, at);
      final to = math.min(whole, at + on);
      if (to > from) {
        canvas.drawLine(_hub + step * from, _hub + step * to, paint);
      }
    }
  }

  void _icon(
    Canvas canvas,
    IconData icon,
    Offset center,
    double size,
    Color color,
  ) => _text(
    canvas,
    String.fromCharCode(icon.codePoint),
    TextStyle(
      fontSize: size,
      height: 1,
      color: color,
      fontFamily: icon.fontFamily,
      package: icon.fontPackage,
    ),
    center,
  );

  /// Text centred under [top], or starting there if [beside], over a dark edge
  /// so the web passes behind it.
  void _label(
    Canvas canvas,
    String text,
    Offset top,
    double size,
    Color color, {
    FontWeight weight = FontWeight.w400,
    double width = 120,
    bool beside = false,
  }) {
    if (text.isEmpty) return;
    final base = TextStyle(
      fontFamily: font,
      fontFamilyFallback: AppFonts.scriptFallbackFor(font),
      fontSize: size,
      fontWeight: weight,
    );
    final center = top + Offset(0, size * .65);
    _text(
      canvas,
      text,
      base.copyWith(
        foreground: Paint()
          ..color = AppColors.grey10
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5
          ..strokeJoin = StrokeJoin.round,
      ),
      center,
      width,
      beside,
    );
    _text(canvas, text, base.copyWith(color: color), center, width, beside);
  }

  void _text(
    Canvas canvas,
    String text,
    TextStyle style,
    Offset center, [
    double width = double.infinity,
    bool startsThere = false,
  ]) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: direction,
      maxLines: 1,
      ellipsis: '…',
    )..layout(maxWidth: width);
    final middle = painter.size.center(Offset.zero);
    painter.paint(
      canvas,
      center - (startsThere ? Offset(0, middle.dy) : middle),
    );
    painter.dispose();
  }

  @override
  bool shouldRepaint(_WebPainter oldDelegate) =>
      oldDelegate.l10n.localeName != l10n.localeName ||
      oldDelegate.font != font ||
      oldDelegate.direction != direction ||
      oldDelegate.compact != compact ||
      oldDelegate.time != time;
}
