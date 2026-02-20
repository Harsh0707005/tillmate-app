/*
  Author Name: Harsh Master
  File Name: pos_desktop_layout
  Description: Desktop 3-column layout for POS screen (≥ 900px width)
*/

import 'package:flutter/material.dart';
import 'package:tillmate/constants/colors.dart';
import 'package:tillmate/screens/pos/utils/pos_layout_config.dart';
import 'package:tillmate/screens/pos/widgets/columns/pos_cart_column.dart';
import 'package:tillmate/screens/pos/widgets/columns/pos_payment_column.dart';
import 'package:tillmate/screens/pos/widgets/columns/pos_product_column.dart';
import 'package:tillmate/utils/is_dark.dart';

class POSDesktopLayout extends StatelessWidget {
  // Product Column Props
  final TabController tabController;
  final List<Map<String, dynamic>> categories;
  final Map<String, dynamic>? selectedCategory;
  final Function(Map<String, dynamic>?) onCategorySelected;
  final String activeTab;
  final String digitalSubTab;
  final Function(String) onDigitalSubTabChanged;
  final List<Map<String, dynamic>> products;
  final ScrollController scrollController;
  final bool isLoadingMore;
  final Function(Map<String, dynamic>) onProductTap;
  final String? serverUrl;
  final String? token;
  final String? setupToken;
  final Widget? digitalItemsGrid;
  final VoidCallback? onScan;
  final Function(String)? onCodeSubmitted;

  // Category Grid Props
  final bool isViewingCategoryProducts;
  final bool isLoadingCategoryProducts;
  final Function(Map<String, dynamic>) onCategoryCardTap;
  final VoidCallback? onBackToCategories;

  // Digital Items Search
  final TextEditingController? digitalItemsSearchController;
  final Function(String)? onDigitalItemsSearchChanged;

  // Cart Column Props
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

  // Payment Column Props
  final List<String> paymentOptions;
  final VoidCallback? onCheckout;
  final VoidCallback? onHold;
  final VoidCallback? onCancel;
  final VoidCallback? onCustomerTap;
  final Function(Map<String, dynamic>?)? onCustomerSelected;
  final Function(String)? onPaymentMethodChanged;
  final Function(String)? onReferenceChanged;
  final String? initialReference;

  // Quick Action Callbacks
  final VoidCallback? onRecentTransactions;
  final VoidCallback? onPrintLastReceipt;
  final VoidCallback? onRegisterDetails;
  final VoidCallback? onTodaySales;

  const POSDesktopLayout({
    Key? key,
    // Product Column
    required this.tabController,
    required this.categories,
    required this.selectedCategory,
    required this.onCategorySelected,
    required this.activeTab,
    required this.digitalSubTab,
    required this.onDigitalSubTabChanged,
    required this.products,
    required this.scrollController,
    required this.isLoadingMore,
    required this.onProductTap,
    this.serverUrl,
    this.token,
    this.setupToken,
    this.digitalItemsGrid,
    this.onScan,
    this.onCodeSubmitted,
    // Category Grid Props
    this.isViewingCategoryProducts = false,
    this.isLoadingCategoryProducts = false,
    required this.onCategoryCardTap,
    this.onBackToCategories,
    // Digital Items Search
    this.digitalItemsSearchController,
    this.onDigitalItemsSearchChanged,
    // Cart Column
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
    // Payment Column
    this.paymentOptions = const ['cash', 'card', 'credit_sale', 'wallet'],
    this.onCheckout,
    this.onHold,
    this.onCancel,
    this.onCustomerTap,
    this.onCustomerSelected,
    this.onPaymentMethodChanged,
    this.onReferenceChanged,
    this.initialReference,
    // Quick Actions
    this.onRecentTransactions,
    this.onPrintLastReceipt,
    this.onRegisterDetails,
    this.onTodaySales,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isDark = useThemeMode(context, light: false, dark: true);
    final columnSpacing = POSLayoutConfig.getColumnSpacing(context);

    return Container(
      color: isDark ? AppColors.greyscaleColor[900] : AppColors.greyscaleColor[50],
      padding: EdgeInsets.fromLTRB(
        context.posContainerPadding,
        20,
        context.posContainerPadding,
        20,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left Column - Products (flex: 2)
          Expanded(
            flex: POSLayoutConfig.productColumnFlex,
            child: POSProductColumn(
              tabController: tabController,
              categories: categories,
              selectedCategory: selectedCategory,
              onCategorySelected: onCategorySelected,
              activeTab: activeTab,
              digitalSubTab: digitalSubTab,
              onDigitalSubTabChanged: onDigitalSubTabChanged,
              products: products,
              scrollController: scrollController,
              isLoadingMore: isLoadingMore,
              onProductTap: onProductTap,
              serverUrl: serverUrl,
              token: token,
              setupToken: setupToken,
              digitalItemsGrid: digitalItemsGrid,
              onScan: onScan,
              onCodeSubmitted: onCodeSubmitted,
              isViewingCategoryProducts: isViewingCategoryProducts,
              isLoadingCategoryProducts: isLoadingCategoryProducts,
              onCategoryCardTap: onCategoryCardTap,
              onBackToCategories: onBackToCategories,
              digitalItemsSearchController: digitalItemsSearchController,
              onDigitalItemsSearchChanged: onDigitalItemsSearchChanged,
            ),
          ),

          SizedBox(width: columnSpacing),

          // Middle Column - Cart (flex: 2)
          Expanded(
            flex: POSLayoutConfig.cartColumnFlex,
            child: POSCartColumn(
              orderNumber: orderNumber,
              selectedCustomer: selectedCustomer,
              cart: cart,
              isSearchingByBarcode: isSearchingByBarcode,
              subtotal: subtotal,
              discount: discount,
              tax: tax,
              grandTotal: grandTotal,
              onUpdateQuantity: onUpdateQuantity,
              onRemoveItem: onRemoveItem,
              onMarkupTap: onMarkupTap,
              onClearCart: onClearCart,
              onCustomerTap: onCustomerTap,
              onRecentTransactions: onRecentTransactions,
              onPrintLastReceipt: onPrintLastReceipt,
              onRegisterDetails: onRegisterDetails,
              onTodaySales: onTodaySales,
            ),
          ),

          SizedBox(width: columnSpacing),

          // Right Column - Payment (flex: 1)
          Expanded(
            flex: POSLayoutConfig.paymentColumnFlex,
            child: POSPaymentColumn(
              grandTotal: grandTotal,
              selectedCustomer: selectedCustomer,
              initialReference: initialReference,
              paymentOptions: paymentOptions,
              serverUrl: serverUrl,
              token: token,
              setupToken: setupToken,
              onCheckout: onCheckout,
              onHold: onHold,
              onCancel: onCancel,
              onCustomerSelected: onCustomerSelected,
              onPaymentMethodChanged: onPaymentMethodChanged,
              onReferenceChanged: onReferenceChanged,
            ),
          ),
        ],
      ),
    );
  }
}
