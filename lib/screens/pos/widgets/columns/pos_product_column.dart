/*
  Author Name: Harsh Master
  File Name: pos_product_column
  Description: Left column widget for POS screen showing products, categories, and search
*/

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:salepro/constants/colors.dart';
import 'package:salepro/constants/spacing.dart';
import 'package:salepro/screens/pos/utils/pos_layout_config.dart';
import 'package:salepro/screens/pos/widgets/category_tabs.dart';
import 'package:salepro/screens/pos/widgets/product_grid.dart';
import 'package:salepro/screens/pos/widgets/product_search_delegate.dart';
import 'package:salepro/utils/get_theme_color.dart';
import 'package:salepro/utils/is_dark.dart';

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
          _buildHeader(isDark),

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
            ),
          ),

          // Breadcrumb (if category selected)
          if (selectedCategory != null && activeTab == 'categories')
            _buildBreadcrumb(isDark),

          // Products/Digital Items Grid
          Expanded(
            child: activeTab == 'digital'
                ? (digitalItemsGrid ?? const SizedBox.shrink())
                : ProductGrid(
                    products: products,
                    scrollController: scrollController,
                    isLoadingMore: isLoadingMore,
                    onProductTap: onProductTap,
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(bool isDark) {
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
            'Item List',
            style: TextStyle(
              fontFamily: 'Geist',
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: isDark ? Colors.white : AppColors.greyscaleColor[900],
              letterSpacing: -0.36,
            ),
          ),
          // Optional: Add "Manage" link if needed
          // Text(
          //   'Manage',
          //   style: TextStyle(
          //     fontFamily: 'Geist',
          //     fontSize: 12,
          //     color: AppColors.primaryColor,
          //     letterSpacing: -0.12,
          //   ),
          // ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context, bool isDark, dynamic themeColor) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          // Scan Button
          Container(
            height: 32,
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
                  'Scan',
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

          const SizedBox(width: 8),

          // Search Input
          Expanded(
            child: GestureDetector(
              onTap: () async {
                if (serverUrl != null && token != null && setupToken != null) {
                  await showSearch(
                    context: context,
                    delegate: ProductSearchDelegate(
                      serverUrl: serverUrl!,
                      token: token,
                      setupToken: setupToken,
                      onProductSelected: onProductTap,
                    ),
                  );
                }
              },
              child: Container(
                height: 32,
                padding: const EdgeInsets.symmetric(horizontal: 8),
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
                      color: const Color(0x16191924).withOpacity(0.03),
                      offset: const Offset(0, 1),
                      blurRadius: 1.5,
                      spreadRadius: 0.1,
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.search,
                      size: 16,
                      color: AppColors.greyscaleColor[400],
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Search products...',
                        style: TextStyle(
                          fontFamily: 'Geist',
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          color: AppColors.greyscaleColor[400],
                          letterSpacing: -0.14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBreadcrumb(bool isDark) {
    return Container(
      height: 32,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.greyscaleColor[50],
        border: Border(
          bottom: BorderSide(
            color: AppColors.greyscaleColor[200]!,
          ),
        ),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => onCategorySelected(null),
            child: Text(
              'All Products',
              style: TextStyle(
                fontFamily: 'Geist',
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColors.greyscaleColor[400],
                letterSpacing: -0.12,
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Icon(
            Icons.chevron_right,
            size: 16,
            color: AppColors.greyscaleColor[400],
          ),
          const SizedBox(width: 8),
          Container(
            height: 20,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: AppColors.greyscaleColor[200]!),
              borderRadius: BorderRadius.circular(4),
              boxShadow: [
                BoxShadow(
                  color: const Color(0x2C36350F).withOpacity(0.03),
                  offset: const Offset(0, 1),
                  blurRadius: 1.5,
                ),
              ],
            ),
            child: Text(
              selectedCategory?['name'] ?? '',
              style: TextStyle(
                fontFamily: 'Geist',
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColors.greyscaleColor[900],
                letterSpacing: -0.12,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
