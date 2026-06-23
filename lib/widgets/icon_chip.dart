import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// A small tinted square holding an accent-colored icon — the visual marker for
/// a metric (steps, sleep, …). Shared by the metric cards and the step hero.
class IconChip extends StatelessWidget {
  const IconChip({super.key, required this.icon, required this.accent});

  final IconData icon;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(Insets.sm),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(Radii.chip),
      ),
      child: Icon(icon, color: accent, size: 22),
    );
  }
}
