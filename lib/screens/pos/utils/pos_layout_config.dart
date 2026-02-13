/*
  Author Name: Harsh Master
  File Name: pos_layout_config
  Description: Layout configuration and responsive utilities for POS screen
*/

import 'package:flutter/material.dart';

/// Layout modes for POS screen based on screen width
enum POSLayoutMode {
  /// Mobile layout - vertical single column (< 600px)
  mobile,
  
  /// Tablet layout - 2 columns (600px - 899px)
  tablet,
  
  /// Desktop layout - 3 columns (≥ 900px)
  desktop,
}

/// Configuration class for POS layout responsive behavior
class POSLayoutConfig {
  // Breakpoints
  static const double mobileBreakpoint = 600.0;
  static const double tabletBreakpoint = 900.0;
  
  // Column widths for desktop layout
  static const double productColumnMinWidth = 400.0;
  static const double cartColumnMinWidth = 300.0;
  static const double paymentColumnMinWidth = 320.0;
  
  // Flex ratios for responsive columns (35%:40%:25%)
  static const int productColumnFlex = 7;
  static const int cartColumnFlex = 8;
  static const int paymentColumnFlex = 5;
  
  // Grid configuration - Always 2 columns as per design requirements
  static const int mobileProductGridColumns = 2;
  static const int tabletProductGridColumns = 2;
  static const int desktopProductGridColumns = 2;
  
  // Spacing
  static const double gridSpacing = 12.0;
  static const double columnPadding = 16.0;
  static const double cardBorderRadius = 12.0;
  static const double inputBorderRadius = 8.0;
  
  // Product card
  static const double productImageHeight = 158.0;
  static const double productImageHeightCompact = 120.0;
  
  /// Determine layout mode based on orientation
  /// Portrait → mobile, Landscape → desktop (3 columns)
  static POSLayoutMode getLayoutMode(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isLandscape = size.width > size.height;

    // Landscape = desktop (3 columns), Portrait = mobile
    return isLandscape ? POSLayoutMode.desktop : POSLayoutMode.mobile;
  }
  
  /// Check if current layout is mobile
  static bool isMobile(BuildContext context) {
    return getLayoutMode(context) == POSLayoutMode.mobile;
  }
  
  /// Check if current layout is tablet
  static bool isTablet(BuildContext context) {
    return getLayoutMode(context) == POSLayoutMode.tablet;
  }
  
  /// Check if current layout is desktop
  static bool isDesktop(BuildContext context) {
    return getLayoutMode(context) == POSLayoutMode.desktop;
  }
  
  /// Check if layout should show 3 columns (desktop only)
  static bool shouldShow3Columns(BuildContext context) {
    return isDesktop(context);
  }
  
  /// Check if layout should show 2 columns (tablet)
  static bool shouldShow2Columns(BuildContext context) {
    return isTablet(context);
  }
  
  /// Get number of columns for product grid based on layout mode
  static int getProductGridColumns(BuildContext context) {
    final mode = getLayoutMode(context);
    
    switch (mode) {
      case POSLayoutMode.mobile:
        return mobileProductGridColumns;
      case POSLayoutMode.tablet:
        return tabletProductGridColumns;
      case POSLayoutMode.desktop:
        return desktopProductGridColumns;
    }
  }
  
  /// Get product card aspect ratio based on layout mode (width/height).
  /// Higher ratio = shorter cards. Portrait (mobile) uses fit-content style; landscape unchanged.
  static double getProductCardAspectRatio(BuildContext context) {
    final mode = getLayoutMode(context);
    
    switch (mode) {
      case POSLayoutMode.mobile:
        return 0.92; // Shorter cards in portrait – fit content (image + name + price)
      case POSLayoutMode.tablet:
        return 0.75;
      case POSLayoutMode.desktop:
        return 0.7; // Landscape unchanged – good visibility
    }
  }
  
  /// Get product image height based on layout mode
  static double getProductImageHeight(BuildContext context) {
    final mode = getLayoutMode(context);
    
    switch (mode) {
      case POSLayoutMode.mobile:
        return productImageHeightCompact;
      case POSLayoutMode.tablet:
      case POSLayoutMode.desktop:
        return productImageHeight;
    }
  }
  
  /// Check if should use compact product cards
  static bool useCompactCards(BuildContext context) {
    return isMobile(context);
  }
  
  /// Get horizontal padding for main container
  static double getContainerPadding(BuildContext context) {
    final mode = getLayoutMode(context);
    
    switch (mode) {
      case POSLayoutMode.mobile:
        return 12.0;
      case POSLayoutMode.tablet:
        return 16.0;
      case POSLayoutMode.desktop:
        return 16.0;
    }
  }
  
  /// Get spacing between columns in multi-column layout
  static double getColumnSpacing(BuildContext context) {
    return 16.0;
  }
}

/// Extension on BuildContext for easier access to layout utilities
extension POSLayoutExtension on BuildContext {
  POSLayoutMode get posLayoutMode => POSLayoutConfig.getLayoutMode(this);
  
  bool get isPOSMobile => POSLayoutConfig.isMobile(this);
  bool get isPOSTablet => POSLayoutConfig.isTablet(this);
  bool get isPOSDesktop => POSLayoutConfig.isDesktop(this);
  
  bool get shouldShow3Columns => POSLayoutConfig.shouldShow3Columns(this);
  bool get shouldShow2Columns => POSLayoutConfig.shouldShow2Columns(this);
  
  int get posProductGridColumns => POSLayoutConfig.getProductGridColumns(this);
  double get posProductCardAspectRatio => POSLayoutConfig.getProductCardAspectRatio(this);
  double get posProductImageHeight => POSLayoutConfig.getProductImageHeight(this);
  
  bool get useCompactPOSCards => POSLayoutConfig.useCompactCards(this);
  double get posContainerPadding => POSLayoutConfig.getContainerPadding(this);
  double get posColumnSpacing => POSLayoutConfig.getColumnSpacing(this);
}
