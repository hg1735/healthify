import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/tokens.dart';
import '../utils/formatters.dart';

/// Hero element: a circular progress ring for today's steps vs a goal.
class StepRing extends StatelessWidget {
  const StepRing({super.key, required this.steps, required this.goal});

  final int steps;
  final int goal;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final progress = goal <= 0 ? 0.0 : (steps / goal).clamp(0.0, 1.0).toDouble();

    return LayoutBuilder(
      builder: (context, constraints) {
        // Cap at 184 but shrink to fit narrow screens.
        final available =
            constraints.maxWidth.isFinite ? constraints.maxWidth : 184.0;
        final diameter = math.min(184.0, available);

        return Semantics(
          label: 'Steps today: ${formatSteps(steps)} of ${formatSteps(goal)} goal',
          child: SizedBox(
            height: diameter,
            width: diameter,
            child: TweenAnimationBuilder<double>(
              duration: const Duration(milliseconds: 700),
              curve: Curves.easeOutCubic,
              tween: Tween(begin: 0, end: progress),
              builder: (context, value, _) => CustomPaint(
                painter: _RingPainter(
                  progress: value,
                  track: scheme.surfaceContainerHighest,
                  color: MetricColors.steps,
                ),
                child: Center(
                  child: Padding(
                    // Keep the label inside the ring; scale it if it's large.
                    padding: EdgeInsets.all(diameter * 0.18),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(formatSteps(steps), style: text.displaySmall),
                          Text(
                            'steps',
                            style: text.labelLarge
                                ?.copyWith(color: scheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.progress, required this.track, required this.color});

  final double progress;
  final Color track;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 14.0;
    final center = size.center(Offset.zero);
    final radius = (size.shortestSide - stroke) / 2;
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, base..color = track);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      base..color = color,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress || old.color != color || old.track != track;
}
