/*
  Author Name: Harsh Master
  File Name: gift_card_grid
*/

import 'package:flutter/material.dart';
import 'package:salepro/constants/colors.dart';
import 'package:salepro/constants/spacing.dart';
import 'package:salepro/models/digital_item.dart';
import 'package:salepro/screens/digital_items/widgets/gift_card_modal.dart';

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
              'No gift cards found',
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
        child: GridView.builder(
          padding: const EdgeInsets.all(AppSpacing.kDefaultPadding),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.75,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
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

  const GiftCardItem({
    super.key,
    required this.giftCard,
    this.walletBalance,
    this.token,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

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
                borderRadius: BorderRadius.circular(16),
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
          const SizedBox(height: 12),
          // Product Name
          Text(
            giftCard.productName ?? 'Gift Card',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: isDark ? Colors.white : AppColors.textPrimary,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          // Country Code
          if (giftCard.countryCode != null)
            Text(
              giftCard.countryCode!,
              style: TextStyle(
                fontSize: 12,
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
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => GiftCardModal(
        giftCard: giftCard,
        walletBalance: walletBalance,
        token: token,
      ),
    );
  }
}
