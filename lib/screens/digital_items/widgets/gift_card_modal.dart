/*
  Author Name: Harsh Master
  File Name: gift_card_modal
*/

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:tillmate/api/digital_items.dart';
import 'package:tillmate/constants/colors.dart';
import 'package:tillmate/constants/spacing.dart';
import 'package:tillmate/models/digital_item.dart';
import 'package:tillmate/utils/show_success_snack_bar.dart';
import 'package:tillmate/utils/currency_converter.dart';
import 'package:tillmate/l10n/app_localizations.dart';

class GiftCardModal extends StatefulWidget {
  final GiftCard giftCard;
  final WalletBalance? walletBalance;
  final String? token;

  const GiftCardModal({
    super.key,
    required this.giftCard,
    this.walletBalance,
    this.token,
  });

  @override
  State<GiftCardModal> createState() => _GiftCardModalState();
}

class _GiftCardModalState extends State<GiftCardModal> {
  final DigitalItemsAPI _api = DigitalItemsAPI();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();

  GiftCardVariant? _selectedVariant;
  bool _isSubmitting = false;
  bool _useCustomAmount = false;
  String? _amountError;
  double? _convertedJmdAmount;
  double? _jmdRate;
  bool _isConvertingCurrency = false;

  @override
  void initState() {
    super.initState();
    // Select first variant if available
    if (widget.giftCard.variants.isNotEmpty) {
      _selectedVariant = widget.giftCard.variants.first;
      // Set initial amount: use faceValue if fixed, otherwise minFaceValue for range
      if (_selectedVariant?.faceValue != null) {
        _amountController.text = _selectedVariant!.faceValue!.toStringAsFixed(2);
      } else if (_selectedVariant?.minFaceValue != null) {
        _amountController.text = _selectedVariant!.minFaceValue!.toStringAsFixed(2);
      }
    }

    // Add listener for amount validation
    _amountController.addListener(_validateAmount);

    // Convert initial amount to JMD
    _convertAmountToJmd();
  }

  @override
  void dispose() {
    _amountController.removeListener(_validateAmount);
    _emailController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _validateAmount() {
    if (!mounted) return;
    final loc = AppLocalizations.of(context);
    if (_useCustomAmount && _selectedVariant != null) {
      final amount = double.tryParse(_amountController.text) ?? 0;
      final min = _selectedVariant!.minFaceValue ?? 0;
      final max = _selectedVariant!.maxFaceValue ?? double.infinity;

      setState(() {
        if (amount < min) {
          _amountError = loc.digitalAmountMin('\$${min.toStringAsFixed(2)}');
        } else if (amount > max) {
          _amountError = loc.digitalAmountMax('\$${max.toStringAsFixed(2)}');
        } else {
          _amountError = null;
        }
      });
    } else {
      setState(() => _amountError = null);
    }

    // Convert to JMD when amount changes
    _convertAmountToJmd();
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
      debugPrint('[GiftCardModal] Error converting to JMD: $e');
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
    return _emailController.text.isNotEmpty &&
        _emailController.text.contains('@') &&
        _selectedVariant != null &&
        _getAmount() > 0 &&
        _amountError == null;
  }

  double _getAmount() {
    if (_useCustomAmount) {
      return double.tryParse(_amountController.text) ?? 0;
    }
    // For fixed denominations, use faceValue; for ranges, use minFaceValue as default
    if (_selectedVariant?.faceValue != null) {
      return _selectedVariant!.faceValue!;
    }
    // If faceValue is null (range card), use minFaceValue
    return _selectedVariant?.minFaceValue ?? 0;
  }

  Future<void> _addToCart() async {
    if (!_isFormValid || _isSubmitting) return;

    final loc = AppLocalizations.of(context);
    setState(() => _isSubmitting = true);

    final usdAmount = _getAmount();
    final variant = _selectedVariant!;

    try {
      // Convert USD to JMD using exchange rate API
      final conversion = await CurrencyConverter.convertUsdToJmd(usdAmount);

      // Return gift card data to POS screen for cart addition
      final cartItem = {
        'type': 'gift_card',
        'skuId': variant.skuId,
        'skuName': variant.productName ?? widget.giftCard.productName ?? loc.digitalGiftCardDefaultName,
        'productName': variant.productName ?? widget.giftCard.productName ?? loc.digitalGiftCardDefaultName,
        'amount': conversion.jmdAmount,  // JMD amount for display in cart
        'originalUsdAmount': conversion.usdAmount,  // Original USD amount
        'jmdRate': conversion.jmdRate,  // Exchange rate used
        'isFallbackRate': conversion.isFallback,  // Whether fallback rate was used
        'recipientEmail': _emailController.text,
        'minValue': variant.minFaceValue ?? variant.faceValue ?? usdAmount,
        'maxValue': variant.maxFaceValue ?? variant.faceValue ?? usdAmount,
        'allowDecimal': variant.minFaceValue != variant.maxFaceValue,
        'currency': 'USD',  // Original currency is always USD
        'displayCurrency': 'JMD',  // Display currency for cart
        'salesTax': variant.salesTax ?? 0,
        'deliveredAmount': variant.formattedDeliveredAmount,
        'imageUrl': widget.giftCard.imageUrl,
      };

      if (!mounted) return;
      Navigator.of(context).pop(cartItem);
    } catch (e) {
      debugPrint('[GiftCardModal] Error converting currency: $e');

      if (!mounted) return;

      // Show error and allow retry
      final loc = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(loc.digitalErrorConvertingCurrency(e.toString())),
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
      constraints: BoxConstraints(maxWidth: 480, maxHeight: screenHeight * 0.9),
      height: screenHeight * 0.9,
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
                  loc.digitalPurchaseGiftCardTitle,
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
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.kDefaultPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Gift Card Info
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Image
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: isDark
                              ? AppColors.greyscaleColor[700]
                              : AppColors.greyscaleColor[50],
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: widget.giftCard.imageUrl != null
                            ? Image.network(
                                widget.giftCard.imageUrl!,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) =>
                                    _buildPlaceholder(isDark),
                              )
                            : _buildPlaceholder(isDark),
                      ),
                      const SizedBox(width: 16),
                      // Info
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.giftCard.productName ?? loc.digitalGiftCardDefaultName,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w500,
                                color: isDark ? Colors.white : AppColors.textPrimary,
                              ),
                            ),
                            if (widget.giftCard.countryCode != null) ...[
                              const SizedBox(height: 4),
                              Text(
                                widget.giftCard.countryCode!,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.greyscaleColor[400],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  // Denomination Selection
                  if (widget.giftCard.variants.isNotEmpty) ...[
                    Text(
                      loc.digitalSelectAmount,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: isDark ? Colors.white : AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildDenominationGrid(isDark, loc),
                    const SizedBox(height: 24),
                  ],
                  // Custom Amount (if variant supports range)
                  if (_selectedVariant != null &&
                      _selectedVariant!.minFaceValue != null &&
                      _selectedVariant!.maxFaceValue != null &&
                      _selectedVariant!.minFaceValue != _selectedVariant!.maxFaceValue) ...[
                    Row(
                      children: [
                        Checkbox(
                          value: _useCustomAmount,
                          onChanged: (value) {
                            setState(() {
                              _useCustomAmount = value ?? false;
                              if (!_useCustomAmount) {
                                // Reset to faceValue if fixed, or minFaceValue if range
                                if (_selectedVariant?.faceValue != null) {
                                  _amountController.text =
                                      _selectedVariant!.faceValue!.toStringAsFixed(2);
                                } else if (_selectedVariant?.minFaceValue != null) {
                                  _amountController.text =
                                      _selectedVariant!.minFaceValue!.toStringAsFixed(2);
                                }
                              }
                            });
                            // Trigger conversion after toggling custom amount
                            _convertAmountToJmd();
                          },
                        ),
                        Text(
                          loc.digitalCustomAmount,
                          style: TextStyle(
                            color: isDark ? Colors.white : AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    if (_useCustomAmount) ...[
                      const SizedBox(height: 8),
                      _buildTextField(
                        controller: _amountController,
                        label: loc.digitalGiftCardAmountInRange(
                          '\$${_selectedVariant!.minFaceValue!.toStringAsFixed(0)} - \$${_selectedVariant!.maxFaceValue!.toStringAsFixed(0)}',
                        ),
                        keyboardType: TextInputType.number,
                        isDark: isDark,
                      ),
                      if (_amountError != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          _amountError!,
                          style: const TextStyle(
                            color: Colors.red,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ],
                    const SizedBox(height: 24),
                  ],
                  // Recipient Details
                  Text(
                    loc.digitalRecipientDetails,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: isDark ? Colors.white : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildTextField(
                    controller: _emailController,
                    label: loc.digitalRecipientEmail,
                    keyboardType: TextInputType.emailAddress,
                    isDark: isDark,
                    prefixIcon: Icons.email_outlined,
                  ),
                  // Delivered Amount Display
                  if (_convertedJmdAmount != null) ...[
                    const SizedBox(height: 24),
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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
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
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              else
                                Expanded(
                                  child: Text(
                                    '\$${_convertedJmdAmount!.toStringAsFixed(2)} JMD',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF2D71F8),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          if (_jmdRate != null) ...[
                            const SizedBox(height: 8),
                            Text(
                              loc.digitalExchangeRateLine(_jmdRate!.toStringAsFixed(2)),
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.greyscaleColor[400],
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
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
                // Add to Cart Button
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _isFormValid && !_isSubmitting
                        ? _addToCart
                        : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          _isFormValid ? const Color(0xFF2D71F8) : AppColors.greyscaleColor[300],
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
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : Text(
                            loc.digitalAddToCart,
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

  Widget _buildDenominationGrid(bool isDark, AppLocalizations loc) {
    // Get unique face values from variants
    final variants = widget.giftCard.variants;
    
    // Calculate optimal cross axis count based on screen width
    final screenWidth = MediaQuery.of(context).size.width;
    final padding = AppSpacing.kDefaultPadding * 2; // Left and right padding
    final availableWidth = screenWidth - padding;
    final cardMinWidth = 100.0;
    final spacing = 12.0;
    final crossAxisCount = ((availableWidth + spacing) / (cardMinWidth + spacing)).floor().clamp(2, 4);

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: spacing,
        mainAxisSpacing: spacing,
        childAspectRatio: 1.1, // Slightly taller than wide for better appearance
      ),
      itemCount: variants.length,
      itemBuilder: (context, index) {
        final variant = variants[index];
        final isSelected = _selectedVariant?.skuId == variant.skuId;
        // For display: use chargeAmount (faceValueInWalletCurrency) or fall back to faceValue/minFaceValue
        final chargeAmount = variant.chargeAmount ?? variant.faceValue ?? variant.minFaceValue ?? 0;

        return GestureDetector(
          onTap: () {
            setState(() {
              _selectedVariant = variant;
              if (!_useCustomAmount) {
                // Set amount based on variant type
                if (variant.faceValue != null) {
                  _amountController.text = variant.faceValue!.toStringAsFixed(2);
                } else if (variant.minFaceValue != null) {
                  _amountController.text = variant.minFaceValue!.toStringAsFixed(2);
                }
              }
            });
            // Trigger conversion after variant selection
            _convertAmountToJmd();
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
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
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  variant.currencyCode ?? 'USD',
                  style: TextStyle(
                    fontSize: 11,
                    color: isSelected
                        ? const Color(0xFF5E9EFC)
                        : AppColors.greyscaleColor[400],
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '\$${chargeAmount.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: isSelected
                        ? const Color(0xFF2D71F8)
                        : (isDark ? Colors.white : AppColors.textPrimary),
                  ),
                ),
                // Show sales tax if available
                if (variant.salesTax != null && variant.salesTax! > 0) ...[
                  const SizedBox(height: 4),
                  Text(
                    loc.digitalTaxLine('\$${variant.salesTax!.toStringAsFixed(2)}'),
                    style: TextStyle(
                      fontSize: 9,
                      color: isSelected
                          ? const Color(0xFF5E9EFC)
                          : AppColors.greyscaleColor[400],
                    ),
                  ),
                ],
                // Show delivered amount if different currency
                if (variant.formattedDeliveredAmount != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    loc.digitalDeliversLine(variant.formattedDeliveredAmount!),
                    style: TextStyle(
                      fontSize: 9,
                      color: isSelected
                          ? const Color(0xFF5E9EFC)
                          : AppColors.greyscaleColor[400],
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required bool isDark,
    TextInputType? keyboardType,
    IconData? prefixIcon,
    FocusNode? focusNode,
    Widget? suffixIcon,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      focusNode: focusNode,
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: prefixIcon != null
            ? Icon(
                prefixIcon,
                color: AppColors.greyscaleColor[400],
                size: 20,
              )
            : null,
        suffixIcon: suffixIcon != null
            ? Padding(
                padding: const EdgeInsets.all(12.0),
                child: suffixIcon,
              )
            : null,
        filled: true,
        fillColor: isDark
            ? AppColors.greyscaleColor[700]
            : AppColors.greyscaleColor[50],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(
            color: isDark
                ? AppColors.greyscaleColor[600]!
                : AppColors.greyscaleColor[200]!,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(
            color: isDark
                ? AppColors.greyscaleColor[600]!
                : AppColors.greyscaleColor[200]!,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(
            color: Color(0xFF2D71F8),
            width: 2,
          ),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
      ),
    );
  }

  Widget _buildPlaceholder(bool isDark) {
    return Center(
      child: Icon(
        Icons.card_giftcard,
        size: 32,
        color: AppColors.greyscaleColor[isDark ? 500 : 300],
      ),
    );
  }
}

/// Modal for adding a new customer
class AddCustomerModal extends StatefulWidget {
  final String? token;
  final Function(Customer) onCustomerCreated;

  const AddCustomerModal({
    super.key,
    this.token,
    required this.onCustomerCreated,
  });

  @override
  State<AddCustomerModal> createState() => _AddCustomerModalState();
}

class _AddCustomerModalState extends State<AddCustomerModal> {
  final DigitalItemsAPI _api = DigitalItemsAPI();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();

  List<CustomerGroup> _customerGroups = [];
  CustomerGroup? _selectedGroup;
  bool _isLoading = true;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadCustomerGroups();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  Future<void> _loadCustomerGroups() async {
    try {
      final groups = await _api.getCustomerGroups(token: widget.token);
      if (mounted) {
        setState(() {
          _customerGroups = groups;
          if (groups.isNotEmpty) {
            _selectedGroup = groups.first;
          }
          _isLoading = false;
        });
      }
    } catch (e) {
      print('[AddCustomerModal] Error loading customer groups: $e');
      if (mounted) {
        final loc = AppLocalizations.of(context);
        setState(() {
          _isLoading = false;
          _errorMessage = loc.digitalFailedLoadCustomerGroups;
        });
      }
    }
  }

  bool get _isFormValid {
    return _nameController.text.isNotEmpty &&
        _phoneController.text.isNotEmpty &&
        _selectedGroup != null;
  }

  Future<void> _createCustomer() async {
    if (!_isFormValid || _isSubmitting) return;

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    final result = await _api.createCustomer(
      token: widget.token,
      name: _nameController.text.trim(),
      phoneNumber: _phoneController.text.trim(),
      customerGroupId: _selectedGroup!.id,
      email: _emailController.text.trim(),
      address: _addressController.text.trim(),
      city: _cityController.text.trim(),
    );

    setState(() => _isSubmitting = false);

    if (result['success'] == true && result['customer'] != null) {
      if (mounted) {
        final loc = AppLocalizations.of(context);
        showSnackBar(loc.digitalCustomerCreatedSuccess, context);
        widget.onCustomerCreated(result['customer'] as Customer);
        Navigator.of(context).pop();
      }
    } else {
      if (mounted) {
        final loc = AppLocalizations.of(context);
        setState(() {
          _errorMessage = result['message'] ?? loc.digitalFailedCreateCustomer;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenHeight = MediaQuery.of(context).size.height;
    final bottomPadding = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      constraints: BoxConstraints(maxWidth: 420, maxHeight: screenHeight * 0.75),
      height: screenHeight * 0.75,
      padding: EdgeInsets.only(bottom: bottomPadding),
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
                  loc.digitalAddCustomerTitle,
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
                        if (_errorMessage != null) ...[
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.red.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.error_outline, color: Colors.red, size: 20),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _errorMessage!,
                                    style: const TextStyle(color: Colors.red, fontSize: 14),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                        // Customer Group Dropdown
                        Text(
                          loc.digitalCustomerGroupRequired,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: isDark ? Colors.white : AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.greyscaleColor[700]
                                : AppColors.greyscaleColor[50],
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isDark
                                  ? AppColors.greyscaleColor[600]!
                                  : AppColors.greyscaleColor[200]!,
                            ),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<CustomerGroup>(
                              value: _selectedGroup,
                              isExpanded: true,
                              hint: Text(
                                loc.digitalSelectCustomerGroupHint,
                                style: TextStyle(color: AppColors.greyscaleColor[400]),
                              ),
                              dropdownColor: isDark
                                  ? AppColors.greyscaleColor[700]
                                  : Colors.white,
                              items: _customerGroups.map((group) {
                                return DropdownMenuItem<CustomerGroup>(
                                  value: group,
                                  child: Text(
                                    group.name,
                                    style: TextStyle(
                                      color: isDark ? Colors.white : AppColors.textPrimary,
                                    ),
                                  ),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() => _selectedGroup = value);
                              },
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        // Name
                        _buildInputField(
                          controller: _nameController,
                          label: loc.digitalCustomerNameRequired,
                          isDark: isDark,
                          prefixIcon: Icons.person_outline,
                        ),
                        const SizedBox(height: 16),
                        // Phone
                        _buildInputField(
                          controller: _phoneController,
                          label: loc.digitalPhoneRequired,
                          isDark: isDark,
                          prefixIcon: Icons.phone_outlined,
                          keyboardType: TextInputType.phone,
                        ),
                        const SizedBox(height: 16),
                        // Email (optional)
                        _buildInputField(
                          controller: _emailController,
                          label: loc.digitalEmailOptional,
                          isDark: isDark,
                          prefixIcon: Icons.email_outlined,
                          keyboardType: TextInputType.emailAddress,
                        ),
                        const SizedBox(height: 16),
                        // Address (optional)
                        _buildInputField(
                          controller: _addressController,
                          label: loc.digitalAddressOptional,
                          isDark: isDark,
                          prefixIcon: Icons.location_on_outlined,
                        ),
                        const SizedBox(height: 16),
                        // City (optional)
                        _buildInputField(
                          controller: _cityController,
                          label: loc.digitalCityOptional,
                          isDark: isDark,
                          prefixIcon: Icons.location_city_outlined,
                        ),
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
            child: SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _isFormValid && !_isSubmitting ? _createCustomer : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      _isFormValid ? const Color(0xFF2D71F8) : AppColors.greyscaleColor[300],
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
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : Text(
                        loc.digitalAddCustomerButton,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required bool isDark,
    IconData? prefixIcon,
    TextInputType? keyboardType,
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
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            prefixIcon: prefixIcon != null
                ? Icon(
                    prefixIcon,
                    color: AppColors.greyscaleColor[400],
                    size: 20,
                  )
                : null,
            filled: true,
            fillColor: isDark
                ? AppColors.greyscaleColor[700]
                : AppColors.greyscaleColor[50],
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(
                color: isDark
                    ? AppColors.greyscaleColor[600]!
                    : AppColors.greyscaleColor[200]!,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(
                color: isDark
                    ? AppColors.greyscaleColor[600]!
                    : AppColors.greyscaleColor[200]!,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(
                color: Color(0xFF2D71F8),
                width: 2,
              ),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
          ),
        ),
      ],
    );
  }
}
