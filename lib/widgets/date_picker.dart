/*
  Author Name: Zarif Sadman
  Company: ZS Software Studio
  Website: https://zarifprogrammer.com/
  File Name: date_picker
*/

import 'dart:io';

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

class AppDatePicker extends StatefulWidget {
  const AppDatePicker({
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
  final List? errorLine;
  final String? formatSpecifier;

  @override
  State<AppDatePicker> createState() => _AppDatePickerState();
}

class _AppDatePickerState extends State<AppDatePicker> {
  bool isLoading = false;
  DateTime changedDateIOS = DateTime.now();
  DateTime? selectedDate;

  @override
  void initState() {
    super.initState();
    if (widget.value != null) {
      selectedDate = widget.value;
      widget.controller?.text =
          DateFormat(widget.formatSpecifier ?? 'dd MMMM, yyyy')
              .format(widget.value!);
      setState(() {
        changedDateIOS = widget.value!;
      });
    } else if (widget.controller?.text.trim() != "" &&
        widget.controller?.text != "Select a Date") {
      // Try to parse existing date from controller
      final parsed = DateTime.tryParse(widget.controller!.text);
      if (parsed != null) {
        selectedDate = parsed;
        changedDateIOS = parsed;
      }
    }

    // Always show placeholder if no date selected
    if (selectedDate == null) {
      widget.controller?.text = "Select a Date";
    }
  }

  Future<void> pickDate() async {
    widget.controller?.text = "Loading...";
    setState(() {
      isLoading = true;
    });

    if (!kIsWeb) {
      if (Platform.isIOS) {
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
                      mode: CupertinoDatePickerMode.date,
                      initialDateTime: changedDateIOS,
                      minimumDate: widget.startingDate ?? DateTime(1970),
                      maximumDate: widget.endingDate ?? DateTime(2100),
                      onDateTimeChanged: (DateTime newDateTime) {
                        widget.controller?.text =
                            DateFormat(widget.formatSpecifier ?? 'dd MMMM, yyyy')
                                .format(newDateTime);
                        setState(() {
                          changedDateIOS = newDateTime;
                          selectedDate = newDateTime;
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
                            DateFormat(widget.formatSpecifier ?? 'dd MMMM, yyyy')
                                .format(changedDateIOS);
                        setState(() {
                          selectedDate = changedDateIOS;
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
            DateFormat(widget.formatSpecifier ?? 'dd MMMM, yyyy')
                .format(changedDateIOS);
        setState(() {
          isLoading = false;
          selectedDate = changedDateIOS;
        });

        if (widget.onChanged != null) {
          widget.onChanged!(changedDateIOS);
        }
      } else if (Platform.isAndroid) {
        final DateTime? picked = await showDatePicker(
          context: context,
          initialDate: widget.value,
          firstDate: widget.startingDate ?? DateTime(1970),
          lastDate: widget.endingDate ?? DateTime(2100),
        );
        if (picked != null) {
          widget.controller?.text =
              DateFormat(widget.formatSpecifier ?? 'dd MMMM, yyyy')
                  .format(picked);
          setState(() {
            isLoading = false;
            selectedDate = picked;
          });
          if (widget.onChanged != null) {
            widget.onChanged!(picked);
          }
        } else {
          widget.controller?.text = "Select a Date";
          setState(() {
            isLoading = false;
            selectedDate = null;
          });
        }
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
                      await pickDate();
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: widget.errorLine!
                  .map(
                    (e) => Text(
                      e.toString(),
                      textAlign: TextAlign.start,
                      maxLines: 5,
                      style: TextStyle(
                        color: AppColors.roseSwatch.shade600,
                        fontSize: AppSpacing.kDefaultPadding * 0.8,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  )
                  .toList(),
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
