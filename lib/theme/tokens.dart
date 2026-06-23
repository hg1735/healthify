import 'package:flutter/material.dart';

/// Spacing on an 8-pt rhythm.
abstract class Insets {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
}

/// Corner radii.
abstract class Radii {
  static const double card = 20;
  static const double chip = 12;
  static const double pill = 999;
}

/// Accent colors carrying data meaning (used only for the metric they represent).
abstract class MetricColors {
  static const Color steps = Color(0xFF16A34A); // active / movement
  static const Color sleep = Color(0xFF7C3AED); // restful violet
  static const Color positive = Color(0xFF16A34A);
  static const Color caution = Color(0xFFD97706);
}

/// A single soft shadow for cards.
abstract class Shadows {
  static List<BoxShadow> soft(Color base) => [
        BoxShadow(
          color: base.withValues(alpha: 0.06),
          blurRadius: 16,
          offset: const Offset(0, 6),
        ),
      ];
}
