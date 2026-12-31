import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:looper_player/core/theme/app_fonts.dart';
import 'package:looper_player/core/theme/app_tokens.dart';
import 'package:looper_player/core/utils/l10n.dart';
import 'package:looper_player/features/settings/presentation/widgets/settings_widgets.dart';
import 'package:looper_player/ui/widgets/sheets/app_bottom_sheet.dart';

import 'connect_ui.dart';
import 'package:looper_player/ui/widgets/sheets/sheet_backdrop.dart';

Future<T?> _show<T>(BuildContext context, Widget sheet) =>
    showModalBottomSheet<T>(
      context: context,
      useRootNavigator: true,
      routeSettings: const RouteSettings(name: SheetBackdrop.holdStill),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => sheet,
    );

/// Asks for one line of text, or a 6-digit PIN when [pin] is set. Null when
/// dismissed.
Future<String?> showConnectInputSheet(
  BuildContext context, {
  required String title,
  required String subtitle,
  required String action,
  String initial = '',
  String hint = '',
  bool pin = false,
}) => _show<String>(
  context,
  _InputSheet(
    title: title,
    subtitle: subtitle,
    action: action,
    initial: initial,
    hint: hint,
    pin: pin,
  ),
);

Future<bool> showConnectConfirmSheet(
  BuildContext context, {
  required String title,
  required String subtitle,
  required String action,
}) async =>
    await _show<bool>(
      context,
      Builder(
        builder: (context) => _SheetFrame(
          title: title,
          subtitle: subtitle,
          action: action,
          onAction: () => Navigator.pop(context, true),
        ),
      ),
    ) ??
    false;

class _SheetFrame extends StatelessWidget {
  const _SheetFrame({
    required this.title,
    required this.subtitle,
    required this.action,
    required this.onAction,
    this.child,
  });

  final String title;
  final String subtitle;
  final String action;
  final VoidCallback? onAction;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final sheet = AppBottomSheetContainer(
      child: Theme(
        data: settingsTheme(Theme.of(context)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: AppFonts.settingsStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.s6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: kSettingsRowSubtitle,
            ),
            if (child != null) ...[
              const SizedBox(height: AppSpacing.s20),
              Material(type: MaterialType.transparency, child: child),
            ],
            const SizedBox(height: AppSpacing.s20),
            ConnectButton(label: action, onPressed: onAction),
            const SizedBox(height: AppSpacing.s10),
            ConnectButton(
              label: context.l10n.cancel,
              primary: false,
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
    // In a Builder, so the keyboard's frames don't rebuild the sheet.
    return Builder(
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: sheet,
      ),
    );
  }
}

class _InputSheet extends StatefulWidget {
  const _InputSheet({
    required this.title,
    required this.subtitle,
    required this.action,
    required this.initial,
    required this.hint,
    required this.pin,
  });

  final String title;
  final String subtitle;
  final String action;
  final String initial;
  final String hint;
  final bool pin;

  @override
  State<_InputSheet> createState() => _InputSheetState();
}

class _InputSheetState extends State<_InputSheet> {
  late final _controller = TextEditingController(text: widget.initial);

  bool get _ready => !widget.pin || _controller.text.length == 6;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (_ready) Navigator.pop(context, _controller.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final pin = widget.pin;
    final style = AppFonts.settingsStyle(
      color: Colors.white,
      fontSize: pin ? 30 : 17,
      fontWeight: pin ? FontWeight.w700 : FontWeight.w500,
    ).copyWith(letterSpacing: pin ? 10 : null);
    return _SheetFrame(
      title: widget.title,
      subtitle: widget.subtitle,
      action: widget.action,
      onAction: _ready ? _submit : null,
      child: TextField(
        controller: _controller,
        autofocus: true,
        keyboardType: pin ? TextInputType.number : TextInputType.url,
        maxLength: pin ? 6 : null,
        textAlign: TextAlign.center,
        inputFormatters: [if (pin) FilteringTextInputFormatter.digitsOnly],
        style: style,
        cursorColor: Colors.white,
        decoration: InputDecoration(
          counterText: '',
          filled: true,
          fillColor: AppColors.sheetCard,
          hintText: pin ? '••••••' : widget.hint,
          hintStyle: style.copyWith(color: Colors.white24),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            borderSide: BorderSide.none,
          ),
        ),
        onChanged: (_) => setState(() {}),
        onSubmitted: (_) => _submit(),
      ),
    );
  }
}
