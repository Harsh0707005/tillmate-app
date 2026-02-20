import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:heroicons/heroicons.dart';
import 'package:tillmate/constants/colors.dart';
import 'package:tillmate/constants/spacing.dart';
import 'package:tillmate/utils/get_theme_color.dart';
import 'package:tillmate/utils/is_dark.dart';

class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String title;
  final String value;
  final HeroIcons icon;
  final MaterialColor color;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(
        top: AppSpacing.kDefaultPadding,
        left: AppSpacing.kDefaultPadding,
        right: AppSpacing.kDefaultPadding,
      ),
      padding: EdgeInsets.all(
        AppSpacing.kDefaultPadding,
      ),
      decoration: BoxDecoration(
        color: useThemeMode(
          context,
          light: getThemeColor(context)?.shade50,
          dark: getThemeColor(context)?.shade100.withValues(
                alpha: 0.1,
              ),
        ),
        borderRadius: BorderRadius.circular(
          AppSpacing.kDefaultPadding,
        ),
      ),
      child: Row(
        children: [
          HeroIcon(
            icon,
            size: AppSpacing.kDefaultPadding * 3,
            color: useThemeMode(
              context,
              light: color,
              dark: color.shade300,
            ),
          ),
          SizedBox(
            width: AppSpacing.kDefaultPadding,
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: AppSpacing.kDefaultPadding * 1.6,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(
                height: AppSpacing.kDefaultPadding * 0.25,
              ),
              Text(
                title,
                style: TextStyle(
                  fontSize: AppSpacing.kDefaultPadding * 1.4,
                  color: useThemeMode(
                    context,
                    light: color,
                    dark: color.shade300,
                  ),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    ).animate().fade(
          delay: 1.seconds,
          duration: const Duration(seconds: 1),
          curve: Curves.easeInOutExpo,
        );
  }
}
