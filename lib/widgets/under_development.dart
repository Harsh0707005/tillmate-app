import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:salepro/constants/spacing.dart';
import 'package:salepro/utils/get_app_logo.dart';
import 'package:salepro/widgets/drawer.dart';

class UnderDevelopmentScreen extends StatelessWidget {
  const UnderDevelopmentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      drawer: const AppDrawer(),
      body: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(
          vertical: AppSpacing.kDefaultPadding * 4,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.all(
                AppSpacing.kDefaultPadding,
              ),
              child: Image.asset(
                getAppLogo(context)!,
                height: AppSpacing.kDefaultPadding * 4,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.kDefaultPadding,
              ),
              child: Text(
                'Sorry, this page is on under development...',
                style: TextStyle(
                  fontSize: AppSpacing.kDefaultPadding * 2,
                  fontWeight: FontWeight.w700,
                  fontFamily: GoogleFonts.firaSansCondensed().fontFamily,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
