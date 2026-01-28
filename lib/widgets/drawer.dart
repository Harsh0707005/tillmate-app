/*
  Author Name: Zarif Sadman
  Company: ZS Software Studio
  Website: https://zarifprogrammer.com/
  File Name: drawer
*/

import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';
import 'package:provider/provider.dart';
import 'package:salepro/constants/colors.dart';
import 'package:salepro/constants/spacing.dart';
import 'package:salepro/models/nav_link.dart';
import 'package:salepro/providers/common_data_provider.dart';
import 'package:salepro/utils/get_app_logo.dart';
import 'package:salepro/utils/get_nav_link.dart';
import 'package:salepro/utils/get_theme_color.dart';
import 'package:salepro/utils/is_dark.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final navLinks = context
        .watch<CommonDataProvider>()
        .drawer
        .map((d) => NavLink.fromJson(d))
        .toList();

    return Drawer(
      child: Container(
        decoration: BoxDecoration(
          color: useThemeMode(
            context,
            light: const Color(0xFFF3F4F6),
            dark: AppColors.darkBG[getThemeColorKey(context)] ?? Colors.transparent,
          ),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(
                height: AppSpacing.kDefaultPadding * 0.5,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.kDefaultPadding,
                  vertical: AppSpacing.kDefaultPadding * 0.5,
                ),
                child: Image.asset(
                  getAppLogo(context)!,
                  height: AppSpacing.kDefaultPadding * 4.5,
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: navLinks.length,
                  itemBuilder: (BuildContext context, int index) {
                    if (index == navLinks.length - 1) {
                      return Padding(
                        padding: const EdgeInsets.only(
                          bottom: AppSpacing.kDefaultPadding * 2,
                        ),
                        child: DrawerCard(
                          navLink: navLinks[index],
                          type: "navlink",
                        ),
                      );
                    } else {
                      return DrawerCard(
                        navLink: navLinks[index],
                        type: "navlink",
                      );
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class DrawerCard extends StatelessWidget {
  const DrawerCard({
    super.key,
    required this.navLink,
    required this.type,
  });

  final NavLink navLink;
  final String type;

  @override
  Widget build(BuildContext context) {
    // Handle header type (section divider)
    if (navLink.type == 'header') {
      return Padding(
        padding: const EdgeInsets.only(
          left: AppSpacing.kDefaultPadding,
          right: AppSpacing.kDefaultPadding,
          top: AppSpacing.kDefaultPadding * 1.5,
          bottom: AppSpacing.kDefaultPadding * 0.5,
        ),
        child: Text(
          navLink.title,
          style: TextStyle(
            fontSize: AppSpacing.kDefaultPadding * 0.75,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.2,
            color: useThemeMode(
              context,
              light: AppColors.textPrimary.withValues(alpha: 0.5),
              dark: AppColors.greyscaleColor[100]!.withValues(alpha: 0.5),
            ),
          ),
        ),
      );
    }
    
    switch (navLink.group) {
      case true:
        return ExpansionTile(
          visualDensity: type == "sublink" || type == "subsublink"
              ? const VisualDensity(vertical: VisualDensity.minimumDensity)
              : VisualDensity.compact,
          title: Text(
            navLink.title,
            style: TextStyle(
              fontSize: type == "sublink" || type == "subsublink"
                  ? AppSpacing.kDefaultPadding * 0.9
                  : AppSpacing.kDefaultPadding,
              fontWeight: type == "sublink" || type == "subsublink"
                  ? FontWeight.w400
                  : FontWeight.w700,
              color: useThemeMode(
                context,
                light: AppColors.textPrimary, // Black for light mode
                dark: AppColors.greyscaleColor[100]!, // Light grey for dark mode
              ),
            ),
          ),
          leading: type == "sublink" || type == "subsublink"
              ? Padding(
                  padding: type == "subsublink"
                      ? const EdgeInsets.all(AppSpacing.kDefaultPadding)
                      : EdgeInsets.zero,
                )
              : DrawerIcon(
                  iconType: navLink.iconType,
                  icon: navLink.icon,
                ),
          children: (navLink.links ?? [])
              .map(
                (link) => DrawerCard(
                  navLink: link,
                  type: type == "sublink" || type == "subsublink"
                      ? "subsublink"
                      : "sublink",
                ),
              )
              .toList(),
        );
      default:
        return ListTile(
          visualDensity: type == "sublink" || type == "subsublink"
              ? const VisualDensity(vertical: VisualDensity.minimumDensity)
              : VisualDensity.compact,
          onTap: navLink.onTap != null
              ? () {
                  navLink.onTap!(context);
                }
              : () {
                  if (navLink.path != null && navLink.screen == null) {
                    if (navLink.replaceScreen == false) {
                      Navigator.of(context).pushNamed(
                        navLink.path!,
                      );
                    } else {
                      Navigator.of(context).pushReplacementNamed(
                        navLink.path!,
                      );
                    }
                  } else if (navLink.path == null && navLink.screen != null) {
                    if (navLink.replaceScreen == false) {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (ctx) => navLink.screen!,
                        ),
                      );
                    } else {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          builder: (ctx) => navLink.screen!,
                        ),
                      );
                    }
                  } else {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (ctx) => getNavScreen(context, navLink),
                      ),
                    );
                  }
                },
          title: Text(
            navLink.title,
            style: TextStyle(
              fontSize: type == "sublink" || type == "subsublink"
                  ? AppSpacing.kDefaultPadding * 0.9
                  : AppSpacing.kDefaultPadding,
              fontWeight: type == "sublink" || type == "subsublink"
                  ? FontWeight.w600
                  : FontWeight.w700,
              color: useThemeMode(
                context,
                light: type == "sublink" || type == "subsublink"
                    ? AppColors.textPrimary.withValues(alpha: 0.7)
                    : AppColors.textPrimary,
                dark: type == "sublink" || type == "subsublink"
                    ? AppColors.greyscaleColor[100]!.withValues(alpha: 0.7)
                    : AppColors.greyscaleColor[100]!,
              ),
            ),
          ),
          leading: type == "sublink" || type == "subsublink"
              ? Padding(
                  padding: type == "subsublink"
                      ? const EdgeInsets.all(AppSpacing.kDefaultPadding * 2)
                      : EdgeInsets.zero,
                )
              : DrawerIcon(
                  iconType: navLink.iconType,
                  icon: navLink.icon,
                ),
          contentPadding: const EdgeInsets.symmetric(
            vertical: 0,
            horizontal: AppSpacing.kDefaultPadding,
          ),
        );
    }
  }
}

class DrawerIcon extends StatelessWidget {
  const DrawerIcon({super.key, required this.iconType, this.icon});
  final String iconType;
  final dynamic icon;

  @override
  Widget build(BuildContext context) {
    switch (iconType) {
      case NavLink.heroIcon:
        return HeroIcon(
          icon,
          color: useThemeMode(
            context,
            dark: AppColors.greyscaleColor[100]!,
            light: AppColors.textPrimary,
          ),
          size: AppSpacing.kDefaultPadding * 2,
        );
      case NavLink.assetIcon:
        return Padding(
          padding: const EdgeInsets.all(
            AppSpacing.kDefaultPadding * 0.2,
          ),
          child: Image.asset(
            icon,
            color: useThemeMode(
              context,
              dark: AppColors.greyscaleColor[100]!,
              light: AppColors.textPrimary,
            ),
            width: AppSpacing.kDefaultPadding * 1.7,
            height: AppSpacing.kDefaultPadding * 1.7,
          ),
        );
      case NavLink.fontAwesomeIcon:
        return Padding(
          padding: const EdgeInsets.all(
            AppSpacing.kDefaultPadding * 0.2,
          ),
          child: Icon(
            icon,
            color: useThemeMode(
              context,
              dark: AppColors.greyscaleColor[100]!,
              light: AppColors.textPrimary,
            ),
            size: AppSpacing.kDefaultPadding * 1.7,
          ),
        );
      default:
        return Icon(
          icon,
          color: useThemeMode(
            context,
            light: getThemeColor(context)!.shade900,
            dark: getThemeColor(context)!.shade100,
          ),
          size: AppSpacing.kDefaultPadding * 2,
        );
    }
  }
}
