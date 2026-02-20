/*
  Author Name: Claude
  File Name: sale_items_modal
  Description: Modal to display items sold in a transaction
*/

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:tillmate/constants/colors.dart';
import 'package:tillmate/utils/is_dark.dart';
import 'package:intl/intl.dart';
import 'package:tillmate/constants/keys.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SaleItemsModal extends StatefulWidget {
  final int? saleId;
  final String? serverUrl;
  final String? token;
  final String? setupToken;

  const SaleItemsModal({
    Key? key,
    required this.saleId,
    this.serverUrl,
    this.token,
    this.setupToken,
  }) : super(key: key);

  @override
  State<SaleItemsModal> createState() => _SaleItemsModalState();
}

class _SaleItemsModalState extends State<SaleItemsModal> {
  bool _isLoading = true;
  Map<String, dynamic>? _saleData;
  List<dynamic> _items = [];
  String? _error;
  String _serverUrl = '';

  @override
  void initState() {
    super.initState();
    if (widget.saleId != null) {
      _fetchSaleDetails();
    } else {
      setState(() {
        _error = 'Invalid sale ID';
        _isLoading = false;
      });
    }
  }

  Future<void> _fetchSaleDetails() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final serverUrl = widget.serverUrl ?? prefs.getString(AppKeys.saleproInstallURL) ?? '';
      final token = widget.token ?? prefs.getString(AppKeys.loginKey) ?? '';
      final setupToken = widget.setupToken ?? prefs.getString(AppKeys.saleproSetupToken) ?? '';

      setState(() {
        _serverUrl = serverUrl;
      });

      final uri = Uri.parse('$serverUrl/sales/${widget.saleId}').replace(
        queryParameters: {'token': setupToken},
      );

      debugPrint('[SaleItemsModal] Fetching sale details: $uri');
      debugPrint('[SaleItemsModal] Sale ID: ${widget.saleId}');

      final response = await http.get(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      debugPrint('[SaleItemsModal] Response status: ${response.statusCode}');
      debugPrint('[SaleItemsModal] Response body: ${response.body}');

      if (response.statusCode == 200 && mounted) {
        final data = jsonDecode(response.body);
        if (data['success'] ?? false) {
          debugPrint('[SaleItemsModal] Items received: ${data['data']['items']?.length ?? 0}');
          if (data['data']['items'] != null && (data['data']['items'] as List).isNotEmpty) {
            final firstItem = (data['data']['items'] as List)[0];
            debugPrint('[SaleItemsModal] First item sample: $firstItem');
            debugPrint('[SaleItemsModal] First item product_image: ${firstItem['product_image']}');
          }
          setState(() {
            _saleData = data['data']['sale'];
            _items = data['data']['items'] ?? [];
            _isLoading = false;
          });
        } else {
          final errorMsg = data['message'] ?? 'Failed to load sale details';
          debugPrint('[SaleItemsModal] API returned success=false: $errorMsg');
          setState(() {
            _error = errorMsg;
            _isLoading = false;
          });
        }
      } else if (mounted) {
        debugPrint('[SaleItemsModal] HTTP error: ${response.statusCode} - ${response.body}');
        setState(() {
          _error = 'Failed to load sale details (Status: ${response.statusCode})';
          _isLoading = false;
        });
      }
    } catch (e, stackTrace) {
      debugPrint('[SaleItemsModal] Error fetching sale details: $e');
      debugPrint('[SaleItemsModal] Stack trace: $stackTrace');
      if (mounted) {
        setState(() {
          _error = 'Error loading sale details: $e';
          _isLoading = false;
        });
      }
    }
  }

  String _formatCurrency(dynamic value) {
    if (value == null) return '0.00';
    final num = double.tryParse(value.toString()) ?? 0.0;
    return num.toStringAsFixed(2).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    );
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null) return '';
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('dd MMM yyyy, hh:mm a').format(date);
    } catch (_) {
      return dateStr;
    }
  }

  String? _getImageUrl(String? imagePath) {
    if (imagePath == null || imagePath.isEmpty) {
      debugPrint('[SaleItemsModal] Image path is null or empty');
      return null;
    }
    // If it's already a full URL, return as is
    if (imagePath.startsWith('http://') || imagePath.startsWith('https://')) {
      debugPrint('[SaleItemsModal] Using full URL: $imagePath');
      return imagePath;
    }
    // Otherwise, prepend the server URL
    final fullUrl = '$_serverUrl/$imagePath';
    debugPrint('[SaleItemsModal] Constructed image URL: $fullUrl (serverUrl: $_serverUrl, imagePath: $imagePath)');
    return fullUrl;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = useThemeMode(context, light: false, dark: true);

    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 600, maxHeight: 700),
        decoration: BoxDecoration(
          color: isDark ? AppColors.greyscaleColor[800] : Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 12, 0),
              child: Row(
                children: [
                  Text(
                    'Sale Items',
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
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator(strokeWidth: 2))
                  : _error != null
                      ? Center(
                          child: Text(
                            _error!,
                            style: TextStyle(color: AppColors.greyscaleColor[400]),
                            textAlign: TextAlign.center,
                          ),
                        )
                      : SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Sale Summary
                                if (_saleData != null) ...[
                                  _buildSaleSummary(isDark),
                                  const SizedBox(height: 20),
                                  Divider(
                                    color: isDark
                                        ? AppColors.greyscaleColor[700]
                                        : AppColors.greyscaleColor[200],
                                  ),
                                  const SizedBox(height: 16),
                                ],

                                // Items Header
                                Text(
                                  'Items',
                                  style: TextStyle(
                                    fontFamily: 'Geist',
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: isDark ? Colors.white : AppColors.greyscaleColor[900],
                                  ),
                                ),
                                const SizedBox(height: 12),

                                // Items List
                                if (_items.isEmpty)
                                  Center(
                                    child: Text(
                                      'No items found',
                                      style: TextStyle(
                                        color: AppColors.greyscaleColor[400],
                                      ),
                                    ),
                                  )
                                else
                                  ..._items.asMap().entries.map((entry) {
                                    final index = entry.key;
                                    final item = entry.value;
                                    final isLast = index == _items.length - 1;

                                    return Column(
                                      children: [
                                        _buildItemRow(item, isDark),
                                        if (!isLast)
                                          Divider(
                                            color: isDark
                                                ? AppColors.greyscaleColor[700]
                                                : AppColors.greyscaleColor[200],
                                            height: 12,
                                          ),
                                      ],
                                    );
                                  }).toList(),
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

  Widget _buildSaleSummary(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.greyscaleColor[700] : AppColors.greyscaleColor[50],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_saleData?['reference_no'] != null) ...[
            _buildSummaryRow(
              'Reference',
              _saleData?['reference_no']?.toString() ?? '',
              isDark,
            ),
            const SizedBox(height: 8),
          ],
          if (_saleData?['customer_name'] != null) ...[
            _buildSummaryRow(
              'Customer',
              _saleData?['customer_name']?.toString() ?? 'Walk-in',
              isDark,
            ),
            const SizedBox(height: 8),
          ],
          if (_saleData?['created_at'] != null) ...[
            _buildSummaryRow(
              'Date',
              _formatDate(_saleData?['created_at']?.toString()),
              isDark,
            ),
            const SizedBox(height: 8),
          ],
          _buildSummaryRow(
            'Subtotal',
            '\$${_formatCurrency(_calculateSubtotal())}',
            isDark,
            isBold: true,
          ),
          if ((_saleData?['total_discount'] ?? 0) > 0) ...[
            const SizedBox(height: 8),
            _buildSummaryRow(
              'Discount',
              '-\$${_formatCurrency(_saleData?['total_discount'])}',
              isDark,
              isRed: true,
            ),
          ],
          if ((_saleData?['total_tax'] ?? 0) > 0) ...[
            const SizedBox(height: 8),
            _buildSummaryRow(
              'Tax',
              '+\$${_formatCurrency(_saleData?['total_tax'])}',
              isDark,
            ),
          ],
          const SizedBox(height: 12),
          Container(
            height: 1,
            color: isDark ? AppColors.greyscaleColor[600] : AppColors.greyscaleColor[200],
          ),
          const SizedBox(height: 12),
          _buildSummaryRow(
            'Total',
            '\$${_formatCurrency(_saleData?['grand_total'])}',
            isDark,
            isBold: true,
            isHighlight: true,
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(
    String label,
    String value,
    bool isDark, {
    bool isBold = false,
    bool isRed = false,
    bool isHighlight = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Geist',
            fontSize: 12,
            fontWeight: isBold ? FontWeight.w600 : FontWeight.w500,
            color: isDark ? Colors.white70 : AppColors.greyscaleColor[700],
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontFamily: 'Geist',
            fontSize: 12,
            fontWeight: isBold ? FontWeight.w600 : FontWeight.w500,
            color: isRed
                ? const Color(0xFFDC2626)
                : isHighlight
                    ? const Color(0xFF2D71F8)
                    : (isDark ? Colors.white : AppColors.greyscaleColor[900]),
          ),
        ),
      ],
    );
  }

  Widget _buildItemRow(Map<String, dynamic> item, bool isDark) {
    final productName = item['product_name'] ?? item['name'] ?? 'Unknown Product';
    final qty = item['qty'] ?? item['quantity'] ?? 0;
    final price = item['net_unit_price'] ?? item['price'] ?? 0;
    final total = item['total'] ?? ((double.tryParse(qty.toString()) ?? 0) * (double.tryParse(price.toString()) ?? 0));
    final imageUrl = _getImageUrl(item['product_image']?.toString());

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product Image
          Container(
            width: 50,
            height: 50,
            margin: const EdgeInsets.only(right: 12),
            decoration: BoxDecoration(
              color: isDark ? AppColors.greyscaleColor[700] : AppColors.greyscaleColor[100],
              borderRadius: BorderRadius.circular(8),
            ),
            child: imageUrl != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Icon(
                          Icons.inventory_2_outlined,
                          color: AppColors.greyscaleColor[400],
                          size: 24,
                        );
                      },
                    ),
                  )
                : Icon(
                    Icons.inventory_2_outlined,
                    color: AppColors.greyscaleColor[400],
                    size: 24,
                  ),
          ),

          // Product Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Product Name
                Text(
                  productName.toString(),
                  style: TextStyle(
                    fontFamily: 'Geist',
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : AppColors.greyscaleColor[900],
                  ),
                ),
                const SizedBox(height: 6),

                // Item Details Row
                Row(
                  children: [
                    // Qty
                    Text(
                      'Qty: ${qty.toString().replaceAll('.0', '')}',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.greyscaleColor[500],
                      ),
                    ),
                    const SizedBox(width: 16),

                    // Unit Price
                    Text(
                      'Unit: \$${_formatCurrency(price)}',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.greyscaleColor[500],
                      ),
                    ),
                    const Spacer(),

                    // Total
                    Text(
                      '\$${_formatCurrency(total)}',
                      style: TextStyle(
                        fontFamily: 'Geist',
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white : AppColors.greyscaleColor[900],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  double _calculateSubtotal() {
    double subtotal = 0;
    for (var item in _items) {
      // Use 'total' field if available, otherwise calculate from qty * net_unit_price
      final itemTotal = double.tryParse(item['total']?.toString() ?? '0') ?? 0;
      if (itemTotal > 0) {
        subtotal += itemTotal;
      } else {
        final qty = double.tryParse(item['qty']?.toString() ?? '0') ?? 0;
        final price = double.tryParse(item['net_unit_price']?.toString() ?? '0') ?? 0;
        subtotal += qty * price;
      }
    }
    return subtotal;
  }
}
