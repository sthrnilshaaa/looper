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

/// Whether the Connect pane shows the chat instead of the devices.
final desktopConnectChatProvider = NotifierProvider<DesktopConnectChat, bool>(
  DesktopConnectChat.new,
);

class DesktopConnectChat extends Notifier<bool> {
  @override
  bool build() => false;

  void show(bool chat) => state = chat;
}

/// Width of the Connect pane, as last dragged.
final desktopConnectWidthProvider =
    NotifierProvider<DesktopConnectWidth, double>(DesktopConnectWidth.new);

class DesktopConnectWidth extends Notifier<double> {
  @override
  double build() => 360;

  void set(double width) => state = width;
}
