import 'package:flutter/widgets.dart';
import 'package:looper_player/ui/desktop/shell/desktop_panel.dart';

/// Tells the player layouts (shared with Android) that they are drawn in a
/// pane of the desktop window.
class DesktopPlayerScope extends InheritedWidget {
  const DesktopPlayerScope({
    super.key,
    required this.usesShellBackdrop,
    required super.child,
  });

  /// The window already shows this song's blurred artwork behind the pane, so
  /// the player draws no background. Its own takes a moment to render and
  /// opened on black.
  final bool usesShellBackdrop;

  static bool shellBackdropOf(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<DesktopPlayerScope>()
          ?.usesShellBackdrop ??
      false;

  /// Cover corners: the panes' radius on desktop, else [fallback].
  static double coverRadiusOf(BuildContext context, double fallback) =>
      context.dependOnInheritedWidgetOfExactType<DesktopPlayerScope>() == null
      ? fallback
      : kDesktopPanelRadius;

  @override
  bool updateShouldNotify(DesktopPlayerScope old) =>
      old.usesShellBackdrop != usesShellBackdrop;
}
