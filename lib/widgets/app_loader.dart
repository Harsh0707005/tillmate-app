/*
  Author Name: Zarif Sadman
  Company: ZS Software Studio
  Website: https://zarifprogrammer.com/
  File Name: app_loader
*/

import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';
import 'package:jumping_dot/jumping_dot.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import 'package:tillmate/constants/colors.dart';
import 'package:tillmate/constants/spacing.dart';
import 'package:tillmate/providers/common_data_provider.dart';
import 'package:tillmate/utils/get_screensize.dart';
import 'package:tillmate/utils/get_theme_color.dart';
import 'package:tillmate/utils/is_dark.dart';

class AppLoader extends StatelessWidget {
  const AppLoader(
      {super.key,
      required this.child,
      this.isSyncing = false,
      this.isForm = true,
      this.physics,
      this.includeScrollView = true});

  final Widget child;
  final bool isSyncing;
  final bool isForm;
  final ScrollPhysics? physics;
  final bool includeScrollView;

  @override
  Widget build(BuildContext context) {
    if (isForm) {
      return Stack(
        children: [
          child,
          if (context.watch<CommonDataProvider>().isLoading)
            Container(
              decoration: BoxDecoration(
                color: AppColors.slateSwatch.withValues(
                  alpha: 0.5,
                ),
              ),
              width: getScreenSize(context, type: 'width'),
              height: getScreenSize(context),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.max,
                  children: [
                    Expanded(
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            width: AppSpacing.kDefaultPadding * 9,
                            height: AppSpacing.kDefaultPadding * 9,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  getThemeColor(context)?.shade900.withValues(
                                            alpha: 0.5,
                                          ) ??
                                      AppColors.slateSwatch.withValues(
                                        alpha: 0.5,
                                      ),
                                  getThemeColor(context)?.shade800.withValues(
                                            alpha: 0.7,
                                          ) ??
                                      AppColors.slateSwatch.withValues(
                                        alpha: 0.7,
                                      ),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(
                                AppSpacing.kDefaultPadding * 1.5,
                              ),
                            ),
                          ),
                          Lottie.asset(
                            'assets/animations/loading.json',
                            width: AppSpacing.kDefaultPadding * 16,
                            height: AppSpacing.kDefaultPadding * 16,
                          ),
                        ],
                      ),
                    ),
                    AnimatedOpacity(
                      duration: Duration(
                        seconds: 1,
                      ),
                      opacity: isSyncing ? 1 : 0,
                      child: SafeArea(
                        child: Text(
                          "Syncing Data from the Server. Please Wait...",
                          style: TextStyle(
                            color: AppColors.white,
                            fontSize: AppSpacing.kDefaultPadding * 1.05,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(
                      height: AppSpacing.kDefaultPadding * 2,
                    ),
                  ],
                ),
              ),
            ),
        ],
      );
    } else if (includeScrollView) {
      return SingleChildScrollView(
        physics: physics ?? NeverScrollableScrollPhysics(),
        child: Column(
          children: [
            AppBanner(
              title: "Syncing Data with the Server...",
              show: context.watch<CommonDataProvider>().isLoading,
              right: SizedBox(
                width: AppSpacing.kDefaultPadding,
                height: AppSpacing.kDefaultPadding,
                child: CircularProgressIndicator(
                  color: AppColors.white,
                ),
              ),
            ),
            AppBanner(
              title:
                  "Downloading your Data from the Server.\nPlease wait for few minutes...",
              show: context.watch<CommonDataProvider>().isCaching,
              color: AppColors.orangeSwatch,
              right: SizedBox(
                width: AppSpacing.kDefaultPadding,
                height: AppSpacing.kDefaultPadding,
                child: CircularProgressIndicator(
                  color: AppColors.white,
                ),
              ),
            ),
            AppBanner(
              title: "Loading more data from the Server...",
              show: context.watch<CommonDataProvider>().isInfiniteLoading,
              right: SizedBox(
                height: AppSpacing.kDefaultPadding,
                child: JumpingDots(
                  color: AppColors.white,
                  radius: 10,
                  numberOfDots: 3,
                  animationDuration: Duration(
                    milliseconds: 500,
                  ),
                ),
              ),
            ),
            AppBanner(
              title: "It seems like you are currently in Offline...",
              color: AppColors.roseSwatch,
              show: context.watch<CommonDataProvider>().noInternet,
              right: SizedBox(
                height: AppSpacing.kDefaultPadding,
                child: HeroIcon(
                  HeroIcons.exclamationTriangle,
                  color: AppColors.white,
                ),
              ),
            ),
            child,
          ],
        ),
      );
    } else {
      return Column(
        children: [
          AppBanner(
            title: "Syncing Data with the Server...",
            show: context.watch<CommonDataProvider>().isLoading,
            right: SizedBox(
              width: AppSpacing.kDefaultPadding,
              height: AppSpacing.kDefaultPadding,
              child: CircularProgressIndicator(
                color: AppColors.white,
              ),
            ),
          ),
          AppBanner(
            title:
                "Downloading your Data from the Server.\nPlease wait for few minutes...",
            show: context.watch<CommonDataProvider>().isCaching,
            color: AppColors.orangeSwatch,
            right: SizedBox(
              width: AppSpacing.kDefaultPadding,
              height: AppSpacing.kDefaultPadding,
              child: CircularProgressIndicator(
                color: AppColors.white,
              ),
            ),
          ),
          AppBanner(
            title: "Loading more data from the Server...",
            show: context.watch<CommonDataProvider>().isInfiniteLoading,
            right: SizedBox(
              height: AppSpacing.kDefaultPadding,
              child: JumpingDots(
                color: AppColors.white,
                radius: 10,
                numberOfDots: 3,
                animationDuration: Duration(
                  milliseconds: 500,
                ),
              ),
            ),
          ),
          AppBanner(
            title: "It seems like you are currently in Offline...",
            color: AppColors.roseSwatch,
            show: context.watch<CommonDataProvider>().noInternet,
            right: SizedBox(
              height: AppSpacing.kDefaultPadding,
              child: HeroIcon(
                HeroIcons.exclamationTriangle,
                color: AppColors.white,
              ),
            ),
          ),
          child,
        ],
      );
    }
  }
}

class AppBanner extends StatelessWidget {
  const AppBanner({
    super.key,
    required this.show,
    required this.title,
    required this.right,
    this.color,
  });

  final bool show;
  final String title;
  final Widget right;
  final MaterialColor? color;

  @override
  Widget build(BuildContext context) {
    return AnimatedCrossFade(
      duration: Duration(
        milliseconds: 500,
      ),
      firstChild: SizedBox(),
      secondChild: Container(
        padding: EdgeInsets.all(
          AppSpacing.kDefaultPadding,
        ),
        decoration: BoxDecoration(
          color: useThemeMode(
            context,
            light: color != null
                ? color?.shade600
                : getThemeColor(context)?.shade600,
            dark: color != null
                ? color?.shade800
                : getThemeColor(context)?.shade900.withValues(
                      alpha: 0.6,
                    ),
          ),
        ),
        width: getScreenSize(
          context,
          type: "width",
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: AppColors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            right,
          ],
        ),
      ),
      crossFadeState:
          show ? CrossFadeState.showSecond : CrossFadeState.showFirst,
    );
  }
}
