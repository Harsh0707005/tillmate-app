/*
  Author Name: Harsh Master
  File Name: product_grid
*/

import 'package:flutter/material.dart';
import 'package:salepro/constants/colors.dart';
import 'package:salepro/constants/spacing.dart';
import 'package:salepro/utils/get_theme_color.dart';
import 'package:salepro/utils/is_dark.dart';
import 'package:salepro/utils/pos_layout_utils.dart';
import 'package:cached_network_image/cached_network_image.dart';

class ProductGrid extends StatelessWidget {
  final List<Map<String, dynamic>> products;
  final ScrollController scrollController;
  final bool isLoadingMore;
  final Function(Map<String, dynamic>) onProductTap;

  const ProductGrid({
    super.key,
    required this.products,
    required this.scrollController,
    required this.isLoadingMore,
    required this.onProductTap,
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

    final crossAxisCount = POSLayoutUtils.getProductGridCrossAxisCount(context);
    final aspectRatio = POSLayoutUtils.getProductCardAspectRatio(context);
    final spacing = POSLayoutUtils.getGridSpacing(context);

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
          isCompact: POSLayoutUtils.useCompactProductCard(context),
        );
      },
    );
  }
}

class ProductCard extends StatelessWidget {
  final Map<String, dynamic> product;
  final VoidCallback onTap;
  final bool isCompact;

  const ProductCard({
    super.key,
    required this.product,
    required this.onTap,
    this.isCompact = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = useThemeMode(context, light: false, dark: true);
    final themeColor = getThemeColor(context);

    // Compact styling for tablets - smaller padding and font sizes
    final padding = isCompact ? 8.0 : 12.0;
    final categoryFontSize = isCompact ? 9.0 : 10.0;
    final nameFontSize = isCompact ? 11.0 : 13.0;
    final priceFontSize = isCompact ? 12.0 : 14.0;
    final stockFontSize = isCompact ? 8.0 : 9.0;

    final name = product['name'] ?? 'Unknown Product';
    final price = double.tryParse(product['price']?.toString() ?? '0') ?? 0.0;
    final imageUrl = product['image'];
    final categoryName = product['category']?['name'] ?? '';
    final stock = product['qty'] ?? product['quantity'] ?? 0;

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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product Image
            Expanded(
              flex: 3,
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.greyscaleColor[600]
                      : AppColors.greyscaleColor[50],
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(12),
                  ),
                ),
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(12),
                  ),
                  child: imageUrl != null && imageUrl.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: imageUrl,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Center(
                            child: Icon(
                              Icons.image_outlined,
                              size: 40,
                              color: AppColors.greyscaleColor[300],
                            ),
                          ),
                          errorWidget: (context, url, error) => Center(
                            child: Icon(
                              Icons.inventory_2_outlined,
                              size: 40,
                              color: AppColors.greyscaleColor[300],
                            ),
                          ),
                        )
                      : Center(
                          child: Icon(
                            Icons.inventory_2_outlined,
                            size: 40,
                            color: AppColors.greyscaleColor[300],
                          ),
                        ),
                ),
              ),
            ),

            // Product Info
            Expanded(
              flex: 2,
              child: Padding(
                padding: EdgeInsets.all(padding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Category Label
                    if (categoryName.isNotEmpty)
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

                    // Product Name
                    Expanded(
                      child: Text(
                        name,
                        style: TextStyle(
                          fontSize: nameFontSize,
                          fontWeight: FontWeight.w500,
                          color: isDark ? Colors.white : AppColors.textPrimary,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),

                    // Price
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '\$${price.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: priceFontSize,
                            fontWeight: FontWeight.w700,
                            color: themeColor?.shade600,
                          ),
                        ),
                        // Stock indicator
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
            ),
          ],
        ),
      ),
    );
  }
}
