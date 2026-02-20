/*
  Author Name: Zarif Sadman
  Company: ZS Software Studio
  Website: https://zarifprogrammer.com/
  File Name: import_data
*/

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:tillmate/constants/colors.dart';
import 'package:tillmate/constants/spacing.dart';
import 'package:tillmate/utils/get_theme_color.dart';
import 'package:tillmate/widgets/button.dart';
import 'package:tillmate/widgets/file_picker.dart';
import 'package:tillmate/widgets/form.dart';

class ImportData extends StatelessWidget {
  const ImportData({
    super.key,
    this.prefix,
    this.suffix,
    this.controller,
    this.fileLink,
    this.hintText,
    this.sampleFileName,
    this.downloadTitle,
  });

  final List<Widget>? prefix;
  final List<Widget>? suffix;
  final TextEditingController? controller;
  final String? fileLink;
  final String? hintText;
  final String? sampleFileName;
  final String? downloadTitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: generateInputGroups([
        if (prefix != null)
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.kDefaultPadding * 0.5,
            ),
            child: Column(
              children: prefix!,
            ),
          ),
        AppFilePicker(
          hintText: hintText ?? "Upload CSV File",
          allowMultiple: false,
          controller: controller,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.kDefaultPadding * 0.25,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                sampleFileName ?? "Sample File",
                style: TextStyle(
                  fontSize: AppSpacing.kDefaultPadding,
                ),
              ),
              const SizedBox(
                height: AppSpacing.kDefaultPadding,
              ),
              SizedBox(
                width: double.infinity,
                child: Transform.scale(
                  scale: 0.9,
                  child: AppButton(
                    title: downloadTitle ?? "Download",
                    onPressed: () {},
                    icon: const Icon(
                      FontAwesomeIcons.download,
                    ),
                    bgColor: getThemeColor(context),
                    textColor: AppColors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
        ...?suffix,
      ]),
    );
  }
}
