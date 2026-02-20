/*
  Author Name: Harsh Master
  File Name: markup_modal
  Description: Add Markup modal for POS - matches web pos.blade.php markup-input-modal
*/

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tillmate/constants/colors.dart';
import 'package:tillmate/utils/is_dark.dart';

class MarkupModal extends StatefulWidget {
  final String productName;
  final double currentMarkup;
  final Function(double markupAmount) onSave;
  final VoidCallback onCancel;

  const MarkupModal({
    super.key,
    required this.productName,
    required this.currentMarkup,
    required this.onSave,
    required this.onCancel,
  });

  @override
  State<MarkupModal> createState() => _MarkupModalState();
}

class _MarkupModalState extends State<MarkupModal> {
  late TextEditingController _controller;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.currentMarkup.toStringAsFixed(2),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
      _controller.selection = TextSelection(
        baseOffset: 0,
        extentOffset: _controller.text.length,
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _handleSave() {
    final value = double.tryParse(_controller.text) ?? 0.0;
    final markupAmount = value < 0 ? 0.0 : value;
    widget.onSave(markupAmount);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = useThemeMode(context, light: false, dark: true);

    return Container(
      constraints: const BoxConstraints(maxWidth: 450),
      decoration: BoxDecoration(
        color: isDark ? AppColors.greyscaleColor[800] : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark
              ? AppColors.greyscaleColor[700]!
              : AppColors.greyscaleColor[200]!,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Add Markup',
                  style: TextStyle(
                    fontFamily: 'Geist',
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    letterSpacing: -0.36,
                    color: isDark ? Colors.white : AppColors.greyscaleColor[900],
                  ),
                ),
                IconButton(
                  onPressed: widget.onCancel,
                  icon: Icon(
                    Icons.close,
                    size: 20,
                    color: isDark ? Colors.white70 : AppColors.greyscaleColor[700],
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                ),
              ],
            ),
          ),

          const Divider(height: 1),

          // Body
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Product label
                Text(
                  'Product',
                  style: TextStyle(
                    fontFamily: 'Geist',
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: AppColors.greyscaleColor[500],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.productName,
                  style: TextStyle(
                    fontFamily: 'Geist',
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: isDark ? Colors.white : AppColors.greyscaleColor[900],
                  ),
                ),
                const SizedBox(height: 16),

                // Markup Amount
                Text(
                  'Markup Amount (\$)',
                  style: TextStyle(
                    fontFamily: 'Geist',
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: AppColors.greyscaleColor[500],
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _controller,
                  focusNode: _focusNode,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
                  ],
                  style: TextStyle(
                    fontFamily: 'Geist',
                    fontSize: 16,
                    color: isDark ? Colors.white : AppColors.greyscaleColor[900],
                  ),
                  decoration: InputDecoration(
                    hintText: '0.00',
                    filled: true,
                    fillColor: isDark
                        ? AppColors.greyscaleColor[700]
                        : Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(
                        color: isDark
                            ? AppColors.greyscaleColor[600]!
                            : AppColors.greyscaleColor[200]!,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(
                        color: isDark
                            ? AppColors.greyscaleColor[600]!
                            : AppColors.greyscaleColor[200]!,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(
                        color: Color(0xFF2D71F8),
                        width: 1.5,
                      ),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                  onSubmitted: (_) => _handleSave(),
                ),
                const SizedBox(height: 4),
                Text(
                  'Current markup: \$${widget.currentMarkup.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontFamily: 'Geist',
                    fontSize: 12,
                    color: AppColors.greyscaleColor[500],
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Enter 0 to remove markup.',
                  style: TextStyle(
                    fontFamily: 'Geist',
                    fontSize: 12,
                    color: AppColors.greyscaleColor[500],
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 1),

          // Footer
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: widget.onCancel,
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                      side: BorderSide(
                        color: isDark
                            ? AppColors.greyscaleColor[600]!
                            : AppColors.greyscaleColor[200]!,
                      ),
                    ),
                  ),
                  child: Text(
                    'Cancel',
                    style: TextStyle(
                      fontFamily: 'Geist',
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.greyscaleColor[700],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: _handleSave,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    backgroundColor: const Color(0xFF2D71F8),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'Save',
                    style: TextStyle(
                      fontFamily: 'Geist',
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
