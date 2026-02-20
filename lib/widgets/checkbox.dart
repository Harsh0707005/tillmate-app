/*
  Author Name: Zarif Sadman
  Company: ZS Software Studio
  Website: https://zarifprogrammer.com/
  File Name: checkbox
*/

import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';
import 'package:tillmate/constants/colors.dart';
import 'package:tillmate/constants/spacing.dart';
import 'package:tillmate/utils/get_screensize.dart';
import 'package:tillmate/utils/get_theme_color.dart';
import 'package:tillmate/utils/get_theme_font.dart';
import 'package:tillmate/utils/is_dark.dart';
import 'package:tillmate/widgets/text_button.dart';

class AppCheckBox extends StatelessWidget {
  const AppCheckBox({
    super.key,
    required this.hintText,
    this.info,
    this.showInfoIcon = true,
    this.value = false,
    required this.onChanged,
    this.errorLine,
    this.fontSize,
  });

  final String hintText;
  final double? fontSize;
  final String? info;
  final bool showInfoIcon;
  final bool value;
  final void Function(bool?)? onChanged;
  final List? errorLine;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.max,
      crossAxisAlignment: info != null && !showInfoIcon
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.center,
      children: [
        Checkbox(
          activeColor: getThemeColor(context),
          value: value,
          onChanged: onChanged,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(
              AppSpacing.kDefaultPadding * 0.3,
            ),
          ),
        ),
        Expanded(
          child: AppTextButton(
            onTap: () {
              onChanged!(!value);
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hintText,
                  style: TextStyle(
                    fontSize: fontSize ?? AppSpacing.kDefaultPadding,
                    fontFamily: getThemeFont(context),
                    fontWeight: FontWeight.w700,
                    color: useThemeMode(
                      context,
                      light: getThemeColor(context)?.shade900,
                      dark: getThemeColor(context)?.shade100,
                    ),
                  ),
                ),
                if (info != null && !showInfoIcon)
                  Padding(
                    padding: const EdgeInsets.only(
                      top: AppSpacing.kDefaultPadding * 0.15,
                    ),
                    child: Text(
                      info!,
                      textAlign: TextAlign.start,
                      maxLines: 5,
                      style: TextStyle(
                        color: useThemeMode(
                          context,
                          light: getThemeColor(context)?.shade900,
                          dark: getThemeColor(context)?.shade100,
                        ),
                        fontSize: AppSpacing.kDefaultPadding * 0.8,
                      ),
                    ),
                  ),
                if (errorLine != null)
                  Container(
                    padding: const EdgeInsets.only(
                      left: AppSpacing.kDefaultPadding * 1.5,
                      right: AppSpacing.kDefaultPadding * 1.5,
                      top: AppSpacing.kDefaultPadding * 0.5,
                    ),
                    width: double.infinity,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: errorLine!
                          .map(
                            (e) => Text(
                              e.toString(),
                              textAlign: TextAlign.start,
                              maxLines: 5,
                              style: TextStyle(
                                color: AppColors.roseSwatch.shade600,
                                fontSize: AppSpacing.kDefaultPadding * 0.8,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(
          width: AppSpacing.kDefaultPadding * 0.05,
        ),
        infoIcon(context)
      ],
    );
  }

  Widget infoIcon(BuildContext context) {
    return info != null && showInfoIcon
        ? IconButton(
            onPressed: () {
              showDialog(
                context: context,
                barrierColor: Colors.black54,
                builder: (BuildContext context) => Dialog(
                  backgroundColor: Colors.transparent,
                  insetPadding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Container(
                    constraints: BoxConstraints(
                      maxWidth: 400,
                      maxHeight: getScreenSize(context) * 0.5,
                    ),
                    padding: const EdgeInsets.all(AppSpacing.kDefaultPadding),
                    decoration: BoxDecoration(
                      color: useThemeMode(
                        context,
                        light: getThemeColor(context)?.shade100,
                        dark: getThemeColor(context)?.shade900.withOpacity(0.95),
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          HeroIcon(
                            HeroIcons.informationCircle,
                            size: AppSpacing.kDefaultPadding * 3,
                            color: useThemeMode(
                              context,
                              light: getThemeColor(context)?.shade900,
                              dark: getThemeColor(context)?.shade100,
                            ),
                          ),
                          const SizedBox(
                            height: AppSpacing.kDefaultPadding * 0.5,
                          ),
                          Text(
                            info!,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: useThemeMode(
                                context,
                                light: getThemeColor(context)?.shade900,
                                dark: getThemeColor(context)?.shade100,
                              ),
                              fontSize: AppSpacing.kDefaultPadding * 1.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
            icon: HeroIcon(
              HeroIcons.questionMarkCircle,
              style: HeroIconStyle.outline,
              color: useThemeMode(
                context,
                light: getThemeColor(context)?.shade800.withValues(alpha: 0.7),
                dark: getThemeColor(context)?.shade200.withValues(alpha: 0.7),
              ),
              size: AppSpacing.kDefaultPadding * 1.2,
            ),
          )
        : const SizedBox(
            width: 0,
            height: 0,
          );
  }
}
