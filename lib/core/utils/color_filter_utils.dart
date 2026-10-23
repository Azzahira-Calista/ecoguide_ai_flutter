import 'package:flutter/material.dart';

/// Utilities for simulated AI coral enhancement filter.
/// Underwater photography suffers from heavy blue-green light absorption
/// and reduced red spectrum contrast. This color matrix restores warm tones,
/// increases vibrance, and balances underwater backscatter.
class ColorFilterUtils {
  ColorFilterUtils._();

  /// 4x5 color transformation matrix:
  /// - Restores red channel attenuation
  /// - Enhances coral saturation & clarity
  /// - Balances blue haze attenuation
  static const List<double> underwaterEnhanceMatrix = <double>[
    1.45, -0.08, -0.08, 0.00, 22.0, // Red: boost red spectrum & offset
    -0.05, 1.18, -0.08, 0.00, 8.0,  // Green: crisp contrast
    -0.08, -0.12, 1.05, 0.00, -12.0, // Blue: reduce cloudy cyan haze
    0.00,  0.00,  0.00, 1.00, 0.0,   // Alpha
  ];

  static ColorFilter get underwaterEnhanceFilter =>
      const ColorFilter.matrix(underwaterEnhanceMatrix);

  /// Helper widget to apply simulated AI restoration
  static Widget applyAiEnhancement({required Widget child}) {
    return ColorFiltered(
      colorFilter: underwaterEnhanceFilter,
      child: child,
    );
  }
}
