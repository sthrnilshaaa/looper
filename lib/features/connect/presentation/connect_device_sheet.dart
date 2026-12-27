import 'package:flutter/material.dart';
import 'package:looper_player/core/services/haptics/app_haptics.dart';
import 'package:looper_player/core/theme/app_tokens.dart';
import 'package:looper_player/core/utils/l10n.dart';
import 'package:looper_player/core/utils/motion.dart';
import 'package:looper_player/ui/widgets/sheets/app_bottom_sheet.dart';

import '../connect_runtime.dart';
import 'connect_pair_sheet.dart';
import 'connect_ui.dart';

/// What was chosen for a paired device; [mode] only for [setMode].
enum ConnectDeviceAction { setMode, connect, disconnect, unpair }

typedef ConnectDeviceChoice = ({
  ConnectDeviceAction action,
  ConnectDirection? mode,
});

/// The options of one paired device. Null when dismissed.
///
/// The modes show only for a device already in use ([mode] isn't null): one
/// that isn't has to accept an invite first.
Future<ConnectDeviceChoice?> showConnectDeviceSheet(
  BuildContext context, {
  required String name,
  required String status,
  required ConnectDirection? mode,
  required bool available,
}) => showModalBottomSheet<ConnectDeviceChoice>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  backgroundColor: Colors.transparent,
  builder: (context) {
    final l10n = context.l10n;
    void choose(ConnectDeviceAction action, [ConnectDirection? mode]) =>
        Navigator.pop(context, (action: action, mode: mode));
    final unpair = ConnectButton(
      label: l10n.connectUnpair,
      primary: false,
      onPressed: () => choose(ConnectDeviceAction.unpair),
    );
    return AppBottomSheetContainer(
      child: Flexible(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ConnectSheetTitle(
                title: name,
                subtitle: mode != null && available
                    ? l10n.connectChooseMode
                    : status,
              ),
              const SizedBox(height: AppSpacing.s20),
              if (mode != null && available)
                for (final option in const [
                  ConnectDirection.toThere,
                  ConnectDirection.toHere,
                  ConnectDirection.bothWays,
                ])
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.s8),
                    child: _ModeCard(
                      mode: option,
                      selected: option == mode,
                      onTap: () => choose(ConnectDeviceAction.setMode, option),
                    ),
                  ),
              if (mode == null && available) ...[
                ConnectButton(
                  label: l10n.connectConnect,
                  onPressed: () => choose(ConnectDeviceAction.connect),
                ),
                const SizedBox(height: AppSpacing.s10),
              ],
              const SizedBox(height: AppSpacing.s8),
              if (mode != null)
                Row(
                  children: [
                    Expanded(child: unpair),
                    const SizedBox(width: AppSpacing.s10),
                    Expanded(
                      child: ConnectButton(
                        label: l10n.connectDisconnect,
                        primary: false,
                        onPressed: () => choose(ConnectDeviceAction.disconnect),
                      ),
                    ),
                  ],
                )
              else
                unpair,
            ],
          ),
        ),
      ),
    );
  },
);

class _ModeCard extends StatelessWidget {
  const _ModeCard({
    required this.mode,
    required this.selected,
    required this.onTap,
  });

  final ConnectDirection mode;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final color = selected ? Colors.black : Colors.white;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? Colors.white : ConnectColors.card,
        borderRadius: BorderRadius.circular(AppRadius.xxl),
        clipBehavior: Clip.antiAlias,
        animationDuration: Motion.reducedOf(context)
            ? Duration.zero
            : AppDurations.short4,
        child: InkWell(
          onTap: () {
            AppHaptics.selection();
            onTap();
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s18,
              vertical: AppSpacing.s16,
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 48,
                  child: Text(
                    connectModeArrow(mode),
                    // The arrows show a direction between devices, not text.
                    textDirection: TextDirection.ltr,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    softWrap: false,
                    style: connectText(size: 18, color: color),
                  ),
                ),
                const SizedBox(width: AppSpacing.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        connectModeLabel(mode),
                        style: connectTitleStyle.copyWith(color: color),
                      ),
                      const SizedBox(height: AppSpacing.s2),
                      Text(
                        switch (mode) {
                          ConnectDirection.toThere => l10n.connectForwardHint,
                          ConnectDirection.toHere => l10n.connectCurrentHint,
                          ConnectDirection.bothWays => l10n.connectBothHint,
                        },
                        style: connectSubtitleStyle.copyWith(
                          color: selected ? AppColors.grey4D : null,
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
    );
  }
}
