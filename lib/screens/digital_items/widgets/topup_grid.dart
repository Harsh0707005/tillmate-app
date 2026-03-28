/*
  Author Name: Harsh Master
  File Name: topup_grid
*/

import 'package:flutter/material.dart';
import 'package:tillmate/constants/colors.dart';
import 'package:tillmate/constants/spacing.dart';
import 'package:tillmate/models/digital_item.dart';
import 'package:tillmate/screens/digital_items/widgets/topup_modal.dart';
import 'package:tillmate/utils/pos_layout_utils.dart';
import 'package:tillmate/l10n/app_localizations.dart';

class TopupGrid extends StatelessWidget {
  final List<TopupProduct> topupProducts;
  final Future<void> Function() onRefresh;
  final WalletBalance? walletBalance;
  final String? token;
  final List<Country> countries;
  /// When true, purchase directly (standalone Digital Items screen). When false, return to caller (POS).
  final bool standaloneMode;
  /// Called after successful standalone purchase - e.g. to refresh wallet.
  final VoidCallback? onPurchaseComplete;

  const TopupGrid({
    super.key,
    required this.topupProducts,
    required this.onRefresh,
    this.walletBalance,
    this.token,
    this.countries = const [],
    this.standaloneMode = false,
    this.onPurchaseComplete,
  });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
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
              loc.digitalNoTopupProducts,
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
    // Shorter aspect ratio so topup cards fit content (name, country, price, button) without extra height
    final aspectRatio = _getTopupCardAspectRatio(context);
    final spacing = POSLayoutUtils.getGridSpacing(context);
    final isCompact = POSLayoutUtils.useCompactProductCard(context);

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: GridView.builder(
        padding: const EdgeInsets.all(AppSpacing.kDefaultPadding),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          childAspectRatio: aspectRatio,
          crossAxisSpacing: spacing,
          mainAxisSpacing: spacing,
        ),
        itemCount: topupProducts.length,
        itemBuilder: (context, index) {
          final topup = topupProducts[index];
          return TopupCard(
            topupProduct: topup,
            walletBalance: walletBalance,
            token: token,
            countries: countries,
            isCompact: isCompact,
            standaloneMode: standaloneMode,
            onPurchaseComplete: onPurchaseComplete,
          );
        },
      ),
    );
  }

  /// Aspect ratio for topup cards (width/height). Higher = shorter cards, fit content.
  static double _getTopupCardAspectRatio(BuildContext context) {
    if (POSLayoutUtils.isLargeTablet(context)) return 1.1;
    if (POSLayoutUtils.isTablet(context)) return 1.0;
    return 0.92;
  }
}

class TopupCard extends StatelessWidget {
  final TopupProduct topupProduct;
  final WalletBalance? walletBalance;
  final String? token;
  final List<Country> countries;
  final bool isCompact;
  final bool standaloneMode;
  final VoidCallback? onPurchaseComplete;

  const TopupCard({
    super.key,
    required this.topupProduct,
    this.walletBalance,
    this.token,
    this.countries = const [],
    this.isCompact = false,
    this.standaloneMode = false,
    this.onPurchaseComplete,
  });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Responsive sizing
    final padding = isCompact ? 10.0 : 16.0;
    final nameFontSize = isCompact ? 13.0 : 16.0;
    final countryFontSize = isCompact ? 10.0 : 12.0;
    final priceFontSize = isCompact ? 13.0 : 16.0;
    final buttonFontSize = isCompact ? 12.0 : 14.0;
    final buttonPadding = isCompact ? 6.0 : 8.0;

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
      padding: EdgeInsets.all(padding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Operator Name
          Text(
            topupProduct.productName ?? topupProduct.operatorName ?? loc.digitalTopupDefaultName,
            style: TextStyle(
              fontSize: nameFontSize,
              fontWeight: FontWeight.w500,
              color: isDark ? Colors.white : AppColors.textPrimary,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: isCompact ? 2 : 4),
          // Country
          Text(
            topupProduct.countryName ?? topupProduct.countryCode ?? '',
            style: TextStyle(
              fontSize: countryFontSize,
              fontWeight: FontWeight.w500,
              color: AppColors.greyscaleColor[400],
            ),
          ),
          SizedBox(height: isCompact ? 4 : 8),
          // Price Range
          Text(
            topupProduct.priceRange,
            style: TextStyle(
              fontSize: priceFontSize,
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
                padding: EdgeInsets.symmetric(vertical: buttonPadding),
              ),
              child: Text(
                loc.digitalSelect,
                style: TextStyle(
                  fontSize: buttonFontSize,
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
    showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: TopupModal(
          topupProduct: topupProduct,
          walletBalance: walletBalance,
          token: token,
          standaloneMode: standaloneMode,
          onPurchaseComplete: onPurchaseComplete,
        ),
      ),
    );
  }
}
