/*
  Author Name: Harsh Master
  File Name: sale_success_modal
*/

import 'package:flutter/material.dart';
import 'package:tillmate/constants/colors.dart';
import 'package:tillmate/utils/get_theme_color.dart';
import 'package:tillmate/utils/is_dark.dart';
import 'package:tillmate/l10n/app_localizations.dart';

/// Returns `null` on success, or an error message string on failure.
typedef SendEmailReceiptCallback = Future<String?> Function(String email);

class SaleSuccessModal extends StatefulWidget {
  final String orderNumber;
  final String? saleId;
  final VoidCallback onPrintReceipt;
  final VoidCallback onNewOrder;
  final SendEmailReceiptCallback? onSendEmailReceipt;

  const SaleSuccessModal({
    super.key,
    this.orderNumber = '',
    this.saleId,
    VoidCallback? onPrintReceipt,
    VoidCallback? onNewOrder,
    this.onSendEmailReceipt,
  })  : onPrintReceipt = onPrintReceipt ?? _kNoop,
        onNewOrder = onNewOrder ?? _kNoop;

  static void _kNoop() {}

  @override
  State<SaleSuccessModal> createState() => _SaleSuccessModalState();
}

class _SaleSuccessModalState extends State<SaleSuccessModal> {
  final TextEditingController _emailController = TextEditingController();
  bool _showEmailInput = false;
  bool _sendingEmail = false;
  String? _emailFeedback;
  bool _emailFeedbackSuccess = false;

  bool get _canEmailReceipt =>
      widget.saleId != null &&
      widget.saleId!.isNotEmpty &&
      widget.onSendEmailReceipt != null;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _onSendEmail() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) return;

    final sender = widget.onSendEmailReceipt;
    if (sender == null) return;

    setState(() {
      _sendingEmail = true;
      _emailFeedback = null;
    });

    final err = await sender(email);

    if (!mounted) return;

    setState(() {
      _sendingEmail = false;
      if (err == null) {
        _showEmailInput = false;
        _emailController.clear();
        _emailFeedback = 'Receipt sent successfully.';
        _emailFeedbackSuccess = true;
      } else {
        _emailFeedback = err;
        _emailFeedbackSuccess = false;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = useThemeMode(context, light: false, dark: true);
    final themeColor = getThemeColor(context);
    final loc = AppLocalizations.of(context)!;

    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 400),
        decoration: BoxDecoration(
          color: isDark ? AppColors.greyscaleColor[800] : Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Success header
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: Column(
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: const BoxDecoration(
                      color: Colors.green,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      size: 48,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '${loc.payment} ${loc.completed}!',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: isDark ? Colors.white : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${loc.order} #${widget.orderNumber}',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: AppColors.greyscaleColor[500],
                    ),
                  ),
                ],
              ),
            ),
            // Buttons (stacked like web: Print, Email, New Order)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        debugPrint('SaleSuccessModal: Print Receipt button pressed');
                        widget.onPrintReceipt();
                      },
                      icon: const Icon(Icons.print, size: 20),
                      label: Text(
                        loc.print,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: themeColor?.shade500,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  if (_canEmailReceipt) ...[
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 48,
                      child: OutlinedButton.icon(
                        onPressed: _sendingEmail
                            ? null
                            : () {
                                setState(() {
                                  _showEmailInput = true;
                                  _emailFeedback = null;
                                });
                              },
                        icon: const Icon(Icons.email_outlined, size: 20),
                        label: const Text(
                          'Email Receipt',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor:
                              isDark ? Colors.white : AppColors.greyscaleColor[900],
                          side: BorderSide(
                            color: AppColors.greyscaleColor[200]!,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    if (_showEmailInput) ...[
                      const SizedBox(height: 10),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              autocorrect: false,
                              enabled: !_sendingEmail,
                              decoration: InputDecoration(
                                hintText: 'Enter email address',
                                isDense: true,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 12,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide(
                                    color: AppColors.greyscaleColor[200]!,
                                  ),
                                ),
                              ),
                              onSubmitted: (_) => _onSendEmail(),
                            ),
                          ),
                          const SizedBox(width: 8),
                          SizedBox(
                            height: 40,
                            child: ElevatedButton(
                              onPressed: _sendingEmail ? null : _onSendEmail,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: themeColor?.shade500,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: _sendingEmail
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Text(
                                      'Send',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (_emailFeedback != null) ...[
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: _emailFeedbackSuccess
                              ? const Color(0xFFECFDF3)
                              : const Color(0xFFFEF3F2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          _emailFeedback!,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: _emailFeedbackSuccess
                                ? const Color(0xFF027A48)
                                : const Color(0xFFB42318),
                          ),
                        ),
                      ),
                    ],
                  ],
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 48,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        debugPrint('SaleSuccessModal: New Order button pressed');
                        widget.onNewOrder();
                      },
                      icon: const Icon(Icons.add_shopping_cart, size: 20),
                      label: const Text(
                        'New Order',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor:
                            isDark ? Colors.white : AppColors.greyscaleColor[900],
                        side: BorderSide(
                          color: AppColors.greyscaleColor[200]!,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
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
