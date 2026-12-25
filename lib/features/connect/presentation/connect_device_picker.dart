import 'package:looper_player/core/utils/ui_utils.dart';
import 'desktop_connect_state.dart';
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:looper_player/core/providers/navigation_provider.dart';
import 'package:looper_player/core/providers/player_expand_provider.dart';
import 'package:looper_player/core/services/haptics/app_haptics.dart';
import 'package:looper_player/core/theme/app_icons.dart';
import 'package:looper_player/core/theme/app_tokens.dart';
import 'package:looper_player/core/utils/l10n.dart';
import 'package:looper_player/core/utils/motion.dart';
import 'package:looper_player/features/playback/data/device_audio_info.dart';
import 'package:looper_player/features/settings/presentation/widgets/settings_widgets.dart';
import 'package:looper_player/ui/widgets/sheets/app_bottom_sheet.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../connect_discovery_service.dart';
import '../connect_profile.dart';
import '../connect_runtime.dart';
import 'connect_ui.dart';
import 'connect_pill.dart';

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
      listenable: runtime,
      builder: (context, _) => builder(
        context,
        runtime.hasActiveSession,
        'Looper Connect · '
        '${runtime.isControllingRemote ? runtime.activeDeviceName : 'Devices'}',
      ),
    );
  }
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
        final active = runtime.hasActiveSession;
        final label = remote ? runtime.activeDeviceName : 'Devices';
        final iconColor = active
            ? (color ?? Theme.of(context).colorScheme.primary)
            : (inactiveColor ?? color);
        final icon = Icon(LucideIcons.radio, size: iconSize, color: iconColor);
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
    unawaited(_startLiveDiscovery());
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

  Future<void> _chooseTarget(
    ConnectDeviceTarget target,
    ConnectDirection direction, {
    bool close = true,
  }) async {
    setState(() {
      _connecting = true;
      _busyId = target.device.deviceId;
      _error = null;
    });
    try {
      final leader = _runtime.activeDevice?.deviceId;
      final id = target.device.deviceId;
      if (direction == ConnectDirection.bothWays &&
          leader != null &&
          leader != id) {
        // Following another device: both join a group led from here.
        await _runtime.addToZone(target);
      } else {
        await _runtime.connect(target, direction);
      }
      ConnectPill.showMode(direction, target.device);
      if (close) _close();
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _connecting = false);
    }
  }

  /// "Both" pressed again takes one device out of a group of several.
  Future<void> _leaveGroup(ConnectDeviceTarget target) async {
    setState(() {
      _connecting = true;
      _busyId = target.device.deviceId;
      _error = null;
    });
    try {
      await _runtime.removeFromZone(target.device.deviceId);
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _connecting = false);
    }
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
    // This sheet, the lyrics page, and the player when it is a page.
    Navigator.of(context, rootNavigator: true).popUntil((r) => r.isFirst);
    if (ref.read(playerExpandProgressProvider).value > 0.01) {
      ref.read(playerCollapseTriggerProvider.notifier).bump();
    }
    ref
        .read(appNavigationProvider.notifier)
        .showSettingsCategory(id: 'connect', title: 'Looper Connect');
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
    color: widget.inDesktopPane ? AppColors.white6 : ConnectColors.card,
    borderRadius: BorderRadius.circular(
      widget.inDesktopPane ? AppRadius.xxl : 15,
    ),
    clipBehavior: Clip.antiAlias,
    child: child,
  );

  /// A tap on an online device uses it right away: it joins when devices are
  /// playing together, else the music goes there. The sheet stays open, as the
  /// row now shows the other modes.
  void _selectTarget(ConnectDeviceTarget target) {
    final together =
        _runtime.zoneMembers.isNotEmpty ||
        _runtime.direction == ConnectDirection.bothWays ||
        _runtime.listenTogether;
    unawaited(
      _chooseTarget(
        target,
        together ? ConnectDirection.bothWays : ConnectDirection.toThere,
        close: false,
      ),
    );
  }

  /// This phone, and the buds or speaker it plays through when there are any.
  Widget _thisDeviceCard(BuildContext context) {
    final l10n = context.l10n;
    // "Forward" plays on the other device only.
    final playsHere = _runtime.direction != ConnectDirection.toThere;
    final output = _output;
    final external = output != null && output.kind != OutputDeviceKind.speaker;
    final name =
        connectLooperName(ConnectProfiles.instance.local?.name) ??
        _runtime.identity.identity?.name ??
        '';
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
        t.isAvailable && _runtime.directionFor(t.device.deviceId) != null;
    // In use, then online, then offline; first paired first within each.
    final sorted = [
      ...targets.where(inUse),
      ...targets.where((t) => t.isAvailable && !inUse(t)),
      ...targets.where((t) => !t.isAvailable),
    ];
    final only = sorted.where((t) => t.isAvailable).toList();
    // Nothing in use and one device to pick: its modes are open already.
    final openId = only.length == 1 && !_runtime.hasActiveSession
        ? only.single.device.deviceId
        : null;
    final group = _runtime.zoneMembers.length > 1;
    final rows = <Widget>[];
    var afterModes = false;
    for (final (index, target) in sorted.indexed) {
      final id = target.device.deviceId;
      final mode = _runtime.directionFor(id);
      final showModes = target.isAvailable && (mode != null || openId == id);
      if (index > 0) rows.add(_divider);
      rows.add(
        _DeviceRow(
          target: target,
          mode: mode,
          busy: _connecting && _busyId == id,
          top: index == 0
              ? AppSpacing.s17
              : afterModes
              ? AppSpacing.s13
              : AppSpacing.s19,
          onTap: target.isAvailable && mode == null && !_connecting
              ? () => _selectTarget(target)
              : null,
          modes: !showModes
              ? null
              : ConnectDirectionButtons(
                  enabled: !_connecting,
                  current: mode,
                  onChoose: (direction) =>
                      group &&
                          mode == ConnectDirection.bothWays &&
                          direction == mode
                      ? _leaveGroup(target)
                      : _chooseTarget(target, direction),
                ),
        ),
      );
      afterModes = showModes;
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

  Widget _footer(BuildContext context) => Row(
    children: [
      Expanded(
        child: _FooterButton(
          compact: widget.inDesktopPane,
          onTap: _connecting ? null : _openSettings,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SvgPicture.asset(AppIcons.connectSettings, width: 24, height: 24),
              const SizedBox(width: AppSpacing.s6),
              Flexible(
                child: Text(
                  context.l10n.connectSettingsButton,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: connectText(size: 16),
                ),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(width: AppSpacing.s15),
      SizedBox(
        width: 65,
        child: Tooltip(
          message: context.l10n.connectSearchAgain,
          child: _FooterButton(
            compact: widget.inDesktopPane,
            onTap: _discovering || _connecting ? null : _discover,
            child: Center(child: _BusyIcon(busy: _discovering || _connecting)),
          ),
        ),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([_runtime, ConnectProfiles.instance]),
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
                  'No paired devices found on this Wi-Fi. Pair one, or '
                  'invite someone far away, in Looper Connect settings.',
            ),
          if (_error != null) ConnectNotice(text: _error!, error: true),
        ];
        final content = Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: AppSpacing.s2),
                    _thisDeviceCard(context),
                    if (targets.isNotEmpty) ...[
                      Padding(
                        padding: const EdgeInsetsDirectional.only(
                          start: AppSpacing.s2,
                          top: AppSpacing.s20,
                          bottom: AppSpacing.s8,
                        ),
                        child: Text(
                          context.l10n.connectDevicesHeading,
                          style: connectText(
                            weight: 500,
                            tracking: -1,
                            color: ConnectColors.secondary,
                            height: 18 / 14,
                          ),
                        ),
                      ),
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
          handleColor: ConnectColors.handle,
          padding: EdgeInsets.fromLTRB(
            19,
            AppSpacing.s15,
            18,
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

/// Title over a grey line, as in every row of the sheet.
class _RowText extends StatelessWidget {
  const _RowText({
    required this.title,
    required this.subtitle,
    this.online = false,
  });

  final String title;
  final String subtitle;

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
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: connectSubtitleStyle.copyWith(height: 20 / 14),
        ),
    ],
  );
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
                child: _RowText(title: title, subtitle: subtitle),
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
    required this.onTap,
    required this.modes,
  });

  final ConnectDeviceTarget target;
  final ConnectDirection? mode;
  final bool busy;
  final double top;
  final VoidCallback? onTap;
  final Widget? modes;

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
    final row = Padding(
      padding: EdgeInsetsDirectional.only(
        start: AppSpacing.s24,
        end: 25,
        top: top,
        bottom: modes != null ? AppSpacing.s16 : AppSpacing.s20,
      ),
      child: Row(
        children: [
          ConnectFace(
            deviceId: device.deviceId,
            fallbackIcon: connectPlatformIcon(device.platform),
          ),
          const SizedBox(width: AppSpacing.s17),
          Expanded(
            child: _RowText(
              title: connectPeerTitle(device.deviceId, device.deviceName),
              subtitle: subtitle,
              online: target.isConnected && mode == null,
            ),
          ),
          const SizedBox(width: AppSpacing.s10),
          if (busy)
            const _RowSpinner()
          else
            SvgPicture.asset(
              connectStateIcon(available: available, inUse: mode != null),
              width: 24,
            ),
        ],
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: onTap == null
              ? null
              : () {
                  AppHaptics.selection();
                  onTap!();
                },
          child: available ? row : Opacity(opacity: 0.26, child: row),
        ),
        if (modes != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 0, 20, AppSpacing.s14),
            child: modes,
          ),
      ],
    );
  }
}

class _FooterButton extends StatelessWidget {
  const _FooterButton({
    required this.onTap,
    required this.child,
    this.compact = false,
  });

  /// The desktop pane's size and fill.
  final bool compact;

  final VoidCallback? onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => Material(
    color: compact ? AppColors.white6 : ConnectColors.card,
    borderRadius: BorderRadius.circular(32.5),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap == null
          ? null
          : () {
              AppHaptics.light();
              onTap!();
            },
      child: SizedBox(height: compact ? 48 : 65, child: child),
    ),
  );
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
