/*
  Author Name: Harsh Master
  File Name: pos_cart_column
  Description: Middle column widget for POS screen showing cart items and summary
*/

import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:salepro/constants/colors.dart';
import 'package:salepro/screens/pos/utils/pos_layout_config.dart';
import 'package:salepro/utils/is_dark.dart';

/// Bluish color matching the Complete Sale button for loading indicator
const _kCompleteSaleBlue = Color(0xFF2D71F8);

class POSCartColumn extends StatelessWidget {
  final String orderNumber;
  final Map<String, dynamic>? selectedCustomer;
  final List<Map<String, dynamic>> cart;
  final bool isSearchingByBarcode;
  final double subtotal;
  final double discount;
  final double tax;
  final double grandTotal;
  final Function(int index, int quantity) onUpdateQuantity;
  final Function(int index) onRemoveItem;
  final VoidCallback onClearCart;
  final VoidCallback? onCustomerTap;

  const POSCartColumn({
    Key? key,
    required this.orderNumber,
    required this.selectedCustomer,
    required this.cart,
    this.isSearchingByBarcode = false,
    required this.subtotal,
    required this.discount,
    required this.tax,
    required this.grandTotal,
    required this.onUpdateQuantity,
    required this.onRemoveItem,
    required this.onClearCart,
    this.onCustomerTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isDark = useThemeMode(context, light: false, dark: true);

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
          // Header with Order Number and Customer
          _buildHeader(context, isDark),

          // Cart Items List (with optional barcode-search loading overlay)
          Expanded(
            child: Stack(
              children: [
                if (cart.isEmpty)
                  _buildEmptyCart(isDark)
                else
                  _buildCartList(isDark),
                if (isSearchingByBarcode)
                  Positioned.fill(
                    child: Container(
                      color: isDark
                          ? AppColors.greyscaleColor[800]!.withOpacity(0.92)
                          : Colors.white.withOpacity(0.92),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircularProgressIndicator(
                              color: _kCompleteSaleBlue,
                              strokeWidth: 2.5,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Finding product...',
                              style: TextStyle(
                                color: isDark
                                    ? Colors.white
                                    : AppColors.greyscaleColor[900],
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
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

          // Cart Summary
          _buildCartSummary(isDark),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: isDark
                ? AppColors.greyscaleColor[700]!
                : AppColors.greyscaleColor[200]!,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Order Number
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Order #$orderNumber',
                style: TextStyle(
                  fontFamily: 'Geist',
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  color: isDark ? Colors.white : AppColors.greyscaleColor[900],
                  letterSpacing: -0.36,
                ),
              ),
              if (cart.isNotEmpty)
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: onClearCart,
                    borderRadius: BorderRadius.circular(6),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                      child: Text(
                        'Clear',
                        style: TextStyle(
                          fontFamily: 'Geist',
                          fontSize: 12,
                          color: Colors.red[400],
                          letterSpacing: -0.12,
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

  Widget _buildEmptyCart(bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.shopping_cart_outlined,
            size: 64,
            color: AppColors.greyscaleColor[300],
          ),
          const SizedBox(height: 16),
          Text(
            'Cart is empty',
            style: TextStyle(
              fontFamily: 'Geist',
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: AppColors.greyscaleColor[400],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add products to get started',
            style: TextStyle(
              fontFamily: 'Geist',
              fontSize: 14,
              color: AppColors.greyscaleColor[400],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCartList(bool isDark) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: cart.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final item = cart[index];
        return _buildCartItem(context, item, index, isDark);
      },
    );
  }

  Widget _buildCartItem(
    BuildContext context,
    Map<String, dynamic> item,
    int index,
    bool isDark,
  ) {
    final name = item['name'] ?? 'Unknown Product';
    final price = double.tryParse(item['price']?.toString() ?? '0') ?? 0.0;
    final quantity = item['quantity'] ?? 1;
    final imageUrl = item['image']?.toString();

    // Debug: Log cart item image
    debugPrint('Cart Item: $name, imageUrl = $imageUrl');

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.greyscaleColor[700] : AppColors.greyscaleColor[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isDark
              ? AppColors.greyscaleColor[600]!
              : AppColors.greyscaleColor[200]!,
        ),
      ),
      child: Row(
        children: [
          // Product Image
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: isDark ? AppColors.greyscaleColor[600] : Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isDark
                    ? AppColors.greyscaleColor[500]!
                    : AppColors.greyscaleColor[200]!,
              ),
            ),
            child: imageUrl != null && imageUrl.isNotEmpty
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(7),
                    child: CachedNetworkImage(
                      imageUrl: imageUrl,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Center(
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.greyscaleColor[400],
                          ),
                        ),
                      ),
                      errorWidget: (context, url, error) {
                        debugPrint('Cart Item: Image error for $url - $error');
                        return Icon(
                          Icons.broken_image_outlined,
                          color: AppColors.greyscaleColor[400],
                          size: 24,
                        );
                      },
                    ),
                  )
                : Icon(
                    Icons.image_outlined,
                    color: AppColors.greyscaleColor[400],
                    size: 24,
                  ),
          ),

          const SizedBox(width: 12),

          // Product Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    fontFamily: 'Geist',
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: isDark ? Colors.white : AppColors.greyscaleColor[900],
                    letterSpacing: -0.14,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  '\$${price.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontFamily: 'Geist',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF2D71F8),
                    letterSpacing: -0.14,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 12),

          // Quantity Controls
          Row(
            children: [
              _buildQuantityButton(
                icon: Icons.remove,
                onTap: () {
                  if (quantity > 1) {
                    onUpdateQuantity(index, quantity - 1);
                  } else {
                    onRemoveItem(index);
                  }
                },
                isDark: isDark,
              ),
              Container(
                width: 40,
                alignment: Alignment.center,
                child: Text(
                  '$quantity',
                  style: TextStyle(
                    fontFamily: 'Geist',
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: isDark ? Colors.white : AppColors.greyscaleColor[900],
                  ),
                ),
              ),
              _buildQuantityButton(
                icon: Icons.add,
                onTap: () => onUpdateQuantity(index, quantity + 1),
                isDark: isDark,
              ),
            ],
          ),

          const SizedBox(width: 8),

          // Delete Button
          GestureDetector(
            onTap: () => onRemoveItem(index),
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: Colors.red[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.delete_outline,
                size: 18,
                color: Colors.red[400],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuantityButton({
    required IconData icon,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: isDark ? AppColors.greyscaleColor[600] : Colors.white,
          border: Border.all(
            color: isDark
                ? AppColors.greyscaleColor[500]!
                : AppColors.greyscaleColor[200]!,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          size: 18,
          color: isDark ? Colors.white : AppColors.greyscaleColor[900],
        ),
      ),
    );
  }

  Widget _buildCartSummary(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(24),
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
          _buildSummaryRow('Subtotal', subtotal, isDark, isRegular: true),
          const SizedBox(height: 12),
          _buildSummaryRow('Discount', discount, isDark, isRegular: true),
          const SizedBox(height: 12),
          _buildSummaryRow('Tax', tax, isDark, isRegular: true),
          const SizedBox(height: 16),
          Container(
            height: 1,
            color: isDark
                ? AppColors.greyscaleColor[700]
                : AppColors.greyscaleColor[200],
          ),
          const SizedBox(height: 16),
          _buildSummaryRow('Grand Total', grandTotal, isDark, isTotal: true),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(
    String label,
    double value,
    bool isDark, {
    bool isRegular = false,
    bool isTotal = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Geist',
            fontSize: isTotal ? 16 : 14,
            fontWeight: isTotal ? FontWeight.w600 : FontWeight.w400,
            color: isTotal
                ? (isDark ? Colors.white : AppColors.greyscaleColor[900])
                : AppColors.greyscaleColor[400],
          ),
        ),
        Text(
          '\$${value.toStringAsFixed(2)}',
          style: TextStyle(
            fontFamily: 'Geist',
            fontSize: isTotal ? 20 : 14,
            fontWeight: isTotal ? FontWeight.w700 : FontWeight.w500,
            color: isTotal
                ? const Color(0xFF2D71F8)
                : (isDark ? Colors.white : AppColors.greyscaleColor[900]),
          ),
        ),
      ],
    );
  }
}
