/*
  Author Name: Harsh Master
  File Name: gift_card_modal
*/

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:salepro/api/digital_items.dart';
import 'package:salepro/constants/colors.dart';
import 'package:salepro/constants/spacing.dart';
import 'package:salepro/models/digital_item.dart';
import 'package:salepro/utils/show_success_snack_bar.dart';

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
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();

  GiftCardVariant? _selectedVariant;
  bool _isSubmitting = false;
  bool _useCustomAmount = false;

  // Customer search state
  List<Customer> _customerResults = [];
  bool _isSearchingCustomers = false;
  bool _showCustomerDropdown = false;
  Customer? _selectedCustomer;
  Timer? _searchDebounce;
  final FocusNode _nameFocusNode = FocusNode();
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;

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

    // Setup customer search listener
    _nameController.addListener(_onNameChanged);
    _nameFocusNode.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _removeOverlay();
    _nameController.removeListener(_onNameChanged);
    _nameFocusNode.removeListener(_onFocusChange);
    _nameController.dispose();
    _emailController.dispose();
    _amountController.dispose();
    _nameFocusNode.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    if (!_nameFocusNode.hasFocus) {
      // Delay to allow tap on dropdown item
      Future.delayed(const Duration(milliseconds: 200), () {
        if (mounted && !_nameFocusNode.hasFocus) {
          _removeOverlay();
          setState(() {
            _showCustomerDropdown = false;
          });
        }
      });
    } else {
      // Only show dropdown if we have results and no customer is selected
      if (_customerResults.isNotEmpty && _selectedCustomer == null) {
        _showOverlay();
      }
    }
  }

  void _onNameChanged() {
    final query = _nameController.text.trim();

    // Clear selected customer when text changes manually
    if (_selectedCustomer != null && _nameController.text != _selectedCustomer!.name) {
      setState(() {
        _selectedCustomer = null;
      });
    }

    // If a customer is selected and text matches, don't show dropdown
    if (_selectedCustomer != null && _nameController.text == _selectedCustomer!.name) {
      _removeOverlay();
      setState(() {
        _showCustomerDropdown = false;
        _customerResults = [];
      });
      return;
    }

    // Debounce search
    _searchDebounce?.cancel();
    if (query.length >= 2) {
      _searchDebounce = Timer(const Duration(milliseconds: 300), () {
        _searchCustomers(query);
      });
    } else {
      _removeOverlay();
      setState(() {
        _customerResults = [];
        _showCustomerDropdown = false;
      });
    }
  }

  Future<void> _searchCustomers(String query) async {
    if (!mounted) return;

    setState(() => _isSearchingCustomers = true);

    try {
      final customers = await _api.searchCustomers(token: widget.token, query: query);
      if (mounted) {
        setState(() {
          _customerResults = customers;
          _showCustomerDropdown = customers.isNotEmpty;
          _isSearchingCustomers = false;
        });
        if (_showCustomerDropdown) {
          _showOverlay();
        } else {
          _removeOverlay();
        }
      }
    } catch (e) {
      print('[GiftCardModal] Error searching customers: $e');
      if (mounted) {
        setState(() {
          _isSearchingCustomers = false;
          _showCustomerDropdown = false;
        });
        _removeOverlay();
      }
    }
  }

  void _selectCustomer(Customer customer) {
    // Remove overlay immediately
    _removeOverlay();
    
    // Unfocus the text field to prevent dropdown from showing again
    _nameFocusNode.unfocus();
    
    setState(() {
      _selectedCustomer = customer;
      _nameController.text = customer.name;
      if (customer.email != null && customer.email!.isNotEmpty) {
        _emailController.text = customer.email!;
      }
      _showCustomerDropdown = false;
      _customerResults = [];
      _isSearchingCustomers = false;
    });
    
    // Cancel any pending search
    _searchDebounce?.cancel();
  }

  void _showOverlay() {
    _removeOverlay();
    _overlayEntry = _createOverlayEntry();
    Overlay.of(context).insert(_overlayEntry!);
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  OverlayEntry _createOverlayEntry() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final renderBox = context.findRenderObject() as RenderBox?;
    final size = renderBox?.size ?? Size.zero;

    return OverlayEntry(
      builder: (context) => Positioned(
        width: size.width - (AppSpacing.kDefaultPadding * 2),
        child: CompositedTransformFollower(
          link: _layerLink,
          showWhenUnlinked: false,
          offset: const Offset(0, 48),
          child: Material(
            elevation: 4,
            borderRadius: BorderRadius.circular(8),
            color: isDark ? AppColors.greyscaleColor[700] : Colors.white,
            child: Container(
              constraints: const BoxConstraints(maxHeight: 200),
              decoration: BoxDecoration(
                border: Border.all(
                  color: isDark
                      ? AppColors.greyscaleColor[600]!
                      : AppColors.greyscaleColor[200]!,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: ListView.builder(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                itemCount: _customerResults.length,
                itemBuilder: (context, index) {
                  final customer = _customerResults[index];
                  return InkWell(
                    onTap: () => _selectCustomer(customer),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            customer.name,
                            style: TextStyle(
                              fontWeight: FontWeight.w500,
                              color: isDark ? Colors.white : AppColors.textPrimary,
                            ),
                          ),
                          if (customer.phoneNumber != null) ...[
                            const SizedBox(height: 2),
                            Text(
                              customer.phoneNumber!,
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.greyscaleColor[400],
                              ),
                            ),
                          ],
                          if (customer.email != null) ...[
                            const SizedBox(height: 2),
                            Text(
                              customer.email!,
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.greyscaleColor[400],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showAddCustomerModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AddCustomerModal(
        token: widget.token,
        onCustomerCreated: (customer) {
          _selectCustomer(customer);
        },
      ),
    );
  }

  bool get _isFormValid {
    return _nameController.text.isNotEmpty &&
        _emailController.text.isNotEmpty &&
        _emailController.text.contains('@') &&
        _selectedVariant != null &&
        _getAmount() > 0;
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

  Future<void> _purchaseGiftCard() async {
    if (!_isFormValid || _isSubmitting) return;

    final amount = _getAmount();
    final balance = widget.walletBalance?.balance ?? 0;

    if (amount > balance) {
      showSnackBar('Insufficient wallet balance', context, type: 'error');
      return;
    }

    setState(() => _isSubmitting = true);

    final variant = _selectedVariant!;
    final result = await _api.purchaseGiftCard(
      token: widget.token,
      skuId: variant.skuId!,
      skuName: variant.productName ?? widget.giftCard.productName ?? 'Gift Card',
      amount: amount,
      recipientName: _nameController.text,
      recipientEmail: _emailController.text,
      minValue: variant.minFaceValue ?? variant.faceValue ?? amount,
      maxValue: variant.maxFaceValue ?? variant.faceValue ?? amount,
      allowDecimal: variant.minFaceValue != variant.maxFaceValue,
      currency: variant.currencyCode ?? 'USD',
      customerId: _selectedCustomer?.id,
    );

    setState(() => _isSubmitting = false);

    if (result.success) {
      if (mounted) {
        showSnackBar('Gift card purchased successfully!', context);
        Navigator.of(context).pop();
      }
    } else {
      if (mounted) {
        showSnackBar(result.message.isNotEmpty ? result.message : 'Failed to purchase gift card', context,
            type: 'error');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenHeight = MediaQuery.of(context).size.height;

    return Container(
      height: screenHeight * 0.9,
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
                  'Purchase Gift Card',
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
                              widget.giftCard.productName ?? 'Gift Card',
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
                      'Select Amount',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: isDark ? Colors.white : AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildDenominationGrid(isDark),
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
                          },
                        ),
                        Text(
                          'Custom Amount',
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
                        label:
                            'Amount (\$${_selectedVariant!.minFaceValue!.toStringAsFixed(0)} - \$${_selectedVariant!.maxFaceValue!.toStringAsFixed(0)})',
                        keyboardType: TextInputType.number,
                        isDark: isDark,
                      ),
                    ],
                    const SizedBox(height: 24),
                  ],
                  // Recipient Details
                  Text(
                    'Recipient Details',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: isDark ? Colors.white : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Recipient Name with autocomplete and add button
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: CompositedTransformTarget(
                          link: _layerLink,
                          child: _buildTextField(
                            controller: _nameController,
                            label: 'Recipient Name',
                            isDark: isDark,
                            prefixIcon: Icons.person_outline,
                            focusNode: _nameFocusNode,
                            suffixIcon: _isSearchingCustomers
                                ? SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        AppColors.greyscaleColor[400]!,
                                      ),
                                    ),
                                  )
                                : (_selectedCustomer != null
                                    ? Icon(
                                        Icons.check_circle,
                                        color: Colors.green,
                                        size: 20,
                                      )
                                    : null),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Add Customer Button
                      GestureDetector(
                        onTap: _showAddCustomerModal,
                        child: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: const Color(0xFF2D71F8),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.add,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildTextField(
                    controller: _emailController,
                    label: 'Recipient Email',
                    keyboardType: TextInputType.emailAddress,
                    isDark: isDark,
                    prefixIcon: Icons.email_outlined,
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
                // Purchase Button
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _isFormValid && !_isSubmitting
                        ? _purchaseGiftCard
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
                            'Pay \$${_getAmount().toStringAsFixed(2)}',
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

  Widget _buildDenominationGrid(bool isDark) {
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
                    'Tax: \$${variant.salesTax!.toStringAsFixed(2)}',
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
                    'Delivers: ${variant.formattedDeliveredAmount}',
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
        setState(() {
          _isLoading = false;
          _errorMessage = 'Failed to load customer groups';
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
        showSnackBar('Customer created successfully', context);
        widget.onCustomerCreated(result['customer'] as Customer);
        Navigator.of(context).pop();
      }
    } else {
      if (mounted) {
        setState(() {
          _errorMessage = result['message'] ?? 'Failed to create customer';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenHeight = MediaQuery.of(context).size.height;
    final bottomPadding = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      height: screenHeight * 0.75,
      padding: EdgeInsets.only(bottom: bottomPadding),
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
                  'Add Customer',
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
                          'Customer Group *',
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
                                'Select Customer Group',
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
                          label: 'Customer Name *',
                          isDark: isDark,
                          prefixIcon: Icons.person_outline,
                        ),
                        const SizedBox(height: 16),
                        // Phone
                        _buildInputField(
                          controller: _phoneController,
                          label: 'Phone Number *',
                          isDark: isDark,
                          prefixIcon: Icons.phone_outlined,
                          keyboardType: TextInputType.phone,
                        ),
                        const SizedBox(height: 16),
                        // Email (optional)
                        _buildInputField(
                          controller: _emailController,
                          label: 'Email (Optional)',
                          isDark: isDark,
                          prefixIcon: Icons.email_outlined,
                          keyboardType: TextInputType.emailAddress,
                        ),
                        const SizedBox(height: 16),
                        // Address (optional)
                        _buildInputField(
                          controller: _addressController,
                          label: 'Address (Optional)',
                          isDark: isDark,
                          prefixIcon: Icons.location_on_outlined,
                        ),
                        const SizedBox(height: 16),
                        // City (optional)
                        _buildInputField(
                          controller: _cityController,
                          label: 'City (Optional)',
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
                    : const Text(
                        'Add Customer',
                        style: TextStyle(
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
