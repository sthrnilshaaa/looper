import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:looper_player/core/services/haptics/app_haptics.dart';
import 'package:looper_player/core/theme/app_tokens.dart';
import 'package:looper_player/core/utils/l10n.dart';
import 'package:looper_player/core/utils/motion.dart';
import 'package:looper_player/core/utils/responsive.dart';
import 'package:looper_player/features/connect/presentation/connect_ui.dart';
import 'package:looper_player/ui/widgets/sheets/sheet_drag_handle.dart';

/// As a [SnackBar.duration]: the user has to decide, so it stays until then.
const kNoticeStays = Duration(days: 1);

/// Turns every snackbar of the app into a small sheet from the bottom, in the
/// look of the Connect confirmation. Call sites keep using
/// `ScaffoldMessenger.of(context).showSnackBar`:
///
/// - only a text: a small card above the navbar and the mini player, which
///   stay usable; leaves by itself, or with a tap;
/// - an error, or with an action (Undo): has "Dismiss" and stays at least 8 s;
/// - an action and [kNoticeStays]: stays until the user picks.
class NoticeMessenger extends ScaffoldMessenger {
  const NoticeMessenger({super.key, required super.child});

  @override
  ScaffoldMessengerState createState() => NoticeMessengerState();
}

class NoticeMessengerState extends ScaffoldMessengerState {
  static const _readable = Duration(seconds: 8);

  @override
  ScaffoldFeatureController<SnackBar, SnackBarClosedReason> showSnackBar(
    SnackBar snackBar, {
    AnimationStyle? snackBarAnimationStyle,
    bool isError = false,
  }) {
    final error = isError || _isRed(snackBar.backgroundColor);
    final action = snackBar.action;
    final buttons = error || action != null;
    final stays = action != null && snackBar.duration >= kNoticeStays;
    return super.showSnackBar(
      SnackBar(
        key: snackBar.key,
        // AndroidMainScreen provides the inset above the navbar and player.
        behavior: SnackBarBehavior.floating,
        backgroundColor: buttons ? AppColors.sheet : ConnectColors.card,
        elevation: 0,
        padding: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xxl),
          side: const BorderSide(color: ConnectColors.outline),
        ),
        clipBehavior: Clip.antiAlias,
        persist: stays,
        duration: buttons && snackBar.duration < _readable
            ? _readable
            : snackBar.duration,
        onVisible: snackBar.onVisible,
        content: _Notice(
          content: snackBar.content,
          action: action,
          isError: error,
          hasButtons: buttons,
          onClose: (reason) => hideCurrentSnackBar(reason: reason),
        ),
      ),
      snackBarAnimationStyle:
          snackBarAnimationStyle ??
          AnimationStyle(
            duration: Motion.reduced
                ? AppDurations.short2
                : AppDurations.medium3,
            reverseDuration: Motion.reduced
                ? AppDurations.short2
                : AppDurations.medium1,
          ),
    );
  }

  /// The colour call sites gave their errors before.
  static bool _isRed(Color? c) =>
      c != null && c.r > 0.4 && c.r > c.g * 2 && c.r > c.b * 2;
}

class _Notice extends StatefulWidget {
  const _Notice({
    required this.content,
    required this.action,
    required this.isError,
    required this.hasButtons,
    required this.onClose,
  });

  final Widget content;
  final SnackBarAction? action;
  final bool isError;
  final bool hasButtons;
  final ValueChanged<SnackBarClosedReason> onClose;

  @override
  State<_Notice> createState() => _NoticeState();
}

class _NoticeState extends State<_Notice> {
  bool _closed = false;

  void _close(SnackBarClosedReason reason) {
    if (_closed) return; // A second tap while it slides away.
    _closed = true;
    if (reason == SnackBarClosedReason.action) widget.action!.onPressed();
    widget.onClose(reason);
  }

  @override
  Widget build(BuildContext context) {
    final action = widget.action;
    if (!widget.hasButtons) {
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _close(SnackBarClosedReason.dismiss),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s20,
            vertical: AppSpacing.s16,
          ),
          child: widget.content,
        ),
      );
    }
    final landscape = Responsive.isLandscape(MediaQuery.sizeOf(context));
    final card = Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s20,
        vertical: AppSpacing.s16,
      ),
      decoration: BoxDecoration(
        color: ConnectColors.card,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          if (widget.isError) ...[
            const Icon(
              Icons.priority_high_rounded,
              size: 18,
              color: Color(0xFFFF8A8A),
            ),
            const SizedBox(width: AppSpacing.s12),
          ],
          Expanded(child: widget.content),
        ],
      ),
    );
    return Align(
      alignment: Alignment.bottomCenter,
      heightFactor: 1,
      child: ConstrainedBox(
        // As wide as the sheets are in landscape.
        constraints: BoxConstraints(
          maxWidth: landscape ? 480 : double.infinity,
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            19,
            AppSpacing.s15,
            18,
            math.max(
              AppSpacing.s8,
              AppSpacing.s20 - MediaQuery.viewPaddingOf(context).bottom,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SheetDragHandle(color: ConnectColors.handle),
              const SizedBox(height: AppSpacing.s20),
              card,
              const SizedBox(height: AppSpacing.s16),
              Row(
                children: [
                  Expanded(
                    flex: 117,
                    child: ConnectButton(
                      label: context.l10n.dismiss,
                      primary: false,
                      onPressed: () => _close(SnackBarClosedReason.dismiss),
                    ),
                  ),
                  if (action != null) ...[
                    const SizedBox(width: AppSpacing.s12),
                    Expanded(
                      flex: 236,
                      child: ConnectButton(
                        label: action.label,
                        onPressed: () => _close(SnackBarClosedReason.action),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
