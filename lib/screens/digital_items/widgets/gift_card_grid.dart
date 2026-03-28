/*
  Author Name: Harsh Master
  File Name: gift_card_grid
*/

import 'package:flutter/material.dart';
import 'package:tillmate/constants/colors.dart';
import 'package:tillmate/constants/spacing.dart';
import 'package:tillmate/models/digital_item.dart';
import 'package:tillmate/screens/digital_items/widgets/gift_card_modal.dart';
import 'package:tillmate/utils/pos_layout_utils.dart';
import 'package:tillmate/l10n/app_localizations.dart';

class GiftCardGrid extends StatelessWidget {
  final List<GiftCard> giftCards;
  final bool isLoadingMore;
  final bool hasNextPage;
  final VoidCallback onLoadMore;
  final Future<void> Function() onRefresh;
  final WalletBalance? walletBalance;
  final String? token;

  const GiftCardGrid({
    super.key,
    required this.giftCards,
    required this.isLoadingMore,
    required this.hasNextPage,
    required this.onLoadMore,
    required this.onRefresh,
    this.walletBalance,
    this.token,
  });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    if (giftCards.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.card_giftcard_outlined,
              size: 64,
              color: AppColors.greyscaleColor[300],
            ),
            const SizedBox(height: 16),
            Text(
              loc.digitalNoGiftCards,
              style: TextStyle(
                fontSize: 16,
                color: AppColors.greyscaleColor[400],
              ),
            ),
          ],
        ),
      );
    }

    return NotificationListener<ScrollNotification>(
      onNotification: (scrollInfo) {
        if (scrollInfo.metrics.pixels >= scrollInfo.metrics.maxScrollExtent - 200 &&
            hasNextPage &&
            !isLoadingMore) {
          onLoadMore();
        }
        return false;
      },
      child: RefreshIndicator(
        onRefresh: onRefresh,
        child: Builder(
          builder: (context) {
            final crossAxisCount = POSLayoutUtils.getProductGridCrossAxisCount(context);
            final aspectRatio = POSLayoutUtils.getProductCardAspectRatio(context);
            final spacing = POSLayoutUtils.getGridSpacing(context);
            final isCompact = POSLayoutUtils.useCompactProductCard(context);

            return GridView.builder(
              padding: const EdgeInsets.all(AppSpacing.kDefaultPadding),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                childAspectRatio: aspectRatio,
                crossAxisSpacing: spacing,
                mainAxisSpacing: spacing,
              ),
              itemCount: giftCards.length + (isLoadingMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (index >= giftCards.length) {
                  return const Center(child: CircularProgressIndicator());
                }

                final giftCard = giftCards[index];
                return GiftCardItem(
                  giftCard: giftCard,
                  walletBalance: walletBalance,
                  token: token,
                  isCompact: isCompact,
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class GiftCardItem extends StatelessWidget {
  final GiftCard giftCard;
  final WalletBalance? walletBalance;
  final String? token;
  final bool isCompact;

  const GiftCardItem({
    super.key,
    required this.giftCard,
    this.walletBalance,
    this.token,
    this.isCompact = false,
  });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Responsive sizing
    final nameFontSize = isCompact ? 13.0 : 16.0;
    final countryFontSize = isCompact ? 10.0 : 12.0;
    final bottomSpacing = isCompact ? 8.0 : 12.0;
    final borderRadius = isCompact ? 12.0 : 16.0;

    return GestureDetector(
      onTap: () => _showGiftCardModal(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Image Container
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(borderRadius),
                color: isDark
                    ? AppColors.greyscaleColor[700]
                    : AppColors.greyscaleColor[50],
              ),
              clipBehavior: Clip.antiAlias,
              child: giftCard.imageUrl != null && giftCard.imageUrl!.isNotEmpty
                  ? Image.network(
                      giftCard.imageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return _buildPlaceholder(isDark);
                      },
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Center(
                          child: CircularProgressIndicator(
                            value: loadingProgress.expectedTotalBytes != null
                                ? loadingProgress.cumulativeBytesLoaded /
                                    loadingProgress.expectedTotalBytes!
                                : null,
                            strokeWidth: 2,
                          ),
                        );
                      },
                    )
                  : _buildPlaceholder(isDark),
            ),
          ),
          SizedBox(height: bottomSpacing),
          // Product Name
          Text(
            giftCard.productName ?? loc.digitalGiftCardDefaultName,
            style: TextStyle(
              fontSize: nameFontSize,
              fontWeight: FontWeight.w500,
              color: isDark ? Colors.white : AppColors.textPrimary,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: isCompact ? 2 : 4),
          // Country Code
          if (giftCard.countryCode != null)
            Text(
              giftCard.countryCode!,
              style: TextStyle(
                fontSize: countryFontSize,
                fontWeight: FontWeight.w500,
                color: AppColors.greyscaleColor[400],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPlaceholder(bool isDark) {
    return Center(
      child: Icon(
        Icons.card_giftcard,
        size: 48,
        color: AppColors.greyscaleColor[isDark ? 500 : 300],
      ),
    );
  }

  void _showGiftCardModal(BuildContext context) {
    showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: GiftCardModal(
          giftCard: giftCard,
          walletBalance: walletBalance,
          token: token,
        ),
      ),
    );
  }
}
