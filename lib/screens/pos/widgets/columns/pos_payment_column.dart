/*
  Author Name: Harsh Master
  File Name: pos_payment_column
  Description: Right column widget for POS screen showing payment methods, customer input and actions
*/

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:salepro/constants/colors.dart';
import 'package:salepro/screens/pos/utils/pos_layout_config.dart';
import 'package:salepro/utils/get_theme_color.dart';
import 'package:salepro/utils/is_dark.dart';

class POSPaymentColumn extends StatefulWidget {
  final double grandTotal;
  final Map<String, dynamic>? selectedCustomer;
  final List<String> paymentOptions;
  final String? serverUrl;
  final String? token;
  final String? setupToken;
  final VoidCallback? onCheckout;
  final VoidCallback? onHold;
  final VoidCallback? onCancel;
  final Function(Map<String, dynamic>?)? onCustomerSelected;
  final Function(String)? onPaymentMethodChanged;
  final Function(String)? onReferenceChanged;

  const POSPaymentColumn({
    Key? key,
    required this.grandTotal,
    this.selectedCustomer,
    this.paymentOptions = const ['cash', 'card', 'credit_sale', 'wallet'],
    this.serverUrl,
    this.token,
    this.setupToken,
    this.onCheckout,
    this.onHold,
    this.onCancel,
    this.onCustomerSelected,
    this.onPaymentMethodChanged,
    this.onReferenceChanged,
  }) : super(key: key);

  @override
  State<POSPaymentColumn> createState() => _POSPaymentColumnState();
}

class _POSPaymentColumnState extends State<POSPaymentColumn> {
  String _selectedPaymentMethod = 'cash';
  final TextEditingController _customerController = TextEditingController();
  final TextEditingController _referenceController = TextEditingController();
  List<Map<String, dynamic>> _customerSuggestions = [];
  bool _showCustomerSuggestions = false;

  @override
  void initState() {
    super.initState();
    _initPaymentMethod();
    if (widget.selectedCustomer != null) {
      _customerController.text = widget.selectedCustomer!['name'] ?? '';
    }
  }

  void _initPaymentMethod() {
    final options = widget.paymentOptions;
    if (options.contains('cash')) {
      _selectedPaymentMethod = 'cash';
    } else if (options.contains('card')) {
      _selectedPaymentMethod = 'card';
    } else if (options.contains('credit_sale')) {
      _selectedPaymentMethod = 'credit';
    } else if (options.contains('wallet')) {
      _selectedPaymentMethod = 'wallet';
    }
  }

  @override
  void didUpdateWidget(POSPaymentColumn oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedCustomer != oldWidget.selectedCustomer) {
      _customerController.text = widget.selectedCustomer?['name'] ?? '';
    }
  }

  Future<void> _searchCustomers(String query) async {
    if (query.length < 2) {
      setState(() {
        _customerSuggestions = [];
        _showCustomerSuggestions = false;
      });
      return;
    }

    try {
      final uri = Uri.parse('${widget.serverUrl}/customers').replace(
        queryParameters: {
          'token': widget.setupToken ?? '',
          'search': query,
          'paginate': 'false',
        },
      );

      final response = await http.get(
        uri,
        headers: {
          'Authorization': 'Bearer ${widget.token}',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _customerSuggestions = List<Map<String, dynamic>>.from(data['data'] ?? []);
          _showCustomerSuggestions = _customerSuggestions.isNotEmpty;
        });
      }
    } catch (e) {
      debugPrint('Error searching customers: $e');
    }
  }

  void _selectCustomer(Map<String, dynamic> customer) {
    setState(() {
      _customerController.text = customer['name'] ?? '';
      _showCustomerSuggestions = false;
    });
    widget.onCustomerSelected?.call(customer);
  }

  void _setPaymentMethod(String method) {
    setState(() {
      _selectedPaymentMethod = method;
    });
    widget.onPaymentMethodChanged?.call(method);
  }

  @override
  void dispose() {
    _customerController.dispose();
    _referenceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = useThemeMode(context, light: false, dark: true);
    final themeColor = getThemeColor(context);

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.greyscaleColor[800] : Colors.white,
        border: Border.all(
          color: isDark
              ? AppColors.greyscaleColor[700]!
              : AppColors.greyscaleColor[200]!,
        ),
        borderRadius: BorderRadius.circular(POSLayoutConfig.cardBorderRadius),
      ),
      child: Column(
        children: [
          // Header
          _buildHeader(isDark),

          // Scrollable Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Customer Input
                  _buildSectionTitle('Customer', isDark),
                  const SizedBox(height: 8),
                  _buildCustomerInput(isDark, themeColor),

                  const SizedBox(height: 20),

                  // Reference Number
                  _buildSectionTitle('Reference Number', isDark),
                  const SizedBox(height: 8),
                  _buildReferenceInput(isDark, themeColor),

                  const SizedBox(height: 24),

                  // Payment Methods
                  _buildSectionTitle('Payment Method', isDark),
                  const SizedBox(height: 12),
                  _buildPaymentMethods(isDark, themeColor),
                ],
              ),
            ),
          ),

          // Action Buttons
          _buildActionButtons(isDark),
        ],
      ),
    );
  }

  Widget _buildHeader(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: isDark
                ? AppColors.greyscaleColor[700]!
                : AppColors.greyscaleColor[200]!,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Payment',
            style: TextStyle(
              fontFamily: 'Geist',
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : AppColors.greyscaleColor[900],
              letterSpacing: -0.36,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, bool isDark) {
    return Text(
      title,
      style: TextStyle(
        fontFamily: 'Geist',
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: isDark ? AppColors.greyscaleColor[300] : AppColors.greyscaleColor[600],
        letterSpacing: -0.13,
      ),
    );
  }

  Widget _buildCustomerInput(bool isDark, dynamic themeColor) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        TextField(
          controller: _customerController,
          onChanged: _searchCustomers,
          style: TextStyle(
            fontFamily: 'Geist',
            fontSize: 14,
            color: isDark ? Colors.white : AppColors.greyscaleColor[900],
          ),
          decoration: InputDecoration(
            hintText: 'Search customer...',
            hintStyle: TextStyle(
              color: AppColors.greyscaleColor[400],
              fontSize: 14,
            ),
            prefixIcon: Icon(
              Icons.person_outline,
              size: 20,
              color: AppColors.greyscaleColor[400],
            ),
            suffixIcon: IconButton(
              icon: Icon(
                Icons.add,
                size: 20,
                color: themeColor?.shade500,
              ),
              onPressed: () {
                // TODO: Add new customer dialog
              },
            ),
            filled: true,
            fillColor: isDark ? AppColors.greyscaleColor[700] : Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(POSLayoutConfig.inputBorderRadius),
              borderSide: BorderSide(
                color: isDark
                    ? AppColors.greyscaleColor[600]!
                    : AppColors.greyscaleColor[200]!,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(POSLayoutConfig.inputBorderRadius),
              borderSide: BorderSide(
                color: isDark
                    ? AppColors.greyscaleColor[600]!
                    : AppColors.greyscaleColor[200]!,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(POSLayoutConfig.inputBorderRadius),
              borderSide: BorderSide(
                color: themeColor?.shade500 ?? const Color(0xFF2D71F8),
                width: 2,
              ),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          ),
        ),
        if (_showCustomerSuggestions)
          Positioned(
            top: 52,
            left: 0,
            right: 0,
            child: Container(
              constraints: const BoxConstraints(maxHeight: 180),
              decoration: BoxDecoration(
                color: isDark ? AppColors.greyscaleColor[700] : Colors.white,
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.15),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ListView.builder(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                itemCount: _customerSuggestions.length,
                itemBuilder: (context, index) {
                  final customer = _customerSuggestions[index];
                  return ListTile(
                    dense: true,
                    title: Text(
                      customer['name'] ?? '',
                      style: TextStyle(
                        fontSize: 14,
                        color: isDark ? Colors.white : AppColors.greyscaleColor[900],
                      ),
                    ),
                    subtitle: Text(
                      customer['phone_number'] ?? customer['email'] ?? '',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.greyscaleColor[400],
                      ),
                    ),
                    onTap: () => _selectCustomer(customer),
                  );
                },
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildReferenceInput(bool isDark, dynamic themeColor) {
    return TextField(
      controller: _referenceController,
      onChanged: (value) => widget.onReferenceChanged?.call(value),
      style: TextStyle(
        fontFamily: 'Geist',
        fontSize: 14,
        color: isDark ? Colors.white : AppColors.greyscaleColor[900],
      ),
      decoration: InputDecoration(
        hintText: 'Enter reference (optional)...',
        hintStyle: TextStyle(
          color: AppColors.greyscaleColor[400],
          fontSize: 14,
        ),
        prefixIcon: Icon(
          FontAwesomeIcons.hashtag,
          size: 14,
          color: AppColors.greyscaleColor[400],
        ),
        filled: true,
        fillColor: isDark ? AppColors.greyscaleColor[700] : Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(POSLayoutConfig.inputBorderRadius),
          borderSide: BorderSide(
            color: isDark
                ? AppColors.greyscaleColor[600]!
                : AppColors.greyscaleColor[200]!,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(POSLayoutConfig.inputBorderRadius),
          borderSide: BorderSide(
            color: isDark
                ? AppColors.greyscaleColor[600]!
                : AppColors.greyscaleColor[200]!,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(POSLayoutConfig.inputBorderRadius),
          borderSide: BorderSide(
            color: themeColor?.shade500 ?? const Color(0xFF2D71F8),
            width: 2,
          ),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      ),
    );
  }

  Widget _buildPaymentMethods(bool isDark, dynamic themeColor) {
    final options = widget.paymentOptions;
    final hasCash = options.contains('cash');
    final hasCard = options.contains('card');
    final hasCredit = options.contains('credit_sale');
    final hasWallet = options.contains('wallet');

    final methods = <Map<String, dynamic>>[];
    if (hasCash) {
      methods.add({'id': 'cash', 'label': 'Cash', 'icon': FontAwesomeIcons.moneyBill});
    }
    if (hasCard) {
      methods.add({'id': 'card', 'label': 'Card/QR', 'icon': FontAwesomeIcons.creditCard});
    }
    if (hasCredit) {
      methods.add({'id': 'credit', 'label': 'Credit Sale', 'icon': FontAwesomeIcons.clock});
    }
    if (hasWallet) {
      methods.add({'id': 'wallet', 'label': 'Wallet', 'icon': FontAwesomeIcons.wallet});
    }

    // Default if nothing enabled
    if (methods.isEmpty) {
      methods.add({'id': 'cash', 'label': 'Cash', 'icon': FontAwesomeIcons.moneyBill});
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final buttonWidth = (constraints.maxWidth - 8) / 2;

        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: methods.map((method) {
            final isSelected = _selectedPaymentMethod == method['id'];
            return GestureDetector(
              onTap: () => _setPaymentMethod(method['id'] as String),
              child: Container(
                width: buttonWidth,
                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
                decoration: BoxDecoration(
                  color: isSelected
                      ? (themeColor?.shade500 ?? const Color(0xFF2D71F8)).withOpacity(0.1)
                      : (isDark ? AppColors.greyscaleColor[700] : Colors.white),
                  border: Border.all(
                    color: isSelected
                        ? (themeColor?.shade500 ?? const Color(0xFF2D71F8))
                        : (isDark
                            ? AppColors.greyscaleColor[600]!
                            : AppColors.greyscaleColor[200]!),
                    width: isSelected ? 2 : 1,
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      method['icon'] as IconData,
                      size: 18,
                      color: isSelected
                          ? (themeColor?.shade500 ?? const Color(0xFF2D71F8))
                          : (isDark ? AppColors.greyscaleColor[300] : AppColors.greyscaleColor[500]),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      method['label'] as String,
                      style: TextStyle(
                        fontFamily: 'Geist',
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: isSelected
                            ? (themeColor?.shade600 ?? const Color(0xFF2D71F8))
                            : (isDark ? AppColors.greyscaleColor[200] : AppColors.greyscaleColor[600]),
                        letterSpacing: -0.12,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildActionButtons(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: isDark
                ? AppColors.greyscaleColor[700]!
                : AppColors.greyscaleColor[200]!,
          ),
        ),
      ),
      child: Column(
        children: [
          // Complete Sale Button
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: widget.onCheckout,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2D71F8),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text(
                'Complete Sale',
                style: TextStyle(
                  fontFamily: 'Geist',
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.16,
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Hold and Cancel Buttons
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 44,
                  child: OutlinedButton(
                    onPressed: widget.onHold,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.orange[600],
                      side: BorderSide(color: Colors.orange[300]!),
                      backgroundColor: Colors.orange[50],
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      'Hold',
                      style: TextStyle(
                        fontFamily: 'Geist',
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: SizedBox(
                  height: 44,
                  child: OutlinedButton(
                    onPressed: widget.onCancel,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red[600],
                      side: BorderSide(color: Colors.red[300]!),
                      backgroundColor: Colors.red[50],
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      'Cancel',
                      style: TextStyle(
                        fontFamily: 'Geist',
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Expose selected payment method
  String get selectedPaymentMethod => _selectedPaymentMethod;
  String get referenceNumber => _referenceController.text;
}
