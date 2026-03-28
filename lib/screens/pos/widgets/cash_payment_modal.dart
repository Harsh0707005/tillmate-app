/*
  Author Name: Harsh Master
  File Name: cash_payment_modal
*/

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:tillmate/constants/colors.dart';
import 'package:tillmate/constants/spacing.dart';
import 'package:tillmate/utils/get_theme_color.dart';
import 'package:tillmate/utils/is_dark.dart';
import 'package:tillmate/l10n/app_localizations.dart';

class CashPaymentModal extends StatefulWidget {
  final double grandTotal;
  final Function(double cashReceived, double change) onPaymentComplete;

  const CashPaymentModal({
    super.key,
    required this.grandTotal,
    required this.onPaymentComplete,
  });

  @override
  State<CashPaymentModal> createState() => _CashPaymentModalState();
}

class _CashPaymentModalState extends State<CashPaymentModal> {
  String _cashReceived = '';
  final TextEditingController _notesController = TextEditingController();

  double get cashReceivedValue {
    return double.tryParse(_cashReceived) ?? 0.0;
  }

  double get changeAmount {
    final received = cashReceivedValue;
    if (received <= 0) return 0.0;
    return received - widget.grandTotal;
  }

  bool get canComplete {
    return cashReceivedValue >= widget.grandTotal;
  }

  void _onKeyPress(String key) {
    setState(() {
      if (key == 'back') {
        if (_cashReceived.isNotEmpty) {
          _cashReceived = _cashReceived.substring(0, _cashReceived.length - 1);
        }
      } else if (key == '.') {
        if (!_cashReceived.contains('.')) {
          if (_cashReceived.isEmpty) {
            _cashReceived = '0.';
          } else {
            _cashReceived += '.';
          }
        }
      } else {
        // Limit decimal places to 2
        if (_cashReceived.contains('.')) {
          final parts = _cashReceived.split('.');
          if (parts.length > 1 && parts[1].length >= 2) {
            return;
          }
        }
        _cashReceived += key;
      }
    });
  }

  void _setExactAmount() {
    setState(() {
      _cashReceived = widget.grandTotal.toStringAsFixed(2);
    });
  }

  void _addQuickAmount(double amount) {
    setState(() {
      final current = cashReceivedValue;
      _cashReceived = (current + amount).toStringAsFixed(2);
    });
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final isDark = useThemeMode(context, light: false, dark: true);
    final themeColor = getThemeColor(context);
    final mq = MediaQuery.of(context);
    final availableHeight = mq.size.height - mq.viewPadding.top - mq.viewInsets.bottom;
    final maxHeight = (availableHeight * 0.92).clamp(400.0, 900.0);

    return LayoutBuilder(
      builder: (context, constraints) {
        return ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 400,
            maxHeight: maxHeight,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: isDark ? AppColors.greyscaleColor[800] : Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Handle Bar
                Container(
                  margin: const EdgeInsets.only(top: 12),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.greyscaleColor[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),

                // Header
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppSpacing.kDefaultPadding.clamp(8.0, 24.0),
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppColors.greenColor[500]?.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                FontAwesomeIcons.wallet,
                                size: 18,
                                color: AppColors.greenColor[500],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    loc.posCashPaymentTitle,
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                      color: isDark ? Colors.white : AppColors.textPrimary,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    loc.posEnterAmountReceived,
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: AppColors.greyscaleColor[400],
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: Icon(
                          Icons.close,
                          color: isDark ? AppColors.greyscaleColor[300] : AppColors.greyscaleColor[500],
                        ),
                      ),
                    ],
                  ),
                ),

                const Divider(height: 1),

                Flexible(
                  child: LayoutBuilder(
                    builder: (context, innerConstraints) {
                      final useHorizontal = innerConstraints.maxWidth >= 480;
                      final paddingH = AppSpacing.kDefaultPadding.clamp(8.0, 24.0);
                      final notesField = Padding(
                        padding: EdgeInsets.only(
                          right: paddingH,
                          top: 12,
                          bottom: 12,
                          left: useHorizontal ? 0 : paddingH,
                        ),
                        child: TextField(
                          controller: _notesController,
                          maxLines: 3,
                          minLines: 2,
                          textAlignVertical: TextAlignVertical.top,
                          decoration: InputDecoration(
                            hintText: loc.posAddNotesOptional,
                            hintStyle: TextStyle(color: AppColors.greyscaleColor[400]),
                            filled: true,
                            fillColor: isDark
                                ? AppColors.greyscaleColor[700]
                                : AppColors.greyscaleColor[50],
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: isDark
                                    ? AppColors.greyscaleColor[600]!
                                    : AppColors.greyscaleColor[200]!,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: isDark
                                    ? AppColors.greyscaleColor[600]!
                                    : AppColors.greyscaleColor[200]!,
                              ),
                            ),
                            contentPadding: const EdgeInsets.all(16),
                          ),
                        ),
                      );
                      final calculatorContent = Padding(
                        padding: EdgeInsets.symmetric(horizontal: paddingH, vertical: 12),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Total Due
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                              decoration: BoxDecoration(
                                color: themeColor?.shade500.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    loc.totalDue,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                      color: isDark ? AppColors.greyscaleColor[200] : AppColors.greyscaleColor[600],
                                    ),
                                  ),
                                  Text(
                                    '\$${widget.grandTotal.toStringAsFixed(2)}',
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w700,
                                      color: themeColor?.shade600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                            // Cash Received Display
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AppColors.greyscaleColor[700]
                                    : AppColors.greyscaleColor[50],
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: isDark
                                      ? AppColors.greyscaleColor[600]!
                                      : AppColors.greyscaleColor[200]!,
                                ),
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    loc.cashReceived,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.greyscaleColor[400],
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    _cashReceived.isEmpty ? '\$0.00' : '\$$_cashReceived',
                                    style: TextStyle(
                                      fontSize: 28,
                                      fontWeight: FontWeight.w700,
                                      color: isDark ? Colors.white : AppColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                            // Quick Amount Buttons
                            Row(
                              children: [
                                _QuickAmountButton(label: loc.posExact, onTap: _setExactAmount),
                                const SizedBox(width: 6),
                                _QuickAmountButton(label: '+\$5', onTap: () => _addQuickAmount(5)),
                                const SizedBox(width: 6),
                                _QuickAmountButton(label: '+\$10', onTap: () => _addQuickAmount(10)),
                                const SizedBox(width: 6),
                                _QuickAmountButton(label: '+\$20', onTap: () => _addQuickAmount(20)),
                              ],
                            ),
                            const SizedBox(height: 12),
                            _NumericKeypad(
                              onKeyPress: _onKeyPress,
                              maxHeight: maxHeight,
                            ),
                            const SizedBox(height: 12),
                            if (changeAmount > 0)
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: AppColors.greenColor[500]?.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      loc.change,
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.greenColor[600],
                                      ),
                                    ),
                                    Text(
                                      '\$${changeAmount.toStringAsFixed(2)}',
                                      style: TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.greenColor[600],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            if (changeAmount < 0)
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: AppColors.roseColor[500]?.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      loc.posAmountShort,
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.roseColor[600],
                                      ),
                                    ),
                                    Text(
                                      '\$${changeAmount.abs().toStringAsFixed(2)}',
                                      style: TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.roseColor[600],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      );
                      if (useHorizontal) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 260),
                              child: SingleChildScrollView(child: calculatorContent),
                            ),
                            const SizedBox(width: 12),
                            Expanded(child: notesField),
                          ],
                        );
                      }
                      return SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            calculatorContent,
                            const SizedBox(height: 12),
                            notesField,
                          ],
                        ),
                      );
                    },
                  ),
                ),

                // Complete Order Button
                Container(
                  padding: EdgeInsets.only(
                    left: AppSpacing.kDefaultPadding.clamp(8.0, 24.0),
                    right: AppSpacing.kDefaultPadding.clamp(8.0, 24.0),
                    top: 12,
                    bottom: mq.padding.bottom + 12,
                  ),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.greyscaleColor[700] : Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 10,
                        offset: const Offset(0, -4),
                      ),
                    ],
                  ),
                  child: SafeArea(
                    top: false,
                    child: SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                onPressed: canComplete
                    ? () => widget.onPaymentComplete(cashReceivedValue, changeAmount)
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: canComplete
                      ? AppColors.greenColor[500]
                      : AppColors.greyscaleColor[300],
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(FontAwesomeIcons.check, size: 18),
                            const SizedBox(width: 8),
                            Text(
                              loc.posCompleteOrder,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _QuickAmountButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _QuickAmountButton({
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = useThemeMode(context, light: false, dark: true);
    final themeColor = getThemeColor(context);

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: themeColor?.shade500.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: themeColor?.shade500.withValues(alpha: 0.3) ?? Colors.blue.withValues(alpha: 0.3),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: themeColor?.shade600,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}

class _NumericKeypad extends StatelessWidget {
  final Function(String) onKeyPress;
  final double? maxHeight;

  const _NumericKeypad({
    required this.onKeyPress,
    this.maxHeight,
  });

  @override
  Widget build(BuildContext context) {
    final keyHeight = maxHeight != null && maxHeight! < 600 ? 36.0 : 44.0;
    final keys = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['00', '0', '.'],
    ];

    return Column(
      children: [
        ...keys.map((row) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: row
                    .map((key) => Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(
                              right: key != row.last ? 8 : 0,
                            ),
                            child: _KeypadButton(
                              label: key,
                              onTap: () => onKeyPress(key),
                              height: keyHeight,
                            ),
                          ),
                        ))
                    .toList(),
              ),
            )),
        // Backspace row
        Row(
          children: [
            Expanded(
              child: _KeypadButton(
                label: 'C',
                height: keyHeight,
                onTap: () {
                  // Clear all
                  for (int i = 0; i < 20; i++) {
                    onKeyPress('back');
                  }
                },
                isAction: true,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 2,
              child: _KeypadButton(
                icon: Icons.backspace_outlined,
                height: keyHeight,
                onTap: () => onKeyPress('back'),
                isAction: true,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _KeypadButton extends StatelessWidget {
  final String? label;
  final IconData? icon;
  final VoidCallback onTap;
  final bool isAction;
  final double height;

  const _KeypadButton({
    this.label,
    this.icon,
    required this.onTap,
    this.isAction = false,
    this.height = 56,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = useThemeMode(context, light: false, dark: true);
    final themeColor = getThemeColor(context);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: isAction
              ? (isDark ? AppColors.greyscaleColor[600] : AppColors.greyscaleColor[100])
              : (isDark ? AppColors.greyscaleColor[700] : Colors.white),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDark
                ? AppColors.greyscaleColor[600]!
                : AppColors.greyscaleColor[200]!,
          ),
        ),
        child: Center(
          child: icon != null
              ? Icon(
                  icon,
                  size: 22,
                  color: isDark ? AppColors.greyscaleColor[300] : AppColors.greyscaleColor[600],
                )
              : Text(
                  label ?? '',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : AppColors.textPrimary,
                  ),
                ),
        ),
      ),
    );
  }
}
