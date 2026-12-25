import 'dart:async';

import 'package:flutter/material.dart';
import 'package:looper_player/core/theme/app_fonts.dart';
import 'package:looper_player/core/theme/app_tokens.dart';
import 'package:looper_player/ui/widgets/common/app_loading_indicator.dart';

/// The start-up spinner. When loading takes longer than [after] it says why
/// and offers a way on, so a failed load or a folder on a disconnected drive
/// can't leave a spinner forever.
class SlowLoadingIndicator extends StatefulWidget {
  const SlowLoadingIndicator({
    super.key,
    required this.message,
    required this.action,
    required this.onAction,
    this.after = const Duration(seconds: 12),
  });

  final String message;
  final String action;
  final VoidCallback onAction;
  final Duration after;

  @override
  State<SlowLoadingIndicator> createState() => _SlowLoadingIndicatorState();
}

class _SlowLoadingIndicatorState extends State<SlowLoadingIndicator> {
  Timer? _timer;
  bool _slow = false;

  @override
  void initState() {
    super.initState();
    _wait();
  }

  void _wait() {
    _timer?.cancel();
    _timer = Timer(widget.after, () => setState(() => _slow = true));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_slow) return const AppLoadingIndicator();
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const AppLoadingIndicator(),
          const SizedBox(height: AppSpacing.s16),
          Text(
            widget.message,
            textAlign: TextAlign.center,
            style: AppFonts.jostStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: AppSpacing.s12),
          TextButton(
            onPressed: () {
              setState(() => _slow = false);
              _wait();
              widget.onAction();
            },
            child: Text(widget.action),
          ),
        ],
      ),
    );
  }
}
