/*
  Author Name: Harsh Master
  File Name: pos_screen
*/

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:salepro/api/client.dart';
import 'package:salepro/constants/colors.dart';
import 'package:salepro/constants/keys.dart';
import 'package:salepro/constants/spacing.dart';
import 'package:salepro/screens/pos/widgets/cart_bottom_sheet.dart';
import 'package:salepro/screens/pos/widgets/checkout_bottom_sheet.dart';
import 'package:salepro/screens/pos/widgets/pos_bottom_bar.dart';
import 'package:salepro/screens/pos/widgets/pos_menu_drawer.dart';
import 'package:salepro/screens/pos/widgets/product_grid.dart';
import 'package:salepro/screens/pos/widgets/category_tabs.dart';
import 'package:salepro/screens/pos/widgets/product_search_delegate.dart';
import 'package:salepro/utils/get_theme_color.dart';
import 'package:salepro/utils/is_dark.dart';
import 'package:salepro/utils/pos_layout_utils.dart';
import 'package:salepro/widgets/drawer.dart';
import 'package:shared_preferences/shared_preferences.dart';

class POSScreen extends StatefulWidget {
  const POSScreen({super.key});

  @override
  State<POSScreen> createState() => _POSScreenState();
}

class _POSScreenState extends State<POSScreen> with SingleTickerProviderStateMixin {
  // Controllers
  final TextEditingController _searchController = TextEditingController();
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
  String _digitalSubTab = 'gift-cards'; // 'gift-cards', 'topups'

  // Totals
  double _subtotal = 0.0;
  double _discount = 0.0;
  double _tax = 0.0;
  double _grandTotal = 0.0;

  // Settings
  Map<String, dynamic> _posSettings = {};
  Map<String, dynamic>? _selectedCustomer;
  String _orderNumber = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(_onTabChanged);
    _loadToken();
    _scrollController.addListener(_onScroll);
    _generateOrderNumber();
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
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Authentication error. Please re-configure the app and login again.'),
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
    setState(() => _isLoading = true);

    await Future.wait([
      _loadCategories(),
      _loadProducts(),
      _loadPOSSettings(),
    ]);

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
        if (data['data'] != null) {
          setState(() {
            _categories = List<Map<String, dynamic>>.from(data['data']);
          });
          debugPrint('POS: Loaded ${_categories.length} categories');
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
      } else {
        debugPrint('POS: ERROR - Failed to load products: ${response.statusCode}');
        debugPrint('POS: ERROR - Response: ${response.body}');
        setState(() => _isLoadingMore = false);
      }
    } catch (e, stackTrace) {
      debugPrint('POS: ERROR - Exception loading products: $e');
      debugPrint('POS: ERROR - Stack trace: $stackTrace');
      setState(() => _isLoadingMore = false);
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
        setState(() {
          _posSettings = data['data'] ?? {};
        });
        debugPrint('POS: Loaded POS settings');
      } else {
        debugPrint('POS: ERROR - Failed to load POS settings: ${response.body}');
      }
    } catch (e) {
      debugPrint('POS: ERROR - Exception loading POS settings: $e');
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
            break;
          case 1:
            _activeTab = 'categories';
            break;
          case 2:
            _activeTab = 'digital';
            break;
        }
        _currentPage = 1;
        _hasNextPage = true;
      });
      
      // Load appropriate data based on active tab
      if (_activeTab == 'digital') {
        // Load digital items based on current sub-tab
        if (_digitalSubTab == 'gift-cards') {
          _loadGiftCards();
        } else {
          _loadTopupProducts();
        }
      } else {
        _loadProducts();
      }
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

  void _onDigitalSubTabChanged(String subTab) {
    setState(() {
      _digitalSubTab = subTab;
    });
    
    // Load appropriate digital items
    if (subTab == 'gift-cards') {
      _loadGiftCards();
    } else if (subTab == 'topups') {
      _loadTopupProducts();
    }
  }

  Future<void> _loadGiftCards() async {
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
    }
  }

  Future<void> _loadTopupProducts() async {
    try {
      final uri = Uri.parse('$_serverUrl/digital-items/topup-products').replace(
        queryParameters: {
          'token': _setupToken ?? '',
          'countryCode': 'JM', // Default to Jamaica
        },
      );

      debugPrint('POS: Loading topup products - $uri');
      final response = await http.get(uri, headers: _buildHeaders());

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _topupProducts = List<Map<String, dynamic>>.from(data['products'] ?? []);
        });
        debugPrint('POS: Loaded ${_topupProducts.length} topup products');
      }
    } catch (e) {
      debugPrint('POS: ERROR - Exception loading topup products: $e');
    }
  }

  void _addToCart(Map<String, dynamic> product) {
    setState(() {
      final existingIndex = _cart.indexWhere((item) => item['id'] == product['id']);

      if (existingIndex >= 0) {
        _cart[existingIndex]['quantity'] = (_cart[existingIndex]['quantity'] ?? 1) + 1;
      } else {
        _cart.add({
          ...product,
          'quantity': 1,
        });
      }
      _calculateTotals();
    });

    // Show feedback
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${product['name']} added to cart'),
        duration: const Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.only(
          bottom: 80,
          left: AppSpacing.kDefaultPadding,
          right: AppSpacing.kDefaultPadding,
        ),
      ),
    );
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

  void _removeFromCart(int index) {
    setState(() {
      _cart.removeAt(index);
      _calculateTotals();
    });
  }

  void _clearCart() {
    setState(() {
      _cart.clear();
      _calculateTotals();
      _generateOrderNumber();
    });
  }

  void _calculateTotals() {
    double subtotal = 0.0;
    double tax = 0.0;

    for (final item in _cart) {
      final price = double.tryParse(item['price']?.toString() ?? '0') ?? 0.0;
      final quantity = item['quantity'] ?? 1;
      final itemTax = double.tryParse(item['tax']?.toString() ?? '0') ?? 0.0;

      subtotal += price * quantity;
      tax += itemTax * quantity;
    }

    setState(() {
      _subtotal = subtotal;
      _tax = tax;
      _grandTotal = subtotal + tax - _discount;
    });
  }

  void _showCartBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => CartBottomSheet(
        cart: _cart,
        subtotal: _subtotal,
        discount: _discount,
        tax: _tax,
        grandTotal: _grandTotal,
        onUpdateQuantity: _updateCartItemQuantity,
        onRemoveItem: _removeFromCart,
        onClearCart: _clearCart,
        onCheckout: () {
          Navigator.pop(context);
          _showCheckoutBottomSheet();
        },
      ),
    );
  }

  void _showCheckoutBottomSheet() {
    // Get warehouse_id from POS settings
    final warehouseId = _posSettings['warehouse_id'] ?? 1;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => CheckoutBottomSheet(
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
        onPaymentComplete: (success) {
          if (success) {
            _clearCart();
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Payment completed successfully!'),
                backgroundColor: Colors.green,
              ),
            );
          }
        },
        onCustomerSelected: (customer) {
          setState(() {
            _selectedCustomer = customer;
          });
        },
      ),
    );
  }

  void _showPOSMenuDrawer() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => POSMenuDrawer(
        onRecentTransactions: () {
          Navigator.pop(context);
          // TODO: Show recent transactions
        },
        onPrintLastReceipt: () {
          Navigator.pop(context);
          // TODO: Print last receipt
        },
        onRegisterDetails: () {
          Navigator.pop(context);
          // TODO: Show register details
        },
        onTodaySales: () {
          Navigator.pop(context);
          // TODO: Show today's sales
        },
      ),
    );
  }

  void _holdTransaction() {
    if (_cart.isEmpty) return;

    // TODO: Implement hold transaction logic
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Transaction held'),
        backgroundColor: Colors.orange,
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  Widget _buildDigitalItemsGrid(BuildContext context, bool isDark, dynamic themeColor) {
    final items = _digitalSubTab == 'gift-cards' ? _giftCards : _topupProducts;
    final crossAxisCount = POSLayoutUtils.getProductGridCrossAxisCount(context);
    final aspectRatio = POSLayoutUtils.getProductCardAspectRatio(context);
    final spacing = POSLayoutUtils.getGridSpacing(context);

    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.card_giftcard,
              size: 64,
              color: AppColors.greyscaleColor[400],
            ),
            const SizedBox(height: 16),
            Text(
              _digitalSubTab == 'gift-cards' 
                  ? 'No gift cards available'
                  : 'No topup products available',
              style: TextStyle(
                color: AppColors.greyscaleColor[400],
                fontSize: 16,
              ),
            ),
          ],
        ),
      );
    }
    
    return GridView.builder(
      padding: const EdgeInsets.all(AppSpacing.kDefaultPadding),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        childAspectRatio: aspectRatio,
        crossAxisSpacing: spacing,
        mainAxisSpacing: spacing,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return _buildDigitalItemCard(context, item, isDark, themeColor);
      },
    );
  }
  
  Widget _buildDigitalItemCard(BuildContext context, Map<String, dynamic> item, bool isDark, dynamic themeColor) {
    final isGiftCard = _digitalSubTab == 'gift-cards';
    final name = item['productName'] ?? item['name'] ?? 'Unknown';
    final imageUrl = item['imageUrl'] ?? item['image'];
    final isCompact = POSLayoutUtils.useCompactProductCard(context);
    final imageHeight = isCompact ? 80.0 : 120.0;
    
    return GestureDetector(
      onTap: () {
        // TODO: Show digital item purchase dialog
        debugPrint('Digital item tapped: $name');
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
            Expanded(
              child: Padding(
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
                    const Spacer(),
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
                        isGiftCard ? 'Gift Card' : 'Mobile Topup',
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
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = useThemeMode(context, light: false, dark: true);
    final themeColor = getThemeColor(context);

    return Scaffold(
      backgroundColor: isDark ? AppColors.greyscaleColor[800] : AppColors.greyscaleColor[50],
      appBar: AppBar(
        elevation: 0,
        backgroundColor: isDark ? AppColors.greyscaleColor[800] : Colors.white,
        title: Text(
          'POS',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white : AppColors.textPrimary,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(
              Icons.menu,
              color: isDark ? Colors.white : AppColors.textPrimary,
            ),
            onPressed: _showPOSMenuDrawer,
          ),
        ],
      ),
      drawer: const AppDrawer(),
      body: Column(
        children: [
          // Search Bar
          Container(
            padding: const EdgeInsets.all(AppSpacing.kDefaultPadding),
            color: isDark ? AppColors.greyscaleColor[800] : Colors.white,
            child: GestureDetector(
              onTap: () async {
                final result = await showSearch(
                  context: context,
                  delegate: ProductSearchDelegate(
                    serverUrl: _serverUrl ?? '',
                    token: _token,
                    setupToken: _setupToken,
                    onProductSelected: _addToCart,
                  ),
                );
                // Product is automatically added by the delegate
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.greyscaleColor[700]
                      : AppColors.greyscaleColor[50],
                  border: Border.all(
                    color: isDark
                        ? AppColors.greyscaleColor[600]!
                        : AppColors.greyscaleColor[200]!,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.search,
                      color: AppColors.greyscaleColor[400],
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Search products...',
                      style: TextStyle(
                        color: AppColors.greyscaleColor[400],
                        fontSize: 16,
                      ),
                    ),
                    const Spacer(),
                    Icon(
                      FontAwesomeIcons.barcode,
                      color: themeColor?.shade500,
                      size: 20,
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Category Tabs
          Container(
            color: isDark ? AppColors.greyscaleColor[800] : Colors.white,
            child: CategoryTabs(
              tabController: _tabController,
              categories: _categories,
              selectedCategory: _selectedCategory,
              onCategorySelected: _onCategorySelected,
              activeTab: _activeTab,
              digitalSubTab: _digitalSubTab,
              onDigitalSubTabChanged: _onDigitalSubTabChanged,
            ),
          ),

          // Products/Digital Items Grid
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _activeTab == 'digital'
                    ? _buildDigitalItemsGrid(context, isDark, themeColor)
                    : ProductGrid(
                        products: _products,
                        scrollController: _scrollController,
                        isLoadingMore: _isLoadingMore,
                        onProductTap: _addToCart,
                      ),
          ),
        ],
      ),
      bottomNavigationBar: POSBottomBar(
        cartItemCount: _cart.fold(0, (sum, item) => sum + (item['quantity'] as int? ?? 1)),
        grandTotal: _grandTotal,
        onCartTap: _showCartBottomSheet,
        onHoldTap: _holdTransaction,
        onCancelTap: _clearCart,
        onCheckoutTap: _cart.isNotEmpty ? _showCheckoutBottomSheet : null,
      ),
    );
  }
}
