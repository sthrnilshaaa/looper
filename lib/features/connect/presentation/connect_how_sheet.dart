import 'package:flutter/material.dart';
import 'package:looper_player/core/theme/app_tokens.dart';
import 'package:looper_player/core/utils/l10n.dart';
import 'package:looper_player/ui/widgets/sheets/app_bottom_sheet.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'connect_pair_sheet.dart';
import 'connect_ui.dart';

/// Says how the chat works and what keeps it private. Every line must stay
/// true to the code: change them together.
Future<void> showConnectHowSheet(BuildContext context) => _show<void>(
  context,
  (context) {
    final l10n = context.l10n;
    return [
      ConnectSheetTitle(
        title: l10n.connectChatHowTitle,
        subtitle: l10n.connectChatHowText,
      ),
      const SizedBox(height: AppSpacing.s16),
      const _Between(),
      const SizedBox(height: AppSpacing.s16),
      _Points([
        (LucideIcons.link2, l10n.connectHowServer, l10n.connectHowServerText),
        (LucideIcons.userCheck, l10n.connectHowWho, l10n.connectHowWhoText),
        (
          LucideIcons.smartphone,
          l10n.connectHowSaved,
          l10n.connectHowSavedText,
        ),
        (LucideIcons.wifi, l10n.connectHowWifi, l10n.connectHowWifiText),
      ]),
    ];
  },
  (context) => [
    ConnectButton(
      label: context.l10n.gotIt,
      onPressed: () => Navigator.pop(context),
    ),
  ],
);

/// [body] scrolls where the screen is too short; [buttons] stay in sight.
Future<T?> _show<T>(
  BuildContext context,
  List<Widget> Function(BuildContext context) body,
  List<Widget> Function(BuildContext context) buttons,
) => showModalBottomSheet<T>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  useSafeArea: true,
  backgroundColor: Colors.transparent,
  builder: (context) => AppBottomSheetContainer(
    overrideUseBlur: false,
    color: ConnectColors.sheet,
    handleColor: ConnectColors.handle,
    child: ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.8,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: body(context),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.s20),
          ...buttons(context),
        ],
      ),
    ),
  ),
);

class _Points extends StatelessWidget {
  const _Points(this.points);

  final List<(IconData, String, String)> points;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: ConnectColors.card,
      borderRadius: BorderRadius.circular(15),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s6),
      child: Column(
        children: [
          for (final (icon, title, text) in points)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s14,
                vertical: AppSpacing.s10,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ConnectDeviceBadge(icon: icon, size: 36),
                  const SizedBox(width: AppSpacing.s12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: connectTitleStyle),
                        const SizedBox(height: AppSpacing.s4),
                        Text(
                          text,
                          style: connectSubtitleStyle.copyWith(
                            color: Colors.white.withValues(alpha: 0.6),
                            height: 19 / 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    ),
  );
}

/// Two phones and a line from one to the other, with nothing in between.
class _Between extends StatelessWidget {
  const _Between();

  @override
  Widget build(BuildContext context) {
    Widget phone(String name) => SizedBox(
      width: 96,
      child: Column(
        children: [
          const Icon(LucideIcons.smartphone, size: 26, color: Colors.white),
          const SizedBox(height: AppSpacing.s4),
          Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: connectSubtitleStyle,
          ),
        ],
      ),
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        phone(context.l10n.connectChatYou),
        Padding(
          padding: const EdgeInsets.only(top: AppSpacing.s12),
          child: Row(
            children: [
              for (var i = 0; i < 9; i++)
                Container(
                  width: 6,
                  height: 2,
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  color: ConnectColors.online,
                ),
            ],
          ),
        ),
        phone(context.l10n.connectChatHowFriend),
      ],
    );
  }
}
