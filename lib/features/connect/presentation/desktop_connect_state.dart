import 'package:flutter_riverpod/flutter_riverpod.dart';

final desktopConnectOpenProvider = NotifierProvider<DesktopConnectOpen, bool>(
  DesktopConnectOpen.new,
);

class DesktopConnectOpen extends Notifier<bool> {
  @override
  bool build() => false;

  void open() => state = true;
  void close() => state = false;
}

/// Width of the Connect pane, as last dragged.
final desktopConnectWidthProvider =
    NotifierProvider<DesktopConnectWidth, double>(DesktopConnectWidth.new);

class DesktopConnectWidth extends Notifier<double> {
  @override
  double build() => 360;

  void set(double width) => state = width;
}
