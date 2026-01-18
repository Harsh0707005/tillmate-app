/*
  Author Name: Harsh Master
  File Name: topup_modal
*/

import 'package:flutter/material.dart';
import 'package:salepro/api/digital_items.dart';
import 'package:salepro/constants/colors.dart';
import 'package:salepro/constants/spacing.dart';
import 'package:salepro/models/digital_item.dart';
import 'package:salepro/utils/show_success_snack_bar.dart';

class TopupModal extends StatefulWidget {
  final TopupProduct topupProduct;
  final WalletBalance? walletBalance;
  final String? token;

  const TopupModal({
    super.key,
    required this.topupProduct,
    this.walletBalance,
    this.token,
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

  @override
  void initState() {
    super.initState();
    _loadSkus();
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

    setState(() {
      _skus = skus;
      if (skus.isNotEmpty) {
        _selectedSku = skus.first;
        if (_selectedSku?.faceValue != null) {
          _amountController.text = _selectedSku!.faceValue!.toStringAsFixed(2);
        } else if (_selectedSku?.minAmount != null) {
          _amountController.text = _selectedSku!.minAmount!.toStringAsFixed(2);
        }
      }
      _isLoading = false;
    });
  }

  @override
  void dispose() {
    _mobileController.dispose();
    _emailController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  bool get _isFormValid {
    return _mobileController.text.isNotEmpty &&
        _emailController.text.isNotEmpty &&
        _emailController.text.contains('@') &&
        _selectedSku != null &&
        _getAmount() > 0;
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

  Future<void> _sendTopup() async {
    if (!_isFormValid || _isSubmitting) return;

    final amount = _getAmount();
    final balance = widget.walletBalance?.balance ?? 0;

    if (amount > balance) {
      showSnackBar('Insufficient wallet balance', context, type: 'error');
      return;
    }

    if (!_isAmountValid()) {
      showSnackBar('Invalid amount for this SKU', context, type: 'error');
      return;
    }

    setState(() => _isSubmitting = true);

    final sku = _selectedSku!;
    final result = await _api.sendTopup(
      token: widget.token,
      skuId: sku.skuId!,
      productId: widget.topupProduct.productId!,
      productName: widget.topupProduct.productName ?? widget.topupProduct.operatorName ?? 'Topup',
      mobileNumber: _mobileController.text,
      email: _emailController.text,
      amount: amount,
      countryCode: widget.topupProduct.countryCode,
      minValue: sku.minAmount,
      maxValue: sku.maxAmount,
      currency: sku.currencyCode ?? widget.topupProduct.currencyCode ?? 'USD',
    );

    setState(() => _isSubmitting = false);

    if (result.success) {
      if (mounted) {
        showSnackBar('Topup sent successfully!', context);
        Navigator.of(context).pop();
      }
    } else {
      if (mounted) {
        showSnackBar(result.message.isNotEmpty ? result.message : 'Failed to send topup', context,
            type: 'error');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenHeight = MediaQuery.of(context).size.height;

    return Container(
      height: screenHeight * 0.85,
      decoration: BoxDecoration(
        color: isDark ? AppColors.greyscaleColor[800] : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Column(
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
                  'Mobile Topup',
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
                                          'Topup',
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
                          label: 'Mobile Number',
                          controller: _mobileController,
                          hint: 'Enter mobile number',
                          keyboardType: TextInputType.phone,
                          prefixIcon: Icons.phone_outlined,
                          isDark: isDark,
                        ),
                        const SizedBox(height: 16),
                        // Email
                        _buildInputGroup(
                          label: 'Email',
                          controller: _emailController,
                          hint: 'Enter email address',
                          keyboardType: TextInputType.emailAddress,
                          prefixIcon: Icons.email_outlined,
                          isDark: isDark,
                        ),
                        const SizedBox(height: 16),
                        // Amount
                        _buildAmountSection(isDark),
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
                          'Wallet Balance',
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
                // Send Button
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _isFormValid && !_isSubmitting ? _sendTopup : null,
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
                            'Send \$${_getAmount().toStringAsFixed(2)}',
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

  Widget _buildAmountSection(bool isDark) {
    // Check if we have fixed denominations or range
    final hasFixedAmounts =
        _skus.any((sku) => sku.isFixedDenomination == true || sku.faceValue != null);

    if (hasFixedAmounts && _skus.length > 1) {
      // Show fixed amount buttons
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Amount',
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
            children: _skus.map((sku) {
              final isSelected = _selectedSku?.skuId == sku.skuId;
              final amount = sku.faceValue ?? sku.minAmount ?? 0;

              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedSku = sku;
                    _amountController.text = amount.toStringAsFixed(2);
                  });
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFFDBE8FE)
                        : (isDark ? AppColors.greyscaleColor[700] : Colors.white),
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
                          : (isDark ? Colors.white : AppColors.textPrimary),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      );
    } else {
      // Show amount input with range hint
      String? hint;
      if (_selectedSku?.minAmount != null && _selectedSku?.maxAmount != null) {
        hint =
            '\$${_selectedSku!.minAmount!.toStringAsFixed(0)} - \$${_selectedSku!.maxAmount!.toStringAsFixed(0)}';
      }

      return _buildInputGroup(
        label: 'Amount',
        controller: _amountController,
        hint: hint ?? 'Enter amount',
        keyboardType: TextInputType.number,
        prefixIcon: Icons.attach_money,
        isDark: isDark,
        helperText: hint != null ? 'Enter amount between $hint' : null,
      );
    }
  }

  Widget _buildInputGroup({
    required String label,
    required TextEditingController controller,
    required String hint,
    required bool isDark,
    TextInputType? keyboardType,
    IconData? prefixIcon,
    String? helperText,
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
      ],
    );
  }
}
