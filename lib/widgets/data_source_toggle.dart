import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/health_providers.dart';
import '../theme/tokens.dart';

/// Top-right AppBar action to switch the screen's data between real Health
/// Connect data and sample data. Shown on both the Dashboard and Insights so a
/// granted user can preview sample data (and switch back) at any time.
class DataSourceToggle extends ConsumerWidget {
  const DataSourceToggle({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isSample = ref.watch(sampleModeProvider);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Insets.sm),
      // Bound the width so the label never crowds the AppBar title on small
      // screens; the FittedBox scales the text down to fit instead.
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 180),
        child: FilledButton.tonal(
          onPressed: ref.read(sampleModeProvider.notifier).toggle,
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: Insets.md),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            textStyle: Theme.of(context).textTheme.labelLarge,
          ),
          // Label the action, not the current state: tapping does what it says.
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child:
                Text(isSample ? 'Toggle to live data' : 'Toggle to sample data'),
          ),
        ),
      ),
    );
  }
}
