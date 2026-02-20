/*
  Author Name: Zarif Sadman
  Company: ZS Software Studio
  Website: https://zarifprogrammer.com/
  File Name: setup_app
*/

import 'package:flutter/material.dart';
import 'package:flutter_barcode_scanner_plus/flutter_barcode_scanner_plus.dart';
import 'package:heroicons/heroicons.dart';
import 'package:tillmate/api/auth.dart';
import 'package:tillmate/api/client.dart';
import 'package:tillmate/constants/colors.dart';
import 'package:tillmate/constants/hero_tags.dart';
import 'package:tillmate/constants/spacing.dart';
import 'package:tillmate/models/message.dart';
import 'package:tillmate/screens/auth/login.dart';
import 'package:tillmate/screens/auth/tenant_signup_screen.dart';
import 'package:tillmate/utils/control_loading.dart';
import 'package:tillmate/utils/get_app_logo.dart';
import 'package:tillmate/utils/get_theme_color.dart';
import 'package:tillmate/utils/get_theme_font.dart';
import 'package:tillmate/utils/is_dark.dart';
import 'package:tillmate/utils/show_success_snack_bar.dart';
import 'package:tillmate/widgets/app_loader.dart';
import 'package:tillmate/widgets/button.dart';
import 'package:tillmate/widgets/checkbox.dart';
import 'package:tillmate/widgets/input.dart';

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  late TextEditingController usernameController;
  Message? message;

  @override
  void initState() {
    super.initState();
    usernameController = TextEditingController();
  }

  @override
  void dispose() {
    usernameController.dispose();
    super.dispose();
  }

  Future<void> handleSubmit(BuildContext context) async {
    await Loading.start(context);

    String username = usernameController.text.trim();
    String installUrl = "https://$username.usetillmate.com";

    // Ensure no trailing slash if user somehow entered it (though less likely with just username)
    if (installUrl.endsWith('/')) {
        installUrl = installUrl.substring(0, installUrl.length - 1);
    }

    message = await setup(
      {
        "install_url": installUrl,
        "app_key": "000000",
      },
    );
    setState(() {});

    await Loading.stop(context);

    if (message?.success == true) {
      showSnackBar(
        message?.message,
        context,
      );

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (ctx) => LoginScreen(),
        ),
      );
    } else {
      showSnackBar(
        message?.message,
        context,
        type: "error",
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppLoader(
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
                          "Connect Server with this App",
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
                          controller: usernameController,
                          hintText: "Username",
                          icon: HeroIcons.user,
                          fancy: true,
                          // If the error relates to install_url, we show it here since we derive URL from username
                          errorLine: message?.errors?['install_url'],
                        ),
                        const SizedBox(
                          height: AppSpacing.kDefaultPadding * 3,
                        ),
                        AppButton(
                          onPressed: () {
                            handleSubmit(context);
                          },
                          title: "Continue",
                          bgColor: const Color(0xFF406ff0),
                          textColor: Colors.white,
                        ),
                        const SizedBox(height: 24),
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
