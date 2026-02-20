/*
  Author Name: Zarif Sadman
  Company: ZS Software Studio
  Website: https://zarifprogrammer.com/
  File Name: welcome
*/

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tillmate/constants/colors.dart';
import 'package:tillmate/constants/hero_tags.dart';
import 'package:tillmate/constants/keys.dart';
import 'package:tillmate/constants/spacing.dart';
import 'package:tillmate/providers/common_data_provider.dart';
import 'package:tillmate/screens/auth/login.dart';
import 'package:tillmate/screens/auth/setup_app.dart';
import 'package:tillmate/utils/get_app_logo.dart';
import 'package:tillmate/widgets/custom_view_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  @override
  void initState() {
    super.initState();
    getAppData();
  }

  Future<void> getAppData() async {
    await Provider.of<CommonDataProvider>(context, listen: false).getData();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: Future.delayed(
        const Duration(seconds: 2),
        () async {
          await getAppData();

          final SharedPreferences prefs = await SharedPreferences.getInstance();
          String? apiUrl = prefs.getString(AppKeys.saleproInstallURL);
          String? spToken = prefs.getString(AppKeys.saleproSetupToken);

              if (apiUrl != null && spToken != null) {
            if (Provider.of<CommonDataProvider>(context, listen: false).user !=
                null) {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  settings: const RouteSettings(name: '/dashboard'),
                  builder: (ctx) => CustomViewScreen(
                    apiUrl: '/dashboard',
                    title: 'Dashboard',
                  ),
                ),
              );
            } else {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder: (ctx) => const LoginScreen(),
                ),
              );
            }
          } else {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (ctx) => const SetupScreen(),
              ),
            );
          }
        },
      ),
      builder: (context, snapshot) {
        return Scaffold(
          body: Container(
            color: Colors.white,
            width: double.infinity,
            height: double.infinity,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Hero(
                    tag: AppHeroTags.appLogo,
                    child: Image.asset(
                      getAppLogo(context)!,
                      height: AppSpacing.kDefaultPadding * 6,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
