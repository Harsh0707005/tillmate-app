/*
  Author Name: Harsh Master
  File Name: cash_register_details_modal
  Description: Modal showing cash register details - cash in hand, totals, payment breakdown.
*/

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:tillmate/constants/colors.dart';
import 'package:tillmate/utils/is_dark.dart';

class CashRegisterDetailsModal extends StatefulWidget {
  final String? serverUrl;
  final String? token;
  final String? setupToken;
  final int? warehouseId;

  const CashRegisterDetailsModal({
    Key? key,
    this.serverUrl,
    this.token,
    this.setupToken,
    this.warehouseId,
  }) : super(key: key);

  @override
  State<CashRegisterDetailsModal> createState() => _CashRegisterDetailsModalState();
}

class _CashRegisterDetailsModalState extends State<CashRegisterDetailsModal> {
  Map<String, dynamic>? _data;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchDetails();
  }

  Future<void> _fetchDetails() async {
    try {
      final whId = widget.warehouseId ?? 1;
      final uri = Uri.parse('${widget.serverUrl}/cash-register/showDetails/$whId').replace(
        queryParameters: {'token': widget.setupToken ?? ''},
      );
      final response = await http.get(uri, headers: {
        'Authorization': 'Bearer ${widget.token}',
        'Accept': 'application/json',
      });
      if (response.statusCode == 200 && mounted) {
        setState(() {
          _data = jsonDecode(response.body);
          _isLoading = false;
        });
      } else if (mounted) {
        setState(() {
          _error = 'No cash register found';
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error fetching register details: $e');
      if (mounted) {
        setState(() {
          _error = 'Failed to load register details';
          _isLoading = false;
        });
      }
    }
  }

  String _fmt(dynamic value) {
    final num = double.tryParse(value?.toString() ?? '0') ?? 0;
    return '\$${num.toStringAsFixed(2)}';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = useThemeMode(context, light: false, dark: true);

    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 440),
        decoration: BoxDecoration(
          color: isDark ? AppColors.greyscaleColor[800] : Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 12, 16),
              child: Row(
                children: [
                  Text(
                    'Cash Register Details',
                    style: TextStyle(
                      fontFamily: 'Geist',
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : AppColors.greyscaleColor[900],
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: Icon(Icons.close, color: AppColors.greyscaleColor[400]),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),

            // Content
            if (_isLoading)
              const Padding(
                padding: EdgeInsets.all(40),
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else if (_error != null)
              Padding(
                padding: const EdgeInsets.all(40),
                child: Text(_error!, style: TextStyle(color: AppColors.greyscaleColor[400])),
              )
            else
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                child: Column(
                  children: [
                    _row('Cash in Hand', _fmt(_data?['cash_in_hand']), isDark),
                    _divider(isDark),
                    _row('Total Sale Amount', _fmt(_data?['total_sale_amount']), isDark),
                    _divider(isDark),
                    _row('Total Payment', _fmt(_data?['total_payment']), isDark),
                    // Payment breakdown (indented)
                    _subRow('Cash Payment', _fmt(_data?['cash_payment']), isDark),
                    _subRow('Card Payment', _fmt(_data?['credit_card_payment']), isDark),
                    _subRow('Deposit Payment', _fmt(_data?['deposit_payment']), isDark),
                    _divider(isDark),
                    _row('Total Sale Return', _fmt(_data?['total_sale_return']), isDark),
                    _divider(isDark),
                    _row('Total Expense', _fmt(_data?['total_expense']), isDark),
                    const SizedBox(height: 16),
                    // Total Cash highlighted
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2D71F8).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFF2D71F8).withOpacity(0.3)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total Cash',
                            style: TextStyle(
                              fontFamily: 'Geist',
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF2D71F8),
                            ),
                          ),
                          Text(
                            _fmt(_data?['total_cash']),
                            style: const TextStyle(
                              fontFamily: 'Geist',
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF2D71F8),
                            ),
                          ),
                        ],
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

  Widget _row(String label, String value, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Geist',
              fontSize: 14,
              color: isDark ? AppColors.greyscaleColor[300] : AppColors.greyscaleColor[600],
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Geist',
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : AppColors.greyscaleColor[900],
            ),
          ),
        ],
      ),
    );
  }

  Widget _subRow(String label, String value, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      margin: const EdgeInsets.only(left: 16, top: 2, bottom: 2),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.greyscaleColor[700]?.withOpacity(0.5)
            : AppColors.greyscaleColor[50],
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Geist',
              fontSize: 12,
              color: AppColors.greyscaleColor[400],
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Geist',
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: isDark ? AppColors.greyscaleColor[300] : AppColors.greyscaleColor[700],
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider(bool isDark) {
    return Divider(
      height: 1,
      color: isDark ? AppColors.greyscaleColor[700] : AppColors.greyscaleColor[100],
    );
  }
}
