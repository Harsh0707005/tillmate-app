/*
  Author Name: Harsh Master
  File Name: wholesale_screen
*/

import 'package:flutter/material.dart';
import 'package:tillmate/constants/colors.dart';
import 'package:tillmate/constants/keys.dart';
import 'package:tillmate/constants/spacing.dart';
import 'package:tillmate/l10n/app_localizations.dart';
import 'package:tillmate/utils/get_theme_color.dart';
import 'package:tillmate/utils/pos_layout_utils.dart';
import 'package:tillmate/widgets/drawer.dart';
import 'package:tillmate/widgets/app_bar_actions.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:tillmate/api/client.dart';
import 'package:tillmate/screens/wholesale/wholesale_products_screen.dart';
import 'dart:convert';

class WholesaleScreen extends StatefulWidget {
  const WholesaleScreen({super.key});

  @override
  State<WholesaleScreen> createState() => _WholesaleScreenState();
}

class _WholesaleScreenState extends State<WholesaleScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();

  // Data
  List<Map<String, dynamic>> _categories = [];
  List<Map<String, dynamic>> _brands = [];
  List<Map<String, dynamic>> _distributors = [];
  double _walletBalance = 0.0;

  // State
  bool _isLoading = true;
  String? _token;
  String? _baseUrl;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(_onTabChanged);
    _loadToken();
  }

  Future<void> _loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString(AppKeys.loginKey);
    _baseUrl = prefs.getString(AppKeys.saleproInstallURL) ?? defaultApiURL;
    _loadData();
  }

  void _onTabChanged() {
    if (_tabController.indexIsChanging) {
      setState(() {
        _searchController.clear();
      });
      _loadData();
    }
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final setupToken = prefs.getString(AppKeys.saleproSetupToken);

    if (_token == null || _baseUrl == null || setupToken == null) {
      print('❌ Wholesale: Token, BaseUrl or SetupToken is null');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final uri = Uri.parse('$_baseUrl/wholesale/wholesale-data').replace(
        queryParameters: {
          'token': setupToken,
        },
      );
      
      final requestBody = {
        'search': _searchController.text,
      };

      final response = await http.post(
        uri,
        headers: {
          'Authorization': 'Bearer $_token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(requestBody),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        if (data['success'] == true) {
          final categories = List<Map<String, dynamic>>.from(data['data']['categories'] ?? []);
          final brands = List<Map<String, dynamic>>.from(data['data']['brands'] ?? []);
          final distributors = List<Map<String, dynamic>>.from(data['data']['distributors'] ?? []);
          
          setState(() {
            _categories = categories;
            _brands = brands;
            _distributors = distributors;
            _walletBalance = (data['data']['wallet_balance'] ?? 0.0).toDouble();
            _isLoading = false;
          });
        } else {
          setState(() => _isLoading = false);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(data['message'] ?? 'Failed to load data')),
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
      print('Error loading wholesale data: $e');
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
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final loc = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.wholesale),
        elevation: 0,
        actions: kAppBarTrailingWithProfile,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(100),
          child: Column(
            children: [
              // Wallet Balance Row
              Container(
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
              // Tab Bar
              Container(
                margin: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.kDefaultPadding,
                ),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.greyscaleColor[700]
                      : AppColors.greyscaleColor[50],
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.all(4),
                child: TabBar(
                  controller: _tabController,
                  indicator: BoxDecoration(
                    color: isDark ? AppColors.greyscaleColor[600] : Colors.white,
                    borderRadius: BorderRadius.circular(6),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  indicatorSize: TabBarIndicatorSize.tab,
                  dividerColor: Colors.transparent,
                  labelColor: isDark ? Colors.white : AppColors.textPrimary,
                  unselectedLabelColor: isDark
                      ? AppColors.greyscaleColor[300]
                      : AppColors.greyscaleColor[400],
                  labelStyle: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                  tabs: const [
                    Tab(text: 'Categories'),
                    Tab(text: 'Brands'),
                    Tab(text: 'Distributors'),
                  ],
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
      drawer: const AppDrawer(),
      body: Column(
        children: [
          // Search Bar
          Container(
            padding: const EdgeInsets.all(AppSpacing.kDefaultPadding),
            child: TextField(
              controller: _searchController,
              onSubmitted: _onSearch,
              decoration: InputDecoration(
                hintText: 'Search categories, brands, or distributors',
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
                : TabBarView(
                    controller: _tabController,
                    children: [
                      _buildGrid(_categories, isDark, 'category'),
                      _buildGrid(_brands, isDark, 'brand'),
                      _buildGrid(_distributors, isDark, 'distributor'),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildGrid(List<Map<String, dynamic>> items, bool isDark, String type) {
    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.store,
              size: 64,
              color: AppColors.greyscaleColor[300],
            ),
            const SizedBox(height: 16),
            Text(
              'No items found',
              style: TextStyle(
                fontSize: 16,
                color: AppColors.greyscaleColor[400],
              ),
            ),
          ],
        ),
      );
    }

    final crossAxisCount = POSLayoutUtils.getProductGridCrossAxisCount(context);
    final aspectRatio = POSLayoutUtils.getProductCardAspectRatio(context);
    final spacing = POSLayoutUtils.getGridSpacing(context);
    final isCompact = POSLayoutUtils.useCompactProductCard(context);

    return RefreshIndicator(
      onRefresh: _loadData,
      child: GridView.builder(
        padding: const EdgeInsets.all(AppSpacing.kDefaultPadding),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          crossAxisSpacing: spacing,
          mainAxisSpacing: spacing,
          childAspectRatio: aspectRatio,
        ),
        itemCount: items.length,
        itemBuilder: (context, index) {
          final item = items[index];
          return _buildCard(item, isDark, type, isCompact);
        },
      ),
    );
  }

  Widget _buildCard(Map<String, dynamic> item, bool isDark, String type, bool isCompact) {
    final nameFontSize = isCompact ? 13.0 : 16.0;
    final countFontSize = isCompact ? 10.0 : 12.0;
    final iconSize = isCompact ? 36.0 : 48.0;
    final padding = isCompact ? 8.0 : 12.0;

    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => WholesaleProductsScreen(
              type: type,
              id: item['id'],
              title: item['name'] ?? '',
            ),
          ),
        ).then((_) => _loadData());
      },
      child: Container(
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
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.greyscaleColor[100],
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12),
                  ),
                ),
                child: item['image'] != null && item['image'].toString().isNotEmpty
                    ? ClipRRect(
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(12),
                          topRight: Radius.circular(12),
                        ),
                        child: Image.network(
                          item['image'],
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return _buildPlaceholderIcon(size: iconSize);
                          },
                        ),
                      )
                    : _buildPlaceholderIcon(size: iconSize),
              ),
            ),
            // Info
            Padding(
              padding: EdgeInsets.all(padding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    item['name'] ?? '',
                    style: TextStyle(
                      fontSize: nameFontSize,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : AppColors.textPrimary,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: isCompact ? 2 : 4),
                  Text(
                    '${item['items_count'] ?? 0} ${(item['items_count'] ?? 0) == 1 ? 'Item' : 'Items'}',
                    style: TextStyle(
                      fontSize: countFontSize,
                      color: AppColors.greyscaleColor[400],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholderIcon({double size = 48}) {
    return Center(
      child: Icon(
        Icons.store,
        size: size,
        color: AppColors.greyscaleColor[300],
      ),
    );
  }
}
