import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:looper_player/core/providers/navigation_provider.dart';
import 'package:looper_player/core/services/haptics/app_haptics.dart';
import 'package:looper_player/core/theme/app_icons.dart';
import 'package:looper_player/core/theme/app_tokens.dart';
import 'package:looper_player/core/utils/l10n.dart';
import 'package:looper_player/core/utils/motion.dart';
import 'package:looper_player/core/utils/ui_utils.dart';
import 'package:looper_player/features/playback/data/device_audio_info.dart';
import 'package:looper_player/features/playback/presentation/providers/playback/playback_notifier.dart';
import 'package:looper_player/features/settings/presentation/screens/settings_category_screen.dart'
    show showSettingsCategorySheet;
import 'package:looper_player/features/settings/presentation/widgets/settings_widgets.dart';
import 'package:looper_player/ui/widgets/sheets/app_bottom_sheet.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../connect_discovery_service.dart';
import '../connect_profile.dart';
import '../connect_runtime.dart';
import 'connect_chat_sheet.dart';
import 'connect_pill.dart';
import 'connect_playing_meter.dart';
import 'connect_sheets.dart';
import 'connect_ui.dart';
import 'package:looper_player/ui/widgets/sheets/sheet_backdrop.dart';
import 'desktop_connect_state.dart';

/// Rebuilds [builder] when a Connect session starts, ends or changes device.
/// `label` names the Connect button for screen readers and tooltips.
class ConnectStatusBuilder extends StatelessWidget {
  const ConnectStatusBuilder({super.key, required this.builder});

  final Widget Function(BuildContext context, bool active, String label)
  builder;

  @override
  Widget build(BuildContext context) {
    final runtime = ConnectRuntime.instance;
    return ListenableBuilder(
      listenable: Listenable.merge([runtime, runtime.room]),
      builder: (context, _) => builder(
        context,
        runtime.hasLiveSession,
        'Looper Connect · '
        '${runtime.isControllingRemote ? runtime.activeDeviceName : 'Devices'}'
        '${_hasConnectNews ? ' · ${context.l10n.connectNews}' : ''}',
      ),
    );
  }
}

/// An unread message, or an invite waiting for an answer.
bool get _hasConnectNews {
  final runtime = ConnectRuntime.instance;
  return runtime.room.hasNews || runtime.requests.incoming != null;
}

/// A green dot on the player's Connect icon while something there is new.
/// Opening the chat clears it.
class ConnectNewsDot extends StatelessWidget {
  const ConnectNewsDot({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([
      ConnectRuntime.instance,
      ConnectRuntime.instance.room,
    ]),
    builder: (context, child) => Badge(
      isLabelVisible: _hasConnectNews,
      backgroundColor: ConnectColors.online,
      smallSize: 7,
      child: child,
    ),
    child: child,
  );
}

class ConnectDevicePickerButton extends StatelessWidget {
  const ConnectDevicePickerButton({
    super.key,
    this.iconOnly = false,
    this.color,
    this.inactiveColor,
    this.iconSize,
  });

  final bool iconOnly;
  final Color? color;
  final Color? inactiveColor;
  final double? iconSize;

  @override
  Widget build(BuildContext context) {
    final runtime = ConnectRuntime.instance;
    return ListenableBuilder(
      listenable: runtime,
      builder: (context, _) {
        final remote = runtime.isControllingRemote;
        final active = runtime.hasLiveSession;
        final label = remote ? runtime.activeDeviceName : 'Devices';
        final iconColor = active
            ? (color ?? Theme.of(context).colorScheme.primary)
            : (inactiveColor ?? color);
        final icon = ConnectNewsDot(
          child: Icon(LucideIcons.radio, size: iconSize, color: iconColor),
        );
        if (iconOnly) {
          return IconButton(
            tooltip: 'Looper Connect · $label',
            onPressed: () => showConnectDevicePicker(context),
            icon: icon,
          );
        }
        return OutlinedButton.icon(
          onPressed: () => showConnectDevicePicker(context),
          icon: icon,
          label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
        );
      },
    );
  }
}

Future<void> showConnectDevicePicker(BuildContext context) async {
  if (UiUtils.isDesktop) {
    ProviderScope.containerOf(
      context,
      listen: false,
    ).read(desktopConnectOpenProvider.notifier).open();
    return;
  }
  await showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    routeSettings: const RouteSettings(name: SheetBackdrop.holdStill),
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => const ConnectDevicePicker(),
  );
}

class ConnectDevicePicker extends ConsumerStatefulWidget {
  const ConnectDevicePicker({super.key, this.inDesktopPane = false});

  final bool inDesktopPane;

  @override
  ConsumerState<ConnectDevicePicker> createState() =>
      _ConnectDevicePickerSheetState();
}

class _ConnectDevicePickerSheetState
    extends ConsumerState<ConnectDevicePicker> {
  final ConnectRuntime _runtime = ConnectRuntime.instance;
  String? _error;
  bool _discovering = true;
  bool _connecting = false;
  bool _holdingDiscovery = false;
  Timer? _scanTimer;
  Timer? _outputTimer;
  OutputDeviceInfo? _output = DeviceAudioInfo.cached?.device;

  bool _seeAll = false;

  @override
  void initState() {
    super.initState();
    if (!widget.inDesktopPane) {
      unawaited(_readOutput());
      // ponytail: asks every 2 s while the sheet is open; an AudioDeviceCallback
      // event channel would be instant if the buds row ever feels late.
      _outputTimer = Timer.periodic(
        const Duration(seconds: 2),
        (_) => unawaited(_readOutput()),
      );
    }
    // After the sheet is up: starting discovery and growing the list while
    // it slid in made it stutter.
    WidgetsBinding.instance.addPostFrameCallback((_) => _discoverWhenOpen());
  }

  void _discoverWhenOpen() {
    if (!mounted) return;
    final animation = ModalRoute.of(context)?.animation;
    if (animation == null || animation.isCompleted) {
      unawaited(_startLiveDiscovery());
      return;
    }
    void onStatus(AnimationStatus status) {
      if (status != AnimationStatus.completed) return;
      animation.removeStatusListener(onStatus);
      if (mounted) unawaited(_startLiveDiscovery());
    }

    animation.addStatusListener(onStatus);
  }

  @override
  void dispose() {
    _outputTimer?.cancel();
    _releaseDiscovery();
    super.dispose();
  }

  Future<void> _readOutput() async {
    final output = (await DeviceAudioInfo.fetch())?.device;
    if (!mounted || output == null) return;
    if (output.name == _output?.name && output.kind == _output?.kind) return;
    setState(() => _output = output);
  }

  void _releaseDiscovery() {
    _scanTimer?.cancel();
    if (!_holdingDiscovery) return;
    _holdingDiscovery = false;
    unawaited(_runtime.discovery.stopDiscovery());
  }

  Future<void> _startLiveDiscovery() async {
    await _runtime.refreshAvailableTargets();
    if (!_runtime.isEnabled) {
      if (mounted) setState(() => _discovering = false);
      return;
    }
    if (!_holdingDiscovery) {
      try {
        _holdingDiscovery = true;
        _scanTimer = Timer(
          ConnectDiscoveryService.screenScanTime,
          _releaseDiscovery,
        );
        await _runtime.discovery.startDiscovery(onPeerFound: (_) {});
      } catch (error) {
        _scanTimer?.cancel();
        _holdingDiscovery = false;
        if (mounted) {
          setState(() {
            _discovering = false;
            _error = 'Discovery failed: $error';
          });
        }
        return;
      }
    }
    await _discover();
  }

  Future<void> _discover() async {
    if (!_runtime.isEnabled) {
      await _runtime.refreshAvailableTargets();
      if (mounted) setState(() => _discovering = false);
      return;
    }
    setState(() {
      _discovering = true;
      _error = null;
    });
    try {
      await _runtime.discoverTrustedTargets();
    } catch (error) {
      if (mounted) setState(() => _error = 'Discovery failed: $error');
    } finally {
      if (mounted) setState(() => _discovering = false);
    }
  }

  Future<void> _enableConnect() async {
    setState(() {
      _connecting = true;
      _error = null;
    });
    try {
      await _runtime.start();
      await _startLiveDiscovery();
    } catch (error) {
      if (mounted) setState(() => _error = 'Could not enable Connect: $error');
    } finally {
      if (mounted) setState(() => _connecting = false);
    }
  }

  void _showPill(String message) => ConnectPill.show(message);

  /// The device whose row was tapped, so that row shows it is working.
  String? _busyId;
  static const _thisDevice = '';

  Future<void> _chooseLocal() async {
    setState(() {
      _connecting = true;
      _busyId = _thisDevice;
    });
    try {
      await _runtime.selectLocal();
      _showPill('Playback switched to this device.');
      _close();
    } catch (error) {
      if (mounted) {
        setState(() => _error = 'Could not switch to this device: $error');
      }
    } finally {
      if (mounted) setState(() => _connecting = false);
    }
  }

  /// Runs [action] for a device, with a spinner in its row. True when it
  /// worked.
  Future<bool> _forDevice(String id, Future<void> Function() action) async {
    setState(() {
      _connecting = true;
      _busyId = id;
      _error = null;
    });
    try {
      await action();
      return true;
    } catch (error) {
      if (mounted) setState(() => _error = connectErrorText(error));
      return false;
    } finally {
      if (mounted) setState(() => _connecting = false);
    }
  }

  Future<void> _chooseMode(
    ConnectDeviceTarget target,
    ConnectDirection direction,
  ) async {
    final ok = await _forDevice(
      target.device.deviceId,
      () => direction == ConnectDirection.bothWays
          ? _runtime.joinTogether(target)
          : _runtime.connect(target, direction),
    );
    if (!ok) return;
    ConnectPill.showMode(direction, target.device);
    _close();
  }

  /// The music starts once the other device's user accepts.
  void _invite(ConnectDeviceTarget target) => unawaited(
    _forDevice(target.device.deviceId, () => _runtime.invite(target)),
  );

  Future<void> _disconnect(ConnectDeviceTarget target) async {
    final device = target.device;
    final l10n = context.l10n;
    final ok = await showConnectConfirmSheet(
      context,
      title: l10n.connectDisconnectTitle(
        connectPeerTitle(device.deviceId, device.deviceName),
      ),
      subtitle: l10n.connectDisconnectHint,
      action: l10n.connectDisconnect,
    );
    if (!ok || !mounted) return;
    await _forDevice(
      device.deviceId,
      () => _runtime.removeFromZone(device.deviceId),
    );
  }

  /// Closes this sheet, unless it is already closing: a second pop would
  /// take the home screen with it and leave a black one.
  void _close() {
    if (!mounted) return;
    if (widget.inDesktopPane) {
      ref.read(desktopConnectOpenProvider.notifier).close();
      return;
    }
    if (ModalRoute.of(context)?.isCurrent != true) return;
    Navigator.of(context, rootNavigator: true).pop();
  }

  void _openChat() {
    if (mounted && widget.inDesktopPane) {
      ref.read(desktopConnectChatProvider.notifier).show(true);
      return;
    }
    if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
    final navigator = Navigator.of(context, rootNavigator: true)..pop();
    unawaited(showConnectChatSheet(navigator.context));
  }

  /// Settings open in the main screen, so the player and anything over it
  /// closes too, or they would open hidden behind it.
  void _openSettings() {
    if (!mounted) return;
    if (widget.inDesktopPane) {
      ref.read(desktopConnectOpenProvider.notifier).close();
      ref.read(appNavigationProvider.notifier)
        ..setPlayerExpansion(false)
        ..showSettingsCategory(id: 'connect', title: 'Looper Connect');
      return;
    }
    if (ModalRoute.of(context)?.isCurrent != true) return;
    unawaited(
      showSettingsCategorySheet(
        context,
        categoryId: 'connect',
        title: 'Looper Connect',
      ),
    );
  }

  static const _collapsedHeight = 324.0;
  static const _divider = Divider(
    height: 1,
    thickness: 1,
    indent: 21,
    endIndent: 20,
    color: ConnectColors.divider,
  );

  Widget _card(Widget child) => Material(
    color: ConnectColors.card,
    borderRadius: BorderRadius.circular(15),
    clipBehavior: Clip.antiAlias,
    child: child,
  );

  /// This phone, and the buds or speaker it plays through when there are any.
  Widget _thisDeviceCard(BuildContext context) {
    final l10n = context.l10n;
    // "Forward" plays on the other device only.
    final playsHere = _runtime.direction != ConnectDirection.toThere;
    final output = _output;
    final external = output != null && output.kind != OutputDeviceKind.speaker;
    final name = connectLocalTitle(_runtime.identity.identity?.name);
    final outputName = output?.name?.trim() ?? '';
    String subtitle(String name, bool playing) => [
      if (name.isNotEmpty) name,
      if (playing) l10n.connectPlayingHere,
    ].join(' • ');
    return _card(
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _OutputRow(
            icon: AppIcons.connectPhone,
            materialIcon: UiUtils.isDesktop ? LucideIcons.monitor : null,
            title: l10n.connectThisDevice,
            subtitle: subtitle(name, playsHere && !external),
            selected: playsHere && !external,
            busy: _connecting && _busyId == _thisDevice,
            onTap: _connecting
                ? null
                // With nothing shared, the only other place sound can be is
                // the buds, and Android decides that.
                : external && !_runtime.hasActiveSession
                ? DeviceAudioInfo.showOutputPicker
                : _chooseLocal,
          ),
          if (external) ...[
            _divider,
            _OutputRow(
              icon: AppIcons.connectHeadphones,
              title: l10n.connectOutputDevices,
              subtitle: subtitle(outputName, playsHere),
              selected: playsHere,
              onTap: DeviceAudioInfo.showOutputPicker,
            ),
          ],
        ],
      ),
    );
  }

  Widget _devicesCard(BuildContext context, List<ConnectDeviceTarget> targets) {
    bool inUse(ConnectDeviceTarget t) =>
        t.isAvailable &&
        _runtime.directionFor(t.device.deviceId) != null &&
        !_runtime.requests.isRejoining(t.device.deviceId);
    // In use, then online, then offline; first paired first within each.
    final sorted = [
      ...targets.where(inUse),
      ...targets.where((t) => t.isAvailable && !inUse(t)),
      ...targets.where((t) => !t.isAvailable),
    ];
    final rows = <Widget>[];
    var afterModes = false;
    for (final (index, target) in sorted.indexed) {
      final id = target.device.deviceId;
      final active = inUse(target);
      final rejoining = _runtime.requests.isRejoining(id);
      if (index > 0) rows.add(_divider);
      rows.add(
        _DeviceRow(
          target: target,
          mode: rejoining ? null : _runtime.directionFor(id),
          busy: _connecting && _busyId == id,
          top: index == 0
              ? AppSpacing.s17
              : afterModes
              ? AppSpacing.s14
              : AppSpacing.s19,
          inviting: rejoining || _runtime.requests.isInviting(id),
          onInvite: _connecting ? null : () => _invite(target),
          onCancelInvite: () => rejoining
              ? unawaited(_forDevice(id, () => _runtime.removeFromZone(id)))
              : _runtime.requests.cancelInvite(id),
          // Only a device in use has modes to pick, and can be let go.
          modes: !active
              ? null
              : Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: ConnectDirectionButtons(
                        enabled: !_connecting,
                        current: _runtime.directionFor(id),
                        onChoose: (mode) =>
                            unawaited(_chooseMode(target, mode)),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s10),
                    _moreButton(context, target),
                  ],
                ),
        ),
      );
      afterModes = active;
    }
    final list = Column(mainAxisSize: MainAxisSize.min, children: rows);
    final collapsed = sorted.length > 3 && !_seeAll;
    return AnimatedSize(
      duration: Motion.reducedOf(context)
          ? Duration.zero
          : AppDurations.medium2,
      curve: AppCurves.standard,
      alignment: Alignment.topCenter,
      child: _card(
        !collapsed
            ? list
            : SizedBox(
                height: _collapsedHeight,
                child: Stack(
                  children: [
                    SingleChildScrollView(
                      physics: const NeverScrollableScrollPhysics(),
                      child: list,
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: AppSpacing.s14,
                      child: Center(child: _seeAllButton(context)),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _moreButton(BuildContext context, ConnectDeviceTarget target) =>
      Tooltip(
        message: context.l10n.connectDisconnect,
        child: Material(
          color: ConnectColors.track,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: _connecting
                ? null
                : () {
                    AppHaptics.selection();
                    unawaited(_disconnect(target));
                  },
            child: SizedBox.square(
              dimension: 38,
              child: Center(
                child: SvgPicture.asset(
                  AppIcons.connectMore,
                  width: 24,
                  height: 24,
                ),
              ),
            ),
          ),
        ),
      );

  Widget _seeAllButton(BuildContext context) => Material(
    color: ConnectColors.card,
    shape: const StadiumBorder(side: BorderSide(color: ConnectColors.outline)),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: () {
        AppHaptics.selection();
        setState(() => _seeAll = true);
      },
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 89, minHeight: 43),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: Text(context.l10n.connectSeeAll, style: connectText()),
          ),
        ),
      ),
    ),
  );

  bool get _searching => _discovering || _connecting;

  /// The heading of the device list, with "search again" at its end. That
  /// steps aside while an invite is out.
  Widget _devicesHeading(BuildContext context) => SizedBox(
    height: 46,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsetsDirectional.only(
              start: AppSpacing.s2,
              bottom: AppSpacing.s8,
            ),
            child: Text(
              context.l10n.connectDevicesHeading,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: connectText(
                weight: 500,
                tracking: -1,
                color: ConnectColors.secondary,
                height: 18 / 14,
              ),
            ),
          ),
        ),
        if (!_runtime.requests.hasSentInvite)
          Tooltip(
            message: context.l10n.connectSearchAgain,
            child: InkResponse(
              onTap: _searching ? null : _discover,
              radius: 24,
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(18, 19, 2, 3),
                child: RepaintBoundary(child: _BusyIcon(busy: _searching)),
              ),
            ),
          ),
      ],
    ),
  );

  Widget _roundButton(String label, VoidCallback? onTap, Widget icon) =>
      SizedBox(
        width: 65,
        child: Tooltip(
          message: label,
          child: ConnectFooterButton(
            onTap: onTap,
            child: Center(child: icon),
          ),
        ),
      );

  /// Settings, chat and "search again"; the last goes with a device in use.
  Widget _footer(BuildContext context) {
    final l10n = context.l10n;
    final settings = SvgPicture.asset(
      AppIcons.connectSettings,
      width: 24,
      height: 24,
    );
    final openSettings = _connecting ? null : _openSettings;
    final chat = _roundButton(
      l10n.connectChat,
      _openChat,
      Badge(
        isLabelVisible: _runtime.room.hasNews,
        backgroundColor: ConnectColors.online,
        smallSize: 9,
        child: SvgPicture.asset(AppIcons.connectChat, width: 24, height: 24),
      ),
    );
    if (_runtime.hasLiveSession) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _roundButton(l10n.connectSettingsButton, openSettings, settings),
          chat,
        ],
      );
    }
    return Row(
      children: [
        Expanded(
          child: ConnectFooterButton(
            onTap: openSettings,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                settings,
                const SizedBox(width: AppSpacing.s6),
                Flexible(
                  child: Text(
                    l10n.connectSettingsButton,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: connectText(size: 16),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.s10),
        chat,
        const SizedBox(width: AppSpacing.s10),
        _roundButton(
          l10n.connectSearchAgain,
          _searching ? null : _discover,
          RepaintBoundary(child: _BusyIcon(busy: _searching)),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        _runtime,
        _runtime.room,
        ConnectProfiles.instance,
      ]),
      builder: (context, _) {
        final targets = _runtime.availableTargets;
        final notices = [
          if (!_runtime.isEnabled)
            ConnectNotice(
              text: 'Looper Connect is off. Turn it on to see devices.',
              action: ConnectButton(
                label: 'Turn on',
                height: 34,
                onPressed: _connecting ? null : _enableConnect,
              ),
            )
          else if (targets.isEmpty && !_discovering)
            const ConnectNotice(
              text:
                  'No paired devices found on this Wi-Fi. Pair one in Looper '
                  'Connect settings.',
            ),
          if (_error != null) ConnectNotice(text: _error!, error: true),
        ];
        final content = Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Flexible(
              child: SingleChildScrollView(
                // Scrolling moves one layer instead of repainting the
                // rows on every frame.
                child: RepaintBoundary(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: AppSpacing.s2),
                      _thisDeviceCard(context),
                      if (targets.isNotEmpty) ...[
                        _devicesHeading(context),
                        _devicesCard(context, targets),
                      ],
                      for (final notice in notices) ...[
                        const SizedBox(height: AppSpacing.s10),
                        notice,
                      ],
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.s20),
            _footer(context),
          ],
        );
        if (widget.inDesktopPane) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.s16,
              AppSpacing.s6,
              AppSpacing.s16,
              AppSpacing.s16,
            ),
            child: content,
          );
        }
        final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
        return AppBottomSheetContainer(
          overrideUseBlur: false,
          jelly: false,
          color: ConnectColors.sheet,
          handleColor: ConnectColors.handle,
          padding: EdgeInsets.fromLTRB(
            19,
            AppSpacing.s15,
            18,
            // 27 below the buttons, the system bar included.
            (27 - bottomInset).clamp(AppSpacing.s8, 27).toDouble(),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.8,
            ),
            child: content,
          ),
        );
      },
    );
  }
}

class _OutputRow extends StatelessWidget {
  const _OutputRow({
    required this.icon,
    this.materialIcon,
    required this.title,
    required this.subtitle,
    required this.selected,
    this.busy = false,
    required this.onTap,
  });

  final String icon;

  /// Drawn instead of [icon] when set.
  final IconData? materialIcon;
  final String title;
  final String subtitle;
  final bool selected;
  final bool busy;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    child: InkWell(
      onTap: onTap == null
          ? null
          : () {
              AppHaptics.selection();
              onTap!();
            },
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 72),
        child: Padding(
          padding: const EdgeInsetsDirectional.only(start: 26, end: 25),
          child: Row(
            children: [
              if (materialIcon != null)
                Icon(materialIcon, size: 26, color: Colors.white)
              else
                SvgPicture.asset(icon, width: 28, height: 28),
              const SizedBox(width: AppSpacing.s21),
              Expanded(
                child: ConnectRowText(title: title, subtitle: subtitle),
              ),
              const SizedBox(width: AppSpacing.s10),
              if (busy)
                const _RowSpinner()
              else
                SvgPicture.asset(
                  selected
                      ? AppIcons.connectSelected
                      : AppIcons.connectUnselected,
                  width: 24,
                  height: 24,
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// In place of a row's state icon while its tap is being carried out.
class _RowSpinner extends StatelessWidget {
  const _RowSpinner();

  @override
  Widget build(BuildContext context) => const SizedBox.square(
    dimension: 24,
    child: Padding(
      padding: EdgeInsets.all(3),
      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
    ),
  );
}

class _DeviceRow extends StatelessWidget {
  const _DeviceRow({
    required this.target,
    required this.mode,
    required this.busy,
    required this.top,
    required this.inviting,
    required this.onInvite,
    required this.onCancelInvite,
    required this.modes,
  });

  final ConnectDeviceTarget target;
  final ConnectDirection? mode;
  final bool busy;

  final double top;

  /// Asked to listen together, and no answer yet.
  final bool inviting;
  final VoidCallback? onInvite;
  final VoidCallback onCancelInvite;
  final Widget? modes;

  /// The end of the row: what the device is doing, or "Connect".
  Widget _state(BuildContext context) {
    if (busy) return const _RowSpinner();
    if (!target.isAvailable) {
      return SvgPicture.asset(AppIcons.connectOfflineLocal, width: 24);
    }
    if (mode != null) {
      // Devices in use share one song, so its state is theirs too.
      return Consumer(
        builder: (context, ref, _) => ConnectPlayingMeter(
          playing: ref.watch(playbackProvider.select((s) => s.isPlaying)),
        ),
      );
    }
    final l10n = context.l10n;
    final device = target.device;
    if (inviting) {
      return Tooltip(
        message: l10n.cancel,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.full),
          onTap: onCancelInvite,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.s8),
            child: Text(
              l10n.connectInviting(
                connectUserName(device.deviceId, device.deviceName),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: connectText(color: ConnectColors.secondary),
            ),
          ),
        ),
      );
    }
    return ConnectPillButton(
      label: l10n.connectConnect,
      icon: AppIcons.connectWaves,
      height: 36,
      onTap: onInvite,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final device = target.device;
    final available = target.isAvailable;
    final link = target.isRelayed
        ? connectLinkType(target)
        : l10n.connectRowLocal;
    final subtitle = !available
        ? '$link · ${l10n.connectRowOffline}'
        : switch (mode) {
            ConnectDirection.bothWays => '$link · ${l10n.connectRowTogether}',
            ConnectDirection.toThere => '$link · ${l10n.connectRowThere}',
            ConnectDirection.toHere => '$link · ${l10n.connectRowHere}',
            null =>
              target.isConnected ? l10n.connectOnline : l10n.connectNearby,
          };
    final canInvite = available && mode == null && !busy && !inviting;
    // By the row, not the window: the desktop pane is only a part of it.
    final row = LayoutBuilder(
      builder: (context, box) => Padding(
        padding: EdgeInsetsDirectional.only(
          start: AppSpacing.s24,
          end: canInvite ? AppSpacing.s20 : 25,
          top: top,
          bottom: modes != null ? 15 : AppSpacing.s19,
        ),
        child: Row(
          children: [
            ConnectFace(
              deviceId: device.deviceId,
              fallbackIcon: connectPlatformIcon(device.platform),
            ),
            const SizedBox(width: AppSpacing.s17),
            Expanded(
              child: ConnectRowText(
                title: connectPeerTitle(device.deviceId, device.deviceName),
                subtitle: subtitle,
                online: target.isConnected && mode == null,
              ),
            ),
            const SizedBox(width: AppSpacing.s10),
            ConstrainedBox(
              constraints: BoxConstraints(
                // Leaves room for the name, however long the invite text is.
                maxWidth: box.maxWidth * 0.45,
              ),
              child: _state(context),
            ),
          ],
        ),
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        available ? row : Opacity(opacity: 0.26, child: row),
        if (modes != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 0, 20, AppSpacing.s14),
            child: modes,
          ),
      ],
    );
  }
}

/// The refresh icon; turns while searching or connecting, or only dims when
/// the user asked for less motion.
class _BusyIcon extends StatefulWidget {
  const _BusyIcon({required this.busy});

  final bool busy;

  @override
  State<_BusyIcon> createState() => _BusyIconState();
}

class _BusyIconState extends State<_BusyIcon>
    with SingleTickerProviderStateMixin {
  late final _turn = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _update();
  }

  @override
  void didUpdateWidget(_BusyIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    _update();
  }

  void _update() {
    if (widget.busy && !Motion.reducedOf(context)) {
      if (!_turn.isAnimating) _turn.repeat();
    } else if (_turn.isAnimating) {
      // Finishes the turn instead of jumping upright.
      _turn.forward();
    }
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: Opacity(
      opacity: widget.busy && Motion.reducedOf(context) ? 0.4 : 1,
      child: RotationTransition(
        turns: _turn,
        child: SvgPicture.asset(AppIcons.connectRefresh, width: 24, height: 24),
      ),
    ),
  );
}
