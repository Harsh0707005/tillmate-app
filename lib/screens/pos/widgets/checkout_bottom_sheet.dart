/*
  Author Name: Harsh Master
  File Name: checkout_bottom_sheet
*/

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:tillmate/api/digital_items.dart';
import 'package:tillmate/constants/colors.dart';
import 'package:tillmate/constants/spacing.dart';
import 'package:tillmate/screens/pos/widgets/cash_payment_modal.dart';
import 'package:tillmate/screens/pos/widgets/card_payment_modal.dart';
import 'package:tillmate/screens/pos/widgets/qr_payment_modal.dart';
import 'package:tillmate/utils/get_theme_color.dart';
import 'package:tillmate/utils/is_dark.dart';
import 'package:tillmate/l10n/app_localizations.dart';

class CheckoutBottomSheet extends StatefulWidget {
  final List<Map<String, dynamic>> cart;
  final double subtotal;
  final double discount;
  final double tax;
  final double grandTotal;
  final String orderNumber;
  final Map<String, dynamic>? selectedCustomer;
  final String? token;
  final String? setupToken;
  final String? serverUrl;
  final int? warehouseId;
  final List<String> paymentOptions;
  final Map<String, dynamic>? powertranzConfig;
  final Function(bool, {String? saleId, String? paymentMethod, double? paidAmount, DateTime? paymentTime}) onPaymentComplete;
  final Function(Map<String, dynamic>?) onCustomerSelected;

  const CheckoutBottomSheet({
    super.key,
    required this.cart,
    required this.subtotal,
    required this.discount,
    required this.tax,
    required this.grandTotal,
    required this.orderNumber,
    required this.selectedCustomer,
    required this.token,
    required this.setupToken,
    required     this.serverUrl,
    this.warehouseId,
    this.paymentOptions = const ['cash', 'card', 'credit_sale', 'wallet'],
    this.powertranzConfig,
    required this.onPaymentComplete,
    required this.onCustomerSelected,
  });

  @override
  State<CheckoutBottomSheet> createState() => _CheckoutBottomSheetState();
}

class _CheckoutBottomSheetState extends State<CheckoutBottomSheet> {
  final TextEditingController _customerController = TextEditingController();
  final TextEditingController _referenceController = TextEditingController();

  String _selectedPaymentMethod = 'cash';
  bool _isProcessing = false;
  List<Map<String, dynamic>> _customerSuggestions = [];
  bool _showCustomerSuggestions = false;

  @override
  void initState() {
    super.initState();
    if (widget.selectedCustomer != null) {
      _customerController.text = widget.selectedCustomer!['name'] ?? '';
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
      final uri = Uri.parse('${widget.serverUrl}/customers/search').replace(
        queryParameters: {
          'token': widget.setupToken ?? '',
          'search': query,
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
    // Hide keyboard
    FocusScope.of(context).unfocus();

    setState(() {
      _customerController.text = customer['name'] ?? '';
      _showCustomerSuggestions = false;
    });
    widget.onCustomerSelected(customer);
  }

  Widget _buildPaymentMethodsGrid(bool isDark) {
    final options = widget.paymentOptions;
    final hasCash = options.contains('cash');
    final hasCard = options.contains('card');
    final hasCredit = options.contains('credit_sale');
    final hasWallet = options.contains('wallet');

    // Default to cash if nothing enabled
    if (!hasCash && !hasCard && !hasCredit && !hasWallet) {
      if (_selectedPaymentMethod != 'cash') {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          setState(() => _selectedPaymentMethod = 'cash');
        });
      }
    } else if (!options.contains(_selectedPaymentMethod)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        setState(() {
          _selectedPaymentMethod = hasCash
              ? 'cash'
              : hasCard
                  ? 'card'
                  : hasCredit
                      ? 'credit'
                      : 'wallet';
        });
      });
    }

    final loc = AppLocalizations.of(context)!;
    final children = <Widget>[];
    if (hasCash) {
      children.add(_PaymentMethodCard(
        icon: FontAwesomeIcons.wallet,
        label: loc.cash,
        isSelected: _selectedPaymentMethod == 'cash',
        onTap: () => setState(() => _selectedPaymentMethod = 'cash'),
      ));
    }
    if (hasCard) {
      children.add(_PaymentMethodCard(
        icon: FontAwesomeIcons.creditCard,
        label: loc.cardQR,
        isSelected: _selectedPaymentMethod == 'card',
        onTap: () => setState(() => _selectedPaymentMethod = 'card'),
      ));
    }
    if (hasCredit) {
      children.add(_PaymentMethodCard(
        icon: FontAwesomeIcons.clock,
        label: '${loc.credit} ${loc.sale}',
        isSelected: _selectedPaymentMethod == 'credit',
        onTap: () => setState(() => _selectedPaymentMethod = 'credit'),
      ));
    }
    if (hasWallet) {
      children.add(_PaymentMethodCard(
        icon: FontAwesomeIcons.buildingColumns,
        label: loc.cashInHand,
        isSelected: _selectedPaymentMethod == 'wallet',
        onTap: () => setState(() => _selectedPaymentMethod = 'wallet'),
      ));
    }

    if (children.isEmpty) {
      children.add(_PaymentMethodCard(
        icon: FontAwesomeIcons.wallet,
        label: loc.cash,
        isSelected: true,
        onTap: () {},
      ));
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final aspectRatio = width < 280 ? 1.2 : 1.5;
        return GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: aspectRatio,
          children: children,
        );
      },
    );
  }

  void _showPaymentModal() {
    if (_selectedPaymentMethod == 'cash') {
      showDialog(
        context: context,
        barrierColor: Colors.black54,
        builder: (context) => Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24),
          child: CashPaymentModal(
            grandTotal: widget.grandTotal,
            onPaymentComplete: (cashReceived, change) {
              Navigator.pop(context);
              _processPayment(cashReceived: cashReceived);
            },
          ),
        ),
      );
    } else if (_selectedPaymentMethod == 'card') {
      showDialog(
        context: context,
        barrierColor: Colors.black54,
        builder: (context) => Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24),
          child: CardPaymentModal(
            grandTotal: widget.grandTotal,
            powertranzConfigured: widget.powertranzConfig?['is_configured'] == true,
            onPaymentComplete: (paymentType, note) {
              Navigator.pop(context);
              if (paymentType == 'qr') {
                _showQrPaymentModal();
              } else {
                _processPayment(cardPaymentType: paymentType, note: note);
              }
            },
          ),
        ),
      );
    } else {
      // Credit or Wallet - process directly
      _processPayment();
    }
  }

  void _showQrPaymentModal() {
    final powertranzConfigured = widget.powertranzConfig?['is_configured'] == true;
    if (!powertranzConfigured) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context).posQrPaymentUnavailable,
          ),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: QrPaymentModal(
          grandTotal: widget.grandTotal,
          serverUrl: widget.serverUrl,
          token: widget.token,
          setupToken: widget.setupToken,
          onPaymentComplete: () {
            Navigator.pop(context);
            _processPayment(cardPaymentType: 'qr');
          },
          onCancel: () => Navigator.pop(context),
        ),
      ),
    );
  }

  Future<void> _processPayment({
    double? cashReceived,
    String? cardPaymentType,
    String? note,
  }) async {
    setState(() => _isProcessing = true);

    try {
      // Separate digital items from regular items
      final regularItems = widget.cart.where((item) => item['isDigitalItem'] != true).toList();
      final digitalItems = widget.cart.where((item) => item['isDigitalItem'] == true).toList();

      debugPrint('CheckoutBottomSheet: Cart breakdown - Total: ${widget.cart.length}, Regular: ${regularItems.length}, Digital: ${digitalItems.length}');

      // If only digital items, process them directly without creating a sale
      if (regularItems.isEmpty && digitalItems.isNotEmpty) {
        debugPrint('CheckoutBottomSheet: Processing digital-only transaction');
        await _processDigitalItems(digitalItems);
        if (mounted) {
          widget.onPaymentComplete(
            true,
            paymentMethod: _selectedPaymentMethod,
            paidAmount: cashReceived ?? widget.grandTotal,
            paymentTime: DateTime.now(),
          );
        }
        setState(() => _isProcessing = false);
        return;
      }

      // If cart is completely empty (shouldn't happen but handle it)
      if (regularItems.isEmpty && digitalItems.isEmpty) {
        debugPrint('CheckoutBottomSheet: ERROR - Cart is empty');
        throw Exception('Cart is empty');
      }

      // Get customer_id - use selected customer or default to 1 (Walk-in Customer)
      final customerId = widget.selectedCustomer?['id'] ?? 1;

      // Get warehouse_id - use provided warehouseId or default to 1
      final warehouseId = widget.warehouseId ?? 1;

      // Build items array (only regular items) in the format the API expects
      final items = regularItems.map((item) {
        final basePrice = double.tryParse(item['price']?.toString() ?? '0') ?? 0.0;
        final markup = double.tryParse(item['markup']?.toString() ?? '0') ?? 0.0;
        final price = basePrice + markup;  // Effective selling price (like web POS)
        final quantity = item['quantity'] ?? 1;
        final itemDiscount = double.tryParse(item['discount']?.toString() ?? '0') ?? 0.0;

        // Get tax rate - handle multiple possible field structures
        double taxRate = 0.0;
        if (item['tax_rate'] != null) {
          taxRate = double.tryParse(item['tax_rate'].toString()) ?? 0.0;
        } else if (item['tax'] is Map && item['tax']['rate'] != null) {
          taxRate = double.tryParse(item['tax']['rate'].toString()) ?? 0.0;
        } else if (item['product_tax'] != null) {
          taxRate = double.tryParse(item['product_tax'].toString()) ?? 0.0;
        }

        final itemTax = taxRate > 0 ? (price * quantity * (taxRate / 100)) : 0.0;

        return {
          'product_id': item['id'],
          'qty': quantity,
          'price': price,
          'discount': itemDiscount,
          'tax': itemTax,
          'tax_rate': taxRate,
          'code': item['code'] ?? '',
          'unit': item['unit'] ?? 'pc',
        };
      }).toList();

      // Determine paid_amount and effective payment_method based on payment method
      double paidAmount;
      String effectivePaymentMethod = _selectedPaymentMethod;
      if (_selectedPaymentMethod == 'credit') {
        paidAmount = 0;
      } else if (cardPaymentType != null) {
        paidAmount = widget.grandTotal;
        effectivePaymentMethod = cardPaymentType == 'qr' ? 'qr' : 'card';
      } else {
        paidAmount = cashReceived ?? widget.grandTotal;
      }

      // Build sale data in the format the API expects
      final saleData = {
        'customer_id': customerId,
        'warehouse_id': warehouseId,
        'items': items,
        'payment_method': effectivePaymentMethod,
        'paid_amount': paidAmount,
        'total_amount': widget.grandTotal,
        'discount': widget.discount,
        'tax': widget.tax,
        'note': note?.isNotEmpty == true
            ? note
            : (_referenceController.text.isNotEmpty
                ? _referenceController.text
                : null),
      };

      debugPrint('POS: Sending sale data - $saleData');

      final uri = Uri.parse('${widget.serverUrl}/sales').replace(
        queryParameters: {
          'token': widget.setupToken ?? '',
        },
      );

      final response = await http.post(
        uri,
        headers: {
          'Authorization': 'Bearer ${widget.token}',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(saleData),
      );

      debugPrint('POS: Sale response status - ${response.statusCode}');
      debugPrint('POS: Sale response body - ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = jsonDecode(response.body);
        if (responseData['success'] == true) {
          // Process digital items if any
          if (digitalItems.isNotEmpty) {
            await _processDigitalItems(digitalItems);
          }

          // Extract sale ID from response (API returns data.sale_id)
          final saleId = responseData['data']?['sale_id']?.toString() ??
                         responseData['sale_id']?.toString() ??
                         responseData['data']?['id']?.toString() ??
                         responseData['id']?.toString();

          widget.onPaymentComplete(
            true,
            saleId: saleId,
            paymentMethod: effectivePaymentMethod,
            paidAmount: paidAmount,
            paymentTime: DateTime.now(),
          );
        } else {
          throw Exception(responseData['message'] ?? 'Failed to process payment');
        }
      } else {
        final responseData = jsonDecode(response.body);
        throw Exception(responseData['message'] ?? 'Failed to process payment');
      }
    } catch (e) {
      debugPrint('Error processing payment: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Payment failed: $e'),
            backgroundColor: AppColors.roseColor[500],
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  Future<void> _processDigitalItems(List<Map<String, dynamic>> digitalItems) async {
    final api = DigitalItemsAPI();

    for (final item in digitalItems) {
      try {
        if (item['type'] == 'gift_card') {
          // Process gift card purchase
          // Use customer name or default to "Customer"
          final recipientName = widget.selectedCustomer?['name'] ?? 'Customer';

          final result = await api.purchaseGiftCard(
            token: widget.setupToken,
            skuId: item['skuId'],
            skuName: item['skuName'] ?? item['productName'] ?? 'Gift Card',
            amount: item['amount'],
            recipientName: recipientName,
            recipientEmail: item['recipientEmail'] ?? '',
            minValue: item['minValue'],
            maxValue: item['maxValue'],
            allowDecimal: item['allowDecimal'] ?? false,
            currency: item['currency'] ?? 'USD',
            customerId: widget.selectedCustomer?['id'],
          );

          if (result.success) {
            debugPrint('Gift card processed successfully: ${item['skuName']}');
          } else {
            debugPrint('Gift card processing failed: ${result.message}');
          }
        } else if (item['type'] == 'topup') {
          // Process mobile topup
          final result = await api.sendTopup(
            token: widget.setupToken,
            skuId: item['skuId'],
            productId: item['productId'],
            productName: item['productName'] ?? item['operatorName'] ?? 'Topup',
            amount: item['amount'],
            mobileNumber: item['mobileNumber'],
            email: item['recipientEmail'] ?? '',
            countryCode: item['countryCode'],
            minValue: item['minValue'],
            maxValue: item['maxValue'],
            currency: item['currency'] ?? 'USD',
          );

          if (result.success) {
            debugPrint('Mobile topup processed successfully: ${item['productName']}');
          } else {
            debugPrint('Mobile topup processing failed: ${result.message}');
          }
        }
      } catch (e) {
        debugPrint('Error processing digital item: $e');
        // Continue processing other items even if one fails
      }
    }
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
    final loc = AppLocalizations.of(context)!;
    final mq = MediaQuery.of(context);
    final availableHeight = mq.size.height - mq.viewPadding.top - mq.viewInsets.bottom;
    final maxHeight = (availableHeight * 0.92).clamp(400.0, 900.0);

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: 480, maxHeight: maxHeight),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.greyscaleColor[800] : Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Stack(
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header
          Padding(
            padding: const EdgeInsets.all(AppSpacing.kDefaultPadding),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      loc.checkOut,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: isDark ? Colors.white : AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${loc.order} #${widget.orderNumber}',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.greyscaleColor[400],
                      ),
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Customer Name Input
                  Text(
                    loc.customer,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Stack(
                    children: [
                      TextField(
                        controller: _customerController,
                        onChanged: _searchCustomers,
                        decoration: InputDecoration(
                          hintText: '${loc.search} ${loc.customer}...',
                          hintStyle: TextStyle(color: AppColors.greyscaleColor[400]),
                          prefixIcon: Icon(
                            Icons.person_outline,
                            color: AppColors.greyscaleColor[400],
                          ),
                          suffixIcon: IconButton(
                            icon: Icon(
                              Icons.add,
                              color: themeColor?.shade500,
                            ),
                            onPressed: () {
                              // TODO: Add new customer
                            },
                          ),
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
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: themeColor?.shade500 ?? Colors.blue,
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                      if (_showCustomerSuggestions)
                        Positioned(
                          top: 56,
                          left: 0,
                          right: 0,
                          child: Container(
                            constraints: const BoxConstraints(maxHeight: 200),
                            decoration: BoxDecoration(
                              color: isDark ? AppColors.greyscaleColor[700] : Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 8,
                                ),
                              ],
                            ),
                            child: ListView.builder(
                              shrinkWrap: true,
                              itemCount: _customerSuggestions.length,
                              itemBuilder: (context, index) {
                                final customer = _customerSuggestions[index];
                                return ListTile(
                                  title: Text(customer['name'] ?? ''),
                                  subtitle: Text(customer['phone_number'] ?? customer['email'] ?? ''),
                                  onTap: () => _selectCustomer(customer),
                                );
                              },
                            ),
                          ),
                        ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Reference Number
                  Text(
                    '${loc.referenceNo} (${loc.option})',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _referenceController,
                    decoration: InputDecoration(
                      hintText: '${loc.enterReferenceNumber}...',
                      hintStyle: TextStyle(color: AppColors.greyscaleColor[400]),
                      prefixIcon: Icon(
                        FontAwesomeIcons.hashtag,
                        size: 16,
                        color: AppColors.greyscaleColor[400],
                      ),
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
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: themeColor?.shade500 ?? Colors.blue,
                          width: 2,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Payment Methods - dynamic from pos-setting
                  Text(
                    loc.paymentMethod,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildPaymentMethodsGrid(isDark),

                  const SizedBox(height: 24),

                  // Order Summary
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.greyscaleColor[700]
                          : AppColors.greyscaleColor[50],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        _SummaryRow(
                          label: loc.subtotal,
                          value: '\$${widget.subtotal.toStringAsFixed(2)}',
                          isDark: isDark,
                        ),
                        const SizedBox(height: 8),
                        _SummaryRow(
                          label: loc.discount,
                          value: '-\$${widget.discount.toStringAsFixed(2)}',
                          isDark: isDark,
                        ),
                        const SizedBox(height: 8),
                        _SummaryRow(
                          label: loc.tax,
                          value: '\$${widget.tax.toStringAsFixed(2)}',
                          isDark: isDark,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Grand Total & Process Button
          Container(
            padding: EdgeInsets.only(
              left: AppSpacing.kDefaultPadding,
              right: AppSpacing.kDefaultPadding,
              top: 16,
              bottom: MediaQuery.of(context).padding.bottom + 16,
            ),
            decoration: BoxDecoration(
              color: isDark ? AppColors.greyscaleColor[700] : Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: SafeArea(
              child: Column(
                children: [
                  // Grand Total
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        loc.grandTotal.toUpperCase(),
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

                  // Process Payment Button
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _isProcessing ? null : _showPaymentModal,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: themeColor?.shade500,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _isProcessing
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              loc.processPayment,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
            ),
            if (_isProcessing)
              Positioned.fill(
                child: Container(
                  color: (isDark ? Colors.black : Colors.white).withOpacity(0.85),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 48,
                          height: 48,
                          child: CircularProgressIndicator(
                            strokeWidth: 3,
                            color: themeColor?.shade500 ?? Colors.blue,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          '${loc.sale}...',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: isDark ? Colors.white : AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PaymentMethodCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _PaymentMethodCard({
    required this.icon,
    required this.label,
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
        decoration: BoxDecoration(
          color: isSelected
              ? (themeColor?.shade500 ?? Colors.blue).withOpacity(0.1)
              : isDark
                  ? AppColors.greyscaleColor[700]
                  : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? themeColor?.shade500 ?? Colors.blue
                : isDark
                    ? AppColors.greyscaleColor[600]!
                    : AppColors.greyscaleColor[200]!,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: isSelected
                    ? (themeColor?.shade500 ?? Colors.blue).withOpacity(0.15)
                    : isDark
                        ? AppColors.greyscaleColor[600]
                        : AppColors.greyscaleColor[50],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                size: 20,
                color: isSelected
                    ? themeColor?.shade500
                    : isDark
                        ? AppColors.greyscaleColor[300]
                        : AppColors.greyscaleColor[500],
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: isSelected
                      ? themeColor?.shade600
                      : isDark
                          ? AppColors.greyscaleColor[200]
                          : AppColors.greyscaleColor[600],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isDark;

  const _SummaryRow({
    required this.label,
    required this.value,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: isDark ? AppColors.greyscaleColor[300] : AppColors.greyscaleColor[500],
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: isDark ? AppColors.greyscaleColor[200] : AppColors.greyscaleColor[700],
          ),
        ),
      ],
    );
  }
}
