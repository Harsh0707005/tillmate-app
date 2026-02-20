import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:tillmate/constants/colors.dart';
import 'package:tillmate/constants/spacing.dart';
import 'package:tillmate/utils/get_theme_color.dart';
import 'package:tillmate/utils/is_dark.dart';
import 'package:tillmate/widgets/app_table.dart';

class StatTable extends StatelessWidget {
  const StatTable({
    super.key,
    required this.title,
    required this.rows,
    required this.columns,
  });

  final String title;
  final List<List<dynamic>> rows;
  final List<String> columns;

  @override
  Widget build(BuildContext context) {
    return Container(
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
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.kDefaultPadding,
      ),
      padding: const EdgeInsets.all(
        AppSpacing.kDefaultPadding,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: AppSpacing.kDefaultPadding * 1.4,
              fontWeight: FontWeight.bold,
            ),
          ),
          AppTable(
            rows: rows,
            columns: columns,
          )
        ],
      ),
    ).animate().fade(
          delay: 1.seconds,
          duration: 1.seconds,
          curve: Curves.easeInOutExpo,
        );
  }
}
