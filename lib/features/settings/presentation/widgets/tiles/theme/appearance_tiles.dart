part of 'theme_settings_tiles.dart';

class SelectAvatarsTile extends ConsumerWidget {
  const SelectAvatarsTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return ListTile(
      title: Text(l10n.selectAvatars, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(l10n.selectAvatarsDesc, style: _tileSubtitleStyle()),
      ),
      trailing: const Icon(
        LucideIcons.chevronRight,
        color: Colors.white,
        size: 18,
      ),
      onTap: () {
        AppHaptics.light();
        showAvatarPickerSheet(context);
      },
    );
  }
}

/// Dynamic Theming: the background of Home, Songs and the other tabs, as
/// Pure Black, Dark, Blur (the blurred artwork) or Gradient cards.
class AppBackgroundTile extends ConsumerWidget
    implements SettingsStandaloneCard {
  const AppBackgroundTile({super.key});

  static const _modes = AppBackgroundMode.values;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final mode = ref.watch(settingsProvider.select((s) => s.appBackgroundMode));
    return BackgroundThumbPicker(
      title: l10n.dynamicTheming,
      labels: [
        for (final m in _modes)
          switch (m) {
            AppBackgroundMode.pureBlack => l10n.appBackgroundPureBlack,
            AppBackgroundMode.dark => l10n.appBackgroundDark,
            AppBackgroundMode.blur => l10n.appBackgroundBlur,
            AppBackgroundMode.gradient => l10n.appBackgroundGradient,
          },
      ],
      current: _modes.indexOf(mode),
      onPick: (i) =>
          ref.read(settingsProvider.notifier).updateAppBackground(_modes[i]),
      painter: (i) => _AppBackgroundThumbPainter(_modes[i]),
    );
  }
}

/// A player skeleton with a red cover (Frame 68014) on each background.
class _AppBackgroundThumbPainter extends CustomPainter {
  const _AppBackgroundThumbPainter(this.mode);

  final AppBackgroundMode mode;

  static const _red = Color(0xFFB33A3A);

  @override
  void paint(Canvas canvas, Size size) {
    const card = AppColors.grey18;
    final frame = RRect.fromRectAndCorners(
      Offset.zero & size,
      topLeft: const Radius.circular(AppRadius.xxl),
      topRight: const Radius.circular(AppRadius.xxl),
    );
    final bg = Paint();
    switch (mode) {
      case AppBackgroundMode.pureBlack:
        bg.color = Colors.black;
      case AppBackgroundMode.dark:
        bg.color = AppColors.grey26;
      case AppBackgroundMode.blur:
        bg.color = Color.alphaBlend(const Color(0x1AB33A3A), card);
      case AppBackgroundMode.gradient:
        bg.shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.alphaBlend(const Color(0x66B33A3A), card),
            Color.alphaBlend(const Color(0x33B33A3A), card),
          ],
        ).createShader(Offset.zero & size);
    }
    canvas.drawRRect(frame, bg);
    final bar = Paint()
      ..color = mode == AppBackgroundMode.pureBlack
          ? AppColors.grey38
          : AppColors.grey61a30;
    void r(double x, double y, double w, double h, Paint p) => canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x, y, w, h),
        const Radius.circular(AppRadius.xxs),
      ),
      p,
    );
    const art = Rect.fromLTWH(10, 11, 79, 79);
    r(
      art.left,
      art.top,
      art.width,
      art.height,
      mode == AppBackgroundMode.gradient
          ? (Paint()
              ..shader = const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFA34E4E), _red],
              ).createShader(art))
          : (Paint()..color = _red),
    );
    r(10, 98, 64, 6, bar);
    r(10, 108, 28, 4, bar);
    r(10, 120, 79, 4, bar);
    for (final x in [24.0, 44.0, 64.0]) {
      r(x, 134, 12, 12, bar);
    }
  }

  @override
  bool shouldRepaint(_AppBackgroundThumbPainter old) => old.mode != mode;
}

/// Blur Style row: which player's blur is drawn. [value] null is [nullLabel]
/// (the default), when given.
class _BlurStyleTile extends StatelessWidget {
  const _BlurStyleTile({
    required this.value,
    required this.onChanged,
    this.nullLabel,
  });

  final ArtBlurStyle? value;
  final ValueChanged<ArtBlurStyle?> onChanged;
  final String? nullLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    DropdownMenuItem<ArtBlurStyle?> item(ArtBlurStyle? v, String label) =>
        DropdownMenuItem(
          value: v,
          child: Text(
            label,
            style: AppFonts.settingsStyle(color: Colors.white),
          ),
        );
    return ListTile(
      title: Text(l10n.blurStyle, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(l10n.blurStyleDesc, style: _tileSubtitleStyle()),
      ),
      trailing: SettingsDropdown<ArtBlurStyle?>(
        value: value,
        items: [
          if (nullLabel != null) item(null, nullLabel!),
          item(ArtBlurStyle.classic, l10n.blurStyleClassic),
          item(ArtBlurStyle.studio, l10n.blurStyleStudio),
          item(ArtBlurStyle.vista, l10n.blurStyleVista),
          item(ArtBlurStyle.expressive, l10n.blurStyleExpressive),
        ],
        onChanged: (v) {
          AppHaptics.selection();
          onChanged(v);
        },
      ),
    );
  }
}

/// Theme > Dynamic Theming > Blur: the tabs' blur. Classic is stored as null.
class AppBlurStyleTile extends ConsumerWidget {
  const AppBlurStyleTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => _BlurStyleTile(
    value: ref.watch(settingsProvider.select((s) => s.appBlurStyle)),
    onChanged: (v) => ref
        .read(settingsProvider.notifier)
        .updateAppBlurStyle(v == ArtBlurStyle.classic ? null : v?.name),
  );
}

/// Now Playing's blur, for any player style; null keeps the style's own.
class PlayerBlurStyleTile extends ConsumerWidget {
  const PlayerBlurStyleTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => _BlurStyleTile(
    value: ArtBlurStyle.fromSetting(
      ref.watch(settingsProvider.select((s) => s.playerBlurStylePref)),
    ),
    nullLabel: AppLocalizations.of(context)!.blurStyleDefault,
    onChanged: (v) =>
        ref.read(settingsProvider.notifier).updatePlayerBlurStyle(v?.name),
  );
}

class DisableBlurTile extends ConsumerWidget {
  const DisableBlurTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final l10n = AppLocalizations.of(context)!;
    return SettingsSwitchTile(
      secondary: const Icon(LucideIcons.eyeOff),
      title: Text(l10n.disableBlurEffects, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(l10n.turnOffBlursOptimize, style: _tileSubtitleStyle()),
      ),
      value: settings.disableBlur,
      onChanged: (value) {
        ref.read(settingsProvider.notifier).updateDisableBlur(value);
      },
    );
  }
}

/// Lets sheets built on AppBottomSheetContainer (the lyrics popup menu,
/// lyrics share sheet, queue sheet, etc.) show their background blur even
/// with Dynamic Theming off -- that toggle also changes accent colors and
/// gradients app-wide, so this gives just the sheet blur without the rest.
/// Only shown while Dynamic Theming is off; once it's on, blur already
/// applies everywhere DisableBlurTile controls it directly.
class AlwaysBlurSheetsTile extends ConsumerWidget {
  const AlwaysBlurSheetsTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final l10n = AppLocalizations.of(context)!;
    return SettingsSwitchTile(
      secondary: const Icon(LucideIcons.droplets),
      title: Text(l10n.alwaysBlurSheets, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(l10n.alwaysBlurSheetsDesc, style: _tileSubtitleStyle()),
      ),
      value: settings.alwaysBlurSheets,
      onChanged: (value) {
        ref.read(settingsProvider.notifier).updateAlwaysBlurSheets(value);
      },
    );
  }
}

/// The Dynamic Theming navbar and music bar blur, with that theme off.
class BlurMusicBarTile extends ConsumerWidget {
  const BlurMusicBarTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final l10n = AppLocalizations.of(context)!;
    return SettingsSwitchTile(
      secondary: const Icon(LucideIcons.panelBottom),
      title: Text(l10n.blurMusicBar, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(l10n.blurMusicBarDesc, style: _tileSubtitleStyle()),
      ),
      value: settings.blurMusicBar,
      onChanged: (value) {
        ref.read(settingsProvider.notifier).updateBlurMusicBar(value);
      },
    );
  }
}

/// Neutral skeleton-preview picker for the 4 Music Bar styles.
class MusicBarStyleTile extends ConsumerWidget
    implements SettingsStandaloneCard {
  const MusicBarStyleTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final current = MusicBarStyle.fromSetting(
      ref.watch(settingsProvider.select((s) => s.musicBarStyle)),
    );
    final options = [
      (MusicBarStyle.pill, l10n.musicBarStylePill),
      (MusicBarStyle.sections, l10n.musicBarStyleSections),
      (MusicBarStyle.artglow, l10n.musicBarStyleArtGlow),
      (MusicBarStyle.bare, l10n.musicBarStyleBare),
    ];
    return _SkeletonStylePickerCard(
      icon: LucideIcons.panelBottom,
      title: l10n.musicBarStyle,
      currentLabel: options.firstWhere((o) => o.$1 == current).$2,
      count: options.length,
      labelAt: (i) => options[i].$2,
      selectedAt: (i) => options[i].$1 == current,
      onTapAt: (i) => ref
          .read(settingsProvider.notifier)
          .updateMusicBarStyle(options[i].$1.name),
      previewAt: (i) => MusicBarStyleSkeleton(
        style: options[i].$1,
        selected: options[i].$1 == current,
      ),
    );
  }
}

/// Neutral skeleton-preview picker for the 4 Navbar styles.
class NavbarStyleTile extends ConsumerWidget implements SettingsStandaloneCard {
  const NavbarStyleTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final current = NavbarStyle.fromSetting(
      ref.watch(settingsProvider.select((s) => s.navbarStyle)),
    );
    final options = [
      (NavbarStyle.premium, l10n.navbarStylePremium),
      (NavbarStyle.classic, l10n.navbarStyleClassic),
      (NavbarStyle.capsule, l10n.navbarStyleCapsule),
      (NavbarStyle.minimal, l10n.navbarStyleMinimal),
      (NavbarStyle.dock, l10n.navbarStyleDock),
    ];
    return _SkeletonStylePickerCard(
      icon: LucideIcons.navigation,
      title: l10n.navbarStyle,
      currentLabel: options.firstWhere((o) => o.$1 == current).$2,
      count: options.length,
      labelAt: (i) => options[i].$2,
      selectedAt: (i) => options[i].$1 == current,
      onTapAt: (i) => ref
          .read(settingsProvider.notifier)
          .updateNavbarStyle(options[i].$1.name),
      previewAt: (i) => NavbarStyleSkeleton(
        style: options[i].$1,
        selected: options[i].$1 == current,
      ),
    );
  }
}

class ReorderNavbarTabsTile extends ConsumerWidget {
  const ReorderNavbarTabsTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return ListTile(
      leading: const Icon(LucideIcons.arrowUpDown),
      title: Text(l10n.reorderNavbarTabs, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(l10n.reorderNavbarTabsDesc, style: _tileSubtitleStyle()),
      ),
      trailing: const Icon(LucideIcons.chevronRight, color: Colors.white),
      onTap: () {
        AppHaptics.light();
        showNavbarOrderSheet(context);
      },
    );
  }
}

class SwipeToSwitchTabsTile extends ConsumerWidget {
  const SwipeToSwitchTabsTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(
      settingsProvider.select((s) => s.swipeToSwitchTabs),
    );
    final l10n = AppLocalizations.of(context)!;
    return SettingsSwitchTile(
      secondary: const Icon(LucideIcons.moveHorizontal),
      title: Text(l10n.swipeToSwitchTabs, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(l10n.swipeToSwitchTabsDesc, style: _tileSubtitleStyle()),
      ),
      value: value,
      onChanged: (v) =>
          ref.read(settingsProvider.notifier).updateSwipeToSwitchTabs(v),
    );
  }
}

class InfiniteTabSwipeTile extends ConsumerWidget {
  const InfiniteTabSwipeTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(settingsProvider.select((s) => s.infiniteTabSwipe));
    final l10n = AppLocalizations.of(context)!;
    return SettingsSwitchTile(
      secondary: const Icon(LucideIcons.infinity),
      title: Text(l10n.infiniteTabSwipe, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(l10n.infiniteTabSwipeDesc, style: _tileSubtitleStyle()),
      ),
      value: value,
      onChanged: (v) =>
          ref.read(settingsProvider.notifier).updateInfiniteTabSwipe(v),
    );
  }
}

class _SkeletonStylePickerCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String currentLabel;
  final int count;
  final String Function(int) labelAt;
  final bool Function(int) selectedAt;
  final ValueChanged<int> onTapAt;
  final Widget Function(int) previewAt;

  const _SkeletonStylePickerCard({
    required this.icon,
    required this.title,
    required this.currentLabel,
    required this.count,
    required this.labelAt,
    required this.selectedAt,
    required this.onTapAt,
    required this.previewAt,
  });

  @override
  Widget build(BuildContext context) {
    return SettingsPickerCard(
      title: title,
      value: currentLabel,
      child: SizedBox(
        height: 47,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.only(left: AppSpacing.s20),
          itemCount: count,
          separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.s11),
          itemBuilder: (context, i) => Semantics(
            button: true,
            selected: selectedAt(i),
            label: labelAt(i),
            child: GestureDetector(
              onTap: () {
                AppHaptics.selection();
                onTapAt(i);
              },
              child: SizedBox(width: 178, child: previewAt(i)),
            ),
          ),
        ),
      ),
    );
  }
}

/// Home screen icon (Android), Figma "iPhone 17 - 669": a card with the
/// current icon in a chip that opens a 4-wide grid. One launcher alias per
/// icon, switched over the launcher_icon channel (LauncherIcons.kt).
class AppIconTile extends StatefulWidget implements SettingsStandaloneCard {
  const AppIconTile({super.key});

  @override
  State<AppIconTile> createState() => _AppIconTileState();
}

class _AppIconTileState extends State<AppIconTile> {
  static const _channel = MethodChannel('com.looper.music/launcher_icon');
  // Ids match LauncherIcons.kt; previews in assets/icons/launcher/<id>.png.
  // One row per style (play, peek, headphones), each white, dark, lime,
  // red as in the design. Rows scroll sideways: add a style's new icons to
  // the end of its row.
  static const _rows = [
    ['light_play', 'dark_play', 'lime_play', 'red_play'],
    ['white_peek', 'dark_peek', 'lime_peek', 'red_peek'],
    [
      'white_headphones',
      'dark_headphones',
      'lime_headphones',
      'red_headphones',
    ],
    // Looper's earlier icons, oldest first.
    ['classic_note', 'classic_vinyl', 'classic_dark', 'classic_white'],
  ];
  // 'default' (the original icon) stays switchable in the manifest, but is
  // no longer offered.
  String _current = 'default';
  bool _open = false;

  @override
  void initState() {
    super.initState();
    _channel.invokeMethod<String>('getIcon').then((id) {
      if (mounted && id != null) setState(() => _current = id);
    }, onError: (_) {});
  }

  String _label(AppLocalizations l10n, String id) {
    if (id == 'default') return l10n.appIconDefault;
    if (id == 'classic_note') return l10n.appIconClassicNote;
    if (id == 'classic_vinyl') return l10n.appIconClassicVinyl;
    if (id == 'classic_dark') return l10n.appIconClassic(l10n.appIconDark);
    if (id == 'classic_white') return l10n.appIconClassic(l10n.appIconWhite);
    final color = switch (id.split('_').first) {
      'lime' => l10n.appIconLime,
      'white' || 'light' => l10n.appIconWhite,
      'red' => l10n.appIconRed,
      _ => l10n.appIconDark,
    };
    if (id.endsWith('headphones')) return l10n.appIconHeadphones(color);
    if (id.endsWith('play')) return l10n.appIconPlay(color);
    return color;
  }

  Future<void> _select(String id) async {
    if (id == _current) return;
    AppHaptics.selection();
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context)!;
    final previous = _current;
    setState(() => _current = id);
    try {
      await _channel.invokeMethod<void>('setIcon', {'id': id});
      messenger.showSnackBar(
        SnackBar(
          content: Text(l10n.appIconChanged),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (_) {
      if (mounted) setState(() => _current = previous);
    }
  }

  // These have a plain SVG, far smaller than a PNG. The rest stay PNG: their
  // art is missing or uses blur filters that flutter_svg doesn't draw.
  static const _svgIcons = {
    'dark_headphones',
    'dark_play',
    'lime_headphones',
    'lime_play',
    'red_headphones',
    'red_play',
  };

  Widget _icon(String id, double size, double radius) => ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: _svgIcons.contains(id)
        ? SvgPicture.asset(
            'assets/icons/launcher/$id.svg',
            width: size,
            height: size,
            fit: BoxFit.cover,
          )
        : Image.asset(
            'assets/icons/launcher/$id.png',
            width: size,
            height: size,
            fit: BoxFit.cover,
          ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    const duration = Duration(milliseconds: 220);
    return Material(
      color: kSettingsSubCard,
      borderRadius: BorderRadius.circular(AppRadius.xl),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            button: true,
            expanded: _open,
            label: '${l10n.appIcon}, ${_label(l10n, _current)}',
            excludeSemantics: true,
            child: InkWell(
              borderRadius: BorderRadius.circular(AppRadius.xl),
              onTap: () {
                AppHaptics.selection();
                setState(() => _open = !_open);
              },
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s22,
                  AppSpacing.s13,
                  AppSpacing.s13,
                  AppSpacing.s13,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.appIcon,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppFonts.settingsStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    // The current icon and a chevron, in a chip.
                    Container(
                      height: 42,
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.s8,
                        AppSpacing.s6,
                        AppSpacing.s10,
                        AppSpacing.s6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(AppRadius.ml),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _icon(_current, 30, 6),
                          const SizedBox(width: AppSpacing.s10),
                          AnimatedRotation(
                            turns: _open ? 0.5 : 0,
                            duration: duration,
                            curve: AppCurves.standard,
                            child: const Icon(
                              LucideIcons.chevronDown,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          AnimatedSize(
            duration: duration,
            curve: AppCurves.standard,
            alignment: Alignment.topCenter,
            child: !_open
                ? const SizedBox(width: double.infinity)
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        height: 1,
                        margin: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.s13,
                        ),
                        color: Colors.white.withValues(alpha: 0.04),
                      ),
                      const SizedBox(height: AppSpacing.s17),
                      for (final (r, row) in _rows.indexed) ...[
                        if (r > 0) const SizedBox(height: AppSpacing.s14),
                        SizedBox(
                          height: 50,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            physics: const LooperScrollPhysics(),
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.s22,
                            ),
                            itemCount: row.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 16.5),
                            itemBuilder: (context, i) {
                              final id = row[i];
                              return Semantics(
                                button: true,
                                selected: id == _current,
                                label: _label(l10n, id),
                                excludeSemantics: true,
                                child: GestureDetector(
                                  onTap: () => _select(id),
                                  child: Container(
                                    foregroundDecoration: id == _current
                                        ? BoxDecoration(
                                            border: Border.all(
                                              color: Colors.white,
                                              width: 2,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                          )
                                        : null,
                                    child: _icon(id, 50, 10),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                      const SizedBox(height: 29),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

/// Light frosted music bar background, as in 2.7.
class FrostedMusicBarTile extends ConsumerWidget {
  const FrostedMusicBarTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final l10n = AppLocalizations.of(context)!;
    return SettingsSwitchTile(
      secondary: const Icon(LucideIcons.snowflake),
      title: Text(l10n.frostedMusicBar, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(l10n.frostedMusicBarDesc, style: _tileSubtitleStyle()),
      ),
      value: settings.frostedMusicBarPref ?? AppDefaults.frostedMusicBar,
      onChanged: (value) {
        ref.read(settingsProvider.notifier).updateFrostedMusicBar(value);
      },
    );
  }
}

/// The fading blur under Home's pinned header at the status bar. Off: a
/// black fade instead.
class StatusBarBlurTile extends ConsumerWidget {
  const StatusBarBlurTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final l10n = AppLocalizations.of(context)!;
    return SettingsSwitchTile(
      secondary: const Icon(LucideIcons.panelTop),
      title: Text(l10n.statusBarBlur, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(l10n.statusBarBlurDesc, style: _tileSubtitleStyle()),
      ),
      value: settings.statusBarBlur,
      onChanged: (value) {
        ref.read(settingsProvider.notifier).updateStatusBarBlur(value);
      },
    );
  }
}

/// The blur behind scrolled page headers; its intensity slider sits under it.
class PageHeaderBlurTile extends ConsumerWidget {
  const PageHeaderBlurTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(settingsProvider.select((s) => s.pageHeaderBlur));
    final l10n = AppLocalizations.of(context)!;
    return SettingsSwitchTile(
      secondary: const Icon(LucideIcons.layoutTemplate),
      title: Text(l10n.blurIntensityHeaders, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(l10n.blurIntensityHeadersDesc, style: _tileSubtitleStyle()),
      ),
      value: value,
      onChanged: (value) {
        ref.read(settingsProvider.notifier).updatePageHeaderBlur(value);
      },
    );
  }
}

/// Dynamic Theming's art background on the player screen only. Hidden while
/// Dynamic Theming is on, which already gives the player that background.
class PlayerDynamicBackgroundTile extends ConsumerWidget {
  const PlayerDynamicBackgroundTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final l10n = AppLocalizations.of(context)!;
    return SettingsSwitchTile(
      secondary: const Icon(LucideIcons.image),
      title: Text(l10n.playerDynamicBackground, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(l10n.playerDynamicBackgroundDesc, style: _tileSubtitleStyle()),
      ),
      value: settings.playerDynamicBackground,
      onChanged: (value) {
        ref
            .read(settingsProvider.notifier)
            .updatePlayerDynamicBackground(value);
      },
    );
  }
}

class DynamicAccentColorTile extends ConsumerWidget {
  const DynamicAccentColorTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final settings = ref.watch(settingsProvider);
    return SettingsSwitchTile(
      secondary: const Icon(LucideIcons.paintBucket),
      title: Text(l10n.dynamicAccentColor, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(l10n.dynamicAccentColorDesc, style: _tileSubtitleStyle()),
      ),
      value: settings.dynamicAccentColor,
      onChanged: (value) {
        ref.read(settingsProvider.notifier).updateDynamicAccentColor(value);
      },
    );
  }
}

/// "Accent Vibrancy": how saturated the app accent is drawn. Previews the
/// colour live while dragging and applies it to the app when let go, since
/// recolouring the whole app on every step would stutter.
class AccentVibrancyTile extends ConsumerStatefulWidget
    implements SettingsStandaloneCard {
  const AccentVibrancyTile({super.key});

  @override
  ConsumerState<AccentVibrancyTile> createState() => _AccentVibrancyTileState();
}

class _AccentVibrancyTileState extends ConsumerState<AccentVibrancyTile> {
  double? _dragging;

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final l10n = AppLocalizations.of(context)!;
    final value = _dragging ?? settings.accentVibrancyValue;
    return SettingsSliderTile(
      icon: LucideIcons.droplet,
      title: l10n.accentVibrancy,
      subtitle: l10n.accentVibrancyDesc,
      value: value * 100,
      min: 0,
      max: 100,
      suffix: '%',
      onChanged: (v) => setState(() => _dragging = v / 100),
      onChangeEnd: (v) {
        ref.read(settingsProvider.notifier).updateAccentVibrancy(v / 100);
        setState(() => _dragging = null);
      },
    );
  }
}

class AccentColorTile extends ConsumerWidget {
  const AccentColorTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final l10n = AppLocalizations.of(context)!;
    return ListTile(
      title: Text(l10n.accentColor, style: _tileTitleStyle()),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ColorCircle(
            color: const Color(AppDefaults.accentColor),
            isSelected: settings.accentColor == AppDefaults.accentColor,
            onTap: () => ref
                .read(settingsProvider.notifier)
                .updateAccentColor(AppDefaults.accentColor),
          ),
          const SizedBox(width: AppSpacing.s8),
          ColorCircle(
            color: AppColors.green,
            isSelected: settings.accentColor == 0xFF41C25E,
            onTap: () => ref
                .read(settingsProvider.notifier)
                .updateAccentColor(0xFF41C25E),
          ),
          const SizedBox(width: AppSpacing.s8),
          ColorCircle(
            color: AppColors.goldPale,
            isSelected: settings.accentColor == 0xFFF7EAA6,
            onTap: () => ref
                .read(settingsProvider.notifier)
                .updateAccentColor(0xFFF7EAA6),
          ),
          const SizedBox(width: AppSpacing.s8),
          ColorCircle(
            color: Colors.blueAccent,
            isSelected: settings.accentColor == Colors.blueAccent.value,
            onTap: () => ref
                .read(settingsProvider.notifier)
                .updateAccentColor(Colors.blueAccent.value),
          ),
        ],
      ),
    );
  }
}

class CustomAccentColorTile extends ConsumerWidget {
  const CustomAccentColorTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final l10n = AppLocalizations.of(context)!;
    return ListTile(
      title: Text(l10n.customAccentColor, style: _tileTitleStyle()),
      subtitle: settingsDesc(
        context,
        Text(l10n.selectCustomColor, style: _tileSubtitleStyle()),
      ),
      trailing: ColorCircle(
        color: settings.accent,
        isSelected:
            settings.accentColor != AppDefaults.accentColor &&
            settings.accentColor != 0xFF41C25E &&
            settings.accentColor != 0xFFF7EAA6 &&
            settings.accentColor != Colors.blueAccent.value,
        onTap: () => showCustomColorPicker(context, ref, settings.accent),
      ),
      onTap: () => showCustomColorPicker(context, ref, settings.accent),
    );
  }
}

/// Whole-app scale (UiScaleSteps). Saved only when the drag ends: applying
/// it live would resize the slider under the finger.
class UiScaleTile extends ConsumerStatefulWidget
    implements SettingsStandaloneCard {
  const UiScaleTile({super.key});

  @override
  ConsumerState<UiScaleTile> createState() => _UiScaleTileState();
}

class _UiScaleTileState extends ConsumerState<UiScaleTile> {
  double? _dragging;

  @override
  Widget build(BuildContext context) {
    final saved = UiScaleSteps.normalize(
      ref.watch(settingsProvider.select((s) => s.desktopUiScale)),
    );
    final steps = UiScaleSteps.steps;
    final l10n = AppLocalizations.of(context)!;
    return SettingsSliderTile(
      icon: LucideIcons.scaling,
      title: l10n.uiScale,
      subtitle: l10n.uiScaleDesc,
      value: (_dragging ?? saved) * 100,
      min: steps.first * 100,
      max: steps.last * 100,
      divisions: steps.length - 1,
      suffix: '%',
      onChanged: (v) => setState(() => _dragging = v / 100),
      onChangeEnd: (v) {
        setState(() => _dragging = null);
        ref.read(settingsProvider.notifier).updateDesktopUiScale(v / 100);
      },
    );
  }
}
