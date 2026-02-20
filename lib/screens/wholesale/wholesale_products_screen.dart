/*
  Author Name: Harsh Master
  File Name: wholesale_products_screen
*/

import 'package:flutter/material.dart';
import 'package:tillmate/constants/colors.dart';
import 'package:tillmate/constants/keys.dart';
import 'package:tillmate/constants/spacing.dart';
import 'package:tillmate/utils/get_theme_color.dart';
import 'package:tillmate/utils/pos_layout_utils.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:tillmate/api/client.dart';
import 'package:tillmate/services/wholesale_cart_service.dart';
import 'package:tillmate/screens/wholesale/wholesale_cart_screen.dart';
import 'dart:convert';

class WholesaleProductsScreen extends StatefulWidget {
  final String type; // 'category', 'brand', or 'distributor'
  final int id;
  final String title;

  const WholesaleProductsScreen({
    super.key,
    required this.type,
    required this.id,
    required this.title,
  });

  @override
  State<WholesaleProductsScreen> createState() => _WholesaleProductsScreenState();
}

class _WholesaleProductsScreenState extends State<WholesaleProductsScreen> {
  final TextEditingController _searchController = TextEditingController();

  // Data
  List<Map<String, dynamic>> _products = [];
  Map<String, dynamic> _entity = {};
  double _walletBalance = 0.0;

  // State
  bool _isLoading = true;
  String? _token;
  String? _baseUrl;
  
  final WholesaleCartService _cartService = WholesaleCartService();

  @override
  void initState() {
    super.initState();
    _loadCart();
    _loadToken();
  }

  Future<void> _loadCart() async {
    await _cartService.loadCart();
    if (mounted) setState(() {});
  }

  Future<void> _loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString(AppKeys.loginKey);
    _baseUrl = prefs.getString(AppKeys.saleproInstallURL) ?? defaultApiURL;
    _loadData();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final setupToken = prefs.getString(AppKeys.saleproSetupToken);

    if (_token == null || _baseUrl == null || setupToken == null) {
      print('❌ Wholesale Products: Token, BaseUrl or SetupToken is null');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final uri = Uri.parse('$_baseUrl/wholesale/products');
      // Add query parameters for GET request
      final uriWithParams = uri.replace(queryParameters: {
        'type': widget.type,
        'id': widget.id.toString(),
        'search': _searchController.text,
        'token': setupToken,
      });

      final response = await http.get(
        uriWithParams,
        headers: {
          'Authorization': 'Bearer $_token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        if (data['success'] == true) {
          final products = List<Map<String, dynamic>>.from(data['data']['products'] ?? []);
          
          setState(() {
            _products = products;
            _entity = Map<String, dynamic>.from(data['data']['entity'] ?? {});
            _walletBalance = (data['data']['wallet_balance'] ?? 0.0).toDouble();
            _isLoading = false;
          });
        } else {
          setState(() => _isLoading = false);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(data['message'] ?? 'Failed to load products')),
            );
          }
        }
      } else {
        setState(() => _isLoading = false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Server Error: ${response.statusCode}')),
          );
        }
      }
    } catch (e) {
      print('Error loading products: $e');
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  void _onSearch(String value) {
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () async {
              await Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const WholesaleCartScreen(),
                ),
              );
              // Refresh state and data when coming back
              _loadData();
            },
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(Icons.shopping_cart_outlined),
                if (_cartService.itemCount > 0)
                  Positioned(
                    right: -4,
                    top: -4,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${_cartService.itemCount}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(50),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.kDefaultPadding,
              vertical: 8,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Wallet Balance',
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark
                        ? AppColors.greyscaleColor[300]
                        : AppColors.greyscaleColor[400],
                  ),
                ),
                Text(
                  '\$${_walletBalance.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          // Search Bar
          Container(
            padding: const EdgeInsets.all(AppSpacing.kDefaultPadding),
            child: TextField(
              controller: _searchController,
              onSubmitted: _onSearch,
              decoration: InputDecoration(
                hintText: 'Search products...',
                prefixIcon: Icon(
                  Icons.search,
                  color: AppColors.greyscaleColor[400],
                  size: 20,
                ),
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
                  borderSide: BorderSide(
                    color: getThemeColor(context)!.shade500,
                    width: 2,
                  ),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
            ),
          ),
          // Content
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _buildProductList(isDark),
          ),
        ],
      ),
    );
  }

  Widget _buildProductList(bool isDark) {
    if (_products.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.shopping_bag_outlined,
              size: 64,
              color: AppColors.greyscaleColor[300],
            ),
            const SizedBox(height: 16),
            Text(
              'No products found',
              style: TextStyle(
                fontSize: 16,
                color: AppColors.greyscaleColor[400],
              ),
            ),
          ],
        ),
      );
    }

    final isTablet = POSLayoutUtils.isTablet(context);

    // Use grid layout on tablets for better space utilization
    if (isTablet) {
      final crossAxisCount = POSLayoutUtils.getProductGridCrossAxisCount(context);
      final spacing = POSLayoutUtils.getGridSpacing(context);

      return RefreshIndicator(
        onRefresh: _loadData,
        child: GridView.builder(
          padding: const EdgeInsets.all(AppSpacing.kDefaultPadding),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: spacing,
            mainAxisSpacing: spacing,
            childAspectRatio: 0.85,
          ),
          itemCount: _products.length,
          itemBuilder: (context, index) {
            final product = _products[index];
            return _buildProductGridCard(product, isDark);
          },
        ),
      );
    }

    // Use list layout on phones
    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView.builder(
        padding: const EdgeInsets.all(AppSpacing.kDefaultPadding),
        itemCount: _products.length,
        itemBuilder: (context, index) {
          final product = _products[index];
          return _buildProductCard(product, isDark);
        },
      ),
    );
  }

  /// Grid card layout for tablets
  Widget _buildProductGridCard(Map<String, dynamic> product, bool isDark) {
    final isCompact = POSLayoutUtils.useCompactProductCard(context);
    final nameFontSize = isCompact ? 12.0 : 14.0;
    final priceFontSize = isCompact ? 13.0 : 15.0;
    final buttonFontSize = isCompact ? 10.0 : 12.0;
    final padding = isCompact ? 8.0 : 12.0;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.greyscaleColor[800] : Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Image
          Expanded(
            flex: 3,
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.greyscaleColor[100],
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(12),
                  topRight: Radius.circular(12),
                ),
              ),
              child: product['image'] != null && product['image'].toString().isNotEmpty
                  ? ClipRRect(
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(12),
                        topRight: Radius.circular(12),
                      ),
                      child: Image.network(
                        product['image'],
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return _buildPlaceholderIcon();
                        },
                      ),
                    )
                  : _buildPlaceholderIcon(),
            ),
          ),
          // Info
          Expanded(
            flex: 2,
            child: Padding(
              padding: EdgeInsets.all(padding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product['name'] ?? '',
                    style: TextStyle(
                      fontSize: nameFontSize,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : AppColors.textPrimary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const Spacer(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '\$${(product['price'] ?? 0).toString()}',
                        style: TextStyle(
                          fontSize: priceFontSize,
                          fontWeight: FontWeight.w700,
                          color: getThemeColor(context)!.shade500,
                        ),
                      ),
                      InkWell(
                        onTap: () async {
                          await _cartService.addToCart(product);
                          if (mounted) setState(() {});
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Added to cart'),
                              duration: Duration(seconds: 1),
                              backgroundColor: Colors.green,
                            ),
                          );
                        },
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: isCompact ? 8 : 10,
                            vertical: isCompact ? 4 : 6,
                          ),
                          decoration: BoxDecoration(
                            color: getThemeColor(context)!.shade500,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'Add',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                              fontSize: buttonFontSize,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductCard(Map<String, dynamic> product, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.greyscaleColor[800] : Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: AppColors.greyscaleColor[100],
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                bottomLeft: Radius.circular(12),
              ),
            ),
            child: product['image'] != null && product['image'].toString().isNotEmpty
                ? ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(12),
                      bottomLeft: Radius.circular(12),
                    ),
                    child: Image.network(
                      product['image'],
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return _buildPlaceholderIcon();
                      },
                    ),
                  )
                : _buildPlaceholderIcon(),
          ),
          // Info
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product['name'] ?? '',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : AppColors.textPrimary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  if (product['description'] != null)
                    Text(
                      product['description'],
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.greyscaleColor[400],
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '\$${(product['price'] ?? 0).toString()}',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: getThemeColor(context)!.shade500,
                        ),
                      ),
                      InkWell(
                        onTap: () async {
                          await _cartService.addToCart(product);
                          if (mounted) setState(() {});
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Added to cart'),
                              duration: Duration(seconds: 1),
                              backgroundColor: Colors.green,
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: getThemeColor(context)!.shade500,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'Add to Cart',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceholderIcon() {
    return Center(
      child: Icon(
        Icons.shopping_bag,
        size: 32,
        color: AppColors.greyscaleColor[300],
      ),
    );
  }
}
