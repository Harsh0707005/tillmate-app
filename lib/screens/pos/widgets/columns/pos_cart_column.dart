/*
  Author Name: Harsh Master
  File Name: pos_cart_column
  Description: Middle column widget for POS screen showing cart items and summary
*/

import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:tillmate/constants/colors.dart';
import 'package:tillmate/l10n/app_localizations.dart';
import 'package:tillmate/screens/pos/utils/pos_layout_config.dart';
import 'package:tillmate/utils/is_dark.dart';

/// Bluish color matching the Complete Sale button for loading indicator
const _kCompleteSaleBlue = Color(0xFF2D71F8);

class POSCartColumn extends StatefulWidget {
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
  final Function(int index)? onMarkupTap;
  final VoidCallback onClearCart;
  final VoidCallback? onCustomerTap;

  // Quick Action Callbacks
  final VoidCallback? onRecentTransactions;
  final VoidCallback? onPrintLastReceipt;
  final VoidCallback? onRegisterDetails;
  final VoidCallback? onTodaySales;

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
    this.onMarkupTap,
    required this.onClearCart,
    this.onCustomerTap,
    this.onRecentTransactions,
    this.onPrintLastReceipt,
    this.onRegisterDetails,
    this.onTodaySales,
  }) : super(key: key);

  @override
  State<POSCartColumn> createState() => _POSCartColumnState();
}

class _POSCartColumnState extends State<POSCartColumn> {
  bool _actionCardsExpanded = false;
  bool _hasAutoCollapsed = false;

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
                if (widget.cart.isEmpty)
                  _buildEmptyCart(context, isDark)
                else
                  _buildCartList(context, isDark),
                if (widget.isSearchingByBarcode)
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
                              AppLocalizations.of(context).posFindingProduct,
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

          // Cart Summary + Quick Action Cards
          _buildCartSummary(context, isDark),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, bool isDark) {
    final loc = AppLocalizations.of(context);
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
                loc.posOrderNumber(widget.orderNumber),
                style: TextStyle(
                  fontFamily: 'Geist',
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  color: isDark ? Colors.white : AppColors.greyscaleColor[900],
                  letterSpacing: -0.36,
                ),
              ),
              if (widget.cart.isNotEmpty)
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: widget.onClearCart,
                    borderRadius: BorderRadius.circular(6),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                      child: Text(
                        loc.clear,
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

  Widget _buildEmptyCart(BuildContext context, bool isDark) {
    final loc = AppLocalizations.of(context);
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
            loc.posCartIsEmpty,
            style: TextStyle(
              fontFamily: 'Geist',
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: AppColors.greyscaleColor[400],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            loc.posAddProductsToGetStarted,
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

  Widget _buildCartList(BuildContext context, bool isDark) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: widget.cart.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final item = widget.cart[index];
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
    final loc = AppLocalizations.of(context);
    final name = item['name'] ?? loc.posUnknownProduct;
    final price = double.tryParse(item['price']?.toString() ?? '0') ?? 0.0;
    final markup = double.tryParse(item['markup']?.toString() ?? '0') ?? 0.0;
    final quantity = item['quantity'] ?? 1;
    final imageUrl = item['image']?.toString();
    final isDigitalItem = item['isDigitalItem'] == true;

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
                  '\$${price.toStringAsFixed(2)}${markup > 0 ? ' ${loc.posPlusMarkupAmount('\$${markup.toStringAsFixed(2)}')}' : ''}',
                  style: TextStyle(
                    fontFamily: 'Geist',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF2D71F8),
                    letterSpacing: -0.14,
                  ),
                ),
                if (!isDigitalItem && widget.onMarkupTap != null) ...[
                  const SizedBox(height: 6),
                  GestureDetector(
                    onTap: () => widget.onMarkupTap!(index),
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
                          fontFamily: 'Geist',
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
                    widget.onUpdateQuantity(index, quantity - 1);
                  } else {
                    widget.onRemoveItem(index);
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
                onTap: () => widget.onUpdateQuantity(index, quantity + 1),
                isDark: isDark,
              ),
            ],
          ),

          const SizedBox(width: 8),

          // Delete Button
          GestureDetector(
            onTap: () => widget.onRemoveItem(index),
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

  Widget _buildCartSummary(BuildContext context, bool isDark) {
    final loc = AppLocalizations.of(context);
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
          _buildSummaryRow(loc.subtotal, widget.subtotal, isDark, isRegular: true),
          const SizedBox(height: 12),
          _buildSummaryRow(loc.discount, widget.discount, isDark, isRegular: true),
          const SizedBox(height: 12),
          _buildSummaryRow(loc.tax, widget.tax, isDark, isRegular: true),
          const SizedBox(height: 16),
          Container(
            height: 1,
            color: isDark
                ? AppColors.greyscaleColor[700]
                : AppColors.greyscaleColor[200],
          ),
          const SizedBox(height: 16),
          _buildSummaryRow(loc.grandTotal, widget.grandTotal, isDark, isTotal: true),

          // Quick Action Cards
          const SizedBox(height: 16),
          _buildQuickActionCards(context, isDark),
        ],
      ),
    );
  }

  Widget _buildQuickActionCards(BuildContext context, bool isDark) {
    final screenHeight = MediaQuery.of(context).size.height;
    final isSmallScreen = screenHeight < 750;

    // Auto-collapse on first build for small screens only
    if (isSmallScreen && !_hasAutoCollapsed) {
      _hasAutoCollapsed = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _actionCardsExpanded = false);
      });
    }

    return Column(
      children: [
        // Toggle button (only on small screens)
        if (isSmallScreen)
          GestureDetector(
            onTap: () => setState(() => _actionCardsExpanded = !_actionCardsExpanded),
            child: Container(
              width: 30,
              height: 30,
              margin: const EdgeInsets.only(bottom: 8),
              decoration: const BoxDecoration(
                color: Color(0xFF2D71F8),
                shape: BoxShape.circle,
              ),
              child: AnimatedRotation(
                turns: _actionCardsExpanded ? 0.5 : 0,
                duration: const Duration(milliseconds: 300),
                child: const Icon(
                  Icons.keyboard_arrow_up,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
          ),

        // Action cards grid
        AnimatedCrossFade(
          firstChild: _buildActionCardsGrid(context, isDark),
          secondChild: const SizedBox.shrink(),
          crossFadeState: (!isSmallScreen || _actionCardsExpanded)
              ? CrossFadeState.showFirst
              : CrossFadeState.showSecond,
          duration: const Duration(milliseconds: 200),
        ),
      ],
    );
  }

  Widget _buildActionCardsGrid(BuildContext context, bool isDark) {
    final loc = AppLocalizations.of(context);
    final actions = [
      (Icons.receipt_long, loc.posTransactions, widget.onRecentTransactions),
      (Icons.print, loc.posLastReceipt, widget.onPrintLastReceipt),
      (Icons.point_of_sale, loc.posRegister, widget.onRegisterDetails),
      (Icons.trending_up, loc.todaySale, widget.onTodaySales),
    ];

    return Row(
      children: actions.asMap().entries.map((entry) {
        final i = entry.key;
        final action = entry.value;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(left: i > 0 ? 8 : 0),
            child: _buildActionCard(action.$1, action.$2, action.$3, isDark),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildActionCard(IconData icon, String title, VoidCallback? onTap, bool isDark) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          color: isDark
              ? const Color(0xFF1E3A5F)
              : const Color(0xFFDBE8FE),
          border: Border.all(
            color: isDark
                ? const Color(0xFF2D71F8).withOpacity(0.4)
                : const Color(0xFF92C0FE),
          ),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 18,
              color: const Color(0xFF2D71F8),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(
                fontFamily: 'Geist',
                fontSize: 10,
                fontWeight: FontWeight.w500,
                color: isDark
                    ? const Color(0xFF93B4F8)
                    : const Color(0xFF2D71F8),
                letterSpacing: -0.1,
                height: 1.2,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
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
