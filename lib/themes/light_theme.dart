/*
  Author Name: Zarif Sadman
  Company: ZS Software Studio
  Website: https://zarifprogrammer.com/
  File Name: light_theme
*/

import 'package:flutter/material.dart';
import 'package:tillmate/constants/colors.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tillmate/constants/spacing.dart';

ThemeData lightTheme(
    {MaterialColor? color = AppColors.greyscaleSwatch, String? font}) {
  return ThemeData(
    brightness: Brightness.light,
    scaffoldBackgroundColor: const Color(0xFFF3F4F6), // Greyscale-50
    primarySwatch: color,
    appBarTheme: AppBarTheme(
      elevation: 0,
      foregroundColor: AppColors.textPrimary,
      backgroundColor: const Color(0xFFF3F4F6), // Greyscale-50
      titleTextStyle: TextStyle(
        fontWeight: FontWeight.w700,
        fontSize: AppSpacing.kDefaultPadding * 1.2,
        fontFamily: font,
        color: AppColors.textPrimary,
      ),
      centerTitle: false,
    ),
    fontFamily: font ?? GoogleFonts.jost().fontFamily,
    useMaterial3: false,
  );
}
