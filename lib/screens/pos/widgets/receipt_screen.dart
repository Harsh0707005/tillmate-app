/*
  Author Name: Harsh Master
  File Name: receipt_screen
  In-app receipt view (no URL).
*/

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tillmate/constants/colors.dart';
import 'package:tillmate/l10n/app_localizations.dart';
import 'package:tillmate/utils/is_dark.dart';

class ReceiptScreen extends StatelessWidget {
  final String saleId;
  final String orderNumber;
  final String paymentMethod;
  final double grandTotal;
  final double paidAmount;
  final DateTime paymentTime;
  final List<Map<String, dynamic>> items;
  final double discount;
  final double tax;

  const ReceiptScreen({
    super.key,
    required this.saleId,
    required this.orderNumber,
    required this.paymentMethod,
    required this.grandTotal,
    required this.paidAmount,
    required this.paymentTime,
    required this.items,
    this.discount = 0,
    this.tax = 0,
  });

  String _formatPaymentMethod(String method) {
    switch (method.toLowerCase()) {
      case 'cash':
        return 'Cash';
      case 'card':
        return 'Credit Card';
      case 'qr':
        return 'Card/QR';
      case 'credit':
      case 'credit_sale':
        return 'Credit Sale';
      case 'wallet':
        return 'Wallet';
      default:
        return method;
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final isDark = useThemeMode(context, light: false, dark: true);
    final bg = isDark ? AppColors.greyscaleColor[900]! : Colors.white;
    final fg = isDark ? Colors.white : AppColors.textPrimary;
    final muted = AppColors.greyscaleColor[500]!;
    final divider = isDark ? AppColors.greyscaleColor[700]! : AppColors.greyscaleColor[200]!;

    final subtotal = items.fold<double>(0, (sum, item) {
      final p = (double.tryParse(item['price']?.toString() ?? '0') ?? 0);
      final q = (item['quantity'] is int) ? (item['quantity'] as int) : (int.tryParse(item['quantity']?.toString() ?? '1') ?? 1);
      return sum + (p * q);
    });
    final change = (paidAmount - grandTotal).clamp(0.0, double.infinity);

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        title: Text(loc.receipt),
        elevation: 0,
        backgroundColor: bg,
        foregroundColor: fg,
        actions: [
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Text(
                'RECEIPT',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: fg,
                  letterSpacing: 1.2,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Order #$orderNumber',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: muted,
                ),
                textAlign: TextAlign.center,
              ),
              Text(
                DateFormat('MMM dd, yyyy · hh:mm a').format(paymentTime),
                style: TextStyle(
                  fontSize: 14,
                  color: muted,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              Divider(height: 1, color: divider),
              const SizedBox(height: 16),

              // Line items
              ...items.map((item) {
                final name = (item['productName'] ?? item['name'] ?? 'Item').toString();
                final qty = (item['quantity'] is int) ? (item['quantity'] as int) : (int.tryParse(item['quantity']?.toString() ?? '1') ?? 1);
                final price = (double.tryParse(item['price']?.toString() ?? '0') ?? 0);
                final total = price * qty;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 3,
                        child: Text(
                          name,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: fg,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        '${qty} × ${NumberFormat.currency(symbol: '\$', decimalDigits: 2).format(price)}',
                        style: TextStyle(
                          fontSize: 13,
                          color: muted,
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 72,
                        child: Text(
                          NumberFormat.currency(symbol: '\$', decimalDigits: 2).format(total),
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: fg,
                          ),
                          textAlign: TextAlign.right,
                        ),
                      ),
                    ],
                  ),
                );
              }),

              Divider(height: 1, color: divider),
              const SizedBox(height: 12),

              // Totals
              _receiptRow('Subtotal', subtotal, fg, muted),
              if (discount > 0) _receiptRow('Discount', -discount, fg, muted),
              if (tax > 0) _receiptRow('Tax', tax, fg, muted),
              const SizedBox(height: 8),
              Divider(height: 1, color: divider),
              const SizedBox(height: 8),
              _receiptRow('Total', grandTotal, fg, muted, bold: true),
              const SizedBox(height: 16),

              // Payment
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.greyscaleColor[800] : AppColors.greyscaleColor[50],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    _receiptRow('Payment', paidAmount, fg, muted),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Method', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: muted)),
                          Text(_formatPaymentMethod(paymentMethod), style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: fg)),
                        ],
                      ),
                    ),
                    if (change > 0) _receiptRow('Change', change, fg, muted),
                  ],
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _receiptRow(String label, double value, Color fg, Color muted, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
              color: bold ? fg : muted,
            ),
          ),
          Text(
            value != 0 ? NumberFormat.currency(symbol: '\$', decimalDigits: 2).format(value) : '',
            style: TextStyle(
              fontSize: 14,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}
