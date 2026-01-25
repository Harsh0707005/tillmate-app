/*
  Author Name: Harsh Master
  File Name: pos_menu_drawer
*/

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:salepro/constants/colors.dart';
import 'package:salepro/constants/spacing.dart';
import 'package:salepro/utils/get_theme_color.dart';
import 'package:salepro/utils/is_dark.dart';

class POSMenuDrawer extends StatelessWidget {
  final VoidCallback onRecentTransactions;
  final VoidCallback onPrintLastReceipt;
  final VoidCallback onRegisterDetails;
  final VoidCallback onTodaySales;

  const POSMenuDrawer({
    super.key,
    required this.onRecentTransactions,
    required this.onPrintLastReceipt,
    required this.onRegisterDetails,
    required this.onTodaySales,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = useThemeMode(context, light: false, dark: true);

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.greyscaleColor[800] : Colors.white,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(20),
        ),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle Bar
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.greyscaleColor[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            // Header
            Padding(
              padding: const EdgeInsets.all(AppSpacing.kDefaultPadding),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'POS Options',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: isDark ? Colors.white : AppColors.textPrimary,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(
                      Icons.close,
                      color: isDark ? AppColors.greyscaleColor[300] : AppColors.greyscaleColor[500],
                    ),
                  ),
                ],
              ),
            ),

            const Divider(height: 1),

            // Menu Items
            Padding(
              padding: const EdgeInsets.all(AppSpacing.kDefaultPadding),
              child: Column(
                children: [
                  _MenuItem(
                    icon: FontAwesomeIcons.clockRotateLeft,
                    title: 'Recent Transactions',
                    subtitle: 'View held and recent sales',
                    onTap: onRecentTransactions,
                  ),
                  const SizedBox(height: 12),
                  _MenuItem(
                    icon: FontAwesomeIcons.print,
                    title: 'Print Last Receipt',
                    subtitle: 'Reprint the last sale receipt',
                    onTap: onPrintLastReceipt,
                  ),
                  const SizedBox(height: 12),
                  _MenuItem(
                    icon: FontAwesomeIcons.cashRegister,
                    title: 'Register Details',
                    subtitle: 'View register information',
                    onTap: onRegisterDetails,
                  ),
                  const SizedBox(height: 12),
                  _MenuItem(
                    icon: FontAwesomeIcons.chartLine,
                    title: "Today's Sales & Profit",
                    subtitle: 'View daily summary',
                    onTap: onTodaySales,
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.kDefaultPadding),
          ],
        ),
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _MenuItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = useThemeMode(context, light: false, dark: true);
    final themeColor = getThemeColor(context);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? AppColors.greyscaleColor[700] : AppColors.greyscaleColor[50],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDark
                ? AppColors.greyscaleColor[600]!
                : AppColors.greyscaleColor[200]!,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: themeColor?.shade500.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                size: 20,
                color: themeColor?.shade500,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.greyscaleColor[400],
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: AppColors.greyscaleColor[400],
            ),
          ],
        ),
      ),
    );
  }
}
