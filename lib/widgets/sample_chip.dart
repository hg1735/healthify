import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// Small honesty pill shown whenever a value is backed by mock/sample data.
class SampleChip extends StatelessWidget {
  const SampleChip({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme.labelSmall;
    return Semantics(
      label: 'Showing sample data',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: Insets.sm, vertical: 3),
        decoration: BoxDecoration(
          color: MetricColors.caution.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(Radii.chip),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.science_outlined, size: 14, color: MetricColors.caution),
            const SizedBox(width: Insets.xs),
            // Flexible so the pill never overflows a tight space (small screens
            // or large text scale); the label ellipsizes instead.
            Flexible(
              child: Text(
                'Sample data',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                softWrap: false,
                style: text?.copyWith(
                  color: MetricColors.caution,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
