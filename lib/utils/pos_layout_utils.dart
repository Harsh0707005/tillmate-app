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
  /// Phone: 2 (full-width cards), Tablet: 3-4, Large tablet: 4-6
  static int getProductGridCrossAxisCount(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= kLargeTabletBreakpoint) return 6;
    if (width >= kTabletBreakpoint) return 4;
    // Mobile: 2 columns for proper card width (matches web POS)
    return 2;
  }

  /// Spacing between grid items.
  static double getGridSpacing(BuildContext context) {
    return 12;
  }

  /// Aspect ratio for product cards (width/height).
  /// Mobile: taller cards (0.52) so name, price, category fit - matches web POS layout.
  /// Tablet/Desktop: slightly wider cards.
  static double getProductCardAspectRatio(BuildContext context) {
    if (isLargeTablet(context)) return 0.72;
    if (isTablet(context)) return 0.65;
    // Mobile: 0.52 = taller cards with room for image + name + price + stock
    return 0.52;
  }

  /// Whether to use compact styling (smaller padding/fonts) for product cards.
  /// Use compact on mobile/phone for better fit.
  static bool useCompactProductCard(BuildContext context) {
    return !isTablet(context);
  }
}
