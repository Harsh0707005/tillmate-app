/*
  Author Name: Harsh Master
  File Name: card_payment_modal
*/

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:salepro/constants/colors.dart';
import 'package:salepro/constants/spacing.dart';
import 'package:salepro/utils/get_theme_color.dart';
import 'package:salepro/utils/is_dark.dart';

class CardPaymentModal extends StatefulWidget {
  final double grandTotal;
  final bool powertranzConfigured;
  final Function(String paymentType) onPaymentComplete;

  const CardPaymentModal({
    super.key,
    required this.grandTotal,
    this.powertranzConfigured = true,
    required this.onPaymentComplete,
  });

  @override
  State<CardPaymentModal> createState() => _CardPaymentModalState();
}

class _CardPaymentModalState extends State<CardPaymentModal> {
  String? _selectedOption;

  @override
  Widget build(BuildContext context) {
    final isDark = useThemeMode(context, light: false, dark: true);
    final themeColor = getThemeColor(context);
    final mq = MediaQuery.of(context);
    final availableHeight = mq.size.height - mq.viewPadding.top - mq.viewInsets.bottom;
    final maxHeight = (availableHeight * 0.75).clamp(350.0, 700.0);

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: Container(
        decoration: BoxDecoration(
        color: isDark ? AppColors.greyscaleColor[800] : Colors.white,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(20),
        ),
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
            padding: const EdgeInsets.all(AppSpacing.kDefaultPadding),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: themeColor?.shade500.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        FontAwesomeIcons.creditCard,
                        size: 18,
                        color: themeColor?.shade500,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Card/QR Payment',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: isDark ? Colors.white : AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Select payment method',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.greyscaleColor[400],
                          ),
                        ),
                      ],
                    ),
                  ],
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
              child: SingleChildScrollView(
                padding: EdgeInsets.all(AppSpacing.kDefaultPadding.clamp(8.0, 24.0)),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                  // Payment Options
                  if (widget.powertranzConfigured)
                    _PaymentOption(
                      icon: FontAwesomeIcons.qrcode,
                      title: 'QR Code',
                      subtitle: 'Scan to pay via QR',
                      isSelected: _selectedOption == 'qr',
                      onTap: () => setState(() => _selectedOption = 'qr'),
                    ),
                  const SizedBox(height: 12),
                  _PaymentOption(
                    icon: FontAwesomeIcons.mobileScreen,
                    title: 'Tap-to-Pay',
                    subtitle: 'Use NFC to pay',
                    isSelected: _selectedOption == 'tap',
                    onTap: () => setState(() => _selectedOption = 'tap'),
                  ),
                  const SizedBox(height: 12),
                  _PaymentOption(
                    icon: FontAwesomeIcons.cashRegister,
                    title: 'Offline Terminal',
                    subtitle: 'Use external card terminal',
                    isSelected: _selectedOption == 'terminal',
                    onTap: () => setState(() => _selectedOption = 'terminal'),
                    ),
                  ],
                ),
              ),
            ),

            // Grand Total & Confirm Button
          Container(
            padding: EdgeInsets.only(
              left: AppSpacing.kDefaultPadding,
              right: AppSpacing.kDefaultPadding,
              top: 16,
              bottom: MediaQuery.of(context).padding.bottom + 16,
            ),
            decoration: BoxDecoration(
              color: isDark ? AppColors.greyscaleColor[700] : AppColors.greyscaleColor[50],
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 10,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: Column(
              children: [
                // Grand Total
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'GRAND TOTAL',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1,
                        color: AppColors.greyscaleColor[400],
                      ),
                    ),
                    Text(
                      '\$${widget.grandTotal.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: themeColor?.shade600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Confirm Button
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _selectedOption != null
                        ? () => widget.onPaymentComplete(_selectedOption!)
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _selectedOption != null
                          ? themeColor?.shade500
                          : AppColors.greyscaleColor[300],
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _selectedOption == 'qr'
                              ? FontAwesomeIcons.qrcode
                              : _selectedOption == 'tap'
                                  ? FontAwesomeIcons.mobileScreen
                                  : FontAwesomeIcons.check,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            _selectedOption == 'qr'
                                ? 'Generate QR Code'
                                : _selectedOption == 'tap'
                                    ? 'Start Tap-to-Pay'
                                    : _selectedOption == 'terminal'
                                        ? 'Confirm Payment'
                                        : 'Select Payment Method',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PaymentOption extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool isSelected;
  final VoidCallback onTap;

  const _PaymentOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = useThemeMode(context, light: false, dark: true);
    final themeColor = getThemeColor(context);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected
              ? themeColor?.shade500.withValues(alpha: 0.1)
              : isDark
                  ? AppColors.greyscaleColor[700]
                  : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? themeColor?.shade500 ?? Colors.blue
                : isDark
                    ? AppColors.greyscaleColor[600]!
                    : AppColors.greyscaleColor[200]!,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: isSelected
                    ? themeColor?.shade500.withValues(alpha: 0.15)
                    : isDark
                        ? AppColors.greyscaleColor[600]
                        : AppColors.greyscaleColor[50],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                size: 24,
                color: isSelected
                    ? themeColor?.shade500
                    : isDark
                        ? AppColors.greyscaleColor[300]
                        : AppColors.greyscaleColor[500],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: isSelected
                          ? themeColor?.shade600
                          : isDark
                              ? Colors.white
                              : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.greyscaleColor[400],
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: themeColor?.shade500,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check,
                  size: 16,
                  color: Colors.white,
                ),
              )
            else
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isDark
                        ? AppColors.greyscaleColor[500]!
                        : AppColors.greyscaleColor[300]!,
                    width: 2,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
