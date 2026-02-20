/*
  Author Name: Zarif Sadman
  Company: ZS Software Studio
  Website: https://zarifprogrammer.com/
  File Name: colors
*/

import 'package:flutter/material.dart';
import 'package:tillmate/utils/get_theme_color.dart';
import 'package:tillmate/utils/is_dark.dart';

class AppColors {
  static const Map<int, Color> indigoColor = {
    50: Color(0xffeef2ff),
    100: Color(0xffe0e7ff),
    200: Color(0xffc7d2fe),
    300: Color(0xffa5b4fc),
    400: Color(0xff818cf8),
    500: Color(0xff6366f1),
    600: Color(0xff4f46e5),
    700: Color(0xff4338ca),
    800: Color(0xff3730a3),
    900: Color(0xff312e81),
  };

  static const Map<int, Color> blueColor = {
    50: Color(0xffeff6ff),
    100: Color(0xffdbeafe),
    200: Color(0xffbfdbfe),
    300: Color(0xff93c5fd),
    400: Color(0xff60a5fa),
    500: Color(0xff3b82f6),
    600: Color(0xff2563eb),
    700: Color(0xff1d4ed8),
    800: Color(0xff1e40af),
    900: Color(0xff1e3a8a),
  };

  static const Map<int, Color> slateColor = {
    50: Color(0xfff8fafc),
    100: Color(0xfff1f5f9),
    200: Color(0xffe2e8f0),
    300: Color(0xffcbd5e1),
    400: Color(0xff94a3b8),
    500: Color(0xff64748b),
    600: Color(0xff475569),
    700: Color(0xff334155),
    800: Color(0xff1e293b),
    900: Color(0xff0f172a),
    950: Color(0xff020617),
  };

  static const Map<int, Color> greyscaleColor = {
    50: Color(0xFFF3F4F6),  // Light gray background
    100: Color(0xFFE5E7EB), // Light gray
    200: Color(0xFFD1D5DB), // Medium light gray
    300: Color(0xFF9CA3AF), // Medium gray
    400: Color(0xFF6B7280), // Dark gray
    500: Color(0xFF406ff0), // Blue for buttons/interactive elements
    600: Color(0xFF3461d9), // Darker blue
    700: Color(0xFF2952c2), // Even darker blue
    800: Color(0xFF1e43ab), // Very dark blue
    900: Color(0xFF133494), // Darkest blue
  };

  static const Map<int, Color> roseColor = {
    50: Color(0xfffff1f2),
    100: Color(0xffffe4e6),
    200: Color(0xfffecdd3),
    300: Color(0xfffda4af),
    400: Color(0xfffb7185),
    500: Color(0xfff43f5e),
    600: Color(0xffe11d48),
    700: Color(0xffbe123c),
    800: Color(0xff9f1239),
    900: Color(0xff881337),
  };
  static const Map<int, Color> orangeColor = {
    50: Color(0xfffff7ed),
    100: Color(0xffffedd5),
    200: Color(0xfffed7aa),
    300: Color(0xfffdba74),
    400: Color(0xfffb923c),
    500: Color(0xfff97316),
    600: Color(0xffea580c),
    700: Color(0xffc2410c),
    800: Color(0xff9a3412),
    900: Color(0xff7c2d12),
  };

  static const Map<int, Color> greenColor = {
    50: Color(0xfff0fdf4),
    100: Color(0xffdcfce7),
    200: Color(0xffbbf7d0),
    300: Color(0xff86efac),
    400: Color(0xff4ade80),
    500: Color(0xff22c55e),
    600: Color(0xff16a34a),
    700: Color(0xff15803d),
    800: Color(0xff166534),
    900: Color(0xff14532d),
  };
  static const Map<int, Color> emeraldColor = {
    50: Color(0xffecfdf5),
    100: Color(0xffd1fae5),
    200: Color(0xffa7f3d0),
    300: Color(0xff6ee7b7),
    400: Color(0xff34d399),
    500: Color(0xff10b981),
    600: Color(0xff059669),
    700: Color(0xff047857),
    800: Color(0xff065f46),
    900: Color(0xff064e3b),
  };

  static const Map<int, Color> purpleColor = {
    50: Color(0xfff5f3ff),
    100: Color(0xffede9fe),
    200: Color(0xffddd6fe),
    300: Color(0xffc4b5fd),
    400: Color(0xffa78bfa),
    500: Color(0xff8b5cf6),
    600: Color(0xff7c3aed),
    700: Color(0xff6d28d9),
    800: Color(0xff5b21b6),
    900: Color(0xff4c1d95)
  };

  static const Map<String, Color> darkBG = {
    'blue': Color.fromARGB(255, 2, 10, 37),
    'indigo': Color.fromARGB(255, 4, 2, 31),
    'purple': Color.fromARGB(255, 14, 2, 24),
    'green': Color.fromARGB(255, 1, 17, 8),
    'orange': Color.fromARGB(255, 15, 4, 1),
    'rose': Color.fromARGB(255, 16, 1, 5),
    'greyscale': Color(0xFF111827), // Greyscale-800
  };

  static const MaterialColor roseSwatch = MaterialColor(
    0xfff43f5e,
    roseColor,
  );

  static const MaterialColor orangeSwatch = MaterialColor(
    0xfff97316,
    orangeColor,
  );

  static const MaterialColor indigoSwatch = MaterialColor(
    0xff6366f1,
    indigoColor,
  );

  static const MaterialColor blueSwatch = MaterialColor(
    0xff3b82f6,
    blueColor,
  );

  static const MaterialColor greenSwatch = MaterialColor(
    0xff22c55e,
    greenColor,
  );

  static const MaterialColor emeraldSwatch = MaterialColor(
    0xff10b981,
    emeraldColor,
  );

  static const purpleSwatch = MaterialColor(
    0xff8b5cf6,
    purpleColor,
  );

  static const MaterialColor slateSwatch = MaterialColor(
    0xff0f172a,
    slateColor,
  );

  static const MaterialColor greyscaleSwatch = MaterialColor(
    0xFF406ff0, // Blue color for buttons and interactive elements
    greyscaleColor,
  );

  static const Color white = Colors.white;
  static const Color black = Colors.black;
  static const Color textPrimary = Color(0xFF030712); // Greyscale-900 (almost black)
  static const Color textSecondary = Color(0xFF6B7280); // Greyscale-400
  static const Color textTertiary = Color(0xFF9CA3AF); // Greyscale-300

  static List<Color> authGradientColors(BuildContext context) {
    return useThemeMode(
      context,
      light: [
        getThemeColor(context)!.shade100,
        getThemeColor(context)!.shade400,
      ],
      dark: [
        getThemeColor(context)!.shade500,
        getThemeColor(context)!.shade900,
      ],
    );
  }
}

/// Compatibility helper for older Flutter SDKs.
///
/// Some parts of the codebase use `Color.withValues(alpha: ...)` (newer SDK API).
/// On older SDKs this method doesn't exist, so we provide a drop-in extension.
extension ColorWithValuesCompat on Color {
  Color withValues({double? alpha}) {
    if (alpha == null) return this;
    return withOpacity(alpha);
  }
}
