/*
  Author Name: Harsh Master
  File Name: pos_screen
*/

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';
import 'package:tillmate/screens/pos/widgets/barcode_scanner_popup.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:tillmate/providers/common_data_provider.dart';
import 'package:tillmate/api/client.dart';
import 'package:tillmate/api/business_settings.dart';
import 'package:tillmate/constants/colors.dart';
import 'package:tillmate/constants/keys.dart';
import 'package:tillmate/constants/spacing.dart';
import 'package:tillmate/screens/auth/login.dart';
import 'package:tillmate/screens/pos/layouts/pos_desktop_layout.dart';
import 'package:tillmate/screens/pos/layouts/pos_mobile_layout.dart';
import 'package:tillmate/screens/pos/utils/pos_layout_config.dart';
import 'package:tillmate/screens/pos/widgets/cart_bottom_sheet.dart';
import 'package:tillmate/screens/pos/widgets/card_payment_modal.dart';
import 'package:tillmate/screens/pos/widgets/cash_payment_modal.dart';
import 'package:tillmate/screens/pos/widgets/checkout_bottom_sheet.dart';
import 'package:tillmate/screens/pos/widgets/pos_bottom_bar.dart';
import 'package:tillmate/screens/pos/widgets/qr_payment_modal.dart';
import 'package:tillmate/screens/pos/widgets/pos_menu_drawer.dart';
import 'package:tillmate/screens/pos/widgets/recent_transactions_modal.dart';
import 'package:tillmate/screens/pos/widgets/cash_register_details_modal.dart';
import 'package:tillmate/screens/pos/widgets/today_sale_profit_modal.dart';
import 'package:tillmate/screens/pos/widgets/sale_success_modal.dart';
import 'package:tillmate/screens/pos/widgets/markup_modal.dart';
import 'package:tillmate/screens/digital_items/widgets/gift_card_modal.dart';
import 'package:tillmate/screens/digital_items/widgets/topup_modal.dart';
import 'package:tillmate/models/digital_item.dart';
import 'package:tillmate/api/digital_items.dart';
import 'package:tillmate/utils/get_theme_color.dart';
import 'package:tillmate/utils/is_dark.dart';
import 'package:tillmate/utils/pos_layout_utils.dart';
import 'package:tillmate/l10n/app_localizations.dart';
import 'package:tillmate/widgets/custom_view_screen.dart';
import 'package:tillmate/widgets/drawer.dart';
import 'package:tillmate/widgets/language_switch_button.dart';
import 'package:tillmate/widgets/pos_menu_button.dart';
import 'package:tillmate/widgets/profile_menu_button.dart';
import 'package:shared_preferences/shared_preferences.dart';

class POSScreen extends StatefulWidget {
  const POSScreen({super.key});

  @override
  State<POSScreen> createState() => _POSScreenState();
}

class _POSScreenState extends State<POSScreen> with SingleTickerProviderStateMixin {
  // Controllers
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _digitalItemsSearchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late TabController _tabController;

  // State
  bool _isLoading = true;
  bool _isLoadingMore = false;
  String? _token;        // Bearer token for Authorization header
  String? _setupToken;   // Token for query parameter
  String? _serverUrl;

  // Data
  List<Map<String, dynamic>> _products = [];
  List<Map<String, dynamic>> _categories = [];
  List<Map<String, dynamic>> _cart = [];
  List<Map<String, dynamic>> _giftCards = [];
  List<Map<String, dynamic>> _topupProducts = [];
  Map<String, dynamic>? _selectedCategory;
  int _currentPage = 1;
  bool _hasNextPage = true;
  String _activeTab = 'featured'; // 'featured', 'categories', 'digital'
  String _digitalSubTab = 'topups'; // 'topups', 'gift-cards'
  bool _isViewingCategoryProducts = false; // true when showing products from a category
  bool _isLoadingCategoryProducts = false; // true while loading products for a category
  bool _isLoadingDigitalItems = false; // true while loading gift cards/topups
  bool _isSearchingByBarcode = false; // true while finding product after scan
  String _digitalItemsSearch = ''; // search query for digital items
  final ValueNotifier<bool> _scanLoadingNotifier = ValueNotifier<bool>(false);

  // Totals
  double _subtotal = 0.0;
  double _discount = 0.0;
  double _tax = 0.0;
  double _grandTotal = 0.0;

  // Settings
  Map<String, dynamic> _posSettings = {};
  Map<String, dynamic>? _selectedCustomer;
  String _orderNumber = '';
  int? _restoredHeldSaleId; // Track restored held transaction to delete on completion

  // POS Header Selections
  int? _selectedWarehouseId;
  int? _selectedCashierId;
  int? _selectedCurrencyId;
  List<BusinessCurrency> _currencies = [];

  // Desktop payment state
  String _selectedPaymentMethod = 'cash';
  String _referenceNumber = '';

  // Debounce timer for digital items search
  Timer? _digitalItemsSearchDebounce;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(_onTabChanged);
    _scrollController.addListener(_onScroll);
    _generateOrderNumber();
    // Defer initial load until after the first frame so the route is fully pushed
    // and mounted. Prevents setState-during-build or restart when opening POS from top bar.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _loadToken();
    });
  }

  void _generateOrderNumber() {
    final now = DateTime.now();
    _orderNumber = 'ORD-${now.day}${now.month}${now.hour}${now.minute}';
  }

  Future<void> _loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString(AppKeys.loginKey);
    _setupToken = prefs.getString(AppKeys.saleproSetupToken);
    _serverUrl = prefs.getString(AppKeys.saleproInstallURL) ?? defaultApiURL;

    debugPrint('POS: Bearer Token - ${_token != null && _token!.isNotEmpty ? "Present (${_token!.substring(0, _token!.length > 10 ? 10 : _token!.length)}...)" : "MISSING"}');
    debugPrint('POS: Setup Token - ${_setupToken != null && _setupToken!.isNotEmpty ? "Present (${_setupToken!.substring(0, _setupToken!.length > 10 ? 10 : _setupToken!.length)}...)" : "MISSING"}');
    debugPrint('POS: Server URL - $_serverUrl');

    if (_setupToken == null || _setupToken!.isEmpty) {
      debugPrint('POS: ERROR - No setup token found! Please re-configure the app.');
      if (mounted) setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).posAuthenticationError),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 5),
          ),
        );
      }
      return;
    }

    await _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    if (!mounted) return;
    setState(() => _isLoading = true);

    await Future.wait([
      _loadCategories(),
      _loadProducts(),
      _loadPOSSettings(),
      _loadCurrencies(),
    ]);

    if (!mounted) return;
    setState(() => _isLoading = false);
  }

  Future<void> _loadCategories() async {
    try {
      final uri = Uri.parse('$_serverUrl/categories').replace(
        queryParameters: {
          'token': _setupToken ?? '',
          'paginate': 'false',
        },
      );

      debugPrint('POS: Loading categories - $uri');

      final response = await http.get(uri, headers: _buildHeaders());

      debugPrint('POS: Categories response status - ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['data'] != null && mounted) {
          setState(() {
            _categories = List<Map<String, dynamic>>.from(data['data']);
          });
          debugPrint('POS: Loaded ${_categories.length} categories');
          // Debug: Log first category to see available fields
          if (_categories.isNotEmpty) {
            debugPrint('POS: Category sample keys: ${_categories.first.keys.toList()}');
            debugPrint('POS: Category sample: ${_categories.first}');
          }
        }
      } else {
        debugPrint('POS: ERROR - Failed to load categories: ${response.body}');
      }
    } catch (e) {
      debugPrint('POS: ERROR - Exception loading categories: $e');
    }
  }

  Future<void> _loadProducts({bool loadMore = false}) async {
    if (loadMore && (_isLoadingMore || !_hasNextPage)) return;

    if (loadMore) {
      setState(() => _isLoadingMore = true);
    }

    try {
      final queryParams = <String, String>{
        'token': _setupToken ?? '',
        'paginate': 'true',
        'per_page': '20',
        'page': loadMore ? '${_currentPage + 1}' : '1',
      };

      if (_searchController.text.isNotEmpty) {
        queryParams['search'] = _searchController.text;
      }
      if (_selectedCategory != null) {
        queryParams['category_id'] = _selectedCategory!['id'].toString();
      }
      if (_activeTab == 'featured') {
        queryParams['featured'] = '1';
      }

      final uri = Uri.parse('$_serverUrl/products').replace(queryParameters: queryParams);
      debugPrint('POS: Loading products - $uri');

      final response = await http.get(uri, headers: _buildHeaders());

      debugPrint('POS: Products response status - ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final products = List<Map<String, dynamic>>.from(data['data'] ?? []);

        debugPrint('POS: Loaded ${products.length} products');

        // Debug: Log first product's tax-related fields to understand structure
        if (products.isNotEmpty) {
          final firstProduct = products.first;
          debugPrint('POS Product sample: ${firstProduct['name']}');
          debugPrint('POS Product tax fields: tax=${firstProduct['tax']}, tax_rate=${firstProduct['tax_rate']}, tax_id=${firstProduct['tax_id']}');
          debugPrint('POS Product all keys: ${firstProduct.keys.toList()}');
        }

        if (mounted) {
          setState(() {
            if (loadMore) {
              _products.addAll(products);
              _currentPage++;
            } else {
              _products = products;
              _currentPage = 1;
            }
            _hasNextPage = products.length >= 20;
            _isLoadingMore = false;
          });
        }
      } else {
        debugPrint('POS: ERROR - Failed to load products: ${response.statusCode}');
        debugPrint('POS: ERROR - Response: ${response.body}');
        if (mounted) setState(() => _isLoadingMore = false);
      }
    } catch (e, stackTrace) {
      debugPrint('POS: ERROR - Exception loading products: $e');
      debugPrint('POS: ERROR - Stack trace: $stackTrace');
      if (mounted) setState(() => _isLoadingMore = false);
    }
  }

  Future<void> _loadPOSSettings() async {
    try {
      final uri = Uri.parse('$_serverUrl/pos-setting').replace(
        queryParameters: {
          'token': _setupToken ?? '',
        },
      );

      debugPrint('POS: Loading POS settings - $uri');

      final response = await http.get(uri, headers: _buildHeaders());

      debugPrint('POS: POS settings response status - ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (mounted) {
          setState(() {
            _posSettings = data['data'] ?? {};
            // Initialize warehouse from POS settings
            if (_posSettings['warehouse_id'] != null) {
              _selectedWarehouseId = _posSettings['warehouse_id'] is int
                  ? _posSettings['warehouse_id']
                  : int.tryParse(_posSettings['warehouse_id'].toString());
            }
          });
        }
        // Debug: Log tax and discount related settings
        debugPrint('POS Settings: order_tax=${_posSettings['order_tax']}, discount=${_posSettings['discount']}, discount_type=${_posSettings['discount_type']}');
        debugPrint('POS Settings: All keys - ${_posSettings.keys.toList()}');
      } else {
        debugPrint('POS: ERROR - Failed to load POS settings: ${response.body}');
      }
    } catch (e) {
      debugPrint('POS: ERROR - Exception loading POS settings: $e');
    }
  }

  Future<void> _loadCurrencies() async {
    try {
      final response = await BusinessSettingsAPI.getBusinessSettings();
      if (response != null && mounted) {
        setState(() {
          _currencies = response.currencies;
          // Initialize selected currency from default or first available
          if (_selectedCurrencyId == null) {
            _selectedCurrencyId = response.defaultCurrencyId ??
                (_currencies.isNotEmpty ? _currencies.first.id : null);
          }
        });
        debugPrint('POS: Loaded ${_currencies.length} currencies');
        debugPrint('POS: Default currency ID - ${response.defaultCurrencyId}');
      }
    } catch (e) {
      debugPrint('POS: ERROR - Exception loading currencies: $e');
    }
  }

  Map<String, String> _buildHeaders() {
    return {
      'Authorization': 'Bearer $_token',
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };
  }

  void _onTabChanged() {
    if (_tabController.indexIsChanging) {
      setState(() {
        switch (_tabController.index) {
          case 0:
            _activeTab = 'featured';
            _selectedCategory = null;
            _isViewingCategoryProducts = false;
            break;
          case 1:
            _activeTab = 'categories';
            _selectedCategory = null;
            _isViewingCategoryProducts = false; // Reset to show category cards
            break;
          case 2:
            _activeTab = 'digital';
            _isViewingCategoryProducts = false;
            break;
        }
        _currentPage = 1;
        _hasNextPage = true;
      });

      // Load appropriate data based on active tab
      if (_activeTab == 'digital') {
        // Clear search when switching to digital tab
        _digitalItemsSearchController.clear();
        _digitalItemsSearch = '';
        // Load digital items (gift cards hidden)
        // _loadGiftCards();
        _loadTopupProducts();
      } else if (_activeTab == 'featured') {
        _loadProducts();
      }
      // For categories tab, we show category cards first (no products to load)
    }
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      _loadProducts(loadMore: true);
    }
  }

  void _onSearch(String value) {
    setState(() {
      _currentPage = 1;
      _hasNextPage = true;
    });
    _loadProducts();
  }

  void _onCategorySelected(Map<String, dynamic>? category) {
    setState(() {
      _selectedCategory = category;
      _currentPage = 1;
      _hasNextPage = true;
    });
    _loadProducts();
  }

  /// Called when a category card is tapped (in category cards grid)
  void _onCategoryCardTap(Map<String, dynamic> category) {
    setState(() {
      _selectedCategory = category;
      _isViewingCategoryProducts = true;
      _isLoadingCategoryProducts = true;
      _products = []; // Clear previous products
      _currentPage = 1;
      _hasNextPage = true;
    });
    _loadProductsForCategory();
  }

  /// Load products for a specific category (with loading state management)
  Future<void> _loadProductsForCategory() async {
    try {
      final queryParams = <String, String>{
        'token': _setupToken ?? '',
        'paginate': 'true',
        'per_page': '20',
        'page': '1',
      };

      if (_selectedCategory != null) {
        queryParams['category_id'] = _selectedCategory!['id'].toString();
      }

      final uri = Uri.parse('$_serverUrl/products').replace(queryParameters: queryParams);
      debugPrint('POS: Loading category products - $uri');

      final response = await http.get(uri, headers: _buildHeaders());

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final products = List<Map<String, dynamic>>.from(data['data'] ?? []);

        debugPrint('POS: Loaded ${products.length} products for category');

        if (mounted) {
          setState(() {
            _products = products;
            _currentPage = 1;
            _hasNextPage = products.length >= 20;
            _isLoadingCategoryProducts = false;
          });
        }
      } else {
        debugPrint('POS: ERROR - Failed to load category products: ${response.statusCode}');
        if (mounted) {
          setState(() => _isLoadingCategoryProducts = false);
        }
      }
    } catch (e) {
      debugPrint('POS: ERROR - Exception loading category products: $e');
      if (mounted) {
        setState(() => _isLoadingCategoryProducts = false);
      }
    }
  }

  /// Called when user taps breadcrumb to go back to categories
  void _onBackToCategories() {
    setState(() {
      _selectedCategory = null;
      _isViewingCategoryProducts = false;
      _products = []; // Clear products when going back to categories
    });
  }

  void _onDigitalSubTabChanged(String subTab) {
    setState(() {
      _digitalSubTab = subTab;
      // Just clear search when switching tabs (keep data)
      _digitalItemsSearchController.clear();
      _digitalItemsSearch = '';
      _digitalItemsSearchDebounce?.cancel();
    });
  }

  void _onDigitalItemsSearchChanged(String query) {
    // Cancel previous timer
    _digitalItemsSearchDebounce?.cancel();

    // Debounce search - wait 300ms for instant frontend filtering
    _digitalItemsSearchDebounce = Timer(const Duration(milliseconds: 300), () {
      if (mounted) {
        setState(() {
          _digitalItemsSearch = query.trim();
        });
      }
    });
  }

  Future<void> _loadGiftCards() async {
    setState(() => _isLoadingDigitalItems = true);
    try {
      final uri = Uri.parse('$_serverUrl/digital-items/gift-cards').replace(
        queryParameters: {
          'token': _setupToken ?? '',
          'page': '1',
        },
      );

      debugPrint('POS: Loading gift cards - $uri');
      final response = await http.get(uri, headers: _buildHeaders());

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _giftCards = List<Map<String, dynamic>>.from(data['giftCards'] ?? []);
        });
        debugPrint('POS: Loaded ${_giftCards.length} gift cards');
      }
    } catch (e) {
      debugPrint('POS: ERROR - Exception loading gift cards: $e');
    } finally {
      if (mounted) setState(() => _isLoadingDigitalItems = false);
    }
  }

  Future<void> _loadTopupProducts() async {
    setState(() => _isLoadingDigitalItems = true);
    try {
      // Use the same endpoint as the web POS (/ppn/topups equivalent for mobile API).
      // No country filter – load ALL products, then filter client-side on search
      // (same behaviour as web POS which loads all products in one shot).
      final uri = Uri.parse('$_serverUrl/digital-items/topups').replace(
        queryParameters: {
          'token': _setupToken ?? '',
        },
      );

      debugPrint('POS: Loading topup products - $uri');
      final response = await http.get(uri, headers: _buildHeaders());

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        // Handle multiple possible response keys (same as DigitalItemsAPI)
        List<dynamic> topupsJson;
        if (data is Map && data['topupProducts'] != null) {
          topupsJson = data['topupProducts'] as List;
        } else if (data is Map && data['products'] != null) {
          topupsJson = data['products'] as List;
        } else if (data is Map && data['data'] != null) {
          final d = data['data'];
          topupsJson = d is List ? d : [];
        } else if (data is List) {
          topupsJson = data;
        } else {
          topupsJson = [];
        }

        setState(() {
          _topupProducts = List<Map<String, dynamic>>.from(topupsJson);
        });
        debugPrint('POS: Loaded ${_topupProducts.length} topup products');
      }
    } catch (e) {
      debugPrint('POS: ERROR - Exception loading topup products: $e');
    } finally {
      if (mounted) setState(() => _isLoadingDigitalItems = false);
    }
  }

  /// Strip HTML tags from a string
  String _stripHtml(String? htmlString) {
    if (htmlString == null || htmlString.isEmpty) return '';

    // Remove HTML tags
    String stripped = htmlString.replaceAll(RegExp(r'<[^>]*>'), '');

    // Decode common HTML entities
    stripped = stripped
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('<br>', '\n')
        .replaceAll('<br/>', '\n')
        .replaceAll('<br />', '\n');

    return stripped.trim();
  }

  void _addToCart(Map<String, dynamic> product) {
    // Clean product name from HTML
    final cleanName = _stripHtml(product['name']?.toString());

    // Debug: Log product data
    debugPrint('POS: Adding product to cart - $cleanName');
    debugPrint('POS: Original name: ${product['name']}');
    debugPrint('POS: Image URL: ${product['image']}');
    debugPrint('POS: Product tax fields - tax: ${product['tax']}, tax_rate: ${product['tax_rate']}, tax_id: ${product['tax_id']}');
    debugPrint('POS: Full product data: $product');

    setState(() {
      final existingIndex = _cart.indexWhere((item) => item['id'] == product['id']);

      if (existingIndex >= 0) {
        _cart[existingIndex]['quantity'] = (_cart[existingIndex]['quantity'] ?? 1) + 1;
      } else {
        // Create a cleaned copy of the product
        final cleanProduct = {
          ...product,
          'name': cleanName,  // Use cleaned name
          'quantity': 1,
          'markup': 0.0,  // Per-unit markup, like web POS
        };
        _cart.add(cleanProduct);
      }
      _calculateTotals();
    });

    // Show compact top-right toast
    _showCartToast('$cleanName added to cart');
  }

  void _showCartToast(String message) {
    final overlay = Overlay.of(context);
    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (context) => _CartToast(
        message: message,
        onDismiss: () => entry.remove(),
      ),
    );
    overlay.insert(entry);
  }

  void _showErrorToast(String message) {
    final overlay = Overlay.of(context);
    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (context) => _ErrorToast(
        message: message,
        onDismiss: () => entry.remove(),
      ),
    );
    overlay.insert(entry);
  }

  void _updateCartItemQuantity(int index, int quantity) {
    setState(() {
      if (quantity <= 0) {
        _cart.removeAt(index);
      } else {
        _cart[index]['quantity'] = quantity;
      }
      _calculateTotals();
    });
  }

  void _updateCartItemMarkup(int index, double markup) {
    if (index < 0 || index >= _cart.length) return;
    setState(() {
      _cart[index]['markup'] = markup;
      _calculateTotals();
    });
  }

  void _showMarkupModal(int index) {
    final item = _cart[index];
    final name = item['name'] ?? 'Unknown Product';
    final currentMarkup = double.tryParse(item['markup']?.toString() ?? '0') ?? 0.0;

    showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: MarkupModal(
          productName: name,
          currentMarkup: currentMarkup,
          onSave: (markupAmount) {
            Navigator.pop(context);
            _updateCartItemMarkup(index, markupAmount);
          },
          onCancel: () => Navigator.pop(context),
        ),
      ),
    );
  }

  void _addDigitalItemToCart(Map<String, dynamic> digitalItem) {
    setState(() {
      // Add digital item to cart with quantity 1
      // Digital items are not stackable (each purchase is unique)
      // amount = JMD amount (for display)
      // originalUsdAmount = USD amount (for API)
      final jmdAmount = digitalItem['amount'] ?? 0;
      final usdAmount = digitalItem['originalUsdAmount'] ?? jmdAmount;
      final jmdRate = digitalItem['jmdRate'] ?? 157.49;
      final isFallbackRate = digitalItem['isFallbackRate'] ?? true;

      _cart.add({
        ...digitalItem,
        'quantity': 1,
        'markup': 0.0,
        'isDigitalItem': true,
        'id': 'digital_${DateTime.now().millisecondsSinceEpoch}', // Unique ID for each digital item
        'name': digitalItem['productName'] ?? 'Digital Item',
        'price': jmdAmount, // Display JMD amount in cart
        'originalUsdAmount': usdAmount, // Store USD amount for API
        'jmdRate': jmdRate, // Store exchange rate used
        'isFallbackRate': isFallbackRate, // Track if fallback was used
        'tax': digitalItem['salesTax'] ?? 0,
        'tax_rate': 0, // Tax already included in salesTax field
      });
      _calculateTotals();
    });

    // Show compact top-right toast with exchange rate info
    final itemType = digitalItem['type'] == 'gift_card' ? 'Gift card' : 'Mobile topup';
    final usdAmount = digitalItem['originalUsdAmount'] ?? digitalItem['amount'];
    final jmdAmount = digitalItem['amount'];
    final jmdRate = digitalItem['jmdRate'] ?? 157.49;
    final rateInfo = digitalItem['isFallbackRate'] == true ? '(fallback rate)' : '';

    debugPrint('[$itemType] Added to cart: \$${usdAmount.toStringAsFixed(2)} USD = \$${jmdAmount.toStringAsFixed(2)} JMD @ ${jmdRate.toStringAsFixed(2)} $rateInfo');

    _showCartToast('$itemType added to cart');
  }

  Future<void> _processDigitalItems(List<Map<String, dynamic>> digitalItems) async {
    final api = DigitalItemsAPI();

    for (final item in digitalItems) {
      try {
        if (item['type'] == 'gift_card') {
          // Process gift card purchase
          // Use customer name or default to "Customer"
          final recipientName = _selectedCustomer?['name'] ?? 'Customer';

          // Use original USD amount for API, not the JMD display amount
          final usdAmount = item['originalUsdAmount'] ?? item['amount'];

          debugPrint('[GiftCard] Processing: \$${usdAmount.toStringAsFixed(2)} USD (displayed as \$${item['amount'].toStringAsFixed(2)} JMD)');

          final result = await api.purchaseGiftCard(
            token: _setupToken,
            skuId: item['skuId'],
            skuName: item['skuName'] ?? item['productName'] ?? 'Gift Card',
            amount: usdAmount, // Send USD amount to API
            recipientName: recipientName,
            recipientEmail: item['recipientEmail'] ?? '',
            minValue: item['minValue'],
            maxValue: item['maxValue'],
            allowDecimal: item['allowDecimal'] ?? false,
            currency: 'USD', // Always USD for PPN
            customerId: _selectedCustomer?['id'],
          );

          if (!result.success) {
            debugPrint('Failed to purchase gift card: ${result.message}');
            // Show error but don't fail the entire transaction
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(AppLocalizations.of(context).posGiftCardPurchaseFailed(result.message ?? '')),
                  backgroundColor: Colors.orange,
                ),
              );
            }
          }
        } else if (item['type'] == 'topup') {
          // Process topup purchase
          // Use original USD amount for API, not the JMD display amount
          final usdAmount = item['originalUsdAmount'] ?? item['amount'];

          debugPrint('[Topup] Processing: \$${usdAmount.toStringAsFixed(2)} USD (displayed as \$${item['amount'].toStringAsFixed(2)} JMD)');

          final result = await api.sendTopup(
            token: _setupToken,
            skuId: item['skuId'],
            productId: item['productId'],
            productName: item['productName'] ?? 'Topup',
            mobileNumber: item['mobileNumber'] ?? '',
            email: item['recipientEmail'] ?? '',
            amount: usdAmount, // Send USD amount to API
            countryCode: item['countryCode'],
            minValue: item['minValue'],
            maxValue: item['maxValue'],
            currency: 'USD', // Always USD for PPN
          );

          if (!result.success) {
            debugPrint('Failed to send topup: ${result.message}');
            // Show error but don't fail the entire transaction
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(AppLocalizations.of(context).posMobileTopupFailed(result.message ?? '')),
                  backgroundColor: Colors.orange,
                ),
              );
            }
          }
        }
      } catch (e) {
        debugPrint('Error processing digital item: $e');
      }
    }
  }

  /// Handle barcode detection from scanner
  Future<void> _handleBarcodeDetected(String barcode) async {
    debugPrint('POS: Barcode detected - $barcode');

    if (barcode.isEmpty) {
      debugPrint('POS: Empty barcode');
      return;
    }

    // Show loading overlay while finding product
    _scanLoadingNotifier.value = true;
    try {
      await _searchProductByCode(barcode);
    } finally {
      _scanLoadingNotifier.value = false;
    }
  }

  /// Scan barcode and search for product
  Future<void> _scanBarcode() async {
    try {
      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (dialogContext) => ValueListenableBuilder<bool>(
            valueListenable: _scanLoadingNotifier,
            builder: (context, isLoading, child) {
              return WillPopScope(
                onWillPop: () async {
                  // Only allow closing if not loading
                  return !isLoading;
                },
                child: BarcodeScannerPopup(
                  onBarcodeDetected: _handleBarcodeDetected,
                  isLoading: isLoading,
                ),
              );
            },
          ),
        );
      }
    } catch (e) {
      _scanLoadingNotifier.value = false;
      debugPrint('POS: Error scanning barcode - $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).posFailedScanBarcode('$e')),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// Search for a product by barcode and add to cart.
  /// Uses paginate=true so the API returns POS format with full image URL (same as product list).
  Future<void> _searchProductByCode(String code) async {
    try {
      final uri = Uri.parse('$_serverUrl/products').replace(
        queryParameters: {
          'token': _setupToken ?? '',
          'search': code,
          'paginate': 'true',
          'per_page': '20',
          'page': '1',
        },
      );

      debugPrint('POS: Searching for product by code - $uri');

      final response = await http.get(uri, headers: _buildHeaders());

      debugPrint('POS: Product search response status - ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final products = List<Map<String, dynamic>>.from(data['data'] ?? []);

        debugPrint('POS: Search returned ${products.length} products');

        if (products.isEmpty) {
          debugPrint('POS: No product found with code - $code');
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(AppLocalizations.of(context).posNoProductWithBarcode(code)),
                backgroundColor: Colors.orange,
              ),
            );
          }
          return;
        }

        // Find exact match by code
        final product = products.firstWhere(
          (p) => p['code']?.toString().toLowerCase() == code.toLowerCase(),
          orElse: () => products.first, // Fallback to first result if no exact match
        );

        debugPrint('POS: Found product - ${product['name']} (${product['code']})');
        debugPrint('POS: Product image from search - ${product['image']}');
        debugPrint('POS: Product keys from search - ${product.keys.toList()}');

        // Add product to cart
        _addToCart(product);
      } else {
        debugPrint('POS: ERROR - Failed to search product: ${response.statusCode}');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppLocalizations.of(context).posFailedSearchProduct),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('POS: ERROR - Exception searching product by code: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).posGenericError('$e')),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _removeFromCart(int index) {
    setState(() {
      _cart.removeAt(index);
      _calculateTotals();
    });
  }

  void _clearCart() {
    setState(() {
      _cart.clear();
      _selectedCustomer = null;
      _referenceNumber = '';
      _restoredHeldSaleId = null; // Clear held sale ID when cart is cleared
      _calculateTotals();
      _generateOrderNumber();
    });
    debugPrint('POS: Cart cleared - fresh state ready');
  }

  Future<void> _deleteHeldTransactionIfRestored() async {
    if (_restoredHeldSaleId == null) return;

    try {
      final deleteUri = Uri.parse('$_serverUrl/sales/$_restoredHeldSaleId').replace(
        queryParameters: {'token': _setupToken ?? ''},
      );

      debugPrint('Deleting restored held transaction: $_restoredHeldSaleId');

      final response = await http.delete(deleteUri, headers: _buildHeaders());

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        if (responseData['success'] == true) {
          debugPrint('Held transaction deleted successfully');
        }
      }
    } catch (e) {
      debugPrint('Error deleting held transaction: $e');
      // Don't show error to user - it's a background cleanup
    } finally {
      // Clear the ID regardless of success/failure
      setState(() {
        _restoredHeldSaleId = null;
      });
    }
  }

  /// POST `/sales/sendmail` — same payload as web POS email receipt (`sale_id`, `email`).
  Future<String?> _sendSaleReceiptEmail({
    required String saleId,
    required String email,
  }) async {
    try {
      final uri = Uri.parse('$_serverUrl/sales/sendmail').replace(
        queryParameters: {'token': _setupToken ?? ''},
      );
      final saleIdJson = int.tryParse(saleId);
      final response = await http.post(
        uri,
        headers: _buildHeaders(),
        body: jsonEncode({
          'sale_id': saleIdJson ?? saleId,
          'email': email,
        }),
      );

      final data = response.body.isNotEmpty
          ? jsonDecode(response.body) as Map<String, dynamic>
          : <String, dynamic>{};

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return null;
      }

      return data['error_message']?.toString() ?? 'Failed to send email.';
    } catch (e) {
      debugPrint('POS: send receipt email error: $e');
      return e.toString();
    }
  }

  void _showSaleSuccessModal({
    String? saleId,
    required String paymentMethod,
    required double paidAmount,
    required DateTime paymentTime,
  }) {
    // Capture cart data at the time of payment completion
    final capturedCart = List<Map<String, dynamic>>.from(_cart);
    final capturedDiscount = _discount;
    final capturedTax = _tax;
    final capturedGrandTotal = _grandTotal;
    final capturedOrderNumber = _orderNumber;
    final capturedSaleId = saleId;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => SaleSuccessModal(
        orderNumber: capturedOrderNumber,
        saleId: capturedSaleId,
        onSendEmailReceipt: capturedSaleId != null && capturedSaleId.isNotEmpty
            ? (email) => _sendSaleReceiptEmail(
                  saleId: capturedSaleId,
                  email: email,
                )
            : null,
        onPrintReceipt: () {
          Navigator.pop(context); // Close success modal
          _openPrintReceipt(
            orderNumber: capturedOrderNumber,
            paymentMethod: paymentMethod,
            paidAmount: paidAmount,
            paymentTime: paymentTime,
            items: capturedCart,
            discount: capturedDiscount,
            tax: capturedTax,
            grandTotal: capturedGrandTotal,
          );
        },
        onNewOrder: () {
          Navigator.pop(context); // Close success modal
          _clearCart();
        },
      ),
    );
  }

  Future<void> _openPrintReceipt({
    required String orderNumber,
    required String paymentMethod,
    required double paidAmount,
    required DateTime paymentTime,
    required List<Map<String, dynamic>> items,
    required double discount,
    required double tax,
    required double grandTotal,
  }) async {
    try {
      if (!mounted) return;

      // Paper size picker (temporarily disabled — default 58mm)
      // final paperWidthMm = await _showPaperSizePicker();
      // if (paperWidthMm == null || !mounted) return; // Cancelled
      const paperWidthMm = 58.0;

      debugPrint('POS: Building receipt PDF (paper: ${paperWidthMm}mm)...');

      final pdfBytes = await _buildReceiptPdf(
        orderNumber: orderNumber,
        paymentMethod: paymentMethod,
        paidAmount: paidAmount,
        paymentTime: paymentTime,
        items: items,
        discount: discount,
        tax: tax,
        grandTotal: grandTotal,
        paperWidthMm: paperWidthMm,
      );

      debugPrint('POS: PDF built, opening print dialog...');

      if (!mounted) return;

      // Calculate the same page height used in _buildReceiptPdf
      final scale = paperWidthMm / 80.0;
      final estimatedHeight = (12 + items.length * 3 + 10) * PdfPageFormat.mm * scale;
      final receiptFormat = PdfPageFormat(
        paperWidthMm * PdfPageFormat.mm,
        estimatedHeight.clamp(80 * PdfPageFormat.mm, 300 * PdfPageFormat.mm),
      );

      await Printing.layoutPdf(
        onLayout: (_) async => pdfBytes,
        name: 'Receipt_$orderNumber',
        format: receiptFormat,
      );

      debugPrint('POS: Print dialog completed');

      // Clear cart after printing completes
      if (mounted) {
        _clearCart();
        debugPrint('POS: Cart cleared after printing');
      }
    } catch (e, stackTrace) {
      debugPrint('POS: Error printing receipt: $e');
      debugPrint('POS: Stack trace: $stackTrace');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).posFailedPrintReceipt('$e')),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  /// Shows a dialog to pick thermal receipt paper size (58mm, 76mm, 80mm)
  Future<double?> _showPaperSizePicker() async {
    return showDialog<double>(
      context: context,
      builder: (dialogContext) {
        final isDark = useThemeMode(dialogContext, light: false, dark: true);
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            constraints: const BoxConstraints(maxWidth: 320),
            decoration: BoxDecoration(
              color: isDark ? AppColors.greyscaleColor[800] : Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                  child: Text(
                    'Select Paper Size',
                    style: TextStyle(
                      fontFamily: 'Geist',
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : AppColors.greyscaleColor[900],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                  child: Text(
                    'Choose the width matching your thermal printer',
                    style: TextStyle(
                      fontFamily: 'Geist',
                      fontSize: 13,
                      color: AppColors.greyscaleColor[400],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 4),
                _paperSizeOption(dialogContext, isDark, '58mm', 58, 'Small (58mm)'),
                _paperSizeOption(dialogContext, isDark, '76mm', 76, 'Medium (76mm)'),
                _paperSizeOption(dialogContext, isDark, '80mm', 80, 'Standard (80mm)'),
                const SizedBox(height: 12),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _paperSizeOption(BuildContext ctx, bool isDark, String label, double widthMm, String subtitle) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () => Navigator.pop(ctx, widthMm),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              border: Border.all(
                color: isDark
                    ? AppColors.greyscaleColor[600]!
                    : AppColors.greyscaleColor[200]!,
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.receipt_long,
                  size: 20,
                  color: isDark ? Colors.white70 : AppColors.greyscaleColor[600],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    subtitle,
                    style: TextStyle(
                      fontFamily: 'Geist',
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: isDark ? Colors.white : AppColors.greyscaleColor[800],
                    ),
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  size: 20,
                  color: AppColors.greyscaleColor[400],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<Uint8List> _buildReceiptPdf({
    required String orderNumber,
    required String paymentMethod,
    required double paidAmount,
    required DateTime paymentTime,
    required List<Map<String, dynamic>> items,
    required double discount,
    required double tax,
    required double grandTotal,
    double paperWidthMm = 80,
  }) async {
    final pdf = pw.Document();
    final subtotal = items.fold<double>(0, (sum, item) {
      final p = (double.tryParse(item['price']?.toString() ?? '0') ?? 0);
      final q = (item['quantity'] is int) ? (item['quantity'] as int) : (int.tryParse(item['quantity']?.toString() ?? '1') ?? 1);
      return sum + (p * q);
    });
    final change = (paidAmount - grandTotal).clamp(0.0, double.infinity);
    final dateStr = DateFormat('MMM dd, yyyy · hh:mm a').format(paymentTime);
    final payMethodLabel = _formatPaymentMethodForPdf(paymentMethod);

    // Scale fonts based on paper width (80mm = base size)
    final scale = paperWidthMm / 80.0;
    final titleSize = 16.0 * scale;
    final headerSize = 11.0 * scale;
    final bodySize = 9.0 * scale;
    final smallSize = 8.0 * scale;
    final margin = 0.3 * PdfPageFormat.cm * scale;
    final nameMaxChars = paperWidthMm <= 58 ? 20 : 28;

    // Estimate receipt height: header + items + footer
    final estimatedHeight = (12 + items.length * 3 + 10) * PdfPageFormat.mm * scale;

    final pageFormat = PdfPageFormat(
      paperWidthMm * PdfPageFormat.mm,
      estimatedHeight.clamp(80 * PdfPageFormat.mm, 300 * PdfPageFormat.mm),
      marginAll: margin,
    );

    pdf.addPage(
      pw.Page(
        pageFormat: pageFormat,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Center(child: pw.Text('RECEIPT', style: pw.TextStyle(fontSize: titleSize, fontWeight: pw.FontWeight.bold))),
              pw.SizedBox(height: 3 * scale),
              pw.Center(child: pw.Text('Order #$orderNumber', style: pw.TextStyle(fontSize: headerSize))),
              pw.Center(child: pw.Text(dateStr, style: pw.TextStyle(fontSize: smallSize))),
              pw.Divider(),
              ...items.map((item) {
                final name = (item['productName'] ?? item['name'] ?? 'Item').toString();
                final qty = (item['quantity'] is int) ? (item['quantity'] as int) : (int.tryParse(item['quantity']?.toString() ?? '1') ?? 1);
                final price = (double.tryParse(item['price']?.toString() ?? '0') ?? 0);
                final total = price * qty;
                final truncatedName = name.length > nameMaxChars ? '${name.substring(0, nameMaxChars)}...' : name;
                return pw.Padding(
                  padding: pw.EdgeInsets.only(bottom: 4 * scale),
                  child: pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Expanded(child: pw.Text(truncatedName, style: pw.TextStyle(fontSize: bodySize))),
                      pw.Text('$qty × \$${price.toStringAsFixed(2)}', style: pw.TextStyle(fontSize: smallSize)),
                      pw.Text(' \$${total.toStringAsFixed(2)}', style: pw.TextStyle(fontSize: bodySize, fontWeight: pw.FontWeight.bold)),
                    ],
                  ),
                );
              }),
              pw.Divider(),
              _pdfRow('Subtotal', subtotal, fontSize: bodySize),
              if (discount > 0) _pdfRow('Discount', -discount, fontSize: bodySize),
              if (tax > 0) _pdfRow('Tax', tax, fontSize: bodySize),
              pw.Divider(),
              _pdfRow('Total', grandTotal, bold: true, fontSize: bodySize),
              pw.SizedBox(height: 6 * scale),
              _pdfRow('Paid', paidAmount, fontSize: bodySize),
              pw.Text('Method: $payMethodLabel', style: pw.TextStyle(fontSize: bodySize)),
              if (change > 0) _pdfRow('Change', change, fontSize: bodySize),
              pw.SizedBox(height: 10 * scale),
              pw.Center(child: pw.Text('Thank you!', style: pw.TextStyle(fontSize: headerSize, fontWeight: pw.FontWeight.bold))),
            ],
          );
        },
      ),
    );
    return pdf.save();
  }

  String _formatPaymentMethodForPdf(String method) {
    switch (method.toLowerCase()) {
      case 'cash': return 'Cash';
      case 'card': return 'Credit Card';
      case 'qr': return 'Card/QR';
      case 'credit':
      case 'credit_sale': return 'Credit Sale';
      case 'wallet': return 'Wallet';
      default: return method;
    }
  }

  pw.Widget _pdfRow(String label, double value, {bool bold = false, double fontSize = 10}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 4),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label, style: pw.TextStyle(fontSize: fontSize, fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal)),
          pw.Text('\$${value.toStringAsFixed(2)}', style: pw.TextStyle(fontSize: fontSize, fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal)),
        ],
      ),
    );
  }

  void _calculateTotals() {
    double subtotal = 0.0;
    double itemTaxTotal = 0.0;

    for (final item in _cart) {
      final price = double.tryParse(item['price']?.toString() ?? '0') ?? 0.0;
      final quantity = item['quantity'] ?? 1;
      final markup = double.tryParse(item['markup']?.toString() ?? '0') ?? 0.0;

      // Calculate item subtotal (include markup per unit, like web POS)
      final itemSubtotal = (price + markup) * quantity;
      subtotal += itemSubtotal;

      // Calculate item tax using tax_rate as percentage (like web does)
      // Web: net_unit_price * quantity * (tax_rate / 100)
      // Handle multiple possible tax field structures:
      // 1. tax_rate - direct percentage
      // 2. tax.rate - nested object with rate
      // 3. product_tax - alternative field name
      double taxRate = 0.0;

      // Try direct tax_rate field first
      if (item['tax_rate'] != null) {
        taxRate = double.tryParse(item['tax_rate'].toString()) ?? 0.0;
      }
      // Try nested tax object with rate
      else if (item['tax'] is Map && item['tax']['rate'] != null) {
        taxRate = double.tryParse(item['tax']['rate'].toString()) ?? 0.0;
      }
      // Try product_tax field
      else if (item['product_tax'] != null) {
        taxRate = double.tryParse(item['product_tax'].toString()) ?? 0.0;
      }

      if (taxRate > 0) {
        // Tax on effective selling price (price + markup)
        final itemTax = (price + markup) * quantity * (taxRate / 100);
        itemTaxTotal += itemTax;
        debugPrint('POS Calc: ${item['name']} - price: $price, qty: $quantity, taxRate: $taxRate%, itemTax: $itemTax');
      }
    }

    // Get order-level tax from POS settings (if any)
    // Web: subtotal * (order_tax / 100)
    final orderTaxRate = double.tryParse(_posSettings['order_tax']?.toString() ?? '0') ?? 0.0;
    double orderTax = 0.0;
    if (orderTaxRate > 0) {
      orderTax = subtotal * (orderTaxRate / 100);
    }
    debugPrint('POS Calc: Order tax rate from settings: $orderTaxRate%, orderTax: $orderTax');

    // Total tax = item-level tax + order-level tax
    final totalTax = itemTaxTotal + orderTax;

    // Calculate discount
    // Web supports both "Flat" and "Percentage" discount types
    double calculatedDiscount = 0.0;
    final discountValue = double.tryParse(_posSettings['discount']?.toString() ?? '0') ?? 0.0;
    final discountType = _posSettings['discount_type']?.toString() ?? 'Flat';
    debugPrint('POS Calc: Discount from settings - value: $discountValue, type: $discountType');

    if (discountValue > 0) {
      if (discountType == 'Percentage') {
        calculatedDiscount = subtotal * (discountValue / 100);
      } else {
        // Flat discount
        calculatedDiscount = discountValue;
      }
    }

    debugPrint('POS Calc: Final - subtotal: $subtotal, itemTaxTotal: $itemTaxTotal, totalTax: $totalTax, discount: $calculatedDiscount');

    setState(() {
      _subtotal = subtotal;
      _tax = totalTax;
      _discount = calculatedDiscount;
      _grandTotal = (subtotal + totalTax) - calculatedDiscount;
    });
  }

  void _showCartBottomSheet() {
    showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: CartBottomSheet(
          cart: _cart,
          subtotal: _subtotal,
          discount: _discount,
          tax: _tax,
          grandTotal: _grandTotal,
          onUpdateQuantity: _updateCartItemQuantity,
          onRemoveItem: _removeFromCart,
          onMarkupTap: _showMarkupModal,
          onClearCart: _clearCart,
          onCheckout: () {
            Navigator.pop(context);
            _showCheckoutBottomSheet();
          },
        ),
      ),
    );
  }

  void _showCheckoutBottomSheet() {
    // Get warehouse_id from selected warehouse or POS settings
    final warehouseId = _selectedWarehouseId ?? _posSettings['warehouse_id'] ?? 1;
    final paymentOptionsRaw = _posSettings['payment_options'] ?? _posSettings['payment_options_list'];
    List<String> paymentOptions = ['cash', 'card', 'credit_sale', 'wallet'];
    if (paymentOptionsRaw is List) {
      paymentOptions = paymentOptionsRaw.map((e) => e.toString().toLowerCase().trim()).toList();
    } else if (paymentOptionsRaw is String && paymentOptionsRaw.isNotEmpty) {
      paymentOptions = paymentOptionsRaw.split(',').map((e) => e.trim().toLowerCase()).toList();
    }
    final powertranzConfig = _posSettings['powertranz_config'] as Map<String, dynamic>?;

    showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: CheckoutBottomSheet(
          cart: _cart,
          subtotal: _subtotal,
          discount: _discount,
          tax: _tax,
          grandTotal: _grandTotal,
          orderNumber: _orderNumber,
          selectedCustomer: _selectedCustomer,
          token: _token,
          setupToken: _setupToken,
          serverUrl: _serverUrl,
          warehouseId: warehouseId is int ? warehouseId : int.tryParse(warehouseId.toString()) ?? 1,
          paymentOptions: paymentOptions,
          powertranzConfig: powertranzConfig,
          onPaymentComplete: (success, {saleId, paymentMethod, paidAmount, paymentTime}) async {
            if (success) {
              Navigator.pop(context); // Close checkout modal

              // Delete held transaction if this was a restored order
              await _deleteHeldTransactionIfRestored();

              _showSaleSuccessModal(
                saleId: saleId,
                paymentMethod: paymentMethod ?? 'cash',
                paidAmount: paidAmount ?? _grandTotal,
                paymentTime: paymentTime ?? DateTime.now(),
              );
            }
          },
          onCustomerSelected: (customer) {
            setState(() {
              _selectedCustomer = customer;
            });
          },
        ),
      ),
    );
  }

  void _showRecentTransactionsModal() {
    showDialog(
      context: context,
      builder: (context) => RecentTransactionsModal(
        serverUrl: _serverUrl,
        token: _token,
        setupToken: _setupToken,
        onHeldTransactionSelected: (heldSale) {
          // Restore the held transaction
          _restoreHeldTransaction(heldSale);
        },
      ),
    );
  }

  void _showRegisterDetailsModal() {
    final warehouseId = _selectedWarehouseId ?? _posSettings['warehouse_id'] ?? 1;
    showDialog(
      context: context,
      builder: (context) => CashRegisterDetailsModal(
        serverUrl: _serverUrl,
        token: _token,
        setupToken: _setupToken,
        warehouseId: warehouseId is int ? warehouseId : int.tryParse(warehouseId.toString()) ?? 1,
      ),
    );
  }

  void _showTodaySaleProfitModal() {
    final warehouseId = _selectedWarehouseId ?? _posSettings['warehouse_id'] ?? 1;
    showDialog(
      context: context,
      builder: (context) => TodaySaleProfitModal(
        serverUrl: _serverUrl,
        token: _token,
        setupToken: _setupToken,
        warehouseId: warehouseId is int ? warehouseId : int.tryParse(warehouseId.toString()) ?? 1,
      ),
    );
  }

  void _printLastReceipt() async {
    try {
      final uri = Uri.parse('$_serverUrl/sales/print-last-receipt').replace(
        queryParameters: {'token': _setupToken ?? ''},
      );
      final response = await http.get(uri, headers: _buildHeaders());
      if (response.statusCode == 200 && mounted) {
        final data = jsonDecode(response.body);
        // If the API returns PDF data or sale data, trigger print
        if (data['sale'] != null) {
          final sale = data['sale'];
          final items = List<Map<String, dynamic>>.from(data['items'] ?? sale['items'] ?? []);
          final grandTotal = double.tryParse(sale['grand_total']?.toString() ?? '0') ?? 0;
          final discount = double.tryParse(sale['total_discount']?.toString() ?? '0') ?? 0;
          final tax = double.tryParse(sale['total_tax']?.toString() ?? '0') ?? 0;
          final paymentMethod = sale['payment_method']?.toString() ?? 'cash';
          final paidAmount = double.tryParse(sale['paid_amount']?.toString() ?? '0') ?? grandTotal;
          final orderNumber = sale['reference_no']?.toString() ?? '';
          final createdAt = DateTime.tryParse(sale['created_at']?.toString() ?? '') ?? DateTime.now();

          await _openPrintReceipt(
            orderNumber: orderNumber,
            paymentMethod: paymentMethod,
            paidAmount: paidAmount,
            paymentTime: createdAt,
            items: items,
            discount: discount,
            tax: tax,
            grandTotal: grandTotal,
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(AppLocalizations.of(context).posNoRecentReceipt)),
          );
        }
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).posNoRecentReceipt), backgroundColor: Colors.orange),
        );
      }
    } catch (e) {
      debugPrint('Error printing last receipt: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).posFailedPrintLastReceipt('$e')), backgroundColor: Colors.red),
        );
      }
    }
  }

  void _showPOSMenuDrawer() {
    showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: POSMenuDrawer(
          onRecentTransactions: () {
            Navigator.pop(context);
            _showRecentTransactionsModal();
          },
          onPrintLastReceipt: () {
            Navigator.pop(context);
            _printLastReceipt();
          },
          onRegisterDetails: () {
            Navigator.pop(context);
            _showRegisterDetailsModal();
          },
          onTodaySales: () {
            Navigator.pop(context);
            _showTodaySaleProfitModal();
          },
        ),
      ),
    );
  }

  Future<void> _holdTransaction() async {
    if (_cart.isEmpty) return;

    // Show loading indicator
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(),
      ),
    );

    try {
      // Separate digital items from regular items (same pattern as desktop checkout)
      final regularItems = _cart.where((item) =>
        item['type'] != 'digital_item' && item['digital_item_id'] == null
      ).toList();

      final digitalItems = _cart.where((item) =>
        item['type'] == 'digital_item' || item['digital_item_id'] != null
      ).toList();

      // Build items array (reuse exact pattern from desktop checkout at line 1640-1667)
      final items = regularItems.map((item) {
        final price = double.tryParse(item['price']?.toString() ?? '0') ?? 0.0;
        final quantity = item['quantity'] ?? 1;
        final itemDiscount = double.tryParse(item['discount']?.toString() ?? '0') ?? 0.0;

        // Get tax rate - handle multiple possible field structures
        double taxRate = 0.0;
        if (item['tax_rate'] != null) {
          taxRate = double.tryParse(item['tax_rate'].toString()) ?? 0.0;
        } else if (item['tax'] is Map && item['tax']['rate'] != null) {
          taxRate = double.tryParse(item['tax']['rate'].toString()) ?? 0.0;
        } else if (item['product_tax'] != null) {
          taxRate = double.tryParse(item['product_tax'].toString()) ?? 0.0;
        }

        final itemTax = taxRate > 0 ? (price * quantity * (taxRate / 100)) : 0.0;

        return {
          'product_id': item['id'],
          'qty': quantity,
          'price': price,
          'discount': itemDiscount,
          'tax': itemTax,
          'tax_rate': taxRate,
          'code': item['code'] ?? '',
          'unit': item['unit'] ?? 'pc',
          'name': item['name'] ?? '', // Include name for easier restore
          'image': item['image'], // Include image for easier restore
        };
      }).toList();

      final customerId = _selectedCustomer?['id'] ?? 1;
      final warehouseId = _selectedWarehouseId ?? _posSettings['warehouse_id'] ?? 1;

      // Build held transaction data
      final heldData = {
        'customer_id': customerId,
        'warehouse_id': warehouseId is int ? warehouseId : int.tryParse(warehouseId.toString()) ?? 1,
        'items': items,
        'payment_method': _selectedPaymentMethod,
        'paid_amount': 0, // No payment for held transactions
        'total_amount': _grandTotal,
        'discount': _discount,
        'tax': _tax,
        'note': _referenceNumber.isNotEmpty
            ? 'REF: $_referenceNumber'
            : null,
        'sale_status': 3, // Status 3 = Draft/Held
      };

      // Add digital items to note if any (for edge case handling)
      if (digitalItems.isNotEmpty) {
        final currentNote = heldData['note']?.toString() ?? '';
        heldData['note'] = currentNote.isEmpty
            ? 'DIGITAL_ITEMS: ${digitalItems.length}'
            : '$currentNote | DIGITAL_ITEMS: ${digitalItems.length}';
      }

      debugPrint('Holding transaction: $heldData');

      final uri = Uri.parse('$_serverUrl/sales').replace(
        queryParameters: {'token': _setupToken ?? ''},
      );

      final response = await http.post(
        uri,
        headers: _buildHeaders(),
        body: jsonEncode(heldData),
      );

      debugPrint('Hold response: ${response.statusCode} - ${response.body}');

      if (mounted) Navigator.of(context).pop(); // Dismiss loading

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = jsonDecode(response.body);
        if (responseData['success'] == true) {
          // Save customer name for reference before clearing
          final customerName = _selectedCustomer?['name'] ?? 'Walk-in Customer';

          // Clear cart after successful hold
          _clearCart();

          if (mounted) {
            final loc = AppLocalizations.of(context);
            _showCartToast(loc.posTransactionHeldFor(customerName));
          }
        } else {
          throw Exception(responseData['message'] ?? 'Failed to hold transaction');
        }
      } else {
        final responseData = jsonDecode(response.body);
        throw Exception(responseData['message'] ?? 'Failed to hold transaction');
      }
    } catch (e) {
      debugPrint('Error holding transaction: $e');
      if (mounted) {
        Navigator.of(context).pop(); // Dismiss loading if still showing
        final loc = AppLocalizations.of(context);
        _showErrorToast(loc.posFailedToHoldTransaction);
      }
    }
  }

  Future<void> _restoreHeldTransaction(Map<String, dynamic> heldSale) async {
    // Show loading indicator
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(),
      ),
    );

    try {
      // Fetch full sale details to get line items
      final saleId = heldSale['id'];
      final uri = Uri.parse('$_serverUrl/sales/$saleId').replace(
        queryParameters: {
          'token': _setupToken ?? '',
        },
      );

      final response = await http.get(uri, headers: _buildHeaders());

      if (response.statusCode != 200) {
        throw Exception('Failed to fetch held transaction details');
      }

      final data = jsonDecode(response.body);

      // Handle the new API response structure
      final responseData = data['data'] ?? data;
      final saleData = responseData['sale'] ?? responseData;
      final saleItems = List<Map<String, dynamic>>.from(
        responseData['items'] ?? saleData['items'] ?? []
      );

      if (saleItems.isEmpty) {
        throw Exception('No items found in held transaction');
      }

      debugPrint('Restoring held transaction - saleItems: $saleItems');

      // Clear current cart first
      setState(() {
        _cart.clear();
      });

      // Restore items to cart
      for (var saleItem in saleItems) {
        debugPrint('Processing saleItem: $saleItem');

        // Get quantity - handle different field names
        final quantity = saleItem['qty'] ?? saleItem['quantity'] ?? 1;
        debugPrint('Quantity from saleItem: $quantity (from qty: ${saleItem['qty']}, quantity: ${saleItem['quantity']})');

        // Get image - handle different field names
        final image = saleItem['product_image'] ?? saleItem['image'];
        debugPrint('Image from saleItem: $image (from product_image: ${saleItem['product_image']}, image: ${saleItem['image']})');

        // Build cart item from sale item
        final cartItem = {
          'id': saleItem['product_id'],
          'name': saleItem['product_name'] ?? saleItem['name'] ?? 'Product',
          'code': saleItem['product_code'] ?? saleItem['code'] ?? '',
          'price': double.tryParse(saleItem['net_unit_price']?.toString() ??
                                    saleItem['price']?.toString() ?? '0') ?? 0.0,
          'quantity': quantity,
          'markup': 0.0,
          'image': image,
          'unit': saleItem['unit_name'] ?? saleItem['unit'] ?? 'pc',
          'tax_rate': double.tryParse(saleItem['tax_rate']?.toString() ?? '0') ?? 0.0,
          'discount': double.tryParse(saleItem['discount_value']?.toString() ??
                                       saleItem['discount']?.toString() ?? '0') ?? 0.0,
        };

        debugPrint('Built cartItem with image: ${cartItem['image']}');

        setState(() {
          _cart.add(cartItem);
        });
      }

      // Restore customer if not walk-in
      if (heldSale['customer_id'] != null && heldSale['customer_id'] != 1) {
        setState(() {
          _selectedCustomer = {
            'id': heldSale['customer_id'],
            'name': heldSale['name'] ?? heldSale['customer_name'] ?? 'Customer',
          };
        });
      } else {
        setState(() {
          _selectedCustomer = null;
        });
      }

      // Restore reference number from note (if exists)
      final note = heldSale['note']?.toString() ?? '';
      if (note.startsWith('REF: ')) {
        setState(() {
          _referenceNumber = note.substring(5).split('|').first.trim();
        });
      } else {
        setState(() {
          _referenceNumber = '';
        });
      }

      // Recalculate totals
      _calculateTotals();

      // Store the held sale ID to delete when sale is completed
      setState(() {
        _restoredHeldSaleId = saleId;
      });

      if (mounted) {
        Navigator.of(context).pop(); // Dismiss loading
        Navigator.of(context).pop(); // Close modal

        final customerName = _selectedCustomer?['name'] ?? 'Walk-in Customer';
        final loc = AppLocalizations.of(context);
        _showCartToast(loc.posOrderRestoredFor(customerName));
      }
    } catch (e) {
      debugPrint('Error restoring transaction: $e');
      if (mounted) {
        Navigator.of(context).pop(); // Dismiss loading
        final loc = AppLocalizations.of(context);
        _showErrorToast(loc.posFailedToRestoreOrder);
      }
    }
  }

  void _onPaymentMethodChanged(String method) {
    setState(() {
      _selectedPaymentMethod = method;
    });
  }

  void _onReferenceChanged(String reference) {
    setState(() {
      _referenceNumber = reference;
    });
  }

  /// Handle desktop checkout - directly show payment modals based on selected method
  void _handleDesktopCheckout() {
    if (_cart.isEmpty) return;

    // For Card/QR - first show the Card/QR selection modal (QR, Tap-to-Pay, Offline Terminal)
    // then route to QR modal or process directly, matching web POS behaviour.
    if (_selectedPaymentMethod == 'card') {
      final powertranzConfig = _posSettings['powertranz_config'] as Map<String, dynamic>?;
      final powertranzConfigured = powertranzConfig?['is_configured'] == true;

      showDialog(
        context: context,
        barrierColor: Colors.black54,
        builder: (context) => Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24),
          child: CardPaymentModal(
            grandTotal: _grandTotal,
            powertranzConfigured: powertranzConfigured,
            onPaymentComplete: (paymentType, note) {
              Navigator.pop(context);
              if (paymentType == 'qr') {
                _showDesktopQrModal();
              } else {
                // Offline Terminal: process directly without QR, passing note
                _processDesktopPayment(cardPaymentType: paymentType, note: note);
              }
            },
          ),
        ),
      );
      return;
    }
    // For Cash, Wallet, Credit Sale - show cash payment modal with calculator
    else {
      showDialog(
        context: context,
        barrierColor: Colors.black54,
        builder: (context) => Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24),
          child: CashPaymentModal(
            grandTotal: _grandTotal,
            onPaymentComplete: (cashReceived, change) {
              Navigator.pop(context);
              _processDesktopPayment(cashReceived: cashReceived);
            },
          ),
        ),
      );
    }
  }

  /// Process payment for desktop mode - hit the sales API
  void _showDesktopQrModal() {
    final powertranzConfig = _posSettings['powertranz_config'] as Map<String, dynamic>?;
    final powertranzConfigured = powertranzConfig?['is_configured'] == true;

    if (!powertranzConfigured) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).posQrPaymentUnavailable),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: QrPaymentModal(
          grandTotal: _grandTotal,
          serverUrl: _serverUrl,
          token: _token,
          setupToken: _setupToken,
          onPaymentComplete: () {
            Navigator.pop(context);
            _processDesktopPayment(cardPaymentType: 'qr');
          },
          onCancel: () {
            Navigator.pop(context);
            // Go back to Card/QR selection modal
            _handleDesktopCheckout();
          },
        ),
      ),
    );
  }

  Future<void> _processDesktopPayment({
    double? cashReceived,
    String? cardPaymentType,
    String? note,
  }) async {
    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => PopScope(
        canPop: false,
        child: Center(
          child: Material(
            color: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
              margin: const EdgeInsets.symmetric(horizontal: 48),
              decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.dark
                    ? AppColors.greyscaleColor[800]
                    : Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(
                    width: 44,
                    height: 44,
                    child: CircularProgressIndicator(strokeWidth: 3),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    AppLocalizations.of(context).posProcessingSale,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).brightness == Brightness.dark
                          ? Colors.white
                          : AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    try {
      // Separate digital items from regular items
      final regularItems = _cart.where((item) => item['isDigitalItem'] != true).toList();
      final digitalItems = _cart.where((item) => item['isDigitalItem'] == true).toList();

      debugPrint('POS Desktop: Cart breakdown - Total: ${_cart.length}, Regular: ${regularItems.length}, Digital: ${digitalItems.length}');

      // If only digital items, process them directly without creating a sale
      if (regularItems.isEmpty && digitalItems.isNotEmpty) {
        debugPrint('POS Desktop: Processing digital-only transaction');
        await _processDigitalItems(digitalItems);
        if (mounted) {
          Navigator.of(context).pop(); // Dismiss loading dialog
          _clearCart();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppLocalizations.of(context).posDigitalItemsProcessedSuccess),
              backgroundColor: Colors.green,
            ),
          );
        }
        return;
      }

      // If cart is completely empty (shouldn't happen but handle it)
      if (regularItems.isEmpty && digitalItems.isEmpty) {
        debugPrint('POS Desktop: ERROR - Cart is empty');
        if (mounted) {
          Navigator.of(context).pop(); // Dismiss loading dialog
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppLocalizations.of(context).posCartIsEmpty),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      // Get customer_id - use selected customer or default to 1 (Walk-in Customer)
      final customerId = _selectedCustomer?['id'] ?? 1;

      // Get warehouse_id from selected warehouse or POS settings
      final warehouseId = _selectedWarehouseId ?? _posSettings['warehouse_id'] ?? 1;

      // Build items array (only regular items)
      final items = regularItems.map((item) {
        final basePrice = double.tryParse(item['price']?.toString() ?? '0') ?? 0.0;
        final markup = double.tryParse(item['markup']?.toString() ?? '0') ?? 0.0;
        final price = basePrice + markup;  // Effective selling price (like web POS)
        final quantity = item['quantity'] ?? 1;
        final itemDiscount = double.tryParse(item['discount']?.toString() ?? '0') ?? 0.0;

        // Get tax rate - handle multiple possible field structures
        double taxRate = 0.0;
        if (item['tax_rate'] != null) {
          taxRate = double.tryParse(item['tax_rate'].toString()) ?? 0.0;
        } else if (item['tax'] is Map && item['tax']['rate'] != null) {
          taxRate = double.tryParse(item['tax']['rate'].toString()) ?? 0.0;
        } else if (item['product_tax'] != null) {
          taxRate = double.tryParse(item['product_tax'].toString()) ?? 0.0;
        }

        final itemTax = taxRate > 0 ? (price * quantity * (taxRate / 100)) : 0.0;

        return {
          'product_id': item['id'],
          'qty': quantity,
          'price': price,
          'discount': itemDiscount,
          'tax': itemTax,
          'tax_rate': taxRate,
          'code': item['code'] ?? '',
          'unit': item['unit'] ?? 'pc',
        };
      }).toList();

      // Determine paid_amount and effective payment_method
      double paidAmount;
      String effectivePaymentMethod = _selectedPaymentMethod;
      if (_selectedPaymentMethod == 'credit') {
        paidAmount = 0;
      } else if (cardPaymentType != null) {
        paidAmount = _grandTotal;
        effectivePaymentMethod = cardPaymentType == 'qr' ? 'qr' : 'card';
      } else {
        paidAmount = cashReceived ?? _grandTotal;
      }

      // Build sale data
      final saleData = {
        'customer_id': customerId,
        'warehouse_id': warehouseId is int ? warehouseId : int.tryParse(warehouseId.toString()) ?? 1,
        'items': items,
        'payment_method': effectivePaymentMethod,
        'paid_amount': paidAmount,
        'total_amount': _grandTotal,
        'discount': _discount,
        'tax': _tax,
        'note': note?.isNotEmpty == true
            ? note
            : (_referenceNumber.isNotEmpty ? _referenceNumber : null),
      };

      debugPrint('POS Desktop: Sending sale data - $saleData');

      final uri = Uri.parse('$_serverUrl/sales').replace(
        queryParameters: {
          'token': _setupToken ?? '',
        },
      );

      final response = await http.post(
        uri,
        headers: _buildHeaders(),
        body: jsonEncode(saleData),
      );

      debugPrint('POS Desktop: Sale response status - ${response.statusCode}');
      debugPrint('POS Desktop: Sale response body - ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = jsonDecode(response.body);
        if (responseData['success'] == true) {
          // Process digital items if any
          if (digitalItems.isNotEmpty) {
            await _processDigitalItems(digitalItems);
          }

          // Delete held transaction if this was a restored order
          await _deleteHeldTransactionIfRestored();

          // Extract sale ID from response (API returns data.sale_id)
          final saleId = responseData['data']?['sale_id']?.toString() ??
                         responseData['sale_id']?.toString() ??
                         responseData['data']?['id']?.toString() ??
                         responseData['id']?.toString();

          if (mounted) {
            Navigator.of(context).pop(); // Dismiss loading dialog first
            _showSaleSuccessModal(
              saleId: saleId,
              paymentMethod: effectivePaymentMethod,
              paidAmount: paidAmount,
              paymentTime: DateTime.now(),
            );
          }
        } else {
          throw Exception(responseData['message'] ?? 'Failed to process payment');
        }
      } else {
        final responseData = jsonDecode(response.body);
        throw Exception(responseData['message'] ?? 'Failed to process payment');
      }
    } catch (e) {
      debugPrint('Error processing desktop payment: $e');
      if (mounted) {
        Navigator.of(context).pop(); // Dismiss loading dialog on error
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).posPaymentFailed('$e')),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _digitalItemsSearchDebounce?.cancel();
    _searchController.dispose();
    _digitalItemsSearchController.dispose();
    _scrollController.dispose();
    _tabController.dispose();
    _scanLoadingNotifier.dispose();
    super.dispose();
  }

  Widget _buildDigitalItemsGrid(BuildContext context, bool isDark, dynamic themeColor) {
    final loc = AppLocalizations.of(context);
    // Show loading state
    if (_isLoadingDigitalItems) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(themeColor?.shade500 ?? AppColors.indigoSwatch.shade500),
            ),
            const SizedBox(height: 16),
            Text(
              loc.posLoadingMobileTopups,
              style: TextStyle(
                color: AppColors.greyscaleColor[600],
                fontSize: 14,
              ),
            ),
          ],
        ),
      );
    }

    final allItems = _topupProducts;

    // No search query: show "Start typing to see results" (don't show all products)
    if (_digitalItemsSearch.trim().isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search,
              size: 64,
              color: AppColors.greyscaleColor[400],
            ),
            const SizedBox(height: 16),
            Text(
              loc.posStartTypingToSeeResults,
              style: TextStyle(
                color: AppColors.greyscaleColor[600],
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              loc.posSearchForMobileTopups,
              style: TextStyle(
                color: AppColors.greyscaleColor[400],
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    // Filter items based on search query
    final filteredItems = allItems.where((item) {
      final query = _digitalItemsSearch.toLowerCase();
      final name = (item['productName'] ?? item['name'] ?? '').toString().toLowerCase();
      final country = (item['countryCode'] ?? '').toString().toLowerCase();
      final countryName = (item['countryName'] ?? '').toString().toLowerCase();
      final operator = (item['operatorName'] ?? '').toString().toLowerCase();
      final skuId = (item['skuId'] ?? '').toString().toLowerCase();
      final productId = (item['productId'] ?? '').toString().toLowerCase();
      final subCategory = (item['subCategory'] ?? '').toString().toLowerCase();
      final description = (item['productDescription'] ?? item['description'] ?? '').toString().toLowerCase();
      return name.contains(query) ||
          country.contains(query) ||
          countryName.contains(query) ||
          operator.contains(query) ||
          skuId.contains(query) ||
          productId.contains(query) ||
          subCategory.contains(query) ||
          description.contains(query);
    }).toList();

    // Search query entered but no matches: show "No available"
    if (filteredItems.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: 64,
              color: AppColors.greyscaleColor[400],
            ),
            const SizedBox(height: 16),
            Text(
              loc.posNoMatchesAvailable,
              style: TextStyle(
                color: AppColors.greyscaleColor[600],
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              loc.posTryDifferentSearch,
              style: TextStyle(
                color: AppColors.greyscaleColor[400],
                fontSize: 14,
              ),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.kDefaultPadding),
      child: Wrap(
        spacing: 12,
        runSpacing: 12,
        children: filteredItems.map((item) {
          return _buildDigitalItemCard(context, item, isDark, themeColor);
        }).toList(),
      ),
    );
  }
  
  Widget _buildDigitalItemCard(BuildContext context, Map<String, dynamic> item, bool isDark, dynamic themeColor) {
    final loc = AppLocalizations.of(context);
    // Gift cards hidden — only topups shown
    const isGiftCard = false;
    final name = item['productName'] ?? item['name'] ?? loc.posUnknownProduct;
    final imageUrl = item['imageUrl'] ?? item['image'];
    final isCompact = POSLayoutUtils.useCompactProductCard(context);
    final imageHeight = isCompact ? 80.0 : 120.0;
    final cardWidth = isCompact ? 140.0 : 180.0;
    final cardHeight = isCompact ? 180.0 : 220.0;

    return SizedBox(
      width: cardWidth,
      height: cardHeight,
      child: GestureDetector(
      onTap: () async {
        if (isGiftCard) {
          // Show gift card modal
          final giftCard = GiftCard.fromJson(item);
          final result = await showDialog<Map<String, dynamic>>(
            context: context,
            barrierColor: Colors.black54,
            builder: (context) => Dialog(
              backgroundColor: Colors.transparent,
              insetPadding: const EdgeInsets.symmetric(horizontal: 24),
              child: GiftCardModal(
                giftCard: giftCard,
                walletBalance: null,
                token: _token,
              ),
            ),
          );

          if (result != null) {
            _addDigitalItemToCart(result);
          }
        } else {
          // Show topup modal
          final topupProduct = TopupProduct.fromJson(item);
          final result = await showDialog<Map<String, dynamic>>(
            context: context,
            barrierColor: Colors.black54,
            builder: (context) => Dialog(
              backgroundColor: Colors.transparent,
              insetPadding: const EdgeInsets.symmetric(horizontal: 24),
              child: TopupModal(
                topupProduct: topupProduct,
                walletBalance: null,
                token: _token,
              ),
            ),
          );

          if (result != null) {
            _addDigitalItemToCart(result);
          }
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.greyscaleColor[700] : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDark
                ? AppColors.greyscaleColor[600]!
                : AppColors.greyscaleColor[200]!,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            if (imageUrl != null)
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                child: Image.network(
                  imageUrl,
                  height: imageHeight,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      height: imageHeight,
                      color: AppColors.greyscaleColor[200],
                      child: Icon(
                        isGiftCard ? Icons.card_giftcard : Icons.phone_android,
                        size: isCompact ? 32 : 48,
                        color: AppColors.greyscaleColor[400],
                      ),
                    );
                  },
                ),
              )
            else
              Container(
                height: imageHeight,
                decoration: BoxDecoration(
                  color: AppColors.greyscaleColor[200],
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                ),
                child: Center(
                  child: Icon(
                    isGiftCard ? Icons.card_giftcard : Icons.phone_android,
                    size: isCompact ? 32 : 48,
                    color: AppColors.greyscaleColor[400],
                  ),
                ),
              ),
            
            // Details
            Padding(
                padding: EdgeInsets.all(isCompact ? 8 : 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: isCompact ? 12 : 14,
                        color: isDark ? Colors.white : AppColors.textPrimary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: isCompact ? 6 : 8,
                        vertical: isCompact ? 2 : 4,
                      ),
                      decoration: BoxDecoration(
                        color: themeColor?.shade500.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        isGiftCard ? loc.giftCard : loc.posMobileTopupBadge,
                        style: TextStyle(
                          fontSize: isCompact ? 10 : 11,
                          fontWeight: FontWeight.w500,
                          color: themeColor?.shade500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = useThemeMode(context, light: false, dark: true);
    final themeColor = getThemeColor(context);
    final layoutMode = POSLayoutConfig.getLayoutMode(context);
    final loc = AppLocalizations.of(context);

    // Access commonData for warehouses and current user
    final commonData = Provider.of<CommonDataProvider>(context, listen: false);

    // Initialize cashier to current logged-in user
    if (_selectedCashierId == null && commonData.user != null) {
      _selectedCashierId = commonData.user!.id;
    }

    // Build digital items grid widget
    final digitalItemsGrid = _buildDigitalItemsGrid(context, isDark, themeColor);

    return Scaffold(
      backgroundColor: isDark ? AppColors.greyscaleColor[800] : AppColors.greyscaleColor[50],
      // Prevent keyboard from pushing up the UI in desktop/landscape mode
      resizeToAvoidBottomInset: layoutMode == POSLayoutMode.mobile,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: isDark ? AppColors.greyscaleColor[800] : Colors.white,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: isDark ? Colors.white : AppColors.textPrimary,
          ),
          onPressed: () {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                settings: const RouteSettings(name: '/dashboard'),
                builder: (ctx) => CustomViewScreen(
                  apiUrl: '/dashboard',
                  title: loc.dashboard,
                ),
              ),
            );
          },
        ),
        title: layoutMode == POSLayoutMode.mobile
            ? Text(
                loc.posScreenTitle,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : AppColors.textPrimary,
                ),
              )
            : null,
        automaticallyImplyLeading: false,
        actions: layoutMode == POSLayoutMode.mobile
            ? [
                IconButton(
                  icon: Icon(
                    Icons.menu,
                    color: isDark ? Colors.white : AppColors.textPrimary,
                  ),
                  onPressed: _showPOSMenuDrawer,
                ),
                const LanguageSwitchButton(),
                const PosMenuButton(),
                const ProfileMenuButton(),
              ]
            : [
                // Desktop: language, Warehouse, Cashier, Currency, Exit
                const LanguageSwitchButton(),
                const SizedBox(width: 12),
                _buildAppBarDropdown(
                  context: context,
                  isDark: isDark,
                  label: loc.warehouse,
                  value: _selectedWarehouseId,
                  items: commonData.wareHouses.map((w) {
                    return DropdownMenuItem<int>(
                      value: w.id,
                      child: Text(w.name, style: TextStyle(fontSize: 13)),
                    );
                  }).toList(),
                  onChanged: (id) => setState(() => _selectedWarehouseId = id),
                ),
                const SizedBox(width: 12),
                // Cashier (current logged-in user) with logout menu
                Container(
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  child: PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'logout') {
                        _performLogout();
                      }
                    },
                    offset: const Offset(0, 40),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.greyscaleColor[700] : AppColors.greyscaleColor[50],
                        border: Border.all(
                          color: isDark
                              ? AppColors.greyscaleColor[600]!
                              : AppColors.greyscaleColor[200]!,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.person_outline,
                            size: 16,
                            color: isDark ? Colors.white : AppColors.greyscaleColor[900],
                          ),
                          const SizedBox(width: 6),
                          Text(
                            commonData.user?.name ?? loc.cashier,
                            style: TextStyle(
                              fontFamily: 'Geist',
                              fontSize: 13,
                              color: isDark ? Colors.white : AppColors.greyscaleColor[900],
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            Icons.arrow_drop_down,
                            size: 20,
                            color: AppColors.greyscaleColor[400],
                          ),
                        ],
                      ),
                    ),
                    itemBuilder: (context) => [
                      PopupMenuItem<String>(
                        value: 'logout',
                        child: Row(
                          children: [
                            const Icon(Icons.logout, size: 18),
                            const SizedBox(width: 8),
                            Text(
                              loc.logout,
                              style: const TextStyle(
                                fontFamily: 'Geist',
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                // Currency Dropdown
                _buildAppBarDropdown(
                  context: context,
                  isDark: isDark,
                  label: loc.currency,
                  value: _selectedCurrencyId,
                  items: _currencies.map((c) {
                    return DropdownMenuItem<int>(
                      value: c.id,
                      child: Text('${c.code} - ${c.name}', style: TextStyle(fontSize: 13)),
                    );
                  }).toList(),
                  onChanged: (id) => setState(() => _selectedCurrencyId = id),
                ),
                const SizedBox(width: 12),
                // Exit POS Button
                Container(
                  margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          settings: const RouteSettings(name: '/dashboard'),
                          builder: (ctx) => CustomViewScreen(
                            apiUrl: '/dashboard',
                            title: loc.dashboard,
                          ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.exit_to_app, size: 14),
                        const SizedBox(width: 6),
                        Text(
                          loc.exitPOSMode,
                          style: const TextStyle(
                            fontFamily: 'Geist',
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
      ),
      drawer: layoutMode == POSLayoutMode.mobile ? const AppDrawer() : null,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : LayoutBuilder(
              builder: (context, constraints) {
                // Desktop Layout (3 columns) - wrap in SafeArea to avoid content
                // appearing behind Android status bar and bottom navigation
                if (layoutMode == POSLayoutMode.desktop) {
                  // Get payment options from settings for desktop
                  final paymentOptionsRaw = _posSettings['payment_options'] ?? _posSettings['payment_options_list'];
                  List<String> paymentOptions = ['cash', 'card', 'credit_sale', 'wallet'];
                  if (paymentOptionsRaw is List) {
                    paymentOptions = paymentOptionsRaw.map((e) => e.toString().toLowerCase().trim()).toList();
                  } else if (paymentOptionsRaw is String && paymentOptionsRaw.isNotEmpty) {
                    paymentOptions = paymentOptionsRaw.split(',').map((e) => e.trim().toLowerCase()).toList();
                  }

                  return SafeArea(
                    child: POSDesktopLayout(
                    // Product Column
                    tabController: _tabController,
                    categories: _categories,
                    selectedCategory: _selectedCategory,
                    onCategorySelected: _onCategorySelected,
                    activeTab: _activeTab,
                    digitalSubTab: _digitalSubTab,
                    onDigitalSubTabChanged: _onDigitalSubTabChanged,
                    products: _products,
                    scrollController: _scrollController,
                    isLoadingMore: _isLoadingMore,
                    onProductTap: _addToCart,
                    serverUrl: _serverUrl,
                    token: _token,
                    setupToken: _setupToken,
                    digitalItemsGrid: digitalItemsGrid,
                    onScan: _scanBarcode,
                    onCodeSubmitted: _searchProductByCode,
                    // Category Grid Props
                    isViewingCategoryProducts: _isViewingCategoryProducts,
                    isLoadingCategoryProducts: _isLoadingCategoryProducts,
                    onCategoryCardTap: _onCategoryCardTap,
                    onBackToCategories: _onBackToCategories,
                    // Digital Items Search
                    digitalItemsSearchController: _digitalItemsSearchController,
                    onDigitalItemsSearchChanged: (q) => _onDigitalItemsSearchChanged(q),
                    // Cart Column
                    orderNumber: _orderNumber,
                    selectedCustomer: _selectedCustomer,
                    cart: _cart,
                    isSearchingByBarcode: _isSearchingByBarcode,
                    subtotal: _subtotal,
                    discount: _discount,
                    tax: _tax,
                    grandTotal: _grandTotal,
                    onUpdateQuantity: _updateCartItemQuantity,
                    onRemoveItem: _removeFromCart,
                    onMarkupTap: _showMarkupModal,
                    onClearCart: _clearCart,
                    // Quick Actions
                    onRecentTransactions: _showRecentTransactionsModal,
                    onPrintLastReceipt: _printLastReceipt,
                    onRegisterDetails: _showRegisterDetailsModal,
                    onTodaySales: _showTodaySaleProfitModal,
                    // Payment Column
                    paymentOptions: paymentOptions,
                    onCheckout: _cart.isNotEmpty ? _handleDesktopCheckout : null,
                    onHold: _holdTransaction,
                    onCancel: _clearCart,
                    onCustomerTap: () => _showCustomerSelector(),
                    onCustomerSelected: (customer) {
                      setState(() {
                        _selectedCustomer = customer;
                      });
                    },
                    onPaymentMethodChanged: _onPaymentMethodChanged,
                    onReferenceChanged: _onReferenceChanged,
                    initialReference: _referenceNumber,
                    ),
                  );
                }
                // Mobile Layout - SafeArea prevents content behind status bar & nav
                else {
                  return SafeArea(
                    child: POSMobileLayout(
                    // Product Section
                    tabController: _tabController,
                    categories: _categories,
                    selectedCategory: _selectedCategory,
                    onCategorySelected: _onCategorySelected,
                    activeTab: _activeTab,
                    digitalSubTab: _digitalSubTab,
                    onDigitalSubTabChanged: _onDigitalSubTabChanged,
                    products: _products,
                    scrollController: _scrollController,
                    isLoadingMore: _isLoadingMore,
                    onProductTap: _addToCart,
                    serverUrl: _serverUrl,
                    token: _token,
                    setupToken: _setupToken,
                    digitalItemsGrid: digitalItemsGrid,
                    onScan: _scanBarcode,
                    onCodeSubmitted: _searchProductByCode,
                    // Category Grid Props
                    isViewingCategoryProducts: _isViewingCategoryProducts,
                    isLoadingCategoryProducts: _isLoadingCategoryProducts,
                    onCategoryCardTap: _onCategoryCardTap,
                    onBackToCategories: _onBackToCategories,
                    // Digital Items Search
                    digitalItemsSearchController: _digitalItemsSearchController,
                    onDigitalItemsSearchChanged: (q) => _onDigitalItemsSearchChanged(q),
                    // Cart Section
                    cartItemCount: _cart.fold(0, (sum, item) => sum + (item['quantity'] as int? ?? 1)),
                    grandTotal: _grandTotal,
                    onCartTap: _showCartBottomSheet,
                    onHoldTap: _holdTransaction,
                    onCancelTap: _clearCart,
                    onCheckoutTap: _cart.isNotEmpty ? _showCheckoutBottomSheet : null,
                    ),
                  );
                }
              },
            ),
      // Show bottom bar only on mobile
      bottomNavigationBar: layoutMode == POSLayoutMode.mobile
          ? POSBottomBar(
              cartItemCount: _cart.fold(0, (sum, item) => sum + (item['quantity'] as int? ?? 1)),
              grandTotal: _grandTotal,
              onCartTap: _showCartBottomSheet,
              onHoldTap: _holdTransaction,
              onCancelTap: _clearCart,
              onCheckoutTap: _cart.isNotEmpty ? _showCheckoutBottomSheet : null,
            )
          : null,
    );
  }

  // Helper method to show customer selector
  void _showCustomerSelector() {
    // TODO: Implement customer selector dialog
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context).posCustomerSelectorComingSoon),
      ),
    );
  }

  Future<void> _performLogout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppKeys.loginKey);
    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => const LoginScreen(),
        ),
      );
    }
  }

  Widget _buildAppBarDropdown<T>({
    required BuildContext context,
    required bool isDark,
    required String label,
    required T? value,
    required List<DropdownMenuItem<T>> items,
    required Function(T?) onChanged,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isDark ? AppColors.greyscaleColor[700] : AppColors.greyscaleColor[50],
        border: Border.all(
          color: isDark
              ? AppColors.greyscaleColor[600]!
              : AppColors.greyscaleColor[200]!,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: items.any((item) => item.value == value) ? value : null,
          hint: Text(
            label,
            style: TextStyle(
              fontFamily: 'Geist',
              fontSize: 13,
              color: AppColors.greyscaleColor[400],
            ),
          ),
          icon: Icon(
            Icons.arrow_drop_down,
            size: 20,
            color: AppColors.greyscaleColor[400],
          ),
          dropdownColor: isDark ? AppColors.greyscaleColor[700] : Colors.white,
          items: items,
          onChanged: onChanged,
          style: TextStyle(
            fontFamily: 'Geist',
            fontSize: 13,
            color: isDark ? Colors.white : AppColors.greyscaleColor[900],
          ),
        ),
      ),
    );
  }
}

/// Compact top-right toast for cart actions
class _CartToast extends StatefulWidget {
  final String message;
  final VoidCallback onDismiss;

  const _CartToast({required this.message, required this.onDismiss});

  @override
  State<_CartToast> createState() => _CartToastState();
}

class _CartToastState extends State<_CartToast>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacity;
  late Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
    _opacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
    _slide = Tween<Offset>(
      begin: const Offset(0.3, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _controller.forward();
    Future.delayed(const Duration(milliseconds: 1200), _dismiss);
  }

  void _dismiss() {
    if (!mounted) return;
    _controller.reverse().then((_) {
      if (mounted) widget.onDismiss();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: MediaQuery.of(context).padding.top + 12,
      right: 16,
      child: SlideTransition(
        position: _slide,
        child: FadeTransition(
          opacity: _opacity,
          child: Material(
            color: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFF10B981),
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.check_circle_outline,
                    color: Colors.white,
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    widget.message,
                    style: const TextStyle(
                      fontFamily: 'Geist',
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ErrorToast extends StatefulWidget {
  final String message;
  final VoidCallback onDismiss;

  const _ErrorToast({required this.message, required this.onDismiss});

  @override
  State<_ErrorToast> createState() => _ErrorToastState();
}

class _ErrorToastState extends State<_ErrorToast>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacity;
  late Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
    _opacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
    _slide = Tween<Offset>(
      begin: const Offset(0.3, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _controller.forward();
    Future.delayed(const Duration(milliseconds: 1200), _dismiss);
  }

  void _dismiss() {
    if (!mounted) return;
    _controller.reverse().then((_) {
      if (mounted) widget.onDismiss();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: MediaQuery.of(context).padding.top + 12,
      right: 16,
      child: SlideTransition(
        position: _slide,
        child: FadeTransition(
          opacity: _opacity,
          child: Material(
            color: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFEF4444),
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline,
                    color: Colors.white,
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    widget.message,
                    style: const TextStyle(
                      fontFamily: 'Geist',
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
