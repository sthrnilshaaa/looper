import 'package:looper_player/core/motion/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_hsvcolor_picker/flutter_hsvcolor_picker.dart';
import 'package:looper_player/core/theme/app_fonts.dart';
import 'package:looper_player/core/services/storage/db_service.dart';
import 'package:looper_player/features/settings/presentation/providers/settings_notifier.dart';
import 'package:looper_player/l10n/app_localizations.dart';
import 'package:looper_player/features/settings/domain/home_order.dart';
import 'package:looper_player/ui/widgets/sheets/app_bottom_sheet.dart';
import 'package:looper_player/ui/widgets/sheets/reorder_menu_sheet.dart';
import 'package:looper_player/core/services/haptics/app_haptics.dart';

void showCustomColorPicker(
  BuildContext context,
  WidgetRef ref,
  Color initialColor,
) {
  showModalBottomSheet(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setModalState) {
          final l10n = AppLocalizations.of(context)!;
          final currentAccent = ref.watch(settingsProvider).accentColor;
          return AppBottomSheetContainer(
            height: 650,
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l10n.customAccentColor,
                      style: AppFonts.settingsStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: Color(currentAccent),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Flexible(
                  child: SingleChildScrollView(
                    child: ColorPicker(
                      color: Color(currentAccent),
                      onChanged: (color) {
                        ref
                            .read(settingsProvider.notifier)
                            .updateAccentColor(color.toARGB32());
                        setModalState(() {});
                      },
                      initialPicker: Picker.paletteHue,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () {
                        AppHaptics.medium();
                        Navigator.pop(context);
                      },
                      child: Text(
                        l10n.done,
                        style: AppFonts.settingsStyle(
                          color: Color(currentAccent),
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      );
    },
  );
}

void showReorderBottomSheet(
  BuildContext context,
  WidgetRef ref,
  AppSettings settings,
) {
  showModalBottomSheet(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black54,
    builder: (context) => const ReorderDashboardSectionsSheet(),
  );
}

class ReorderDashboardSectionsSheet extends ConsumerStatefulWidget {
  const ReorderDashboardSectionsSheet({super.key});

  @override
  ConsumerState<ReorderDashboardSectionsSheet> createState() =>
      _ReorderDashboardSectionsSheetState();
}

class _ReorderDashboardSectionsSheetState
    extends ConsumerState<ReorderDashboardSectionsSheet> {
  late List<String> _currentOrder;

  @override
  void initState() {
    super.initState();
    final settings = ref.read(settingsProvider);
    final savedOrder = settings.homeSectionOrder.isEmpty
        ? AppSettings.defaultHomeSectionOrder
        : settings.homeSectionOrder;
    _currentOrder = [...savedOrder];
  }

  void _onReorder(int oldIndex, int newIndex) {
    AppHaptics.light();
    setState(() {
      if (oldIndex < newIndex) {
        newIndex -= 1;
      }
      final String item = _currentOrder.removeAt(oldIndex);
      _currentOrder.insert(newIndex, item);
    });

    final currentSettings = ref.read(settingsProvider);
    final savedOrder = currentSettings.homeSectionOrder.isEmpty
        ? AppSettings.defaultHomeSectionOrder
        : currentSettings.homeSectionOrder;
    ref
        .read(settingsProvider.notifier)
        .updateHomeSectionOrder(mergeHomeOrder(savedOrder, _currentOrder));
  }

  void _resetToDefault() {
    final defaultOrder = [...AppSettings.defaultHomeSectionOrder];
    setState(() => _currentOrder = [...defaultOrder]);
    ref.read(settingsProvider.notifier).updateHomeSectionOrder(defaultOrder);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ReorderMenuSheet(
      title: l10n.reorderDashboardSections,
      subtitle: l10n.reorderDashboardSectionsDesc,
      resetLabel: l10n.reset,
      onReset: _resetToDefault,
      onReorder: _onReorder,
      maxHeightFactor: 0.85,
      items: [
        for (final key in _currentOrder)
          () {
            final (:title, description: desc, :icon) = homeRowInfo(key, l10n);
            return ReorderMenuItem(
              id: key,
              label: title,
              subtitle: desc,
              leading: Icon(icon, color: Colors.white, size: 18),
            );
          }(),
      ],
    );
  }
}

void showClearDialog(BuildContext context, AppLocalizations l10n) {
  showTaskDialog(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: const Color(0xFF1A1A1A),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(
        l10n.resetLibrary,
        style: AppFonts.settingsStyle(color: Colors.white),
      ),
      content: Text(
        l10n.resetLibraryConfirmNew,
        style: AppFonts.settingsStyle(color: Colors.white70),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(
            l10n.cancel,
            style: AppFonts.settingsStyle(color: Colors.white38),
          ),
        ),
        TextButton(
          onPressed: () async {
            await DbService.isar.writeTxn(() async {
              await DbService.isar.songs.clear();
              await DbService.isar.albums.clear();
              await DbService.isar.artists.clear();
            });
            if (context.mounted) {
              Navigator.pop(context);
            }
          },
          child: Text(
            l10n.clear,
            style: AppFonts.settingsStyle(color: Colors.redAccent),
          ),
        ),
      ],
    ),
  );
}
