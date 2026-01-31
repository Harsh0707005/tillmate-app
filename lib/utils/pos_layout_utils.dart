/*
  Author Name: Harsh Master
  File Name: pos_layout_utils
*/

import 'package:flutter/material.dart';

/// Responsive breakpoints and utilities for the POS screen.
/// Optimizes layout for phones vs tablets.
class POSLayoutUtils {
  /// Shortest side breakpoints (works for both portrait and landscape).
  /// - Phone: < 600
  /// - Tablet: 600 - 900
  /// - Large tablet: >= 900
  static const double kTabletBreakpoint = 600;
  static const double kLargeTabletBreakpoint = 900;

  /// Returns true if the device is a tablet or larger.
  static bool isTablet(BuildContext context) {
    return MediaQuery.sizeOf(context).shortestSide >= kTabletBreakpoint;
  }

  /// Returns true if the device is a large tablet or desktop.
  static bool isLargeTablet(BuildContext context) {
    return MediaQuery.sizeOf(context).shortestSide >= kLargeTabletBreakpoint;
  }

  /// Number of product grid columns based on screen width.
  /// Phone: 2, Tablet: 4, Large tablet: 5-6
  static int getProductGridCrossAxisCount(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= kLargeTabletBreakpoint) return 6;
    if (width >= kTabletBreakpoint) return 4;
    return 2;
  }

  /// Spacing between grid items. Slightly tighter on tablet for more density.
  static double getGridSpacing(BuildContext context) {
    return isTablet(context) ? 12 : 12;
  }

  /// Aspect ratio for product cards. Slightly more compact on tablet.
  static double getProductCardAspectRatio(BuildContext context) {
    return isTablet(context) ? 0.72 : 0.75;
  }

  /// Whether to use compact styling (smaller padding/fonts) for product cards.
  static bool useCompactProductCard(BuildContext context) {
    return isTablet(context);
  }
}
