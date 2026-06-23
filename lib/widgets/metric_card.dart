import 'package:flutter/material.dart';

import '../theme/tokens.dart';
import 'icon_chip.dart';

/// Metric card: icon, label, big value, optional footer. Only icon uses accent.
class MetricCard extends StatelessWidget {
  const MetricCard({
    super.key,
    required this.icon,
    required this.accent,
    required this.label,
    required this.value,
    this.suffix,
    this.footer,
    this.semanticsValue,
    this.iconLeading = false,
  });

  final IconData icon;
  final Color accent;
  final String label;
  final String value;
  final String? suffix;
  final Widget? footer;
  final String? semanticsValue;

  /// When true, lays the card out as a row — the icon on the left, vertically
  /// aligned with the label + value which are centered beside it. Default is the
  /// stacked layout (icon on top, content left-aligned).
  final bool iconLeading;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    final content = <Widget>[
      Text(
        label,
        textAlign: iconLeading ? TextAlign.center : TextAlign.start,
        style: text.labelLarge?.copyWith(color: scheme.onSurfaceVariant),
      ),
      const SizedBox(height: Insets.xs),
      // Scale down so long numbers don't overflow in narrow cards.
      FittedBox(
        fit: BoxFit.scaleDown,
        alignment: iconLeading ? Alignment.center : Alignment.centerLeft,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(value, style: text.displaySmall, maxLines: 1),
            if (suffix != null) ...[
              const SizedBox(width: Insets.xs),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  suffix!,
                  style: text.titleMedium?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ),
            ],
          ],
        ),
      ),
      if (footer != null) ...[
        const SizedBox(height: Insets.sm),
        DefaultTextStyle.merge(
          style: text.bodyMedium!.copyWith(color: scheme.onSurfaceVariant),
          child: footer!,
        ),
      ],
    ];

    final Widget body = iconLeading
        // Content centered with icon left-aligned, vertically centered.
        ? Stack(
            children: [
              SizedBox(
                width: double.infinity,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: content,
                ),
              ),
              Positioned.fill(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: IconChip(icon: icon, accent: accent),
                ),
              ),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconChip(icon: icon, accent: accent),
              const SizedBox(height: Insets.md),
              ...content,
            ],
          );

    return Semantics(
      label: semanticsValue ?? '$label: $value ${suffix ?? ''}'.trim(),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(Insets.lg),
          child: body,
        ),
      ),
    );
  }
}