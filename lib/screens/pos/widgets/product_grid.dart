/*
  Author Name: Harsh Master
  File Name: product_grid
*/

import 'package:flutter/material.dart';
import 'package:tillmate/constants/colors.dart';
import 'package:tillmate/constants/spacing.dart';
import 'package:tillmate/utils/get_theme_color.dart';
import 'package:tillmate/utils/is_dark.dart';
import 'package:tillmate/utils/html_utils.dart';
import 'package:tillmate/screens/pos/utils/pos_layout_config.dart';
import 'package:cached_network_image/cached_network_image.dart';

class ProductGrid extends StatelessWidget {
  final List<Map<String, dynamic>> products;
  final ScrollController scrollController;
  final bool isLoadingMore;
  final Function(Map<String, dynamic>) onProductTap;
  final String? serverUrl;

  const ProductGrid({
    super.key,
    required this.products,
    required this.scrollController,
    required this.isLoadingMore,
    required this.onProductTap,
    this.serverUrl,
  });

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.inventory_2_outlined,
              size: 64,
              color: AppColors.greyscaleColor[300],
            ),
            const SizedBox(height: AppSpacing.kDefaultPadding),
            Text(
              'No products found',
              style: TextStyle(
                fontSize: 16,
                color: AppColors.greyscaleColor[400],
              ),
            ),
          ],
        ),
      );
    }

    final crossAxisCount = POSLayoutConfig.getProductGridColumns(context);
    final aspectRatio = POSLayoutConfig.getProductCardAspectRatio(context);
    const spacing = POSLayoutConfig.gridSpacing;

    return GridView.builder(
      controller: scrollController,
      padding: const EdgeInsets.all(AppSpacing.kDefaultPadding),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: spacing,
        mainAxisSpacing: spacing,
        childAspectRatio: aspectRatio,
      ),
      itemCount: products.length + (isLoadingMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index >= products.length) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(AppSpacing.kDefaultPadding),
              child: CircularProgressIndicator(),
            ),
          );
        }

        final product = products[index];
        return ProductCard(
          product: product,
          onTap: () => onProductTap(product),
          isCompact: POSLayoutConfig.useCompactCards(context),
          serverUrl: serverUrl,
        );
      },
    );
  }
}

/// Grid widget to display categories as cards (like web POS)
class CategoryGrid extends StatelessWidget {
  final List<Map<String, dynamic>> categories;
  final Function(Map<String, dynamic>) onCategoryTap;

  const CategoryGrid({
    super.key,
    required this.categories,
    required this.onCategoryTap,
  });

  @override
  Widget build(BuildContext context) {
    if (categories.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.category_outlined,
              size: 64,
              color: AppColors.greyscaleColor[300],
            ),
            const SizedBox(height: AppSpacing.kDefaultPadding),
            Text(
              'No categories found',
              style: TextStyle(
                fontSize: 16,
                color: AppColors.greyscaleColor[400],
              ),
            ),
          ],
        ),
      );
    }

    final crossAxisCount = POSLayoutConfig.getProductGridColumns(context);
    final aspectRatio = POSLayoutConfig.getProductCardAspectRatio(context);
    const spacing = POSLayoutConfig.gridSpacing;

    return GridView.builder(
      padding: const EdgeInsets.all(AppSpacing.kDefaultPadding),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: spacing,
        mainAxisSpacing: spacing,
        childAspectRatio: aspectRatio,
      ),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final category = categories[index];
        return CategoryCard(
          category: category,
          onTap: () => onCategoryTap(category),
          isCompact: POSLayoutConfig.useCompactCards(context),
        );
      },
    );
  }
}

/// Card widget to display a category (similar to ProductCard)
class CategoryCard extends StatelessWidget {
  final Map<String, dynamic> category;
  final VoidCallback onTap;
  final bool isCompact;

  const CategoryCard({
    super.key,
    required this.category,
    required this.onTap,
    this.isCompact = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = useThemeMode(context, light: false, dark: true);
    final themeColor = getThemeColor(context);

    final isDesktop = MediaQuery.of(context).size.width >= 900;
    final padding = isCompact ? 8.0 : (isDesktop ? 14.0 : 12.0);
    final nameFontSize = isCompact ? 12.0 : (isDesktop ? 16.0 : 14.0);
    final countFontSize = isCompact ? 10.0 : (isDesktop ? 12.0 : 11.0);

    final name = category['name'] ?? 'Unknown Category';
    // Check multiple possible field names for product count
    final productCount = category['product_count']
        ?? category['products_count']
        ?? category['total_products']
        ?? category['items_count']
        ?? category['count']
        ?? 0;
    final imageUrl = category['image'];

    const double imageHeight = 120.0;
    const double imageHeightCompact = 100.0;
    final effectiveImageHeight = isCompact ? imageHeightCompact : imageHeight;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.greyscaleColor[700] : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDark
                ? AppColors.greyscaleColor[600]!
                : AppColors.greyscaleColor[100]!,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Category Image
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(12),
              ),
              child: SizedBox(
                height: effectiveImageHeight,
                width: double.infinity,
                child: Container(
                  color: isDark
                      ? AppColors.greyscaleColor[600]
                      : AppColors.greyscaleColor[50],
                  child: imageUrl != null && imageUrl.toString().isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: imageUrl.toString(),
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: effectiveImageHeight,
                          placeholder: (context, url) => Center(
                            child: Icon(
                              Icons.category_outlined,
                              size: isCompact ? 32 : 40,
                              color: themeColor?.shade400,
                            ),
                          ),
                          errorWidget: (context, url, error) => Center(
                            child: Icon(
                              Icons.category_outlined,
                              size: isCompact ? 32 : 40,
                              color: themeColor?.shade400,
                            ),
                          ),
                        )
                      : Center(
                          child: Icon(
                            Icons.category_outlined,
                            size: isCompact ? 32 : 40,
                            color: themeColor?.shade400,
                          ),
                        ),
                ),
              ),
            ),

            // Category Info
            Padding(
              padding: EdgeInsets.all(padding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Category Name
                  Text(
                    name,
                    style: TextStyle(
                      fontSize: nameFontSize,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : AppColors.textPrimary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: isCompact ? 4 : 6),

                  // Product Count
                  Text(
                    '$productCount items',
                    style: TextStyle(
                      fontSize: countFontSize,
                      fontWeight: FontWeight.w500,
                      color: AppColors.greyscaleColor[400],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProductCard extends StatelessWidget {
  final Map<String, dynamic> product;
  final VoidCallback onTap;
  final bool isCompact;
  final String? serverUrl;

  const ProductCard({
    super.key,
    required this.product,
    required this.onTap,
    this.isCompact = false,
    this.serverUrl,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = useThemeMode(context, light: false, dark: true);
    final themeColor = getThemeColor(context);
    final size = MediaQuery.of(context).size;
    final isPortrait = size.height > size.width;

    // Mobile uses compact; desktop uses larger
    final isDesktop = MediaQuery.of(context).size.width >= 900;
    final padding = isCompact ? 8.0 : (isDesktop ? 14.0 : 12.0);
    final categoryFontSize = isCompact ? 9.0 : (isDesktop ? 11.0 : 10.0);
    final nameFontSize = isCompact ? 11.0 : (isDesktop ? 14.0 : 13.0);
    final priceFontSize = isCompact ? 12.0 : (isDesktop ? 16.0 : 14.0);
    final stockFontSize = isCompact ? 8.0 : (isDesktop ? 10.0 : 9.0);

    // Strip HTML from product name
    final name = stripHtml(product['name']).isNotEmpty
        ? stripHtml(product['name'])
        : 'Unknown Product';
    final price = double.tryParse(product['price']?.toString() ?? '0') ?? 0.0;

    // Get image URL - API already returns full URL in 'image' field
    final String? imageUrl = product['image']?.toString();

    // Debug: Log image data
    debugPrint('POS Card: Product = $name, imageUrl = $imageUrl');

    final categoryName = stripHtml(product['category']?['name']) ?? stripHtml(product['category_name']?.toString()) ?? '';
    final stock = product['qty'] ?? product['quantity'] ?? 0;

    // Image height: larger in portrait mode to fill card height better
    double imageHeight = 120.0;
    double imageHeightCompact = 100.0;
    if (isPortrait) {
      // Portrait: larger image to fill more of the card
      imageHeight = 180.0;
      imageHeightCompact = 160.0;
    }
    final effectiveImageHeight = isCompact ? imageHeightCompact : imageHeight;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.greyscaleColor[700] : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDark
                ? AppColors.greyscaleColor[600]!
                : AppColors.greyscaleColor[100]!,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Product Image - larger in portrait mode
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(12),
              ),
              child: SizedBox(
                height: effectiveImageHeight,
                width: double.infinity,
                child: Container(
                  color: isDark
                      ? AppColors.greyscaleColor[600]
                      : AppColors.greyscaleColor[50],
                  child: imageUrl != null && imageUrl.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: imageUrl,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: effectiveImageHeight,
                          placeholder: (context, url) => Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.image_outlined,
                                  size: isCompact ? 32 : 40,
                                  color: AppColors.greyscaleColor[300],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Loading...',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: AppColors.greyscaleColor[400],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          errorWidget: (context, url, error) {
                            debugPrint('POS Card: Image error for $url - $error');
                            return Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.broken_image_outlined,
                                    size: isCompact ? 32 : 40,
                                    color: AppColors.greyscaleColor[300],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'No image',
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: AppColors.greyscaleColor[400],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        )
                      : Center(
                          child: Icon(
                            Icons.inventory_2_outlined,
                            size: isCompact ? 32 : 40,
                            color: AppColors.greyscaleColor[300],
                          ),
                        ),
                ),
              ),
            ),

            // Product Info - fit content, no extra space below
            Padding(
              padding: EdgeInsets.all(padding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Category Label
                  if (categoryName.isNotEmpty) ...[
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: isCompact ? 4 : 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: themeColor?.shade500.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        categoryName,
                        style: TextStyle(
                          fontSize: categoryFontSize,
                          fontWeight: FontWeight.w500,
                          color: themeColor?.shade600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    SizedBox(height: isCompact ? 4 : 6),
                  ],

                  // Product Name
                  Text(
                    name,
                    style: TextStyle(
                      fontSize: nameFontSize,
                      fontWeight: FontWeight.w500,
                      color: isDark ? Colors.white : AppColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: isCompact ? 6 : 8),

                  // Price and Stock row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        '\$${price.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: priceFontSize,
                          fontWeight: FontWeight.w700,
                          color: themeColor?.shade600,
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: isCompact ? 4 : 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: stock > 0
                              ? AppColors.greenColor[50]
                              : AppColors.roseColor[50],
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          stock > 0 ? 'In Stock' : 'Out',
                          style: TextStyle(
                            fontSize: stockFontSize,
                            fontWeight: FontWeight.w500,
                            color: stock > 0
                                ? AppColors.greenColor[600]
                                : AppColors.roseColor[600],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
