/*
  Author Name: Zarif Sadman
  Company: ZS Software Studio
  Website: https://zarifprogrammer.com/
  File Name: dark_theme
*/

import 'package:flutter/material.dart';
import 'package:tillmate/constants/colors.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tillmate/constants/spacing.dart';

ThemeData darkTheme({
  MaterialColor? color = AppColors.greyscaleSwatch,
  String? font,
  Color? bg,
}) {
  return ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: bg ?? const Color(0xFF111827), // Greyscale-800
    primarySwatch: color,
    primaryColor: color,
    appBarTheme: AppBarTheme(
      elevation: 0,
      foregroundColor: color?.shade100,
      backgroundColor: bg ?? const Color(0xFF111827), // Greyscale-800
      titleTextStyle: TextStyle(
        color: color?.shade100,
        fontWeight: FontWeight.w700,
        fontSize: AppSpacing.kDefaultPadding * 1.2,
        fontFamily: font,
      ),
      centerTitle: false,
    ),
    drawerTheme: DrawerThemeData(
      backgroundColor: (bg ?? const Color(0xFF111827)).withValues(alpha: 0.8),
    ),
    fontFamily: font ?? GoogleFonts.jost().fontFamily,
    useMaterial3: false,
  );
}
