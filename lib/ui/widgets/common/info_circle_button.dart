import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// The italic "i" from assets/icons/app, tinted.
Widget infoGlyph({double height = 13, Color color = Colors.white}) =>
    SvgPicture.asset(
      'assets/icons/app/info.svg',
      height: height,
      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
    );

/// The round "i" button (Figma Frame 68017): 37 across, 5% white, with the
/// italic i 13 tall.
class InfoCircleButton extends StatelessWidget {
  const InfoCircleButton({super.key, required this.onTap, this.tooltip});

  final VoidCallback onTap;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final Widget button = SizedBox.square(
      dimension: 37,
      child: Material(
        color: Colors.white.withValues(alpha: 0.05),
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Center(child: infoGlyph()),
        ),
      ),
    );
    return tooltip == null ? button : Tooltip(message: tooltip!, child: button);
  }
}
