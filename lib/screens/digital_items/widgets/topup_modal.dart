/*
  Author Name: Harsh Master
  File Name: topup_modal
*/

import 'package:flutter/material.dart';
import 'package:tillmate/api/digital_items.dart';
import 'package:tillmate/constants/colors.dart';
import 'package:tillmate/constants/spacing.dart';
import 'package:tillmate/models/digital_item.dart';
import 'package:tillmate/utils/show_success_snack_bar.dart' show showSnackBar;
import 'package:tillmate/utils/currency_converter.dart';
import 'package:tillmate/l10n/app_localizations.dart';

class TopupModal extends StatefulWidget {
  final TopupProduct topupProduct;
  final WalletBalance? walletBalance;
  final String? token;
  /// When true, purchase directly (standalone Digital Items screen).
  /// When false, return cart item to caller (POS add to cart).
  final bool standaloneMode;
  /// Called after successful standalone purchase - e.g. to refresh wallet.
  final VoidCallback? onPurchaseComplete;

  const TopupModal({
    super.key,
    required this.topupProduct,
    this.walletBalance,
    this.token,
    this.standaloneMode = false,
    this.onPurchaseComplete,
  });

  @override
  State<TopupModal> createState() => _TopupModalState();
}

class _TopupModalState extends State<TopupModal> {
  final DigitalItemsAPI _api = DigitalItemsAPI();
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();

  List<TopupSku> _skus = [];
  TopupSku? _selectedSku;
  bool _isLoading = true;
  bool _isSubmitting = false;
  String? _amountError;
  double? _convertedJmdAmount;
  double? _jmdRate;
  bool _isConvertingCurrency = false;

  @override
  void initState() {
    super.initState();
    _loadSkus();
    _amountController.addListener(_validateAmount);
  }

  Future<void> _loadSkus() async {
    if (widget.topupProduct.productId == null) {
      setState(() => _isLoading = false);
      return;
    }

    final skus = await _api.getTopupSkus(
      token: widget.token,
      productId: widget.topupProduct.productId!,
    );

    // If API did not return SKUs (or they are unusable), fall back to product-level
    // min/max pricing that we already enrich on the backend. This ensures we can
    // still show fixed / range UI similar to web even if SKU lookup fails.
    TopupSku? fallbackSku;
    if (skus.isEmpty) {
      final minPrice = widget.topupProduct.minPrice;
      final maxPrice = widget.topupProduct.maxPrice;
      if (minPrice != null || maxPrice != null) {
        final min = minPrice ?? maxPrice ?? 0;
        final max = maxPrice ?? minPrice ?? min;
        final isFixed = min == max && min > 0;
        fallbackSku = TopupSku(
          skuId: widget.topupProduct.productId,
          minAmount: min,
          maxAmount: max,
          faceValue: isFixed ? min : null,
          currencyCode: widget.topupProduct.currencyCode ?? 'USD',
          isFixedDenomination: isFixed,
        );
      }
    }

    setState(() {
      _skus = fallbackSku != null ? [fallbackSku] : skus;
      if (_skus.isNotEmpty) {
        _selectedSku = _skus.first;
        if (_selectedSku?.faceValue != null) {
          _amountController.text =
              _selectedSku!.faceValue!.toStringAsFixed(2);
        } else if (_selectedSku?.minAmount != null &&
            _selectedSku!.minAmount! > 0) {
          _amountController.text =
              _selectedSku!.minAmount!.toStringAsFixed(2);
        }
      }
      _isLoading = false;
    });

    // Convert initial amount to JMD
    _convertAmountToJmd();
  }

  @override
  void dispose() {
    _amountController.removeListener(_validateAmount);
    _mobileController.dispose();
    _emailController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _validateAmount() {
    if (!mounted) return;
    final loc = AppLocalizations.of(context);
    if (_selectedSku != null) {
      final amount = double.tryParse(_amountController.text) ?? 0;
      final min = _selectedSku!.minAmount ?? 0;
      final max = _selectedSku!.maxAmount ?? double.infinity;

      // Fixed denomination - no validation needed
      if (_selectedSku!.isFixedDenomination == true || _selectedSku!.faceValue != null) {
        setState(() => _amountError = null);
        _convertAmountToJmd();
        return;
      }

      setState(() {
        if (amount < min) {
          _amountError = loc.digitalAmountMin('\$${min.toStringAsFixed(2)}');
        } else if (amount > max) {
          _amountError = loc.digitalAmountMax('\$${max.toStringAsFixed(2)}');
        } else {
          _amountError = null;
        }
      });

      // Convert to JMD when amount changes
      _convertAmountToJmd();
    } else {
      setState(() => _amountError = null);
    }
  }

  Future<void> _convertAmountToJmd() async {
    final usdAmount = _getAmount();
    if (usdAmount <= 0) {
      setState(() {
        _convertedJmdAmount = null;
        _jmdRate = null;
      });
      return;
    }

    setState(() => _isConvertingCurrency = true);

    try {
      final conversion = await CurrencyConverter.convertUsdToJmd(usdAmount);
      if (mounted) {
        setState(() {
          _convertedJmdAmount = conversion.jmdAmount;
          _jmdRate = conversion.jmdRate;
          _isConvertingCurrency = false;
        });
      }
    } catch (e) {
      debugPrint('[TopupModal] Error converting to JMD: $e');
      if (mounted) {
        setState(() {
          _convertedJmdAmount = null;
          _jmdRate = null;
          _isConvertingCurrency = false;
        });
      }
    }
  }

  bool get _isFormValid {
    return _mobileController.text.isNotEmpty &&
        _emailController.text.isNotEmpty &&
        _emailController.text.contains('@') &&
        _selectedSku != null &&
        _getAmount() > 0 &&
        _amountError == null;
  }

  double _getAmount() {
    return double.tryParse(_amountController.text) ?? 0;
  }

  bool _isAmountValid() {
    if (_selectedSku == null) return false;
    final amount = _getAmount();

    // Fixed denomination
    if (_selectedSku!.isFixedDenomination == true ||
        _selectedSku!.faceValue != null) {
      return true;
    }

    // Range denomination
    if (_selectedSku!.minAmount != null && _selectedSku!.maxAmount != null) {
      return amount >= _selectedSku!.minAmount! &&
          amount <= _selectedSku!.maxAmount!;
    }

    return amount > 0;
  }

  Future<void> _addToCart() async {
    if (!_isFormValid || _isSubmitting) return;

    final loc = AppLocalizations.of(context);
    setState(() => _isSubmitting = true);

    final usdAmount = _getAmount();
    final sku = _selectedSku!;

    try {
      // Convert USD to JMD using exchange rate API
      final conversion = await CurrencyConverter.convertUsdToJmd(usdAmount);

      if (widget.standaloneMode) {
        // Standalone Digital Items screen: purchase directly via API
        final skuId = sku.skuId ?? widget.topupProduct.productId!;
        final result = await _api.sendTopup(
          token: widget.token,
          skuId: skuId,
          productId: widget.topupProduct.productId!,
          productName: widget.topupProduct.productName ?? widget.topupProduct.operatorName ?? loc.digitalTopupDefaultName,
          mobileNumber: _mobileController.text,
          email: _emailController.text,
          amount: conversion.usdAmount,  // API expects USD
          countryCode: widget.topupProduct.countryCode,
          minValue: sku.minAmount,
          maxValue: sku.maxAmount,
          currency: 'USD',
        );

        if (!mounted) return;

        if (result.success) {
          showSnackBar(loc.digitalTopupSentSuccess, context, type: 'success');
          widget.onPurchaseComplete?.call();
          Navigator.of(context).pop();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result.message ?? loc.digitalPurchaseFailed),
              backgroundColor: Colors.red,
            ),
          );
          setState(() => _isSubmitting = false);
        }
      } else {
        // POS mode: return cart item to caller
        final cartItem = {
          'type': 'topup',
          'skuId': sku.skuId,
          'productId': widget.topupProduct.productId,
          'productName': widget.topupProduct.productName ?? widget.topupProduct.operatorName ?? loc.digitalTopupDefaultName,
          'operatorName': widget.topupProduct.operatorName,
          'amount': conversion.jmdAmount,  // JMD amount for display in cart
          'originalUsdAmount': conversion.usdAmount,  // Original USD amount
          'jmdRate': conversion.jmdRate,  // Exchange rate used
          'isFallbackRate': conversion.isFallback,  // Whether fallback rate was used
          'mobileNumber': _mobileController.text,
          'recipientEmail': _emailController.text,
          'countryCode': widget.topupProduct.countryCode,
          'minValue': sku.minAmount,
          'maxValue': sku.maxAmount,
          'currency': 'USD',  // Original currency is always USD
          'displayCurrency': 'JMD',  // Display currency for cart
        };

        if (!mounted) return;
        Navigator.of(context).pop(cartItem);
      }
    } catch (e) {
      debugPrint('[TopupModal] Error: $e');

      if (!mounted) return;

      final loc = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(loc.digitalErrorGeneric(e.toString())),
          backgroundColor: Colors.red,
        ),
      );

      setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenHeight = MediaQuery.of(context).size.height;

    return Container(
      constraints: BoxConstraints(maxWidth: 480, maxHeight: screenHeight * 0.85),
      height: screenHeight * 0.85,
      decoration: BoxDecoration(
        color: isDark ? AppColors.greyscaleColor[800] : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(AppSpacing.kDefaultPadding),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: isDark
                      ? AppColors.greyscaleColor[700]!
                      : AppColors.greyscaleColor[200]!,
                ),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  loc.digitalMobileTopupTitle,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    color: isDark ? Colors.white : AppColors.textPrimary,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: Icon(
                    Icons.close,
                    color: isDark ? Colors.white : AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          // Content
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(AppSpacing.kDefaultPadding),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Topup Info Card
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.greyscaleColor[700]
                                : AppColors.greyscaleColor[50],
                            border: Border.all(
                              color: isDark
                                  ? AppColors.greyscaleColor[600]!
                                  : AppColors.greyscaleColor[200]!,
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      widget.topupProduct.productName ??
                                          widget.topupProduct.operatorName ??
                                          loc.digitalTopupDefaultName,
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w500,
                                        color: isDark
                                            ? Colors.white
                                            : AppColors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      widget.topupProduct.countryName ??
                                          widget.topupProduct.countryCode ??
                                          '',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: AppColors.greyscaleColor[400],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                widget.topupProduct.priceRange,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color:
                                      isDark ? Colors.white : AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        // Mobile Number
                        _buildInputGroup(
                          label: loc.digitalLabelMobileNumber,
                          controller: _mobileController,
                          hint: loc.digitalHintMobileNumber,
                          keyboardType: TextInputType.phone,
                          prefixIcon: Icons.phone_outlined,
                          isDark: isDark,
                        ),
                        const SizedBox(height: 16),
                        // Email
                        _buildInputGroup(
                          label: loc.digitalLabelEmailShort,
                          controller: _emailController,
                          hint: loc.digitalHintEmailAddress,
                          keyboardType: TextInputType.emailAddress,
                          prefixIcon: Icons.email_outlined,
                          isDark: isDark,
                        ),
                        const SizedBox(height: 16),
                        // Amount
                        _buildAmountSection(isDark, loc),
                      ],
                    ),
                  ),
          ),
          // Footer
          Container(
            padding: const EdgeInsets.all(AppSpacing.kDefaultPadding),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: isDark
                      ? AppColors.greyscaleColor[700]!
                      : AppColors.greyscaleColor[200]!,
                ),
              ),
            ),
            child: Column(
              children: [
                // Wallet Balance
                if (widget.walletBalance != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          loc.digitalWalletBalance,
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.greyscaleColor[400],
                          ),
                        ),
                        Text(
                          widget.walletBalance!.formattedBalance,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: isDark ? Colors.white : AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                // Purchase / Add to Cart Button
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _isFormValid && !_isSubmitting ? _addToCart : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _isFormValid
                          ? const Color(0xFF2D71F8)
                          : AppColors.greyscaleColor[300],
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: _isSubmitting
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : Text(
                            widget.standaloneMode ? loc.digitalPurchase : loc.digitalAddToCart,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAmountSection(bool isDark, AppLocalizations loc) {
    // Determine amount UI mode: fixed (single), fixed options (multiple), or range input
    final hasFixedAmounts = _skus.any(
      (sku) => sku.isFixedDenomination == true || sku.faceValue != null,
    );
    final isSingleSku = _skus.length == 1 && _selectedSku != null;
    final TopupSku? sku = _selectedSku;

    // Helper to build Delivered Amount + Sales Tax rows
    Widget _buildPricingInfo() {
      final double salesTax = sku?.salesTax ?? 0.0;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Show converted JMD amount
          if (_convertedJmdAmount != null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Text(
                  '${loc.digitalDeliveredAmountLabel} ',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.greyscaleColor[400],
                  ),
                ),
                if (_isConvertingCurrency)
                  const SizedBox(
                    width: 12,
                    height: 12,
                    child: CircularProgressIndicator(strokeWidth: 1.5),
                  )
                else
                  Expanded(
                    child: Text(
                      '\$${_convertedJmdAmount!.toStringAsFixed(2)} JMD',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF2D71F8),
                      ),
                    ),
                  ),
              ],
            ),
            if (_jmdRate != null) ...[
              const SizedBox(height: 4),
              Text(
                loc.digitalExchangeRateLine(_jmdRate!.toStringAsFixed(2)),
                style: TextStyle(
                  fontSize: 11,
                  color: AppColors.greyscaleColor[400],
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ],
          const SizedBox(height: 8),
          Text(
            loc.digitalSalesTaxLine('\$${salesTax.toStringAsFixed(2)}'),
            style: TextStyle(
              fontSize: 14,
              color: AppColors.greyscaleColor[400],
            ),
          ),
        ],
      );
    }

    // Case 1: Single fixed denomination – lock the amount (cannot edit)
    final bool isSingleFixed = isSingleSku &&
        (sku!.isFixedDenomination == true ||
            sku.faceValue != null ||
            (sku.minAmount != null &&
                sku.maxAmount != null &&
                sku.minAmount == sku.maxAmount));

    if (isSingleFixed) {
      final double fixedAmount =
          sku.faceValue ?? sku.minAmount ?? sku.maxAmount ?? 0;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            loc.digitalLabelAmount,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: isDark ? Colors.white : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.greyscaleColor[700]
                  : AppColors.greyscaleColor[50],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isDark
                    ? AppColors.greyscaleColor[600]!
                    : AppColors.greyscaleColor[200]!,
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.lock_outline,
                  size: 20,
                  color: Colors.grey,
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      loc.digitalFixedAmount,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey,
                      ),
                    ),
                    Text(
                      '\$${fixedAmount.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color:
                            isDark ? Colors.white : AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          _buildPricingInfo(),
        ],
      );
    }

    // Case 2: Multiple fixed denominations – show selectable buttons
    if (hasFixedAmounts && _skus.length > 1) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            loc.digitalLabelAmount,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: isDark ? Colors.white : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: _skus.map((skuOption) {
              final isSelected = _selectedSku?.skuId == skuOption.skuId;
              final amount =
                  skuOption.faceValue ?? skuOption.minAmount ?? 0;

              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedSku = skuOption;
                    _amountController.text =
                        amount.toStringAsFixed(2);
                    _validateAmount();
                  });
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFFDBE8FE)
                        : (isDark
                            ? AppColors.greyscaleColor[700]
                            : Colors.white),
                    border: Border.all(
                      color: isSelected
                          ? const Color(0xFF2D71F8)
                          : (isDark
                              ? AppColors.greyscaleColor[600]!
                              : AppColors.greyscaleColor[200]!),
                      width: isSelected ? 2 : 1,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '\$${amount.toStringAsFixed(0)}',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: isSelected
                          ? const Color(0xFF2D71F8)
                          : (isDark
                              ? Colors.white
                              : AppColors.textPrimary),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          _buildPricingInfo(),
        ],
      );
    }

    // Case 3: Range denomination – show amount input with range hint + validation
    String? hint;
    if (_selectedSku?.minAmount != null && _selectedSku?.maxAmount != null) {
      hint =
          '\$${_selectedSku!.minAmount!.toStringAsFixed(0)} - \$${_selectedSku!.maxAmount!.toStringAsFixed(0)}';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildInputGroup(
          label: loc.digitalLabelAmount,
          controller: _amountController,
          hint: hint ?? loc.digitalHintEnterAmount,
          keyboardType: TextInputType.number,
          prefixIcon: Icons.attach_money,
          isDark: isDark,
          helperText:
              hint != null ? loc.digitalEnterAmountBetweenRange(hint) : null,
          errorText: _amountError,
        ),
        _buildPricingInfo(),
      ],
    );
  }

  Widget _buildInputGroup({
    required String label,
    required TextEditingController controller,
    required String hint,
    required bool isDark,
    TextInputType? keyboardType,
    IconData? prefixIcon,
    String? helperText,
    String? errorText,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: isDark ? Colors.white : AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.greyscaleColor[700]
                : AppColors.greyscaleColor[50],
            border: Border.all(
              color: isDark
                  ? AppColors.greyscaleColor[600]!
                  : AppColors.greyscaleColor[200]!,
            ),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              if (prefixIcon != null)
                Padding(
                  padding: const EdgeInsets.only(left: 12),
                  child: Icon(
                    prefixIcon,
                    size: 18,
                    color: AppColors.greyscaleColor[400],
                  ),
                ),
              Expanded(
                child: TextField(
                  controller: controller,
                  keyboardType: keyboardType,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: hint,
                    hintStyle: TextStyle(
                      color: AppColors.greyscaleColor[400],
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 14,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (helperText != null) ...[
          const SizedBox(height: 4),
          Text(
            helperText,
            style: TextStyle(
              fontSize: 12,
              color: AppColors.greyscaleColor[400],
            ),
          ),
        ],
        if (errorText != null) ...[
          const SizedBox(height: 4),
          Text(
            errorText,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.red,
            ),
          ),
        ],
      ],
    );
  }
}
