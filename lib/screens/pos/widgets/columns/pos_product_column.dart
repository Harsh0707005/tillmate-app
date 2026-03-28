/*
  Author Name: Harsh Master
  File Name: pos_product_column
  Description: Left column widget for POS screen showing products, categories, and search
*/

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:tillmate/constants/colors.dart';
import 'package:tillmate/screens/pos/utils/pos_layout_config.dart';
import 'package:tillmate/screens/pos/widgets/category_tabs.dart';
import 'package:tillmate/screens/pos/widgets/product_grid.dart';
import 'package:tillmate/screens/pos/widgets/pos_inline_search.dart';
import 'package:tillmate/l10n/app_localizations.dart';
import 'package:tillmate/utils/get_theme_color.dart';
import 'package:tillmate/utils/is_dark.dart';

class POSProductColumn extends StatelessWidget {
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
  /// Look up product by code on submit (barcode scanner when keyboard is open)
  final Function(String)? onCodeSubmitted;

  // Category Grid Props
  final bool isViewingCategoryProducts;
  final bool isLoadingCategoryProducts;
  final Function(Map<String, dynamic>) onCategoryCardTap;
  final VoidCallback? onBackToCategories;

  // Digital Items Search
  final TextEditingController? digitalItemsSearchController;
  final Function(String)? onDigitalItemsSearchChanged;

  const POSProductColumn({
    Key? key,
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
    this.isViewingCategoryProducts = false,
    this.isLoadingCategoryProducts = false,
    required this.onCategoryCardTap,
    this.onBackToCategories,
    this.digitalItemsSearchController,
    this.onDigitalItemsSearchChanged,
  }) : super(key: key);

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
          _buildHeader(context, isDark),

          // Search Bar
          _buildSearchBar(context, isDark, themeColor),

          // Category Tabs
          Container(
            color: isDark ? AppColors.greyscaleColor[800] : Colors.white,
            child: CategoryTabs(
              tabController: tabController,
              categories: categories,
              selectedCategory: selectedCategory,
              onCategorySelected: onCategorySelected,
              activeTab: activeTab,
              digitalSubTab: digitalSubTab,
              onDigitalSubTabChanged: onDigitalSubTabChanged,
              isViewingCategoryProducts: isViewingCategoryProducts,
              onBackToCategories: onBackToCategories,
              digitalItemsSearchController: digitalItemsSearchController,
              onDigitalItemsSearchChanged: onDigitalItemsSearchChanged,
            ),
          ),

          // Grid Content
          Expanded(
            child: _buildGridContent(),
          ),
        ],
      ),
    );
  }

  /// Build the appropriate grid content based on active tab and state
  Widget _buildGridContent() {
    // Digital Items tab
    if (activeTab == 'digital') {
      return digitalItemsGrid ?? const SizedBox.shrink();
    }

    // Categories tab - show category cards or products
    if (activeTab == 'categories') {
      if (isViewingCategoryProducts) {
        // Show loading indicator while loading category products
        if (isLoadingCategoryProducts) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }
        // Show products from selected category
        return ProductGrid(
          products: products,
          scrollController: scrollController,
          isLoadingMore: isLoadingMore,
          onProductTap: onProductTap,
          serverUrl: serverUrl,
        );
      } else {
        // Show category cards grid
        return CategoryGrid(
          categories: categories,
          onCategoryTap: onCategoryCardTap,
        );
      }
    }

    // Featured tab - show products
    return ProductGrid(
      products: products,
      scrollController: scrollController,
      isLoadingMore: isLoadingMore,
      onProductTap: onProductTap,
      serverUrl: serverUrl,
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
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            loc.posItemList,
            style: TextStyle(
              fontFamily: 'Geist',
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: isDark ? Colors.white : AppColors.greyscaleColor[900],
              letterSpacing: -0.36,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context, bool isDark, dynamic themeColor) {
    final loc = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          // Scan Button
          GestureDetector(
            onTap: onScan,
            child: Container(
              height: 42,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: isDark ? AppColors.greyscaleColor[700] : Colors.white,
                border: Border.all(
                  color: isDark
                      ? AppColors.greyscaleColor[600]!
                      : AppColors.greyscaleColor[200]!,
                ),
                borderRadius: BorderRadius.circular(POSLayoutConfig.inputBorderRadius),
                boxShadow: [
                  BoxShadow(
                    color: Colors.white.withOpacity(0.3),
                    offset: const Offset(0, 1.5),
                    blurRadius: 0.5,
                    spreadRadius: 0,
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    FontAwesomeIcons.barcode,
                    size: 14,
                    color: isDark ? Colors.white : AppColors.greyscaleColor[900],
                  ),
                  const SizedBox(width: 8),
                  Text(
                    loc.posScan,
                    style: TextStyle(
                      fontFamily: 'Public Sans',
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: isDark ? Colors.white : AppColors.greyscaleColor[900],
                      letterSpacing: -0.14,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(width: 8),

          // Inline Search Input with autocomplete dropdown
          Expanded(
            child: POSInlineSearch(
              serverUrl: serverUrl,
              token: token,
              setupToken: setupToken,
              onProductSelected: onProductTap,
              onCodeSubmitted: onCodeSubmitted,
              isDark: isDark,
              height: 42,
            ),
          ),
        ],
      ),
    );
  }
}
