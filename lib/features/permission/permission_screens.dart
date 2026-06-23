import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/health_providers.dart';
import '../../theme/tokens.dart';

class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _GateScaffold(
      icon: Icons.favorite_outline,
      title: 'Connect your health data',
      message:
          'Healthify reads your steps and sleep from Health Connect to show '
          'your daily activity and weekly insights. Your data stays on your device.',
      actions: [
        FilledButton(
          onPressed: () => ref.read(permissionControllerProvider.notifier).request(),
          child: const Text('Connect Health Connect'),
        ),
      ],
    );
  }
}

class DeniedScreen extends ConsumerWidget {
  const DeniedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _GateScaffold(
      icon: Icons.lock_outline,
      title: 'Permission needed',
      message:
          'Healthify needs access to your steps and sleep. Grant it in Health '
          'Connect, or preview the app with sample data.',
      actions: [
        FilledButton(
          onPressed: () async {
            final opened =
                await ref.read(permissionControllerProvider.notifier).openSettings();
            if (!opened && context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Open Health Connect and allow Healthify to read Steps and Sleep.',
                  ),
                ),
              );
            }
          },
          child: const Text('Grant access'),
        ),
        TextButton(
          onPressed: ref.read(sampleModeProvider.notifier).enable,
          child: const Text('Preview with sample data'),
        ),
      ],
    );
  }
}

class UnavailableScreen extends ConsumerWidget {
  const UnavailableScreen({super.key, required this.canInstall});

  final bool canInstall;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(permissionControllerProvider.notifier);
    return _GateScaffold(
      icon: Icons.health_and_safety_outlined,
      title: 'Health Connect not available',
      message: canInstall
          ? 'Install or update Health Connect to read your steps and sleep, '
              'or preview the app with sample data.'
          : "Health Connect isn't supported on this device. You can still "
              'preview the app with sample data.',
      actions: [
        if (canInstall) ...[
          FilledButton(
            onPressed: controller.install,
            child: const Text('Install Health Connect'),
          ),
          OutlinedButton(
            onPressed: controller.recheck,
            child: const Text("I've installed it — check again"),
          ),
        ],
        TextButton(
          onPressed: ref.read(sampleModeProvider.notifier).enable,
          child: const Text('Preview with sample data'),
        ),
      ],
    );
  }
}

class _GateScaffold extends StatelessWidget {
  const _GateScaffold({
    required this.icon,
    required this.title,
    required this.message,
    required this.actions,
  });

  final IconData icon;
  final String title;
  final String message;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(Insets.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(icon, size: 56, color: scheme.primary),
                  const SizedBox(height: Insets.lg),
                  Text(title, style: text.headlineSmall, textAlign: TextAlign.center),
                  const SizedBox(height: Insets.sm),
                  Text(
                    message,
                    style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: Insets.xl),
                  for (var i = 0; i < actions.length; i++) ...[
                    if (i > 0) const SizedBox(height: Insets.sm),
                    actions[i],
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
