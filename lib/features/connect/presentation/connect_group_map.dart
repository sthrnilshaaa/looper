import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:looper_player/core/utils/l10n.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../connect_group.dart';
import '../connect_runtime.dart';
import 'connect_ui.dart';

/// The name to show for someone in the group, also when this phone never
/// paired with them.
String connectMemberName(ConnectGroup group, String id) {
  final target = ConnectRuntime.instance.availableTargets
      .where((t) => t.device.deviceId == id)
      .firstOrNull;
  final known = group.member(id)?.name ?? '';
  return connectUserName(
    id,
    known.isNotEmpty ? known : target?.device.deviceName ?? 'Looper',
  );
}

/// Who is linked to whom: this phone on one side, then everyone by how many
/// links away they are. A solid line is the local network, a dashed one the
/// internet.
class ConnectGroupMap extends StatelessWidget {
  const ConnectGroupMap({super.key, required this.group});

  final ConnectGroup group;

  static const _face = ConnectFace.size;
  static const _cell = Size(80, 60);
  static const _badge = 20.0;

  /// Where each face's centre goes. A column per distance, spread over
  /// [width]; the columns get closer when there are many.
  static ({Map<String, Offset> at, Size size}) layout(
    List<ConnectGroupMember> members,
    double width,
  ) {
    final columns = <int, List<String>>{};
    for (final m in members) {
      columns.putIfAbsent(m.steps, () => []).add(m.id);
    }
    final rows = columns.values.fold(1, (n, c) => math.max(n, c.length));
    final size = Size(
      math.max(width, _cell.width * columns.length),
      _cell.height * rows,
    );
    final step = size.width / math.max(1, columns.length);
    return (
      at: {
        for (final MapEntry(key: column, value: ids) in columns.entries)
          for (final (row, id) in ids.indexed)
            id: Offset(
              step * (column + 0.5),
              (size.height - _cell.height * ids.length) / 2 +
                  _cell.height * row +
                  _face / 2,
            ),
      },
      size: size,
    );
  }

  /// Two in the same column: the line bends around the names between them.
  static Offset _bend(Offset a, Offset b) => (a.dx - b.dx).abs() < 1
      ? Offset(a.dx + 100, (a.dy + b.dy) / 2)
      : Offset.lerp(a, b, 0.5)!;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final (:at, :size) = layout(group.members, box.maxWidth);
      Offset middle(ConnectGroupLink link) {
        final a = at[link.a]!, b = at[link.b]!, c = _bend(a, b);
        return a * 0.25 + c * 0.5 + b * 0.25;
      }

      return FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox.fromSize(
          size: size,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _LinksPainter([
                    for (final link in group.links)
                      (at[link.a]!, at[link.b]!, link.internet),
                  ]),
                ),
              ),
              for (final link in group.links)
                Positioned.fromRect(
                  rect: Rect.fromCircle(
                    center: middle(link),
                    radius: _badge / 2,
                  ),
                  child: Semantics(
                    label:
                        '${_name(context, link.a)} – ${_name(context, link.b)}: '
                        '${link.internet ? context.l10n.connectViaInternet : context.l10n.connectViaLocal}',
                    child: ColoredBox(
                      color: ConnectColors.card,
                      child: Icon(
                        link.internet ? LucideIcons.globe : LucideIcons.wifi,
                        size: 12,
                        color: ConnectColors.secondary,
                      ),
                    ),
                  ),
                ),
              for (final m in group.members)
                Positioned(
                  left: at[m.id]!.dx - _cell.width / 2,
                  top: at[m.id]!.dy - _face / 2,
                  width: _cell.width,
                  child: Column(
                    children: [
                      ConnectFace(
                        deviceId: m.steps == 0 ? null : m.id,
                        fallbackIcon: connectPlatformIcon(m.platform),
                      ),
                      const SizedBox(height: 2),
                      ColoredBox(
                        color: ConnectColors.card,
                        child: Text(
                          _name(context, m.id),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: connectText(
                            size: 12,
                            height: 16 / 12,
                            color: m.steps == 0
                                ? Colors.white
                                : ConnectColors.secondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );

  String _name(BuildContext context, String id) => id == group.localId
      ? context.l10n.connectThisDevice
      : connectMemberName(group, id);
}

class _LinksPainter extends CustomPainter {
  const _LinksPainter(this.links);

  final List<(Offset, Offset, bool)> links;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = ConnectColors.ring
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1.5;
    for (final (a, b, internet) in links) {
      final bend = ConnectGroupMap._bend(a, b);
      final path = Path()
        ..moveTo(a.dx, a.dy)
        ..quadraticBezierTo(bend.dx, bend.dy, b.dx, b.dy);
      if (!internet) {
        canvas.drawPath(path, paint);
        continue;
      }
      for (final metric in path.computeMetrics()) {
        for (var at = 0.0; at < metric.length; at += 8) {
          canvas.drawPath(metric.extractPath(at, at + 4), paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_LinksPainter old) =>
      old.links.length != links.length ||
      Iterable<int>.generate(links.length).any((i) => old.links[i] != links[i]);
}
