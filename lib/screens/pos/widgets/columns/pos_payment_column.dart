/*
  Author Name: Harsh Master
  File Name: pos_payment_column
  Description: Right column widget for POS screen showing payment methods, customer input and actions
*/

import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:tillmate/constants/colors.dart';
import 'package:tillmate/l10n/app_localizations.dart';
import 'package:tillmate/screens/pos/utils/pos_layout_config.dart';
import 'package:tillmate/screens/pos/widgets/add_customer_bottom_sheet.dart';
import 'package:tillmate/utils/get_theme_color.dart';
import 'package:tillmate/utils/is_dark.dart';

class POSPaymentColumn extends StatefulWidget {
  final double grandTotal;
  final Map<String, dynamic>? selectedCustomer;
  final List<String> paymentOptions;
  final String? serverUrl;
  final String? token;
  final String? setupToken;
  final VoidCallback? onCheckout;
  final VoidCallback? onHold;
  final VoidCallback? onCancel;
  final Function(Map<String, dynamic>?)? onCustomerSelected;
  final Function(String)? onPaymentMethodChanged;
  final Function(String)? onReferenceChanged;
  /// When parent clears for new order, pass empty to reset the reference input.
  final String? initialReference;

  const POSPaymentColumn({
    Key? key,
    required this.grandTotal,
    this.selectedCustomer,
    this.initialReference,
    this.paymentOptions = const ['cash', 'card', 'credit_sale', 'wallet'],
    this.serverUrl,
    this.token,
    this.setupToken,
    this.onCheckout,
    this.onHold,
    this.onCancel,
    this.onCustomerSelected,
    this.onPaymentMethodChanged,
    this.onReferenceChanged,
  }) : super(key: key);

  @override
  State<POSPaymentColumn> createState() => _POSPaymentColumnState();
}

class _POSPaymentColumnState extends State<POSPaymentColumn> {
  String _selectedPaymentMethod = 'cash';
  final TextEditingController _customerController = TextEditingController();
  final TextEditingController _referenceController = TextEditingController();
  final FocusNode _customerFocusNode = FocusNode();
  final LayerLink _customerDropdownLink = LayerLink();
  OverlayEntry? _dropdownOverlay;
  Timer? _customerSearchDebounce;
  List<Map<String, dynamic>> _customerSuggestions = [];
  bool _showCustomerSuggestions = false;
  bool _isSearchingCustomers = false;

  @override
  void initState() {
    super.initState();
    _initPaymentMethod();
    if (widget.selectedCustomer != null) {
      _customerController.text = widget.selectedCustomer!['name'] ?? '';
    }
    if (widget.initialReference != null) {
      _referenceController.text = widget.initialReference!;
    }
    _customerFocusNode.addListener(_onCustomerFocusChange);
  }

  void _onCustomerFocusChange() {
    if (!_customerFocusNode.hasFocus && mounted) {
      Future.delayed(const Duration(milliseconds: 200), () {
        if (mounted) _hideDropdown();
      });
    }
  }

  void _hideDropdown() {
    _dropdownOverlay?.remove();
    _dropdownOverlay = null;
    if (mounted) setState(() {
      _showCustomerSuggestions = false;
      _isSearchingCustomers = false;
    });
  }

  void _showDropdown(BuildContext context, bool isDark, {bool isLoading = false}) {
    _dropdownOverlay?.remove();
    final minWidth = _getCustomerInputWidth(context);
    _dropdownOverlay = OverlayEntry(
      builder: (context) => CompositedTransformFollower(
        link: _customerDropdownLink,
        showWhenUnlinked: false,
        offset: const Offset(0, 52),
        child: Align(
          alignment: Alignment.topLeft,
          child: Material(
            elevation: 24,
            borderRadius: BorderRadius.circular(8),
            child: IntrinsicWidth(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minWidth: minWidth,
                  maxHeight: 200,
                ),
                child: Container(
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.greyscaleColor[700] : Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isDark
                          ? AppColors.greyscaleColor[600]!
                          : AppColors.greyscaleColor[200]!,
                    ),
                  ),
                  child: isLoading
                    ? SizedBox(
                        width: minWidth,
                        height: 56,
                        child: Center(
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        ),
                      )
                    : SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: _customerSuggestions.map((customer) {
                          return ListTile(
                            dense: true,
                            title: Text(
                              customer['name'] ?? '',
                              style: TextStyle(
                                fontSize: 14,
                                color: isDark ? Colors.white : AppColors.greyscaleColor[900],
                              ),
                            ),
                            subtitle: (customer['phone_number'] ?? customer['email'] ?? '').toString().isNotEmpty
                                ? Text(
                                    (customer['phone_number'] ?? customer['email'] ?? '').toString(),
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppColors.greyscaleColor[400],
                                    ),
                                  )
                                : null,
                            onTap: () => _selectCustomer(customer),
                          );
                        }).toList(),
                      ),
                    ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    Overlay.of(context).insert(_dropdownOverlay!);
  }

  double _getCustomerInputWidth(BuildContext context) {
    return MediaQuery.of(context).size.width * 0.25;
  }

  @override
  void didUpdateWidget(POSPaymentColumn oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedCustomer != oldWidget.selectedCustomer) {
      _customerController.text = widget.selectedCustomer?['name'] ?? '';
    }
    if (widget.initialReference != oldWidget.initialReference) {
      _referenceController.text = widget.initialReference ?? '';
    }
  }

  void _onCustomerSearchChanged(BuildContext context, String query, bool isDark) {
    _customerSearchDebounce?.cancel();
    if (query.trim().isEmpty) {
      _hideDropdown();
      return;
    }
    _customerSearchDebounce = Timer(const Duration(milliseconds: 500), () {
      _searchCustomers(context, query, isDark);
    });
  }

  Future<void> _searchCustomers(BuildContext context, String query, bool isDark) async {
    if (widget.serverUrl == null || widget.setupToken == null) return;
    if (query.trim().isEmpty) {
      _hideDropdown();
      return;
    }

    if (mounted) {
      setState(() => _isSearchingCustomers = true);
      _showDropdown(context, isDark, isLoading: true);
    }

    try {
      final uri = Uri.parse('${widget.serverUrl}/customers/search').replace(
        queryParameters: {
          'token': widget.setupToken ?? '',
          'search': query.trim(),
        },
      );

      final response = await http.get(
        uri,
        headers: {
          'Authorization': 'Bearer ${widget.token}',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200 && mounted) {
        final data = jsonDecode(response.body);
        final suggestions = List<Map<String, dynamic>>.from(data['data'] ?? []);
        setState(() {
          _customerSuggestions = suggestions;
          _isSearchingCustomers = false;
        });
        if (mounted) {
          if (suggestions.isNotEmpty) {
            _showDropdown(context, isDark, isLoading: false);
          } else {
            _hideDropdown();
          }
        }
      } else if (mounted) {
        _hideDropdown();
      }
    } catch (e) {
      debugPrint('Error searching customers: $e');
      if (mounted) _hideDropdown();
    }
  }

  void _selectCustomer(Map<String, dynamic> customer) {
    setState(() => _customerController.text = customer['name'] ?? '');
    _hideDropdown();
    _customerFocusNode.unfocus();
    widget.onCustomerSelected?.call(customer);
  }

  void _clearCustomer() {
    setState(() => _customerController.clear());
    _hideDropdown();
    widget.onCustomerSelected?.call(null);
  }

  void _initPaymentMethod() {
    final options = widget.paymentOptions;
    if (options.contains('cash')) {
      _selectedPaymentMethod = 'cash';
    } else if (options.contains('card')) {
      _selectedPaymentMethod = 'card';
    } else if (options.contains('credit_sale')) {
      _selectedPaymentMethod = 'credit';
    } else if (options.contains('wallet')) {
      _selectedPaymentMethod = 'wallet';
    }
  }

  void _setPaymentMethod(String method) {
    setState(() {
      _selectedPaymentMethod = method;
    });
    widget.onPaymentMethodChanged?.call(method);
  }

  @override
  void dispose() {
    _customerSearchDebounce?.cancel();
    // Only remove overlay; do not call _hideDropdown() - it uses setState which is invalid during dispose
    _dropdownOverlay?.remove();
    _dropdownOverlay = null;
    _customerFocusNode.removeListener(_onCustomerFocusChange);
    _customerFocusNode.dispose();
    _customerController.dispose();
    _referenceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = useThemeMode(context, light: false, dark: true);
    final themeColor = getThemeColor(context);
    final loc = AppLocalizations.of(context);

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.greyscaleColor[800] : Colors.white,
        border: Border.all(
          color: isDark
              ? AppColors.greyscaleColor[700]!
              : AppColors.greyscaleColor[200]!,
        ),
        borderRadius: BorderRadius.circular(POSLayoutConfig.cardBorderRadius),
      ),
      child: Column(
        children: [
          // Header
          _buildHeader(context, isDark),

          // Scrollable Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Customer Input with Autocomplete
                  _buildSectionTitle(loc.customer, isDark),
                  const SizedBox(height: 8),
                  _buildCustomerInput(context, isDark, themeColor),

                  const SizedBox(height: 20),

                  // Reference Number
                  _buildSectionTitle(loc.posReferenceNumber, isDark),
                  const SizedBox(height: 8),
                  _buildReferenceInput(isDark, themeColor),

                  const SizedBox(height: 24),

                  // Payment Methods
                  _buildSectionTitle(loc.paymentMethod, isDark),
                  const SizedBox(height: 12),
                  _buildPaymentMethods(isDark, themeColor),
                ],
              ),
            ),
          ),

          // Action Buttons
          _buildActionButtons(isDark),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, bool isDark) {
    final loc = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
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
            loc.payment,
            style: TextStyle(
              fontFamily: 'Geist',
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : AppColors.greyscaleColor[900],
              letterSpacing: -0.36,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, bool isDark) {
    return Text(
      title,
      style: TextStyle(
        fontFamily: 'Geist',
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: isDark ? AppColors.greyscaleColor[300] : AppColors.greyscaleColor[600],
        letterSpacing: -0.13,
      ),
    );
  }

  Widget _buildCustomerInput(BuildContext context, bool isDark, dynamic themeColor) {
    final loc = AppLocalizations.of(context);
    return Row(
      children: [
        Expanded(
          child: CompositedTransformTarget(
            link: _customerDropdownLink,
            child: TextField(
              controller: _customerController,
              focusNode: _customerFocusNode,
              onChanged: (q) => _onCustomerSearchChanged(context, q, isDark),
              style: TextStyle(
                fontFamily: 'Geist',
                fontSize: 14,
                color: isDark ? Colors.white : AppColors.greyscaleColor[900],
              ),
              decoration: InputDecoration(
                hintText: loc.enterCustomerName,
                hintStyle: TextStyle(
                  color: AppColors.greyscaleColor[400],
                  fontSize: 14,
                ),
                prefixIcon: Icon(
                  Icons.person_outline,
                  size: 20,
                  color: AppColors.greyscaleColor[400],
                ),
                suffixIcon: ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _customerController,
                  builder: (context, value, child) {
                    return value.text.isNotEmpty
                        ? IconButton(
                            icon: Icon(Icons.clear, size: 18, color: AppColors.greyscaleColor[400]),
                            onPressed: _clearCustomer,
                          )
                        : const SizedBox.shrink();
                  },
                ),
                filled: true,
                fillColor: isDark ? AppColors.greyscaleColor[700] : Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(POSLayoutConfig.inputBorderRadius),
                  borderSide: BorderSide(
                    color: isDark
                        ? AppColors.greyscaleColor[600]!
                        : AppColors.greyscaleColor[200]!,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(POSLayoutConfig.inputBorderRadius),
                  borderSide: BorderSide(
                    color: isDark
                        ? AppColors.greyscaleColor[600]!
                        : AppColors.greyscaleColor[200]!,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(POSLayoutConfig.inputBorderRadius),
                  borderSide: BorderSide(
                    color: themeColor?.shade500 ?? const Color(0xFF2D71F8),
                    width: 2,
                  ),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        _buildAddCustomerButton(isDark),
      ],
    );
  }

  Widget _buildAddCustomerButton(bool isDark) {
    return SizedBox(
      width: 44,
      height: 44,
      child: OutlinedButton(
        onPressed: _showAddCustomerSheet,
        style: OutlinedButton.styleFrom(
          padding: EdgeInsets.zero,
          side: BorderSide(
            color: isDark ? AppColors.greyscaleColor[600]! : AppColors.greyscaleColor[200]!,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(POSLayoutConfig.inputBorderRadius),
          ),
          backgroundColor: isDark ? AppColors.greyscaleColor[700] : Colors.white,
        ),
        child: Icon(
          Icons.person_add_outlined,
          size: 20,
          color: const Color(0xFF2D71F8),
        ),
      ),
    );
  }

  Future<void> _showAddCustomerSheet() async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      barrierColor: Colors.black54,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: AddCustomerBottomSheet(
          serverUrl: widget.serverUrl,
          token: widget.token,
          setupToken: widget.setupToken,
        ),
      ),
    );
    if (result != null && mounted) {
      _selectCustomer(result);
    }
  }

  Widget _buildReferenceInput(bool isDark, dynamic themeColor) {
    final loc = AppLocalizations.of(context);
    return TextField(
      controller: _referenceController,
      onChanged: (value) => widget.onReferenceChanged?.call(value),
      style: TextStyle(
        fontFamily: 'Geist',
        fontSize: 14,
        color: isDark ? Colors.white : AppColors.greyscaleColor[900],
      ),
      decoration: InputDecoration(
        hintText: loc.posEnterReferenceOptional,
        hintStyle: TextStyle(
          color: AppColors.greyscaleColor[400],
          fontSize: 14,
        ),
        prefixIcon: Icon(
          FontAwesomeIcons.hashtag,
          size: 14,
          color: AppColors.greyscaleColor[400],
        ),
        filled: true,
        fillColor: isDark ? AppColors.greyscaleColor[700] : Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(POSLayoutConfig.inputBorderRadius),
          borderSide: BorderSide(
            color: isDark
                ? AppColors.greyscaleColor[600]!
                : AppColors.greyscaleColor[200]!,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(POSLayoutConfig.inputBorderRadius),
          borderSide: BorderSide(
            color: isDark
                ? AppColors.greyscaleColor[600]!
                : AppColors.greyscaleColor[200]!,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(POSLayoutConfig.inputBorderRadius),
          borderSide: BorderSide(
            color: themeColor?.shade500 ?? const Color(0xFF2D71F8),
            width: 2,
          ),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      ),
    );
  }

  Widget _buildPaymentMethods(bool isDark, dynamic themeColor) {
    final loc = AppLocalizations.of(context);
    final options = widget.paymentOptions;
    final hasCash = options.contains('cash');
    final hasCard = options.contains('card');
    final hasCredit = options.contains('credit_sale');
    final hasWallet = options.contains('wallet');

    final methods = <Map<String, dynamic>>[];
    if (hasCash) {
      methods.add({'id': 'cash', 'label': loc.cash, 'icon': FontAwesomeIcons.moneyBill});
    }
    if (hasCard) {
      methods.add({'id': 'card', 'label': loc.cardQR, 'icon': FontAwesomeIcons.creditCard});
    }
    if (hasCredit) {
      methods.add({'id': 'credit', 'label': loc.posCreditSale, 'icon': FontAwesomeIcons.clock});
    }
    if (hasWallet) {
      methods.add({'id': 'wallet', 'label': loc.posWallet, 'icon': FontAwesomeIcons.wallet});
    }

    // Default if nothing enabled
    if (methods.isEmpty) {
      methods.add({'id': 'cash', 'label': loc.cash, 'icon': FontAwesomeIcons.moneyBill});
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final buttonWidth = (constraints.maxWidth - 8) / 2;

        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: methods.map((method) {
            final isSelected = _selectedPaymentMethod == method['id'];
            return GestureDetector(
              onTap: () => _setPaymentMethod(method['id'] as String),
              child: Container(
                width: buttonWidth,
                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
                decoration: BoxDecoration(
                  color: isSelected
                      ? (themeColor?.shade500 ?? const Color(0xFF2D71F8)).withOpacity(0.1)
                      : (isDark ? AppColors.greyscaleColor[700] : Colors.white),
                  border: Border.all(
                    color: isSelected
                        ? (themeColor?.shade500 ?? const Color(0xFF2D71F8))
                        : (isDark
                            ? AppColors.greyscaleColor[600]!
                            : AppColors.greyscaleColor[200]!),
                    width: isSelected ? 2 : 1,
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      method['icon'] as IconData,
                      size: 18,
                      color: isSelected
                          ? (themeColor?.shade500 ?? const Color(0xFF2D71F8))
                          : (isDark ? AppColors.greyscaleColor[300] : AppColors.greyscaleColor[500]),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      method['label'] as String,
                      style: TextStyle(
                        fontFamily: 'Geist',
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: isSelected
                            ? (themeColor?.shade600 ?? const Color(0xFF2D71F8))
                            : (isDark ? AppColors.greyscaleColor[200] : AppColors.greyscaleColor[600]),
                        letterSpacing: -0.12,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildActionButtons(bool isDark) {
    final loc = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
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
          // Complete Sale Button
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: widget.onCheckout,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2D71F8),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: Text(
                loc.posCompleteSale,
                style: const TextStyle(
                  fontFamily: 'Geist',
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.16,
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Hold and Cancel Buttons
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 44,
                  child: OutlinedButton(
                    onPressed: widget.onHold,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.orange[600],
                      side: BorderSide(color: Colors.orange[300]!),
                      backgroundColor: Colors.orange[50],
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(
                      loc.hold,
                      style: const TextStyle(
                        fontFamily: 'Geist',
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: SizedBox(
                  height: 44,
                  child: OutlinedButton(
                    onPressed: widget.onCancel,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red[600],
                      side: BorderSide(color: Colors.red[300]!),
                      backgroundColor: Colors.red[50],
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(
                      loc.cancel,
                      style: const TextStyle(
                        fontFamily: 'Geist',
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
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

  // Expose selected payment method
  String get selectedPaymentMethod => _selectedPaymentMethod;
  String get referenceNumber => _referenceController.text;
}
