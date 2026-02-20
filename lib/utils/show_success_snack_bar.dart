/*
  Author Name: Zarif Sadman
  Company: ZS Software Studio
  Website: https://zarifprogrammer.com/
  File Name: show_success_snack_bar
*/

import 'package:flutter/material.dart';
import 'package:tillmate/constants/spacing.dart';
import 'package:tillmate/utils/get_theme_font.dart';

void showSnackBar(String? message, BuildContext context,
    {String type = "success"}) {
  final snackBar = SnackBar(
    elevation: 0,
    behavior: SnackBarBehavior.floating,
    backgroundColor: type == "success" ? Colors.green : Colors.red,
    content: Text(
      message ?? "",
      style: TextStyle(
        fontSize: AppSpacing.kDefaultPadding,
        fontFamily: getThemeFont(context, type: "read"),
        color: Colors.white,
      ),
    ),
  );

  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(snackBar);
}
