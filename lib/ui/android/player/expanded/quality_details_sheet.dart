import 'package:looper_player/ui/widgets/sheets/sheet_drag_handle.dart';
import 'package:looper_player/core/motion/looper_scroll_physics.dart';

import 'dart:async';

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:mpv_audio_kit/mpv_audio_kit.dart';
import 'package:looper_player/core/providers/providers.dart';
import 'package:looper_player/core/theme/app_fonts.dart';
import 'package:looper_player/core/utils/l10n.dart';
import 'package:looper_player/features/library/domain/models/models.dart';
import 'package:looper_player/features/playback/data/audio_analyzer.dart';
import 'package:looper_player/features/playback/data/device_audio_info.dart';
import 'package:looper_player/features/playback/data/quality_check_service.dart';
import 'package:metadata_god/metadata_god.dart' show QualityReport;
import 'package:looper_player/features/playback/data/crossmix/crossmix_settings.dart';
import 'package:looper_player/core/services/audio/bit_perfect_manager.dart';
import 'package:looper_player/core/services/audio/audio_service.dart';
import 'package:looper_player/features/playback/presentation/providers/equalizer/equalizer_notifier.dart';
import 'package:looper_player/features/settings/presentation/providers/settings_notifier.dart';
import 'package:looper_player/l10n/app_localizations.dart';

import 'package:looper_player/ui/widgets/common/song_artwork.dart';
import 'package:looper_player/ui/widgets/player/quality_badge.dart'
    show QualityInfo;
import 'package:looper_player/ui/widgets/sheets/app_bottom_sheet.dart';

import 'package:looper_player/core/theme/app_tokens.dart';
part 'quality_details_widgets.dart';

/// Opened by tapping the Now Playing quality badge: a "Stream Info" bottom
/// sheet with the file, what the engine decodes and outputs (live), the
/// output device and the phone.
///
/// The device info and file size are resolved before the push (each wait
/// capped) so the sheet doesn't grow under the slide-up animation.
Future<void> showQualityDetailsSheet(BuildContext context, Song song) async {
  if (_opening) return;
  _opening = true;
  try {
    final String path = song.path;
    final String? file = _playingFile(song);
    final (device, _, fileSize) = await (
      _capped(DeviceAudioInfo.fetch()),
      _capped(AudioAnalyzer.analyze(path)),
      file == null || file.startsWith('content://')
          ? Future<int?>.value()
          : _capped(File(file).length()),
    ).wait;
    if (!context.mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _QualityDetailsSheet(
        song: song,
        device: device ?? DeviceAudioInfo.cached,
        deviceFresh: device != null,
        fileSize: fileSize,
      ),
    );
  } finally {
    _opening = false;
  }
}

/// The file on disk this song plays from.
String? _playingFile(Song song) => song.path;

/// Guards against a double tap pushing two sheets while the data loads.
bool _opening = false;

const Duration _prefetchCap = Duration(milliseconds: 250);

// Re-typed to Future<T?> first: timing out a non-nullable future (like
// File.length()'s Future<int>) with a null result throws a TypeError.
Future<T?> _capped<T>(Future<T> future) => future
    .then<T?>((value) => value, onError: (Object _) => null)
    .timeout(_prefetchCap, onTimeout: () => null);

String _khz(int hz) => '${(hz / 1000).toStringAsFixed(1)} kHz';

/// "96 kHz", "44.1 kHz": the metric tiles drop a trailing ".0".
String _khzShort(int hz) =>
    '${(hz / 1000).toStringAsFixed(hz % 1000 == 0 ? 0 : 1)} kHz';

/// Horizontal inset of the sheet's content (Figma 668).
const double _pad = 28;

String? _formatLabel(Format? f) => switch (f) {
  null || Format.auto => null,
  Format.u8 || Format.u8Planar => '8-bit int',
  Format.s16 || Format.s16Planar => '16-bit int',
  Format.s32 || Format.s32Planar => '32-bit int',
  Format.s64 || Format.s64Planar => '64-bit int',
  Format.float32 || Format.float32Planar => '32-bit float',
  Format.float64 || Format.float64Planar => '64-bit float',
};

class _QualityDetailsSheet extends ConsumerStatefulWidget {
  final Song song;

  /// Resolved before the push (see [showQualityDetailsSheet]); when
  /// [deviceFresh] is false it's the last cached value, refreshed here.
  final DeviceAudioInfo? device;
  final bool deviceFresh;
  final int? fileSize;

  const _QualityDetailsSheet({
    required this.song,
    this.device,
    this.deviceFresh = false,
    this.fileSize,
  });

  @override
  ConsumerState<_QualityDetailsSheet> createState() =>
      _QualityDetailsSheetState();
}

class _QualityDetailsSheetState extends ConsumerState<_QualityDetailsSheet> {
  late final Player _player = ref.read(audioServiceProvider).player;
  final List<StreamSubscription<Object?>> _subs = [];
  late DeviceAudioInfo? _device = widget.device;
  late bool _deviceLoaded = widget.deviceFresh || !Platform.isAndroid;
  late int? _fileSize = widget.fileSize;
  Timer? _recheckTimer;
  bool _hasBlockerBackup = false;
  QualityReport? _qualityReport;
  bool _checkingQuality = false;

  Future<void> _runQualityCheck() async {
    final file = _playingFile(widget.song);
    if (file == null || _checkingQuality) return;
    setState(() => _checkingQuality = true);
    final report = await QualityCheckService.check(file, full: true);
    if (!mounted) return;
    setState(() {
      _qualityReport = report;
      _checkingQuality = false;
    });
  }

  void _refreshDevice() {
    DeviceAudioInfo.fetch().then((info) {
      if (mounted && info != null) {
        setState(() => _device = info);
      }
    });
  }

  @override
  void initState() {
    super.initState();
    // Periodic route & device recheck (doc 25 §3.7: 600ms, then every 2.5s)
    _recheckTimer = Timer(const Duration(milliseconds: 600), () {
      if (!mounted) return;
      _refreshDevice();
      _recheckTimer = Timer.periodic(const Duration(milliseconds: 2500), (_) {
        if (mounted) _refreshDevice();
      });
    });
    BitPerfectManager.loadBlockersBackup().then((backup) {
      if (mounted && backup != null) setState(() => _hasBlockerBackup = true);
    });

    // The engine values change as mpv (re)configures the output; rebuild
    // from player.state whenever one of them moves.
    void refresh(Object? _) {
      if (mounted) setState(() {});
    }

    _subs
      ..add(_player.stream.audioParams.listen(refresh))
      ..add(_player.stream.audioOutParams.listen(refresh))
      ..add(_player.stream.audioBitrate.listen(refresh))
      ..add(_player.stream.audioDevice.listen(refresh));

    // Only when the pre-push fetches ran out of time.
    if (!_deviceLoaded) {
      DeviceAudioInfo.fetch().then((info) {
        if (mounted) {
          setState(() {
            _device = info ?? _device;
            _deviceLoaded = true;
          });
        }
      });
    }
    final path = widget.song.path;
    if (AudioAnalyzer.getCachedAnalysis(path) == null) {
      AudioAnalyzer.analyze(path).then((_) {
        if (mounted) setState(() {});
      }, onError: (_) {});
    }
    final file = _playingFile(widget.song);
    if (file != null && QualityCheckService.isCheckableFlac(file)) {
      QualityCheckService.loadCached(file).then((report) {
        if (mounted && report != null) setState(() => _qualityReport = report);
      });
    }
    if (_fileSize == null && file != null && !file.startsWith('content://')) {
      File(file).length().then((size) {
        if (mounted) setState(() => _fileSize = size);
      }, onError: (_) {});
    }
  }

  @override
  void dispose() {
    _recheckTimer?.cancel();
    for (final s in _subs) {
      s.cancel();
    }
    super.dispose();
  }

  Future<void> _turnBlockersOff(List<AudioBlocker> activeBlockers) async {
    await BitPerfectManager.saveBlockersBackup(activeBlockers);
    final eq = ref.read(equalizerProvider.notifier);
    await eq.toggleEqualizer(false);
    await eq.setMonoEnabled(false);
    await eq.setAutoEqEnabled(false);
    await eq.setReplayGainMode(0);
    await _player.setRate(1.0);
    await _player.setPitch(1.0);
    await ref
        .read(crossmixSettingsProvider.notifier)
        .setCrossfadeEnabled(false);
    if (mounted) setState(() => _hasBlockerBackup = true);
  }

  Future<void> _restoreBlockers() async {
    final backup = await BitPerfectManager.loadBlockersBackup();
    if (backup == null) return;
    final eq = ref.read(equalizerProvider.notifier);
    if (backup.containsKey('eq_enabled')) {
      await eq.toggleEqualizer(backup['eq_enabled'] as bool);
    }
    if (backup.containsKey('mono')) {
      await eq.setMonoEnabled(backup['mono'] as bool);
    }
    if (backup.containsKey('auto_eq')) {
      await eq.setAutoEqEnabled(backup['auto_eq'] as bool);
    }
    if (backup.containsKey('replay_gain')) {
      await eq.setReplayGainMode(backup['replay_gain'] as int);
    }
    if (backup.containsKey('speed')) {
      await _player.setRate((backup['speed'] as num).toDouble());
    }
    if (backup.containsKey('pitch')) {
      await _player.setPitch((backup['pitch'] as num).toDouble());
    }
    if (backup.containsKey('crossfade')) {
      await ref
          .read(crossmixSettingsProvider.notifier)
          .setCrossfadeEnabled(backup['crossfade'] as bool);
    }
    await BitPerfectManager.clearBlockersBackup();
    if (mounted) setState(() => _hasBlockerBackup = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final song = widget.song;
    final AudioAnalysis? analysis = AudioAnalyzer.getCachedAnalysis(song.path);
    final QualityInfo info = analysis != null
        ? QualityInfo.fromAnalysis(analysis)
        : QualityInfo.fromPath(song.path);
    final bool eqOn = ref.watch(equalizerProvider.select((s) => s.enabled));
    final bool exclusiveMode = ref.watch(
      settingsProvider.select((s) => s.exclusiveHardwareMode),
    );
    final EqualizerState eqState = ref.watch(equalizerProvider);
    final bool crossfadeActive = ref.watch(
      crossmixSettingsProvider.select((s) => s.crossfadeEnabled),
    );

    final PlayerState ps = _player.state;
    final AudioParams dec = ps.file.audioParams;
    final AudioParams out = ps.output.audioOutParams;
    final DeviceAudioInfo? device = _device;

    final int? sourceRate = info.sampleRate > 0
        ? info.sampleRate
        : dec.sampleRate;
    final int? outRate = out.sampleRate;

    final int? shownSize =
        (ps.file.fileSize > 0 ? ps.file.fileSize : null) ?? _fileSize;
    final bool mpvResamples =
        dec.sampleRate != null && outRate != null && dec.sampleRate != outRate;
    final int? mixerRate = device?.nativeSampleRate;
    final String? file = _playingFile(song);
    final bool checkable =
        file != null && QualityCheckService.isCheckableFlac(file);

    final activeBlockers = BitPerfectManager.getActiveBlockers(
      eqState: eqState,
      playbackRate: ps.settings.rate,
      playbackPitch: ps.settings.pitch,
      crossfadeActive: crossfadeActive,
    );
    final bool isBitPerfect = BitPerfectManager.isBitPerfect(
      exclusiveMode: exclusiveMode,
      activeBlockers: activeBlockers,
      sourceRate: sourceRate,
      outRate: outRate,
      sourceFormat: dec.format?.name,
      outFormat: out.format?.name,
      sourceChannels: dec.channelCount,
      outChannels: out.channelCount,
    );

    final String sourceLabel = l10n.qualitySourceLocal;

    final cards = <Widget>[
      _InfoCard(
        title: l10n.qualitySectionFormat,
        rows: [
          (l10n.codec, info.codec ?? l10n.qualityAudio),
          if (analysis != null)
            (l10n.container, analysis.container.toUpperCase()),
          if (sourceRate != null) (l10n.sampleRate, _khz(sourceRate)),
          if (info.bitrate > 0)
            (l10n.bitrate, '${(info.bitrate / 1000).round()} kbps'),
          if (info.channels > 0)
            (l10n.channels, _channelLabel(l10n, info.channels)),
          if (shownSize != null) (l10n.fileSize, _bytes(shownSize)),
          if (_checkingQuality)
            (l10n.qualityCheckLabel, l10n.qualityCheckRunning)
          else if (_qualityReport != null)
            (
              l10n.qualityCheckLabel,
              QualityCheckService.describe(_qualityReport!, l10n),
            ),
        ],
        actions: [
          if (checkable && !_checkingQuality && _qualityReport == null)
            _PillButton(label: l10n.checkQuality, onTap: _runQualityCheck),
        ],
      ),
      _InfoCard(
        title: l10n.qualityStageDecoder,
        rows: [
          if (dec.codecName != null || dec.codec != null)
            (l10n.codec, dec.codecName ?? dec.codec!),
          if (_formatLabel(dec.format) != null)
            (l10n.decodedFormat, _formatLabel(dec.format)!),
          if (dec.sampleRate != null) (l10n.sampleRate, _khz(dec.sampleRate!)),
          if (dec.hrChannels != null || dec.channelCount != null)
            (
              l10n.channels,
              dec.hrChannels ?? _channelLabel(l10n, dec.channelCount ?? 0),
            ),
          if (ps.file.audioBitrate != null)
            (
              l10n.qualityLiveBitrate,
              '${(ps.file.audioBitrate! / 1000).round()} kbps',
            ),
        ],
      ),
      _InfoCard(
        title: l10n.qualityStageOutput,
        rows: [
          if (_formatLabel(out.format) != null)
            (l10n.qualityOutputFormat, _formatLabel(out.format)!),
          if (outRate != null) (l10n.qualityOutputRate, _khz(outRate)),
          if (out.hrChannels != null || out.channelCount != null)
            (
              l10n.qualityOutputChannels,
              out.hrChannels ?? _channelLabel(l10n, out.channelCount ?? 0),
            ),
          (
            l10n.qualitySectionResampler,
            mpvResamples
                ? '${_khz(dec.sampleRate!)} → ${_khz(outRate)}'
                : l10n.qualityResamplerNotNeeded,
          ),
          if (outRate != null && mixerRate != null)
            (
              l10n.qualityAndroidMixer,
              outRate != mixerRate
                  ? '${_khz(outRate)} → ${_khz(mixerRate)}'
                  : l10n.qualityResamplerNotNeeded,
            ),
          (l10n.qualityBitPerfect, isBitPerfect ? l10n.on : l10n.off),
        ],
      ),
      if (device?.device != null)
        _InfoCard(
          title: l10n.qualityStageDevice,
          rows: _deviceRows(l10n, device!.device!, device),
        ),
      _InfoCard(
        title: l10n.qualitySectionDsp,
        rows: [
          (l10n.equalizer, eqOn ? l10n.on : l10n.off),
          (
            l10n.qualityReplayGain,
            switch (ps.settings.replayGain.mode) {
              ReplayGain.no => l10n.off,
              ReplayGain.track => l10n.qualityReplayGainTrack,
              ReplayGain.album => l10n.qualityReplayGainAlbum,
            },
          ),
          (l10n.qualitySpeed, '${ps.settings.rate.toStringAsFixed(2)}×'),
          (l10n.qualityPitch, '${ps.settings.pitch.toStringAsFixed(2)}×'),
          (l10n.qualityCrossfade, crossfadeActive ? l10n.on : l10n.off),
          (
            l10n.qualityGapless,
            ps.settings.gapless == Gapless.no ? l10n.off : l10n.on,
          ),
          (
            l10n.qualityBlockersTitle,
            activeBlockers.isEmpty
                ? l10n.off
                : '${activeBlockers.length} active',
          ),
        ],
        actions: [
          if (activeBlockers.isNotEmpty)
            _PillButton(
              label: l10n.qualityTurnBlockersOff,
              onTap: () => _turnBlockersOff(activeBlockers),
            ),
          if (_hasBlockerBackup)
            _PillButton(
              label: l10n.qualityTurnBlockersOn,
              onTap: _restoreBlockers,
            ),
        ],
      ),
      if (device != null)
        _InfoCard(
          title: l10n.qualitySectionPhone,
          rows: [
            (
              l10n.qualityPhoneModel,
              '${_capitalize(device.manufacturer)} ${device.model}'.trim(),
            ),
            (
              l10n.qualityAndroidVersion,
              '${device.androidVersion} (API ${device.sdkInt})',
            ),
            if (device.nativeSampleRate != null)
              (l10n.qualityMixerRate, _khz(device.nativeSampleRate!)),
            if (device.framesPerBuffer != null)
              (
                l10n.qualityMixerBuffer,
                device.bufferMs != null
                    ? '${device.framesPerBuffer} · '
                          '${device.bufferMs!.toStringAsFixed(1)} ms'
                    : '${device.framesPerBuffer}',
              ),
            (
              l10n.qualityLowLatency,
              device.lowLatency
                  ? l10n.qualitySupported
                  : l10n.qualityNotSupported,
            ),
            (
              l10n.qualityProAudio,
              device.proAudio
                  ? l10n.qualitySupported
                  : l10n.qualityNotSupported,
            ),
          ],
        )
      else if (_deviceLoaded && !Platform.isAndroid)
        _InfoCard(
          title: l10n.qualitySectionPhone,
          rows: [(l10n.qualityDeviceUnavailable, '')],
        ),
    ];

    return AppBottomSheetContainer(
      padding: EdgeInsets.zero,
      showDragHandle: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.8,
        ),
        child: SingleChildScrollView(
          physics: const LooperScrollPhysics(),
          padding: const EdgeInsets.only(
            top: AppSpacing.s15,
            bottom: AppSpacing.s16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SheetDragHandle(),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  _pad,
                  AppSpacing.s16,
                  _pad,
                  0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.streamInfo,
                      style: AppFonts.jostStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s14),
                    _SongRow(song: song),
                    const SizedBox(height: AppSpacing.s16),
                    _SourceCard(
                      label: l10n.qualityStageSource,
                      value: sourceLabel,
                      online: false,
                    ),
                    const SizedBox(height: AppSpacing.s10),
                    Row(
                      children: [
                        _Metric(
                          l10n.sampleRate,
                          sourceRate != null ? _khzShort(sourceRate) : '—',
                        ),
                        const SizedBox(width: AppSpacing.s9),
                        _Metric(
                          l10n.bitDepth,
                          info.bitsPerSample > 1
                              ? '${info.bitsPerSample}-bit'
                              : '—',
                        ),
                        const SizedBox(width: AppSpacing.s9),
                        _Metric(
                          l10n.fileSize,
                          shownSize != null ? _bytes(shownSize) : '—',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.s24),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: _pad),
                // Every card as tall as the tallest one.
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (int i = 0; i < cards.length; i++) ...[
                        if (i > 0) const SizedBox(width: AppSpacing.s18),
                        cards[i],
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<(String, String)> _deviceRows(
    AppLocalizations l10n,
    OutputDeviceInfo d,
    DeviceAudioInfo phone,
  ) {
    final rates = d.sampleRates;
    return [
      if (d.name != null && d.name!.isNotEmpty)
        (l10n.qualityDeviceName, d.name!),
      (l10n.qualityDeviceType, _deviceKindLabel(l10n, d.kind)),
      (
        l10n.qualitySupportedRates,
        rates.isEmpty
            ? l10n.qualityAnyRate
            : rates.length == 1
            ? _khz(rates.first)
            : '${_khz(rates.first)} – ${_khz(rates.last)}',
      ),
      if (d.maxBits > 0)
        (
          l10n.qualityMaxBitDepth,
          d.supportsFloat ? '${d.maxBits}-bit (float)' : '${d.maxBits}-bit',
        ),
      if (d.maxChannels > 0)
        (l10n.qualityMaxChannels, _channelLabel(l10n, d.maxChannels)),
      if (d.bluetoothCodec != null) (l10n.bluetoothCodec, d.bluetoothCodec!),
      (
        l10n.qualityBitPerfect,
        d.bitPerfect ? l10n.qualitySupported : l10n.qualityNotSupported,
      ),
      if (phone.spatialAvailable != null)
        (
          l10n.qualitySpatialAudio,
          phone.spatialAvailable != true
              ? l10n.notAvailable
              : (phone.spatialEnabled == true ? l10n.on : l10n.off),
        ),
    ];
  }

  static String _capitalize(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

  static String _duration(int ms) {
    final d = Duration(milliseconds: ms);
    final m = d.inMinutes;
    final s = d.inSeconds % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  static String _bytes(int bytes) {
    if (bytes >= 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / 1024).toStringAsFixed(0)} KB';
  }
}

String _channelLabel(AppLocalizations l10n, int channels) => switch (channels) {
  1 => l10n.qualityMono,
  2 => l10n.qualityStereo,
  6 => '5.1',
  8 => '7.1',
  final n => '$n ch',
};

IconData _deviceIcon(OutputDeviceKind? kind) => switch (kind) {
  null || OutputDeviceKind.speaker => LucideIcons.speaker,
  OutputDeviceKind.wired => LucideIcons.headphones,
  OutputDeviceKind.bluetooth => LucideIcons.bluetooth,
  OutputDeviceKind.usb => LucideIcons.usb,
  OutputDeviceKind.hdmi => LucideIcons.tv,
  OutputDeviceKind.hearingAid => LucideIcons.ear,
  OutputDeviceKind.dock => LucideIcons.monitorSpeaker,
};

String _deviceKindLabel(AppLocalizations l10n, OutputDeviceKind kind) =>
    switch (kind) {
      OutputDeviceKind.speaker => l10n.qualityDeviceSpeaker,
      OutputDeviceKind.wired => l10n.qualityDeviceWired,
      OutputDeviceKind.bluetooth => l10n.qualityDeviceBluetooth,
      OutputDeviceKind.usb => l10n.qualityDeviceUsb,
      OutputDeviceKind.hdmi => l10n.qualityDeviceHdmi,
      OutputDeviceKind.hearingAid => l10n.qualityDeviceHearingAid,
      OutputDeviceKind.dock => l10n.qualityDeviceDock,
    };
