/*
  Author Name: Zarif Sadman
  Company: ZS Software Studio
  Website: https://zarifprogrammer.com/
  File Name: button
*/

import 'package:flutter/material.dart';
import 'package:tillmate/constants/colors.dart';
import 'package:tillmate/constants/spacing.dart';

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    this.onPressed,
    this.title,
    this.textColor,
    this.bgColor,
    this.icon,
    this.padding,
    this.radius,
    this.fontSize,
    this.fontWeight,
    this.child,
    this.width,
    this.height,
  });

  final void Function()? onPressed;
  final double? width;
  final double? height;
  final String? title;
  final Widget? child;
  final Color? textColor;
  final Color? bgColor;
  final Widget? icon;
  final EdgeInsetsGeometry? padding;
  final double? radius;
  final double? fontSize;
  final FontWeight? fontWeight;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: bgColor ?? AppColors.white,
          elevation: 0,
          padding: padding ??
              EdgeInsets.symmetric(
                horizontal: AppSpacing.kDefaultPadding * 2.2,
                vertical: AppSpacing.kDefaultPadding * 0.8,
              ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(
              radius ?? AppSpacing.kDefaultPadding,
            ),
          ),
        ),
        icon: icon,
        label: child ??
            Text(
              title ?? "",
              style: TextStyle(
                color: textColor ?? AppColors.slateSwatch,
                fontSize: fontSize ?? AppSpacing.kDefaultPadding,
                fontWeight: fontWeight ?? FontWeight.w600,
              ),
            ),
      ),
    );
  }
}
