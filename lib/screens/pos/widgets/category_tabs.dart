/*
  Author Name: Harsh Master
  File Name: category_tabs
*/

import 'package:flutter/material.dart';
import 'package:tillmate/constants/colors.dart';
import 'package:tillmate/constants/spacing.dart';
import 'package:tillmate/utils/get_theme_color.dart';
import 'package:tillmate/utils/is_dark.dart';
import 'package:tillmate/l10n/app_localizations.dart';

class CategoryTabs extends StatelessWidget {
  final TabController tabController;
  final List<Map<String, dynamic>> categories;
  final Map<String, dynamic>? selectedCategory;
  final Function(Map<String, dynamic>?) onCategorySelected;
  final String activeTab;
  final String digitalSubTab;
  final Function(String) onDigitalSubTabChanged;
  final bool isViewingCategoryProducts;
  final VoidCallback? onBackToCategories;
  final TextEditingController? digitalItemsSearchController;
  final Function(String)? onDigitalItemsSearchChanged;

  const CategoryTabs({
    super.key,
    required this.tabController,
    required this.categories,
    required this.selectedCategory,
    required this.onCategorySelected,
    required this.activeTab,
    required this.digitalSubTab,
    required this.onDigitalSubTabChanged,
    this.isViewingCategoryProducts = false,
    this.onBackToCategories,
    this.digitalItemsSearchController,
    this.onDigitalItemsSearchChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = useThemeMode(context, light: false, dark: true);
    final loc = AppLocalizations.of(context)!;

    return Column(
      children: [
        // Main Tabs (Featured, Categories, Digital Items)
        Container(
          margin: const EdgeInsets.symmetric(
            horizontal: AppSpacing.kDefaultPadding,
          ),
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.greyscaleColor[700]
                : AppColors.greyscaleColor[50],
            borderRadius: BorderRadius.circular(10),
          ),
          padding: const EdgeInsets.all(4),
          child: TabBar(
            controller: tabController,
            indicator: BoxDecoration(
              color: isDark ? AppColors.greyscaleColor[600] : Colors.white,
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            indicatorSize: TabBarIndicatorSize.tab,
            dividerColor: Colors.transparent,
            labelColor: isDark ? Colors.white : AppColors.textPrimary,
            unselectedLabelColor: isDark
                ? AppColors.greyscaleColor[300]
                : AppColors.greyscaleColor[400],
            labelStyle: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
            unselectedLabelStyle: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
            tabs: [
              Tab(text: loc.featured),
              Tab(text: loc.categories),
              Tab(text: loc.posDigitalItems),
            ],
          ),
        ),

        // Breadcrumb Navigation (shown when viewing products from a category)
        if (activeTab == 'categories' && isViewingCategoryProducts && selectedCategory != null)
          _CategoryBreadcrumb(
            categoryName: selectedCategory!['name'] ?? loc.category,
            onBackToCategories: onBackToCategories,
          ),

        // Digital Items Sub-tabs (shown when Digital Items tab is active)
        if (activeTab == 'digital') ...[
          Container(
            margin: const EdgeInsets.only(
              top: 12,
              left: AppSpacing.kDefaultPadding,
              right: AppSpacing.kDefaultPadding,
            ),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: isDark
                      ? AppColors.greyscaleColor[700]!
                      : AppColors.greyscaleColor[200]!,
                  width: 1,
                ),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Expanded(
                  child: _UnderlineTab(
                    label: loc.posMobileTopups,
                    isSelected: digitalSubTab == 'topups',
                    onTap: () => onDigitalSubTabChanged('topups'),
                  ),
                ),
                // Gift Cards tab hidden
                // Expanded(
                //   child: _UnderlineTab(
                //     label: 'Gift Cards',
                //     isSelected: digitalSubTab == 'gift-cards',
                //     onTap: () => onDigitalSubTabChanged('gift-cards'),
                //   ),
                // ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // Search bar for digital items
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.kDefaultPadding),
            child: Container(
              height: 44,
              decoration: BoxDecoration(
                color: isDark ? AppColors.greyscaleColor[700] : Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isDark
                      ? AppColors.greyscaleColor[600]!
                      : AppColors.greyscaleColor[200]!,
                ),
              ),
              child: TextField(
                controller: digitalItemsSearchController,
                onChanged: onDigitalItemsSearchChanged,
                decoration: InputDecoration(
                  hintText: loc.posSearchMobileTopupsHint,
                  hintStyle: TextStyle(
                    color: AppColors.greyscaleColor[400],
                    fontSize: 14,
                  ),
                  prefixIcon: Icon(
                    Icons.search,
                    color: AppColors.greyscaleColor[400],
                    size: 20,
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
                style: TextStyle(
                  color: isDark ? Colors.white : AppColors.textPrimary,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ],

        const SizedBox(height: 8),
      ],
    );
  }
}

/// Breadcrumb widget for navigating back to categories
class _CategoryBreadcrumb extends StatelessWidget {
  final String categoryName;
  final VoidCallback? onBackToCategories;

  const _CategoryBreadcrumb({
    required this.categoryName,
    this.onBackToCategories,
  });

  @override
  Widget build(BuildContext context) {
    final themeColor = getThemeColor(context);
    final loc = AppLocalizations.of(context)!;

    return Container(
      margin: const EdgeInsets.only(
        top: 12,
        left: AppSpacing.kDefaultPadding,
        right: AppSpacing.kDefaultPadding,
      ),
      child: Row(
        children: [
          // Back to Categories button
          GestureDetector(
            onTap: onBackToCategories,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.arrow_back_ios,
                  size: 14,
                  color: themeColor?.shade500,
                ),
                const SizedBox(width: 4),
                Text(
                  loc.categories.toUpperCase(),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: themeColor?.shade500,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),

          // Chevron separator
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Icon(
              Icons.chevron_right,
              size: 16,
              color: AppColors.greyscaleColor[400],
            ),
          ),

          // Current category badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: themeColor?.shade500.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              categoryName,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: themeColor?.shade600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _CategoryChip({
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
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? themeColor?.shade500
              : isDark
                  ? AppColors.greyscaleColor[700]
                  : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? themeColor?.shade500 ?? Colors.blue
                : isDark
                    ? AppColors.greyscaleColor[600]!
                    : AppColors.greyscaleColor[200]!,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              color: isSelected
                  ? Colors.white
                  : isDark
                      ? AppColors.greyscaleColor[200]
                      : AppColors.greyscaleColor[600],
            ),
          ),
        ),
      ),
    );
  }
}

class _UnderlineTab extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _UnderlineTab({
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
      child: Container(
        padding: const EdgeInsets.only(bottom: 12),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isSelected
                  ? themeColor?.shade500 ?? Colors.blue
                  : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            color: isSelected
                ? (isDark ? Colors.white : AppColors.textPrimary)
                : AppColors.greyscaleColor[500],
          ),
        ),
      ),
    );
  }
}
