import 'package:flutter/material.dart';

extension ColorWithValues on Color {
  /// Returns a color with components modified. Use [opacity] (0..1) or
  /// per-component [red],[green],[blue] (0..1) or [alpha] (0..1).
  /// This avoids precision loss from some deprecated helpers.
  Color withValues({
    double? opacity,
    double? alpha,
    double? red,
    double? green,
    double? blue,
  }) {
    final int a = alpha != null
        ? (alpha * 255).round().clamp(0, 255)
        : (opacity != null
              ? (opacity * 255).round().clamp(0, 255)
              : (this.a * 255.0).round().clamp(0, 255));
    final int r = red != null
        ? (red * 255).round().clamp(0, 255)
        : (this.r * 255.0).round().clamp(0, 255);
    final int g = green != null
        ? (green * 255).round().clamp(0, 255)
        : (this.g * 255.0).round().clamp(0, 255);
    final int b = blue != null
        ? (blue * 255).round().clamp(0, 255)
        : (this.b * 255.0).round().clamp(0, 255);
    return Color.fromARGB(a, r, g, b);
  }
}
