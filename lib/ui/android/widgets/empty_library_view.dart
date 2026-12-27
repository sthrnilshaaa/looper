import 'package:flutter/material.dart';
import 'package:looper_player/core/utils/ui_utils.dart';
import 'package:looper_player/ui/widgets/common/app_loading_indicator.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:looper_player/features/library/presentation/providers/library/library_notifier.dart';
import 'package:looper_player/features/settings/presentation/providers/settings_notifier.dart';
import 'package:looper_player/core/theme/app_fonts.dart';
import 'package:looper_player/l10n/app_localizations.dart';
import 'package:looper_player/ui/widgets/common/folder_picker_helper.dart';
import 'premium_section.dart';
import 'package:looper_player/core/services/haptics/app_haptics.dart';

class EmptyLibraryView extends ConsumerWidget {
  final String title;
  final bool compactActions;

  const EmptyLibraryView({
    super.key,
    required this.title,
    this.compactActions = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final library = ref.watch(libraryProvider);
    final settings = ref.watch(settingsProvider);
    final isScanning = library.isScanning;
    final l10n = AppLocalizations.of(context)!;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: PremiumSection(
          borderRadius: BorderRadius.circular(UiUtils.cardCorner(24)),
          useBlur: true,
          // Static background behind it: a live blur looks the same.
          forceNoBlur: true,
          useExpanded: false,
          padding: EdgeInsets.symmetric(
            vertical: compactActions ? 28 : 40,
            horizontal: 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Icon or scanning animation
              if (isScanning)
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: settings.accent.withValues(alpha: 0.06),
                  ),
                  child: const AppLoadingIndicator(size: 96),
                )
              else
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.02),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.04),
                      width: 1.5,
                    ),
                  ),
                  child: Icon(
                    LucideIcons.music,
                    size: 48,
                    color: settings.accent.withValues(alpha: 0.8),
                  ),
                ),
              const SizedBox(height: 24),

              // Title
              Text(
                isScanning ? l10n.scanningStorage : title.toUpperCase(),
                textAlign: TextAlign.center,
                style: AppFonts.jostStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 12),

              // Subtitle
              Text(
                isScanning ? l10n.scanningStorageDesc : l10n.emptyLibraryDesc,
                textAlign: TextAlign.center,
                style: AppFonts.jostStyle(
                  fontSize: 13,
                  color: Colors.white.withValues(alpha: 0.4),
                  height: 1.5,
                ),
              ),
              SizedBox(height: compactActions ? 24 : 36),

              // Actions
              if (!isScanning) ...[
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    // Primary Action: Scan Storage
                    _EmptyActionButton(
                      onPressed: () {
                        AppHaptics.medium();
                        ref.read(libraryProvider.notifier).scanSavedFolders();
                      },
                      label: l10n.scanForMusic,
                      icon: LucideIcons.searchCode,
                      compact: compactActions,
                      isPrimary: true,
                      accentColor: settings.accent,
                    ),
                    // Secondary Action: Select Folder
                    _EmptyActionButton(
                      onPressed: () async {
                        AppHaptics.light();
                        await FolderPickerHelper.pickFolder(context, ref);
                      },
                      label: l10n.selectCustomFolder,
                      icon: LucideIcons.folderPlus,
                      compact: compactActions,
                      isPrimary: false,
                      accentColor: settings.accent,
                    ),
                  ],
                ),
              ] else ...[
                // Loading indicator auxiliary status
                Text(
                  l10n.scanningInBackground,
                  style: AppFonts.jostStyle(
                    fontSize: 12,
                    fontStyle: FontStyle.italic,
                    color: Colors.white.withValues(alpha: 0.3),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyActionButton extends StatelessWidget {
  final VoidCallback onPressed;
  final String label;
  final IconData icon;
  final bool isPrimary;
  final bool compact;
  final Color accentColor;

  const _EmptyActionButton({
    required this.onPressed,
    required this.label,
    required this.icon,
    required this.isPrimary,
    required this.compact,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: compact ? null : double.infinity,
      height: 48,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: isPrimary
            ? LinearGradient(
                colors: [accentColor, accentColor.withValues(alpha: 0.75)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null,
        color: isPrimary ? null : Colors.white.withValues(alpha: 0.03),
        border: isPrimary
            ? null
            : Border.all(color: Colors.white.withValues(alpha: 0.08), width: 1),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: compact ? 18 : 0),
            child: Row(
              mainAxisSize: compact ? MainAxisSize.min : MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  color: isPrimary ? Colors.black : Colors.white70,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: AppFonts.jostStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: isPrimary ? Colors.black : Colors.white,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
