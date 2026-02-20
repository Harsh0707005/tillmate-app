/*
  Author Name: Zarif Sadman
  Company: ZS Software Studio
  Website: https://zarifprogrammer.com/
  File Name: form_screen
*/

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:heroicons/heroicons.dart';
import 'package:liquid_pull_to_refresh/liquid_pull_to_refresh.dart';
import 'package:provider/provider.dart';
import 'package:tillmate/constants/colors.dart';
import 'package:tillmate/constants/spacing.dart';
import 'package:tillmate/providers/common_data_provider.dart';
import 'package:tillmate/screens/debug_screen.dart';
import 'package:tillmate/utils/get_theme_color.dart';
import 'package:tillmate/utils/is_dark.dart';
import 'package:tillmate/widgets/app_loader.dart';
import 'package:tillmate/widgets/drawer.dart';
import 'package:tillmate/widgets/form.dart';

class FormScreen extends StatelessWidget {
  const FormScreen({
    super.key,
    required this.title,
    required this.onSubmit,
    required this.children,
    this.scaffoldKey,
    this.padding,
    this.onRefresh,
    this.debugBar = false,
    this.isModal = false,
    this.showSubmitButton = true,
    this.submitLabel = "Submit",
  });

  final String title;
  final VoidCallback onSubmit;
  final List<Widget> children;
  final GlobalKey<ScaffoldState>? scaffoldKey;
  final EdgeInsetsGeometry? padding;
  final Future<void> Function()? onRefresh;
  final bool debugBar;
  final bool isModal;
  final bool showSubmitButton;
  final String submitLabel;

  @override
  Widget build(BuildContext context) {
    Widget content = SizedBox(
      width: double.infinity,
      child: LiquidPullToRefresh(
        color: useThemeMode(
          context,
          light: getThemeColor(context)?.shade400.withValues(alpha: 0.2),
          dark: getThemeColor(context)?.shade900.withValues(alpha: 0.2),
        ),
        backgroundColor: useThemeMode(
          context,
          light: getThemeColor(context),
          dark: getThemeColor(context)?.shade100,
        ),
        onRefresh: () async {
          if (onRefresh != null) {
            await onRefresh!();
          }
        },
        child: Stack(
          children: [
            Align(
              alignment: Alignment.topCenter,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: AppForm(
                  onSubmit: onSubmit,
                  padding: padding,
                  children: children,
                  showSubmitButton: showSubmitButton,
                  submitLabel: submitLabel,
                ),
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: AnimatedContainer(
                duration: const Duration(
                  milliseconds: 500,
                ),
                color: context.watch<CommonDataProvider>().noInternet
                    ? AppColors.roseSwatch
                    : Colors.transparent,
                padding: EdgeInsets.only(
                  bottom: isModal ? AppSpacing.kDefaultPadding : AppSpacing.kDefaultPadding * 2,
                ),
                child: AppBanner(
                  title: "It seems like you are currently in Offline...",
                  color: AppColors.roseSwatch,
                  show: context.watch<CommonDataProvider>().noInternet,
                  right: const SizedBox(
                    height: AppSpacing.kDefaultPadding,
                    child: HeroIcon(
                      HeroIcons.exclamationTriangle,
                      color: AppColors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ).animate().fade(
          duration: const Duration(
            seconds: 1,
          ),
          curve: Curves.easeInOutExpo,
        );

    if (isModal) {
      return AppLoader(
        child: content,
      );
    }

    return AppLoader(
      child: Scaffold(
        key: scaffoldKey,
        appBar: AppBar(
          title: Text(title),
          actions: debugBar
              ? [
                  IconButton(
                    icon: const Icon(Icons.bug_report),
                    tooltip: 'Debug Console',
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const DebugScreen(),
                        ),
                      );
                    },
                  ),
                ]
              : null,
        ),
        drawer: const AppDrawer(),
        body: content,
      ),
    );
  }
}
