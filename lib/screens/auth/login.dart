/*
  Author Name: Zarif Sadman
  Company: ZS Software Studio
  Website: https://zarifprogrammer.com/
  File Name: login
*/

import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:provider/provider.dart';
import 'package:tillmate/api/auth.dart';
import 'package:tillmate/constants/colors.dart';
import 'package:tillmate/constants/hero_tags.dart';
import 'package:tillmate/constants/spacing.dart';
import 'package:tillmate/models/message.dart';
import 'package:tillmate/providers/common_data_provider.dart';
import 'package:tillmate/screens/auth/forget_password.dart';
import 'package:tillmate/screens/auth/tenant_signup_screen.dart';
import 'package:tillmate/utils/control_loading.dart';
import 'package:tillmate/utils/get_app_logo.dart';
import 'package:tillmate/utils/get_theme_color.dart';
import 'package:tillmate/utils/get_theme_font.dart';
import 'package:tillmate/utils/is_dark.dart';
import 'package:tillmate/utils/show_success_snack_bar.dart';
import 'package:tillmate/widgets/app_loader.dart';
import 'package:tillmate/widgets/button.dart';
import 'package:tillmate/widgets/custom_view_screen.dart';
import 'package:tillmate/widgets/input.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late TextEditingController userNameController;
  late TextEditingController passwordController;
  Message? message;
  bool isSyncing = false;

  @override
  void initState() {
    super.initState();
    userNameController = TextEditingController();
    passwordController = TextEditingController();
  }

  @override
  void dispose() {
    userNameController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> handleSubmit(BuildContext context) async {
    await Loading.start(context);

    message = await login(
      {
        "name": userNameController.text,
        "password": passwordController.text,
      },
    );
    setState(() {});

    await Loading.stop(context);

    if (message?.success == true) {
      await OneSignal.login(message!.data!['user']['id'].toString());
      showSnackBar(
        message?.message,
        context,
      );

      await Loading.start(context);

      await context.read<CommonDataProvider>().getData();

      Navigator.of(context).pushReplacement(
MaterialPageRoute(
            settings: const RouteSettings(name: '/dashboard'),
            builder: (ctx) => const CustomViewScreen(
              apiUrl: '/dashboard',
            title: 'Dashboard',
          ),
        ),
      );
    } else {
      showSnackBar(
        message?.message,
        context,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppLoader(
        isSyncing: isSyncing,
        child: Container(
          color: Colors.white,
          width: double.infinity,
          height: double.infinity,
          child: Center(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 400),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.max,
                      children: [
                        Hero(
                          tag: AppHeroTags.appLogo,
                          child: Image.asset(
                            getAppLogo(context)!,
                            height: AppSpacing.kDefaultPadding * 4.5,
                          ),
                        ),
                        const SizedBox(
                          height: AppSpacing.kDefaultPadding,
                        ),
                        Text(
                          "Login to Your Account",
                          style: TextStyle(
                            fontSize: AppSpacing.kDefaultPadding * 1.5,
                            fontWeight: FontWeight.w600,
                            fontStyle: FontStyle.italic,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(
                          height: AppSpacing.kDefaultPadding * 3.5,
                        ),
                        AppInput(
                          controller: userNameController,
                          hintText: "User Name",
                          icon: HeroIcons.user,
                          fancy: true,
                          errorLine: message?.errors?['name'],
                        ),
                        const SizedBox(
                          height: AppSpacing.kDefaultPadding,
                        ),
                        AppInput(
                          controller: passwordController,
                          hintText: "Password",
                          icon: HeroIcons.key,
                          password: true,
                          fancy: true,
                          errorLine: message?.errors?['password'],
                        ),
                        const SizedBox(
                          height: AppSpacing.kDefaultPadding,
                        ),
                        if (context
                                .watch<CommonDataProvider>()
                                .generalSetting
                                ?.disableForgotPassword !=
                            true) ...[
                          Container(
                            padding: const EdgeInsets.only(
                              right: AppSpacing.kDefaultPadding * 2,
                            ),
                            width: double.infinity,
                            child: InkWell(
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (ctx) => const ForgetPasswordScreen(),
                                  ),
                                );
                              },
                              child: RichText(
                                textAlign: TextAlign.end,
                                text: TextSpan(
                                  style: TextStyle(
                                    fontSize: AppSpacing.kDefaultPadding * 0.8,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black54,
                                    fontFamily: getThemeFont(context),
                                  ),
                                  children: [
                                    TextSpan(
                                      text: "Forgot Password?",
                                      style: TextStyle(
                                        height: 1.2,
                                        color: Colors.black87,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(
                            height: AppSpacing.kDefaultPadding * 3,
                          ),
                        ],
                        AppButton(
                          onPressed: () {
                            handleSubmit(context);
                          },
                          title: "Submit",
                          bgColor: const Color(0xFF406ff0),
                          textColor: Colors.white,
                        ),
                        const SizedBox(
                          height: AppSpacing.kDefaultPadding * 4,
                        ),
                        if (context.watch<CommonDataProvider>().usingDemo)
                          AppButton(
                            bgColor: getThemeColor(context)?.shade900.withValues(
                                  alpha: 0.3,
                                ),
                            textColor: getThemeColor(context)?.shade100,
                            onPressed: () {
                              setState(() {
                                userNameController.text = "admin";
                                passwordController.text = "admin";
                              });
                              handleSubmit(context);
                            },
                            title: "Login as Demo Admin",
                            fontSize: AppSpacing.kDefaultPadding,
                            padding: EdgeInsets.symmetric(
                              vertical: AppSpacing.kDefaultPadding,
                              horizontal: AppSpacing.kDefaultPadding * 1.5,
                            ),
                          ),
                        const SizedBox(
                          height: AppSpacing.kDefaultPadding * 2,
                        ),
                        InkWell(
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (ctx) => const TenantSignupScreen(),
                              ),
                            );
                          },
                          child: Center(
                            child: Text(
                              "Don't have an account? Create new account",
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: Colors.grey.shade700,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
