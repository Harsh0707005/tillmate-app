/*
  Author Name: Harsh Master
  File Name: pos_bottom_bar
*/

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:tillmate/constants/colors.dart';
import 'package:tillmate/constants/spacing.dart';
import 'package:tillmate/utils/get_theme_color.dart';
import 'package:tillmate/utils/is_dark.dart';
import 'package:tillmate/l10n/app_localizations.dart';

class POSBottomBar extends StatelessWidget {
  final int cartItemCount;
  final double grandTotal;
  final VoidCallback onCartTap;
  final VoidCallback onHoldTap;
  final VoidCallback onCancelTap;
  final VoidCallback? onCheckoutTap;

  const POSBottomBar({
    super.key,
    required this.cartItemCount,
    required this.grandTotal,
    required this.onCartTap,
    required this.onHoldTap,
    required this.onCancelTap,
    this.onCheckoutTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = useThemeMode(context, light: false, dark: true);
    final themeColor = getThemeColor(context);
    final loc = AppLocalizations.of(context);

    return Container(
      padding: EdgeInsets.only(
        left: AppSpacing.kDefaultPadding,
        right: AppSpacing.kDefaultPadding,
        top: 12,
        bottom: MediaQuery.of(context).padding.bottom + 12,
      ),
      decoration: BoxDecoration(
        color: isDark ? AppColors.greyscaleColor[800] : Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Total Display Row
          GestureDetector(
            onTap: onCartTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.greyscaleColor[700]
                    : AppColors.greyscaleColor[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isDark
                      ? AppColors.greyscaleColor[600]!
                      : AppColors.greyscaleColor[200]!,
                ),
              ),
              child: Row(
                children: [
                  // Cart Icon with Badge
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Icon(
                        FontAwesomeIcons.cartShopping,
                        size: 24,
                        color: themeColor?.shade500,
                      ),
                      if (cartItemCount > 0)
                        Positioned(
                          top: -8,
                          right: -8,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: AppColors.roseColor[500],
                              shape: BoxShape.circle,
                            ),
                            constraints: const BoxConstraints(
                              minWidth: 18,
                              minHeight: 18,
                            ),
                            child: Text(
                              cartItemCount > 99 ? '99+' : '$cartItemCount',
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(width: 16),

                  // Total Amount
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          loc.grandTotal.toUpperCase(),
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1,
                            color: AppColors.greyscaleColor[400],
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '\$${grandTotal.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: isDark ? Colors.white : AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Arrow
                  Icon(
                    Icons.keyboard_arrow_up,
                    color: AppColors.greyscaleColor[400],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Action Buttons Row
          Row(
            children: [
              // Cancel Button
              _ActionButton(
                icon: Icons.close,
                label: loc.cancel,
                color: AppColors.roseColor[500]!,
                onTap: cartItemCount > 0
                    ? () {
                        showDialog(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: Text(loc.cancel),
                            content: Text(loc.posCancelTransactionConfirm),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx),
                                child: Text(loc.no),
                              ),
                              TextButton(
                                onPressed: () {
                                  Navigator.pop(ctx);
                                  onCancelTap();
                                },
                                child: Text(
                                  loc.cancel,
                                  style: TextStyle(color: AppColors.roseColor[500]),
                                ),
                              ),
                            ],
                          ),
                        );
                      }
                    : null,
              ),

              const SizedBox(width: 8),

              // Hold Button
              _ActionButton(
                icon: FontAwesomeIcons.pause,
                label: loc.hold,
                color: AppColors.orangeColor[500]!,
                onTap: cartItemCount > 0 ? onHoldTap : null,
              ),

              const SizedBox(width: 8),

              // Checkout Button
              Expanded(
                flex: 2,
                child: SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: onCheckoutTap,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: onCheckoutTap != null
                          ? themeColor?.shade500
                          : AppColors.greyscaleColor[300],
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          loc.payment,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.arrow_forward, size: 20),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = useThemeMode(context, light: false, dark: true);
    final isDisabled = onTap == null;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 48,
          decoration: BoxDecoration(
            color: isDisabled
                ? (isDark ? AppColors.greyscaleColor[700] : AppColors.greyscaleColor[100])
                : color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isDisabled
                  ? (isDark ? AppColors.greyscaleColor[600]! : AppColors.greyscaleColor[200]!)
                  : color.withValues(alpha: 0.3),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: isDisabled ? AppColors.greyscaleColor[400] : color,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isDisabled ? AppColors.greyscaleColor[400] : color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
