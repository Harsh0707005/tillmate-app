/*
  Author Name: Harsh Master
  File Name: cart_bottom_sheet
*/

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:tillmate/constants/colors.dart';
import 'package:tillmate/constants/spacing.dart';
import 'package:tillmate/utils/get_theme_color.dart';
import 'package:tillmate/utils/is_dark.dart';
import 'package:tillmate/l10n/app_localizations.dart';

class CartBottomSheet extends StatelessWidget {
  final List<Map<String, dynamic>> cart;
  final double subtotal;
  final double discount;
  final double tax;
  final double grandTotal;
  final Function(int, int) onUpdateQuantity;
  final Function(int) onRemoveItem;
  final Function(int)? onMarkupTap;
  final VoidCallback onClearCart;
  final VoidCallback onCheckout;

  const CartBottomSheet({
    super.key,
    required this.cart,
    required this.subtotal,
    required this.discount,
    required this.tax,
    required this.grandTotal,
    required this.onUpdateQuantity,
    required this.onRemoveItem,
    this.onMarkupTap,
    required this.onClearCart,
    required this.onCheckout,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = useThemeMode(context, light: false, dark: true);
    final themeColor = getThemeColor(context);
    final loc = AppLocalizations.of(context)!;
    final mq = MediaQuery.of(context);
    final availableHeight = mq.size.height - mq.viewPadding.top - mq.viewInsets.bottom;
    final maxHeight = (availableHeight * 0.9).clamp(400.0, 900.0);

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight, maxWidth: 500),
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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(AppSpacing.kDefaultPadding),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${loc.cart} (${cart.fold(0, (sum, item) => sum + (item['quantity'] as int? ?? 1))} ${loc.items})',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white : AppColors.textPrimary,
                  ),
                ),
                if (cart.isNotEmpty)
                  TextButton.icon(
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: Text(loc.clear),
                          content: Text('${loc.cancel} ${loc.order}?'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx),
                              child: Text(loc.cancel),
                            ),
                            TextButton(
                              onPressed: () {
                                Navigator.pop(ctx);
                                onClearCart();
                                Navigator.pop(context);
                              },
                              child: Text(
                                loc.clear,
                                style: TextStyle(color: AppColors.roseColor[500]),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                    icon: Icon(
                      Icons.delete_outline,
                      size: 18,
                      color: AppColors.roseColor[500],
                    ),
                    label: Text(
                      loc.clear,
                      style: TextStyle(color: AppColors.roseColor[500]),
                    ),
                  ),
              ],
            ),
          ),

          const Divider(height: 1),

          // Cart Items
          Expanded(
            child: cart.isEmpty
                ? _buildEmptyCart(isDark, context)
                : ListView.separated(
                    padding: const EdgeInsets.all(AppSpacing.kDefaultPadding),
                    itemCount: cart.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final item = cart[index];
                      return _CartItem(
                        item: item,
                        onUpdateQuantity: (qty) => onUpdateQuantity(index, qty),
                        onRemove: () => onRemoveItem(index),
                        onMarkupTap: onMarkupTap != null ? () => onMarkupTap!(index) : null,
                      );
                    },
                  ),
          ),

          // Summary & Checkout
          if (cart.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(AppSpacing.kDefaultPadding),
              decoration: BoxDecoration(
                color: isDark ? AppColors.greyscaleColor[700] : AppColors.greyscaleColor[50],
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(20),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 10,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: SafeArea(
                child: Column(
                  children: [
                    // Summary Rows
                    _SummaryRow(
                      label: loc.subtotal,
                      value: '\$${subtotal.toStringAsFixed(2)}',
                      isDark: isDark,
                    ),
                    const SizedBox(height: 8),
                    _SummaryRow(
                      label: loc.discount,
                      value: '-\$${discount.toStringAsFixed(2)}',
                      isDark: isDark,
                      valueColor: AppColors.greenColor[500],
                    ),
                    const SizedBox(height: 8),
                    _SummaryRow(
                      label: loc.tax,
                      value: '\$${tax.toStringAsFixed(2)}',
                      isDark: isDark,
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Divider(height: 1),
                    ),
                    _SummaryRow(
                      label: loc.grandTotal,
                      value: '\$${grandTotal.toStringAsFixed(2)}',
                      isDark: isDark,
                      isTotal: true,
                      valueColor: themeColor?.shade600,
                    ),
                    const SizedBox(height: 16),

                    // Checkout Button
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: onCheckout,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: themeColor?.shade500,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              loc.proceedToCheckout,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.arrow_forward, size: 20),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    ),
    );
  }

  Widget _buildEmptyCart(bool isDark, BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            FontAwesomeIcons.cartShopping,
            size: 64,
            color: AppColors.greyscaleColor[300],
          ),
          const SizedBox(height: AppSpacing.kDefaultPadding),
          Text(
            loc.startAddingItemsToTheCart,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: isDark ? AppColors.greyscaleColor[300] : AppColors.greyscaleColor[500],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            loc.purchasedItemsWillAppearHere,
            style: TextStyle(
              fontSize: 14,
              color: AppColors.greyscaleColor[400],
            ),
          ),
        ],
      ),
    );
  }
}

class _CartItem extends StatelessWidget {
  final Map<String, dynamic> item;
  final Function(int) onUpdateQuantity;
  final VoidCallback onRemove;
  final VoidCallback? onMarkupTap;

  const _CartItem({
    required this.item,
    required this.onUpdateQuantity,
    required this.onRemove,
    this.onMarkupTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = useThemeMode(context, light: false, dark: true);
    final themeColor = getThemeColor(context);
    final loc = AppLocalizations.of(context);

    final name = item['name'] ?? loc.posUnknownProduct;
    final price = double.tryParse(item['price']?.toString() ?? '0') ?? 0.0;
    final markup = double.tryParse(item['markup']?.toString() ?? '0') ?? 0.0;
    final quantity = item['quantity'] ?? 1;
    final subtotal = (price + markup) * quantity;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.greyscaleColor[700] : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark
              ? AppColors.greyscaleColor[600]!
              : AppColors.greyscaleColor[100]!,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : AppColors.textPrimary,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  loc.posPriceEachWithMarkup(
                    '\$${price.toStringAsFixed(2)}',
                    markup > 0 ? ' ${loc.posPlusMarkupAmount('\$${markup.toStringAsFixed(2)}')}' : '',
                  ),
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.greyscaleColor[400],
                  ),
                ),
                if (onMarkupTap != null && item['isDigitalItem'] != true) ...[
                  const SizedBox(height: 6),
                  GestureDetector(
                    onTap: onMarkupTap,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: markup > 0
                            ? const Color(0xFF2D71F8).withOpacity(0.15)
                            : (isDark ? AppColors.greyscaleColor[600] : AppColors.greyscaleColor[100]),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: markup > 0
                              ? const Color(0xFF2D71F8).withOpacity(0.5)
                              : (isDark ? AppColors.greyscaleColor[500]! : AppColors.greyscaleColor[300]!),
                        ),
                      ),
                      child: Text(
                        markup > 0
                            ? loc.posMarkupAmount('\$${markup.toStringAsFixed(2)}')
                            : loc.posAddMarkup,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: markup > 0
                              ? const Color(0xFF2D71F8)
                              : (isDark ? AppColors.greyscaleColor[400] : AppColors.greyscaleColor[500]),
                        ),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                // Quantity Controls
                Row(
                  children: [
                    _QuantityButton(
                      icon: Icons.remove,
                      onTap: () => onUpdateQuantity(quantity - 1),
                    ),
                    Container(
                      width: 40,
                      alignment: Alignment.center,
                      child: Text(
                        '$quantity',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.white : AppColors.textPrimary,
                        ),
                      ),
                    ),
                    _QuantityButton(
                      icon: Icons.add,
                      onTap: () => onUpdateQuantity(quantity + 1),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Subtotal & Remove
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              IconButton(
                onPressed: onRemove,
                icon: Icon(
                  Icons.close,
                  size: 18,
                  color: AppColors.greyscaleColor[400],
                ),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
              const SizedBox(height: 16),
              Text(
                '\$${subtotal.toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: themeColor?.shade600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuantityButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _QuantityButton({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = useThemeMode(context, light: false, dark: true);
    final themeColor = getThemeColor(context);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: themeColor?.shade500.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          size: 16,
          color: themeColor?.shade600,
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isDark;
  final bool isTotal;
  final Color? valueColor;

  const _SummaryRow({
    required this.label,
    required this.value,
    required this.isDark,
    this.isTotal = false,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isTotal ? 16 : 14,
            fontWeight: isTotal ? FontWeight.w700 : FontWeight.w500,
            color: isDark
                ? (isTotal ? Colors.white : AppColors.greyscaleColor[300])
                : (isTotal ? AppColors.textPrimary : AppColors.greyscaleColor[500]),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isTotal ? 20 : 14,
            fontWeight: isTotal ? FontWeight.w700 : FontWeight.w600,
            color: valueColor ??
                (isDark
                    ? (isTotal ? Colors.white : AppColors.greyscaleColor[200])
                    : (isTotal ? AppColors.textPrimary : AppColors.greyscaleColor[700])),
          ),
        ),
      ],
    );
  }
}
