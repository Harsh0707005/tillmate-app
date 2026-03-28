/*
  Author Name: Harsh Master
  File Name: digital_items_screen
*/

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:tillmate/api/digital_items.dart';
import 'package:tillmate/constants/colors.dart';
import 'package:tillmate/constants/keys.dart';
import 'package:tillmate/constants/spacing.dart';
import 'package:tillmate/models/digital_item.dart';
import 'package:tillmate/screens/digital_items/widgets/gift_card_grid.dart';
import 'package:tillmate/screens/digital_items/widgets/topup_grid.dart';
import 'package:tillmate/utils/get_theme_color.dart';
import 'package:tillmate/widgets/drawer.dart';
import 'package:tillmate/widgets/app_bar_actions.dart';
import 'package:tillmate/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DigitalItemsScreen extends StatefulWidget {
  const DigitalItemsScreen({super.key});

  @override
  State<DigitalItemsScreen> createState() => _DigitalItemsScreenState();
}

class _DigitalItemsScreenState extends State<DigitalItemsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final DigitalItemsAPI _api = DigitalItemsAPI();
  final TextEditingController _searchController = TextEditingController();

  // Data
  List<GiftCard> _giftCards = [];
  List<TopupProduct> _topupProducts = [];
  List<Country> _countries = [];
  WalletBalance? _walletBalance;

  // State
  static const bool _showGiftCardTab = false; // Set true to show Gift Cards tab
  static const int _searchDebounceMs = 1500;
  static const int _topupPageSize = 20;
  Timer? _searchDebounce;
  bool _isLoading = true;
  bool _isLoadingMore = false;
  String? _selectedCountryCode;
  int _currentPage = 1;
  bool _hasNextPage = true;
  String? _token;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: _showGiftCardTab ? 2 : 1,
      vsync: this,
      initialIndex: _showGiftCardTab ? 0 : 0,
    );
    _tabController.addListener(_onTabChanged);
    _loadToken();
  }

  Future<void> _loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString(AppKeys.loginKey);
    _loadInitialData();
  }

  void _onTabChanged() {
    if (_tabController.indexIsChanging) {
      setState(() {
        _searchController.clear();
        _currentPage = 1;
        _hasNextPage = true;
      });
      _loadData();
    }
  }

  Future<void> _loadInitialData() async {
    print('[DigitalItemsScreen] _loadInitialData - Starting...');
    setState(() => _isLoading = true);

    // Load countries and wallet balance in parallel
    print('[DigitalItemsScreen] Loading countries and wallet balance...');
    final results = await Future.wait([
      _api.getCountries(token: _token),
      _api.getWalletBalance(token: _token),
    ]);

    _countries = results[0] as List<Country>;
    _walletBalance = results[1] as WalletBalance?;
    
    print('[DigitalItemsScreen] Countries loaded: ${_countries.length}');
    print('[DigitalItemsScreen] Wallet balance: ${_walletBalance?.balance ?? "null"}');

    await _loadData();
  }

  Future<void> _refreshWalletBalance() async {
    final balance = await _api.getWalletBalance(token: _token);
    if (mounted) {
      setState(() => _walletBalance = balance);
    }
  }

  Future<void> _loadData() async {
    print('[DigitalItemsScreen] _loadData - Tab: ${_tabController.index}, Page: $_currentPage');
    setState(() => _isLoading = true);

    final isGiftCardsTab = _showGiftCardTab && _tabController.index == 0;
    if (isGiftCardsTab) {
      // Gift Cards tab
      print('[DigitalItemsScreen] Loading gift cards...');
      final giftCards = await _api.getGiftCards(
        token: _token,
        page: _currentPage,
        search: _searchController.text,
        countryCode: _selectedCountryCode,
      );
      print('[DigitalItemsScreen] Gift cards loaded: ${giftCards.length}');
      setState(() {
        _giftCards = giftCards;
        _hasNextPage = giftCards.length >= 20;
        _isLoading = false;
      });
    } else {
      // Topups tab - paginated (20 per page), search hits API
      print('[DigitalItemsScreen] Loading topups (page 1, limit $_topupPageSize)...');
      final topups = await _api.getTopupProducts(
        token: _token,
        search: _searchController.text.trim().isNotEmpty ? _searchController.text.trim() : null,
        countryCode: _selectedCountryCode,
        page: 1,
        limit: _topupPageSize,
      );
      print('[DigitalItemsScreen] Topups loaded: ${topups.length}');
      setState(() {
        _topupProducts = topups;
        _isLoading = false;
      });
    }
  }

  Future<void> _loadMoreGiftCards() async {
    if (_isLoadingMore || !_hasNextPage) return;

    setState(() => _isLoadingMore = true);

    final moreCards = await _api.getGiftCards(
      token: _token,
      page: _currentPage + 1,
      search: _searchController.text,
      countryCode: _selectedCountryCode,
    );

    setState(() {
      _giftCards.addAll(moreCards);
      _currentPage++;
      _hasNextPage = moreCards.length >= 20;
      _isLoadingMore = false;
    });
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: _searchDebounceMs), () {
      if (mounted) _loadData();
    });
  }

  void _onCountryChanged(String? countryCode) {
    setState(() {
      _selectedCountryCode = countryCode;
      _currentPage = 1;
      _hasNextPage = true;
    });
    _loadData();
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.digitalItemsTitle),
        elevation: 0,
        actions: kAppBarTrailingWithProfile,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(100),
          child: Column(
            children: [
              // Wallet Balance Row
              if (_walletBalance != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.kDefaultPadding,
                    vertical: 8,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        loc.digitalWalletBalance,
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark
                              ? AppColors.greyscaleColor[300]
                              : AppColors.greyscaleColor[400],
                        ),
                      ),
                      Text(
                        _walletBalance!.formattedBalance,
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
                  tabs: _showGiftCardTab
                      ? [
                          Tab(text: loc.digitalTabGiftCards),
                          Tab(text: loc.digitalTabTopups),
                        ]
                      : [
                          Tab(text: loc.digitalTabTopups),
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
          // Search and Filter Bar
          Container(
            padding: const EdgeInsets.all(AppSpacing.kDefaultPadding),
            child: Column(
              children: [
                // Search Input (debounced 1.5s, hits API)
                TextField(
                  controller: _searchController,
                  onChanged: _onSearchChanged,
                  decoration: InputDecoration(
                    hintText: loc.digitalSearchHint,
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
                const SizedBox(height: 12),
                // Country Filter
                if (_countries.isNotEmpty)
                  Container(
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
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedCountryCode,
                        hint: Row(
                          children: [
                            Icon(
                              Icons.public,
                              size: 16,
                              color: AppColors.greyscaleColor[400],
                            ),
                            const SizedBox(width: 8),
                            Text(
                              loc.digitalAllCountries,
                              style: TextStyle(
                                color: AppColors.greyscaleColor[400],
                              ),
                            ),
                          ],
                        ),
                        isExpanded: true,
                        icon: Icon(
                          Icons.keyboard_arrow_down,
                          color: isDark ? Colors.white : AppColors.textPrimary,
                        ),
                        dropdownColor: isDark
                            ? AppColors.greyscaleColor[700]
                            : Colors.white,
                        items: [
                          DropdownMenuItem<String>(
                            value: null,
                            child: Row(
                              children: [
                                Icon(
                                  Icons.public,
                                  size: 16,
                                  color: AppColors.greyscaleColor[400],
                                ),
                                const SizedBox(width: 8),
                                Text(loc.digitalAllCountries),
                              ],
                            ),
                          ),
                          ..._countries.map((country) {
                            return DropdownMenuItem<String>(
                              value: country.code,
                              child: Text(country.name),
                            );
                          }),
                        ],
                        onChanged: _onCountryChanged,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          // Content
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : TabBarView(
                    controller: _tabController,
                    children: _showGiftCardTab
                        ? [
                            // Gift Cards Tab
                            GiftCardGrid(
                              giftCards: _giftCards,
                              isLoadingMore: _isLoadingMore,
                              hasNextPage: _hasNextPage,
                              onLoadMore: _loadMoreGiftCards,
                              onRefresh: _loadData,
                              walletBalance: _walletBalance,
                              token: _token,
                            ),
                            // Topups Tab
                            TopupGrid(
                              topupProducts: _topupProducts,
                              onRefresh: _loadData,
                              walletBalance: _walletBalance,
                              token: _token,
                              countries: _countries,
                              standaloneMode: true,
                              onPurchaseComplete: _refreshWalletBalance,
                            ),
                          ]
                        : [
                            // Topups Tab only (Gift Cards hidden)
                            TopupGrid(
                              topupProducts: _topupProducts,
                              onRefresh: _loadData,
                              walletBalance: _walletBalance,
                              token: _token,
                              countries: _countries,
                              standaloneMode: true,
                              onPurchaseComplete: _refreshWalletBalance,
                            ),
                          ],
                  ),
          ),
        ],
      ),
    );
  }
}
