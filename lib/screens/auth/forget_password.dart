/*
  Author Name: Zarif Sadman
  Company: ZS Software Studio
  Website: https://zarifprogrammer.com/
  File Name: forget_password
*/

import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';
import 'package:tillmate/api/auth.dart';
import 'package:tillmate/constants/hero_tags.dart';
import 'package:tillmate/constants/spacing.dart';
import 'package:tillmate/screens/auth/login.dart';
import 'package:tillmate/utils/get_app_logo.dart';
import 'package:tillmate/utils/get_theme_font.dart';
import 'package:tillmate/utils/control_loading.dart';
import 'package:tillmate/utils/show_success_snack_bar.dart';
import 'package:tillmate/widgets/button.dart';
import 'package:tillmate/widgets/input.dart';

class ForgetPasswordScreen extends StatefulWidget {
  const ForgetPasswordScreen({super.key});

  @override
  State<ForgetPasswordScreen> createState() => _ForgetPasswordScreenState();
}

class _ForgetPasswordScreenState extends State<ForgetPasswordScreen> {
  late TextEditingController emailController;

  @override
  void initState() {
    super.initState();
    emailController = TextEditingController();
  }

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit(BuildContext context) async {
    final email = emailController.text.trim();
    if (email.isEmpty) {
      showSnackBar('Please enter your email address', context, type: 'error');
      return;
    }
    await Loading.start(context);
    final message = await forgotPassword(email);
    await Loading.stop(context);
    if (message.success == true) {
      showSnackBar(message.message ?? 'Password reset link sent to your email', context, type: 'success');
      if (context.mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (ctx) => const LoginScreen()),
        );
      }
    } else {
      showSnackBar(message.message ?? 'Could not send reset link. Try again or contact support.', context, type: 'error');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        color: Colors.white,
        width: double.infinity,
        height: double.infinity,
        child: Center(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Hero(
                  tag: AppHeroTags.appLogo,
                  child: Image.asset(
                    getAppLogo(context)!,
                    height: AppSpacing.kDefaultPadding * 3,
                  ),
                ),
                const SizedBox(
                  height: AppSpacing.kDefaultPadding,
                ),
                Text(
                  "Reset Your Password",
                  style: TextStyle(
                    fontSize: AppSpacing.kDefaultPadding * 1.5,
                    fontWeight: FontWeight.w600,
                    fontStyle: FontStyle.italic,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: AppSpacing.kDefaultPadding * 0.5),
                Text(
                  "Enter your email and we'll send you a link to reset your password.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: AppSpacing.kDefaultPadding * 0.85,
                    color: Colors.black54,
                    fontFamily: getThemeFont(context),
                  ),
                ),
                const SizedBox(
                  height: AppSpacing.kDefaultPadding * 3.5,
                ),
                AppInput(
                  controller: emailController,
                  hintText: "Email Address",
                  icon: HeroIcons.envelope,
                  keyboardType: TextInputType.emailAddress,
                  fancy: true,
                ),
                const SizedBox(
                  height: AppSpacing.kDefaultPadding * 3,
                ),
                AppButton(
                  onPressed: () => _handleSubmit(context),
                  title: "Send Reset Link",
                  bgColor: const Color(0xFF406ff0),
                  textColor: Colors.white,
                ),
                const SizedBox(
                  height: AppSpacing.kDefaultPadding * 4,
                ),
                SizedBox(
                  width: double.infinity,
                  child: InkWell(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (ctx) => const LoginScreen(),
                        ),
                      );
                    },
                    child: RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        style: TextStyle(
                          fontSize: AppSpacing.kDefaultPadding * 0.8,
                          fontWeight: FontWeight.w600,
                          color: Colors.black54,
                          fontFamily: getThemeFont(context),
                        ),
                        text: "Back to ",
                        children: [
                          TextSpan(
                            text: "Login",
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
                  height: AppSpacing.kDefaultPadding,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
