/*
  Author Name: Harsh Master
  File Name: category_tabs
*/

import 'package:flutter/material.dart';
import 'package:salepro/constants/colors.dart';
import 'package:salepro/constants/spacing.dart';
import 'package:salepro/utils/get_theme_color.dart';
import 'package:salepro/utils/is_dark.dart';

class CategoryTabs extends StatelessWidget {
  final TabController tabController;
  final List<Map<String, dynamic>> categories;
  final Map<String, dynamic>? selectedCategory;
  final Function(Map<String, dynamic>?) onCategorySelected;
  final String activeTab;
  final String digitalSubTab;
  final Function(String) onDigitalSubTabChanged;

  const CategoryTabs({
    super.key,
    required this.tabController,
    required this.categories,
    required this.selectedCategory,
    required this.onCategorySelected,
    required this.activeTab,
    required this.digitalSubTab,
    required this.onDigitalSubTabChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = useThemeMode(context, light: false, dark: true);
    final themeColor = getThemeColor(context);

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
            tabs: const [
              Tab(text: 'Featured'),
              Tab(text: 'Categories'),
              Tab(text: 'Digital Items'),
            ],
          ),
        ),

        // Category Chips (shown when Categories tab is active)
        if (activeTab == 'categories' && categories.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(top: 12),
            height: 40,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.kDefaultPadding,
              ),
              itemCount: categories.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  // "All" chip
                  final isSelected = selectedCategory == null;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _CategoryChip(
                      label: 'All',
                      isSelected: isSelected,
                      onTap: () => onCategorySelected(null),
                    ),
                  );
                }

                final category = categories[index - 1];
                final isSelected = selectedCategory?['id'] == category['id'];

                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: _CategoryChip(
                    label: category['name'] ?? 'Category',
                    isSelected: isSelected,
                    onTap: () => onCategorySelected(category),
                  ),
                );
              },
            ),
          ),

        // Digital Items Sub-tabs (shown when Digital Items tab is active)
        if (activeTab == 'digital')
          Container(
            margin: const EdgeInsets.only(top: 12),
            height: 40,
            child: Row(
              children: [
                const SizedBox(width: AppSpacing.kDefaultPadding),
                Expanded(
                  child: _CategoryChip(
                    label: 'Mobile Topups',
                    isSelected: digitalSubTab == 'topups',
                    onTap: () => onDigitalSubTabChanged('topups'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _CategoryChip(
                    label: 'Gift Cards',
                    isSelected: digitalSubTab == 'gift-cards',
                    onTap: () => onDigitalSubTabChanged('gift-cards'),
                  ),
                ),
                const SizedBox(width: AppSpacing.kDefaultPadding),
              ],
            ),
          ),

        const SizedBox(height: 8),
      ],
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
    );
  }
}
