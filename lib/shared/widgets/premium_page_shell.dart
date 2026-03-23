import 'package:flutter/material.dart';

import 'premium_backdrop.dart';

/// Provides the stacked premium backdrop and safe area wrapper used across tabs.
class PremiumPageShell extends StatelessWidget {
  const PremiumPageShell({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const PremiumBackdrop(),
        SafeArea(
          child: child,
        ),
      ],
    );
  }
}
