import 'dart:io';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:window_manager/window_manager.dart';

class CustomTitleBar extends StatelessWidget {
  final bool showMenu;
  final List<Widget> nowPlayingControls;
  const CustomTitleBar({
    super.key,
    this.showMenu = false,
    this.nowPlayingControls = const [],
  });

  @override
  Widget build(BuildContext context) {
    if (Platform.isAndroid || Platform.isIOS) {
      return const SizedBox.shrink();
    }
    if (Platform.isMacOS) {
      // macOS draws its own close, minimize and zoom buttons at the top left.
      return DragToMoveArea(
        child: SizedBox.expand(
          child: Padding(
            padding: const EdgeInsets.only(left: 76),
            child: _controls(context),
          ),
        ),
      );
    }
    return WindowCaption(
      brightness: Brightness.dark,
      backgroundColor: Colors.transparent,
      title: _controls(context),
    );
  }

  Widget _controls(BuildContext context) => Row(
    children: [
      ...nowPlayingControls,
      if (showMenu)
        IconButton(
          icon: const Icon(LucideIcons.menu, color: Colors.white),
          onPressed: () => Scaffold.of(context).openDrawer(),
        ),
    ],
  );
}
