import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';
import 'package:tillmate/constants/colors.dart';
import 'package:tillmate/constants/spacing.dart';
import 'package:tillmate/utils/get_screensize.dart';
import 'package:tillmate/utils/get_theme_color.dart';
import 'package:tillmate/utils/get_theme_font.dart';
import 'package:tillmate/utils/is_dark.dart';

class AppTagsInput extends StatefulWidget {
  final String hintText;
  final String? placeholder;
  final List<String>? initialTags;
  final Function(List<String>) onChanged;
  final String? errorLine;
  final String? info;
  final bool showInfoIcon;

  const AppTagsInput({
    super.key,
    required this.hintText,
    this.placeholder,
    this.initialTags,
    required this.onChanged,
    this.errorLine,
    this.info,
    this.showInfoIcon = false,
  });

  @override
  State<AppTagsInput> createState() => _AppTagsInputState();
}

class _AppTagsInputState extends State<AppTagsInput> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  List<String> _tags = [];

  @override
  void initState() {
    super.initState();
    if (widget.initialTags != null && widget.initialTags!.isNotEmpty) {
      _tags = List<String>.from(widget.initialTags!);
    }
  }

  void _addTag(String value) {
    final tag = value.trim();
    if (tag.isNotEmpty && !_tags.contains(tag)) {
      setState(() {
        _tags.add(tag);
      });
      widget.onChanged(_tags);
      _controller.clear();
    }
  }

  void _removeTag(int index) {
    setState(() {
      _tags.removeAt(index);
    });
    widget.onChanged(_tags);
  }

  void _processInput(String value) {
    // Handle comma-separated values
    if (value.contains(',')) {
      final parts = value.split(',');
      for (int i = 0; i < parts.length - 1; i++) {
        _addTag(parts[i]);
      }
      _controller.text = parts.last;
      // Move cursor to end
      _controller.selection = TextSelection.fromPosition(
        TextPosition(offset: _controller.text.length),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeColor = getThemeColor(context);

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
                light: widget.errorLine != null
                    ? AppColors.roseSwatch
                    : themeColor?.shade800.withValues(alpha: 0.5),
                dark: widget.errorLine != null
                    ? AppColors.roseSwatch.shade400
                    : themeColor?.shade100.withValues(alpha: 0.5),
              ),
            ),
            color: useThemeMode(
              context,
              light: themeColor?.shade200.withValues(alpha: 0.5),
              dark: themeColor?.shade100.withValues(alpha: 0.1),
            ),
            borderRadius: BorderRadius.circular(AppSpacing.kDefaultPadding),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Display existing tags
              if (_tags.isNotEmpty)
                Wrap(
                  spacing: AppSpacing.kDefaultPadding * 0.5,
                  runSpacing: AppSpacing.kDefaultPadding * 0.5,
                  children: _tags.asMap().entries.map((entry) {
                    final index = entry.key;
                    final tag = entry.value;
                    return Chip(
                      label: Text(
                        tag,
                        style: TextStyle(
                          fontSize: AppSpacing.kDefaultPadding * 0.9,
                          fontFamily: getThemeFont(context),
                          color: useThemeMode(
                            context,
                            light: themeColor?.shade900,
                            dark: themeColor?.shade100,
                          ),
                        ),
                      ),
                      deleteIcon: HeroIcon(
                        HeroIcons.xMark,
                        size: AppSpacing.kDefaultPadding * 1.2,
                        color: useThemeMode(
                          context,
                          light: themeColor?.shade900,
                          dark: themeColor?.shade100,
                        ),
                      ),
                      onDeleted: () => _removeTag(index),
                      backgroundColor: useThemeMode(
                        context,
                        light: themeColor?.shade300,
                        dark: themeColor?.shade800,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppSpacing.kDefaultPadding * 0.8,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              if (_tags.isNotEmpty)
                const SizedBox(height: AppSpacing.kDefaultPadding * 0.5),

              // Input field
              TextField(
                controller: _controller,
                focusNode: _focusNode,
                style: TextStyle(
                  fontSize: AppSpacing.kDefaultPadding,
                  fontFamily: getThemeFont(context),
                  color: useThemeMode(
                    context,
                    light: themeColor?.shade900,
                    dark: themeColor?.shade100,
                  ),
                ),
                decoration: InputDecoration(
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: AppSpacing.kDefaultPadding * 0.5,
                    horizontal: AppSpacing.kDefaultPadding,
                  ),
                  labelText: widget.hintText,
                  labelStyle: TextStyle(
                    fontSize: AppSpacing.kDefaultPadding,
                    fontFamily: getThemeFont(context),
                    color: useThemeMode(
                      context,
                      light: widget.errorLine != null
                          ? AppColors.roseSwatch
                          : themeColor?.shade900,
                      dark: widget.errorLine != null
                          ? AppColors.roseSwatch.shade400
                          : themeColor?.shade100,
                    ),
                  ),
                  hintText:
                      widget.placeholder ?? 'Type and press Enter or comma',
                  hintStyle: TextStyle(
                    fontSize: AppSpacing.kDefaultPadding * 0.9,
                    fontFamily: getThemeFont(context),
                    color: useThemeMode(
                      context,
                      light: widget.errorLine != null
                          ? AppColors.roseSwatch
                          : themeColor?.shade900.withValues(alpha: 0.6),
                      dark: widget.errorLine != null
                          ? AppColors.roseSwatch.shade400
                          : themeColor?.shade100.withValues(alpha: 0.6),
                    ),
                  ),
                  suffixIcon: widget.info != null && widget.showInfoIcon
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
                                      light: themeColor?.shade100,
                                      dark: themeColor?.shade900.withOpacity(0.95),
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
                                            light: themeColor?.shade900,
                                            dark: themeColor?.shade100,
                                          ),
                                        ),
                                        const SizedBox(
                                          height:
                                              AppSpacing.kDefaultPadding * 0.5,
                                        ),
                                        Text(
                                          widget.info!,
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            color: useThemeMode(
                                              context,
                                              light: themeColor?.shade900,
                                              dark: themeColor?.shade100,
                                            ),
                                            fontSize:
                                                AppSpacing.kDefaultPadding *
                                                    1.2,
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
                            HeroIcons.informationCircle,
                            style: HeroIconStyle.solid,
                            color: useThemeMode(
                              context,
                              light:
                                  themeColor?.shade800.withValues(alpha: 0.7),
                              dark: themeColor?.shade200.withValues(alpha: 0.7),
                            ),
                            size: AppSpacing.kDefaultPadding * 1.5,
                          ),
                        )
                      : null,
                  border: InputBorder.none,
                ),
                onChanged: (value) {
                  _processInput(value);
                },
                onSubmitted: (value) {
                  _addTag(value);
                },
                textInputAction: TextInputAction.done,
              ),
            ],
          ),
        ),

        // Info text without icon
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
                  light: themeColor?.shade900,
                  dark: themeColor?.shade100,
                ),
                fontSize: AppSpacing.kDefaultPadding * 0.8,
              ),
            ),
          ),

        // Error message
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
}
