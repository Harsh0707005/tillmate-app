/*
  Author Name: Harsh Master
  File Name: topup_grid
*/

import 'package:flutter/material.dart';
import 'package:salepro/constants/colors.dart';
import 'package:salepro/constants/spacing.dart';
import 'package:salepro/models/digital_item.dart';
import 'package:salepro/screens/digital_items/widgets/topup_modal.dart';

class TopupGrid extends StatelessWidget {
  final List<TopupProduct> topupProducts;
  final Future<void> Function() onRefresh;
  final WalletBalance? walletBalance;
  final String? token;
  final List<Country> countries;

  const TopupGrid({
    super.key,
    required this.topupProducts,
    required this.onRefresh,
    this.walletBalance,
    this.token,
    this.countries = const [],
  });

  @override
  Widget build(BuildContext context) {
    if (topupProducts.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.phone_android_outlined,
              size: 64,
              color: AppColors.greyscaleColor[300],
            ),
            const SizedBox(height: 16),
            Text(
              'No topup products found',
              style: TextStyle(
                fontSize: 16,
                color: AppColors.greyscaleColor[400],
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: GridView.builder(
        padding: const EdgeInsets.all(AppSpacing.kDefaultPadding),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.85,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
        ),
        itemCount: topupProducts.length,
        itemBuilder: (context, index) {
          final topup = topupProducts[index];
          return TopupCard(
            topupProduct: topup,
            walletBalance: walletBalance,
            token: token,
            countries: countries,
          );
        },
      ),
    );
  }
}

class TopupCard extends StatelessWidget {
  final TopupProduct topupProduct;
  final WalletBalance? walletBalance;
  final String? token;
  final List<Country> countries;

  const TopupCard({
    super.key,
    required this.topupProduct,
    this.walletBalance,
    this.token,
    this.countries = const [],
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.greyscaleColor[700] : Colors.white,
        border: Border.all(
          color: isDark
              ? AppColors.greyscaleColor[600]!
              : AppColors.greyscaleColor[200]!,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Operator Name
          Text(
            topupProduct.productName ?? topupProduct.operatorName ?? 'Topup',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: isDark ? Colors.white : AppColors.textPrimary,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          // Country
          Text(
            topupProduct.countryName ?? topupProduct.countryCode ?? '',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.greyscaleColor[400],
            ),
          ),
          const SizedBox(height: 8),
          // Price Range
          Text(
            topupProduct.priceRange,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : AppColors.textPrimary,
            ),
          ),
          const Spacer(),
          // Select Button
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => _showTopupModal(context),
              style: OutlinedButton.styleFrom(
                foregroundColor: isDark ? Colors.white : AppColors.textPrimary,
                side: BorderSide(
                  color: isDark
                      ? AppColors.greyscaleColor[500]!
                      : AppColors.greyscaleColor[300]!,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.symmetric(vertical: 8),
              ),
              child: const Text(
                'Select',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showTopupModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => TopupModal(
        topupProduct: topupProduct,
        walletBalance: walletBalance,
        token: token,
      ),
    );
  }
}
