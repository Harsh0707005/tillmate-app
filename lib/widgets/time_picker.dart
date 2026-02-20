/*
  Author Name: Zarif Sadman
  Company: ZS Software Studio
  Website: https://zarifprogrammer.com/
  File Name: time_picker
*/

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';
import 'package:intl/intl.dart';
import 'package:tillmate/constants/colors.dart';
import 'package:tillmate/constants/spacing.dart';
import 'package:tillmate/utils/get_screensize.dart';
import 'package:tillmate/utils/get_theme_color.dart';
import 'package:tillmate/utils/get_theme_font.dart';
import 'package:tillmate/utils/is_dark.dart';
import 'package:tillmate/widgets/button.dart';

class AppTimePicker extends StatefulWidget {
  const AppTimePicker({
    super.key,
    required this.hintText,
    this.prefix,
    this.icon,
    this.controller,
    this.info,
    this.showInfoIcon = true,
    this.onChanged,
    this.fancy = false,
    this.value,
    this.startingDate,
    this.endingDate,
    this.errorLine,
    this.formatSpecifier,
  });

  final String hintText;
  final Widget? prefix;
  final HeroIcons? icon;
  final TextEditingController? controller;
  final String? info;
  final bool showInfoIcon;
  final DateTime? value;
  final DateTime? startingDate;
  final DateTime? endingDate;
  final void Function(DateTime)? onChanged;
  final bool fancy;
  final String? errorLine;
  final String? formatSpecifier;

  @override
  State<AppTimePicker> createState() => _AppTimePickerState();
}

class _AppTimePickerState extends State<AppTimePicker> {
  bool isLoading = false;
  DateTime changedTimeIOS = DateTime.now();
  DateTime? selectedTime;

  @override
  void initState() {
    super.initState();
    if (widget.value != null) {
      selectedTime = widget.value;
      widget.controller?.text =
          DateFormat(widget.formatSpecifier ?? 'jm').format(widget.value!);
      setState(() {
        changedTimeIOS = widget.value!;
      });
    } else if (widget.controller?.text.trim() != "" &&
        widget.controller?.text != "Select a Time") {
      // Try to parse existing time from controller
      final parsed = DateTime.tryParse(widget.controller!.text);
      if (parsed != null) {
        selectedTime = parsed;
        changedTimeIOS = parsed;
      }
    }

    // Always show placeholder if no time selected
    if (selectedTime == null) {
      widget.controller?.text = "Select a Time";
    }
  }

  Future<void> pickTime() async {
    widget.controller?.text = "Loading...";
    setState(() {
      isLoading = true;
    });

    if (!kIsWeb) {
      await showDialog(
        context: context,
        barrierColor: Colors.black54,
        builder: (context) => Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24),
          child: Container(
            constraints: BoxConstraints(
              maxWidth: 400,
              maxHeight: MediaQuery.of(context).size.height * 0.6,
            ),
            decoration: BoxDecoration(
              color: Theme.of(context).dialogBackgroundColor,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: AppSpacing.kDefaultPadding * 20,
                  child: CupertinoDatePicker(
                    mode: CupertinoDatePickerMode.time,
                    initialDateTime: changedTimeIOS,
                    minimumDate: widget.startingDate ?? DateTime(1970),
                    maximumDate: widget.endingDate ?? DateTime(2100),
                    onDateTimeChanged: (DateTime newDateTime) {
                      widget.controller?.text =
                          DateFormat(widget.formatSpecifier ?? 'jm')
                              .format(newDateTime);
                      setState(() {
                        changedTimeIOS = newDateTime;
                        selectedTime = newDateTime;
                      });
                    },
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.kDefaultPadding,
                  ),
                  width: double.infinity,
                  child: AppButton(
                    title: "Done",
                    onPressed: () {
                      widget.controller?.text =
                          DateFormat(widget.formatSpecifier ?? 'jm')
                              .format(changedTimeIOS);
                      setState(() {
                        selectedTime = changedTimeIOS;
                      });
                      Navigator.of(context).pop();
                    },
                  ),
                )
              ],
            ),
          ),
        ),
      );
      widget.controller?.text =
          DateFormat(widget.formatSpecifier ?? 'jm').format(changedTimeIOS);
      setState(() {
        isLoading = false;
        selectedTime = changedTimeIOS;
      });
      if (widget.onChanged != null) {
        widget.onChanged!(changedTimeIOS);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: MediaQuery.of(context).size.width * 0.9,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.kDefaultPadding * 0.8,
            vertical: AppSpacing.kDefaultPadding * 0.3,
          ),
          decoration: BoxDecoration(
            border: Border.all(
              width: 0.5,
              color: useThemeMode(
                context,
                light: getThemeColor(context)?.shade800.withValues(alpha: 0.5),
                dark: getThemeColor(context)?.shade100.withValues(alpha: 0.5),
              ),
            ),
            color: useThemeMode(
              context,
              light: widget.fancy
                  ? getThemeColor(context)?.shade100.withValues(alpha: 0.9)
                  : getThemeColor(context)?.shade200.withValues(alpha: 0.5),
              dark: widget.fancy
                  ? getThemeColor(context)?.shade900.withValues(alpha: 0.9)
                  : getThemeColor(context)?.shade100.withValues(alpha: 0.1),
            ),
            borderRadius: BorderRadius.circular(AppSpacing.kDefaultPadding),
            boxShadow: widget.fancy
                ? [
                    BoxShadow(
                      color: useThemeMode(
                        context,
                        light: getThemeColor(context)
                            ?.shade100
                            .withValues(alpha: 0.25),
                        dark: getThemeColor(context)
                            ?.shade900
                            .withValues(alpha: 0.5),
                      ),
                      spreadRadius: 2,
                      blurRadius: 5,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () async {
                    if (!isLoading) {
                      await pickTime();
                    }
                  },
                  child: TextField(
                    readOnly: true,
                    enabled: false,
                    controller: widget.controller,
                    decoration: InputDecoration(
                      contentPadding: EdgeInsets.symmetric(
                        vertical: widget.fancy
                            ? AppSpacing.kDefaultPadding
                            : AppSpacing.kDefaultPadding * 0.5,
                        horizontal: AppSpacing.kDefaultPadding,
                      ),
                      label: widget.fancy ? null : Text(widget.hintText),
                      hintText: "Select Date",
                      labelStyle: TextStyle(
                        fontSize: AppSpacing.kDefaultPadding,
                        fontFamily: getThemeFont(context),
                        color: useThemeMode(
                          context,
                          light: getThemeColor(context)?.shade900,
                          dark: getThemeColor(context)?.shade100,
                        ),
                      ),
                      hintStyle: TextStyle(
                        fontSize: AppSpacing.kDefaultPadding,
                        fontFamily: getThemeFont(context),
                        color: useThemeMode(
                          context,
                          light: getThemeColor(context)
                              ?.shade900
                              .withValues(alpha: 0.6),
                          dark: getThemeColor(context)
                              ?.shade100
                              .withValues(alpha: 0.6),
                        ),
                      ),
                      prefixIconColor: useThemeMode(
                        context,
                        light: getThemeColor(context)
                            ?.shade800
                            .withValues(alpha: 0.6),
                        dark: getThemeColor(context)
                            ?.shade200
                            .withValues(alpha: 0.6),
                      ),
                      prefixIcon: widget.icon == null &&
                              widget.prefix == null &&
                              !isLoading
                          ? null
                          : isLoading
                              ? const SizedBox(
                                  width: AppSpacing.kDefaultPadding * 0.5,
                                  height: AppSpacing.kDefaultPadding * 0.5,
                                  child: CircularProgressIndicator.adaptive(),
                                )
                              : Padding(
                                  padding: EdgeInsets.only(
                                    right: widget.icon == null &&
                                            widget.prefix == null &&
                                            !isLoading
                                        ? 0
                                        : AppSpacing.kDefaultPadding * 0.5,
                                  ),
                                  child: widget.prefix == null
                                      ? widget.icon != null
                                          ? HeroIcon(
                                              widget.icon!,
                                              style: HeroIconStyle.solid,
                                              size: AppSpacing.kDefaultPadding *
                                                  1.6,
                                            )
                                          : const SizedBox(
                                              width: 0,
                                            )
                                      : widget.prefix!,
                                ),
                      suffixIconColor: useThemeMode(
                        context,
                        light: getThemeColor(context)
                            ?.shade800
                            .withValues(alpha: 0.7),
                        dark: getThemeColor(context)
                            ?.shade200
                            .withValues(alpha: 0.7),
                      ),
                      border: InputBorder.none,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(
                  left: AppSpacing.kDefaultPadding * 0.5,
                ),
                child: inputIcons(context),
              ),
            ],
          ),
        ),
        if (widget.info != null && !widget.showInfoIcon)
          Container(
            padding: const EdgeInsets.only(
              left: AppSpacing.kDefaultPadding * 1.5,
              right: AppSpacing.kDefaultPadding * 1.5,
              top: AppSpacing.kDefaultPadding * 0.5,
            ),
            width: double.infinity,
            child: Text(
              widget.info!,
              textAlign: TextAlign.start,
              maxLines: 5,
              style: TextStyle(
                color: useThemeMode(
                  context,
                  light: getThemeColor(context)?.shade900,
                  dark: getThemeColor(context)?.shade100,
                ),
                fontSize: AppSpacing.kDefaultPadding * 0.8,
              ),
            ),
          ),
        if (widget.errorLine != null)
          Container(
            padding: const EdgeInsets.only(
              left: AppSpacing.kDefaultPadding * 1.5,
              right: AppSpacing.kDefaultPadding * 1.5,
              top: AppSpacing.kDefaultPadding * 0.5,
            ),
            width: double.infinity,
            child: Text(
              widget.errorLine!,
              textAlign: TextAlign.start,
              maxLines: 5,
              style: TextStyle(
                color: AppColors.roseSwatch.shade600,
                fontSize: AppSpacing.kDefaultPadding * 0.8,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
      ],
    );
  }

  Widget inputIcons(BuildContext context) {
    return widget.info != null && widget.showInfoIcon
        ? IconButton(
            onPressed: () {
              showDialog(
                context: context,
                barrierColor: Colors.black54,
                builder: (BuildContext context) => Dialog(
                  backgroundColor: Colors.transparent,
                  insetPadding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Container(
                    constraints: BoxConstraints(
                      maxWidth: 400,
                      maxHeight: getScreenSize(context) * 0.5,
                    ),
                    padding: const EdgeInsets.all(AppSpacing.kDefaultPadding),
                    decoration: BoxDecoration(
                      color: useThemeMode(
                        context,
                        light: getThemeColor(context)?.shade100,
                        dark: getThemeColor(context)?.shade900.withOpacity(0.95),
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          HeroIcon(
                            HeroIcons.informationCircle,
                            size: AppSpacing.kDefaultPadding * 3,
                            color: useThemeMode(
                              context,
                              light: getThemeColor(context)?.shade900,
                              dark: getThemeColor(context)?.shade100,
                            ),
                          ),
                          const SizedBox(
                            height: AppSpacing.kDefaultPadding * 0.5,
                          ),
                          Text(
                            widget.info!,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: useThemeMode(
                                context,
                                light: getThemeColor(context)?.shade900,
                                dark: getThemeColor(context)?.shade100,
                              ),
                              fontSize: AppSpacing.kDefaultPadding * 1.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
            icon: HeroIcon(
              HeroIcons.questionMarkCircle,
              style: HeroIconStyle.outline,
              color: useThemeMode(
                context,
                light: getThemeColor(context)?.shade800.withValues(alpha: 0.7),
                dark: getThemeColor(context)?.shade200.withValues(alpha: 0.7),
              ),
              size: AppSpacing.kDefaultPadding * 1.2,
            ),
          )
        : const SizedBox(
            width: 0,
            height: 0,
          );
  }
}
