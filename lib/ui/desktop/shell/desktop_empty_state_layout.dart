import 'package:flutter/material.dart';

/// Keeps empty cards centred and clear of the desktop panel dividers.
class DesktopEmptyStateLayout extends StatelessWidget {
  const DesktopEmptyStateLayout({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Center(
        child: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 608),
            child: child,
          ),
        ),
      ),
    );
  }
}
