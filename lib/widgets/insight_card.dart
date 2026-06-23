import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// Sentence-first card for the Insights screen: a tinted icon, a small category
/// label, and the finding itself as the focal text ([child] so callers can bold
/// parts with RichText).
class InsightCard extends StatelessWidget {
  const InsightCard({
    super.key,
    required this.icon,
    required this.accent,
    required this.category,
    required this.child,
  });

  final IconData icon;
  final Color accent;
  final String category;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Insets.lg),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(Insets.sm),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(Radii.chip),
              ),
              child: Icon(icon, color: accent, size: 22),
            ),
            const SizedBox(width: Insets.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category.toUpperCase(),
                    style: text.labelSmall
                        ?.copyWith(color: scheme.onSurfaceVariant, letterSpacing: 0.6),
                  ),
                  const SizedBox(height: Insets.xs),
                  DefaultTextStyle.merge(
                    style: text.titleMedium!.copyWith(
                      fontWeight: FontWeight.w500,
                      height: 1.3,
                    ),
                    child: child,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
