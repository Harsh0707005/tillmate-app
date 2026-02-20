/*
  Author Name: Zarif Sadman
  Company: ZS Software Studio
  Website: https://zarifprogrammer.com/
  File Name: form
*/

import 'package:flutter/material.dart';
import 'package:tillmate/constants/colors.dart';
import 'package:tillmate/constants/spacing.dart';
import 'package:tillmate/utils/get_theme_color.dart';
import 'package:tillmate/utils/is_dark.dart';
import 'package:tillmate/widgets/button.dart';

class AppForm extends StatelessWidget {
  const AppForm(
      {super.key,
      required this.children,
      required this.onSubmit,
      this.padding,
      this.showSubmitButton = true,
      this.submitLabel = "Submit"});

  final List<Widget> children;
  final VoidCallback onSubmit;
  final EdgeInsetsGeometry? padding;
  final bool showSubmitButton;
  final String submitLabel;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.max,
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        const SizedBox(
          height: AppSpacing.kDefaultPadding,
        ),
        if (children.isNotEmpty)
          ...generateInputGroups(
            children,
            padding: padding,
          ),
        if (children.isEmpty)
          Center(
            child: CircularProgressIndicator.adaptive(),
          ),
        const SizedBox(
          height: AppSpacing.kDefaultPadding * 2,
        ),
        if (children.isNotEmpty && showSubmitButton)
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.kDefaultPadding,
            ),
            child: AppButton(
              bgColor: useThemeMode(
                context,
                light: getThemeColor(context)?.shade900,
                dark: AppColors.white,
              ),
              textColor: useThemeMode(
                context,
                light: AppColors.white,
                dark: getThemeColor(context)?.shade900,
              ),
              title: submitLabel,
              onPressed: onSubmit,
            ),
          ),
        const SizedBox(
          height: AppSpacing.kDefaultPadding * 8,
        ),
      ],
    );
  }
}

List<Widget> generateInputGroups(List<Widget> children,
    {EdgeInsetsGeometry? padding}) {
  return children.map(
    (child) {
      if (child.runtimeType == AnimatedCrossFade) {
        return Padding(
          padding: padding ??
              EdgeInsets.symmetric(
                horizontal: AppSpacing.kDefaultPadding * 0.7,
              ),
          child: child,
        );
      } else {
        return Padding(
          padding: padding ??
              EdgeInsets.symmetric(
                horizontal: AppSpacing.kDefaultPadding * 0.5,
                vertical: AppSpacing.kDefaultPadding * 0.5,
              ),
          child: child,
        );
      }
    },
  ).toList();
}
