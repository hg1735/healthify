import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../theme/tokens.dart';

/// A single shimmering placeholder block matching a card silhouette.
class SkeletonBox extends StatelessWidget {
  const SkeletonBox({super.key, this.height = 132, this.width = double.infinity});

  final double height;
  final double width;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Shimmer.fromColors(
      baseColor: scheme.surfaceContainerHighest,
      highlightColor: scheme.surfaceContainerLow,
      child: Container(
        height: height,
        width: width,
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(Radii.card),
        ),
      ),
    );
  }
}

/// Dashboard's shape while loading: hero + two metric cards.
class DashboardSkeleton extends StatelessWidget {
  const DashboardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(Insets.md),
      children: const [
        SkeletonBox(height: 220),
        SizedBox(height: Insets.md),
        SkeletonBox(),
        SizedBox(height: Insets.md),
        SkeletonBox(),
      ],
    );
  }
}

/// Insights' shape while loading: two averages + a chart.
class InsightsSkeleton extends StatelessWidget {
  const InsightsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(Insets.md),
      children: const [
        Row(
          children: [
            Expanded(child: SkeletonBox(height: 110)),
            SizedBox(width: Insets.md),
            Expanded(child: SkeletonBox(height: 110)),
          ],
        ),
        SizedBox(height: Insets.md),
        SkeletonBox(height: 96),
        SizedBox(height: Insets.md),
        SkeletonBox(height: 220),
      ],
    );
  }
}
