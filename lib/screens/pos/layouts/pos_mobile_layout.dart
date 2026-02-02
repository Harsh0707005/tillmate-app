/*
  Author Name: Harsh Master
  File Name: pos_mobile_layout
  Description: Mobile vertical layout for POS screen (< 600px width)
*/

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:salepro/constants/colors.dart';
import 'package:salepro/constants/spacing.dart';
import 'package:salepro/screens/pos/widgets/category_tabs.dart';
import 'package:salepro/screens/pos/widgets/product_grid.dart';
import 'package:salepro/screens/pos/widgets/product_search_delegate.dart';
import 'package:salepro/utils/get_theme_color.dart';
import 'package:salepro/utils/is_dark.dart';

class POSMobileLayout extends StatelessWidget {
  // Product Section Props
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

  // Cart Section Props
  final int cartItemCount;
  final double grandTotal;
  final VoidCallback onCartTap;
  final VoidCallback? onHoldTap;
  final VoidCallback? onCancelTap;
  final VoidCallback? onCheckoutTap;

  const POSMobileLayout({
    Key? key,
    // Product Section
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
    // Cart Section
    required this.cartItemCount,
    required this.grandTotal,
    required this.onCartTap,
    this.onHoldTap,
    this.onCancelTap,
    this.onCheckoutTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isDark = useThemeMode(context, light: false, dark: true);
    final themeColor = getThemeColor(context);

    return Column(
      children: [
        // Search Bar
        Container(
          padding: const EdgeInsets.all(AppSpacing.kDefaultPadding),
          color: isDark ? AppColors.greyscaleColor[800] : Colors.white,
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
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.greyscaleColor[700]
                    : AppColors.greyscaleColor[50],
                border: Border.all(
                  color: isDark
                      ? AppColors.greyscaleColor[600]!
                      : AppColors.greyscaleColor[200]!,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.search,
                    color: AppColors.greyscaleColor[400],
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Search products...',
                    style: TextStyle(
                      color: AppColors.greyscaleColor[400],
                      fontSize: 16,
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    FontAwesomeIcons.barcode,
                    color: themeColor?.shade500,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
        ),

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
    );
  }
}
