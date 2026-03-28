/*
  Author Name: Harsh Master
  File Name: today_sale_profit_modal
  Description: Modal showing today's sale totals, payment breakdown, and profit data.
*/

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:tillmate/constants/colors.dart';
import 'package:tillmate/utils/is_dark.dart';
import 'package:tillmate/l10n/app_localizations.dart';

class TodaySaleProfitModal extends StatefulWidget {
  final String? serverUrl;
  final String? token;
  final String? setupToken;
  final int? warehouseId;

  const TodaySaleProfitModal({
    Key? key,
    this.serverUrl,
    this.token,
    this.setupToken,
    this.warehouseId,
  }) : super(key: key);

  @override
  State<TodaySaleProfitModal> createState() => _TodaySaleProfitModalState();
}

class _TodaySaleProfitModalState extends State<TodaySaleProfitModal>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  Map<String, dynamic>? _saleData;
  Map<String, dynamic>? _profitData;
  bool _isLoadingSales = true;
  bool _isLoadingProfit = true;
  String? _saleError;
  String? _profitError;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _fetchTodaySale();
    _fetchTodayProfit();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _fetchTodaySale() async {
    try {
      final uri = Uri.parse('${widget.serverUrl}/sales/today-sale').replace(
        queryParameters: {'token': widget.setupToken ?? ''},
      );
      debugPrint('TodaySale: Fetching $uri');
      final response = await http.get(uri, headers: {
        'Authorization': 'Bearer ${widget.token}',
        'Accept': 'application/json',
      });
      debugPrint('TodaySale: Status ${response.statusCode}, Body: ${response.body.substring(0, response.body.length > 200 ? 200 : response.body.length)}');
      if (response.statusCode == 200 && mounted) {
        setState(() {
          _saleData = jsonDecode(response.body);
          _isLoadingSales = false;
        });
      } else if (mounted) {
        setState(() {
          _saleError = 'Failed to load sales data (${response.statusCode})';
          _isLoadingSales = false;
        });
      }
    } catch (e) {
      debugPrint('Error fetching today sale: $e');
      if (mounted) {
        setState(() {
          _saleError = 'Failed to load sales data';
          _isLoadingSales = false;
        });
      }
    }
  }

  Future<void> _fetchTodayProfit() async {
    try {
      final whId = widget.warehouseId ?? 1;
      final uri = Uri.parse('${widget.serverUrl}/sales/today-profit/$whId').replace(
        queryParameters: {'token': widget.setupToken ?? ''},
      );
      final response = await http.get(uri, headers: {
        'Authorization': 'Bearer ${widget.token}',
        'Accept': 'application/json',
      });
      if (response.statusCode == 200 && mounted) {
        setState(() {
          _profitData = jsonDecode(response.body);
          _isLoadingProfit = false;
        });
      } else if (mounted) {
        setState(() {
          _profitError = 'Failed to load profit data';
          _isLoadingProfit = false;
        });
      }
    } catch (e) {
      debugPrint('Error fetching today profit: $e');
      if (mounted) {
        setState(() {
          _profitError = 'Failed to load profit data';
          _isLoadingProfit = false;
        });
      }
    }
  }

  String _fmt(dynamic value) {
    final num = double.tryParse(value?.toString() ?? '0') ?? 0;
    return '\$${num.toStringAsFixed(2)}';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = useThemeMode(context, light: false, dark: true);
    final loc = AppLocalizations.of(context)!;

    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 480, maxHeight: 520),
        decoration: BoxDecoration(
          color: isDark ? AppColors.greyscaleColor[800] : Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 12, 0),
              child: Row(
                children: [
                  Text(
                    '${loc.todaySale} & ${loc.todayProfit}',
                    style: TextStyle(
                      fontFamily: 'Geist',
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : AppColors.greyscaleColor[900],
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: Icon(Icons.close, color: AppColors.greyscaleColor[400]),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),

            // Tabs
            TabBar(
              controller: _tabController,
              labelColor: const Color(0xFF2D71F8),
              unselectedLabelColor: AppColors.greyscaleColor[400],
              indicatorColor: const Color(0xFF2D71F8),
              labelStyle: const TextStyle(fontFamily: 'Geist', fontSize: 14, fontWeight: FontWeight.w600),
              tabs: [
                Tab(text: loc.sale),
                Tab(text: loc.todayProfit),
              ],
            ),

            // Content
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildSalesTab(isDark, context),
                  _buildProfitTab(isDark, context),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSalesTab(bool isDark, BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    if (_isLoadingSales) {
      return const Center(child: CircularProgressIndicator(strokeWidth: 2));
    }
    if (_saleError != null) {
      return Center(
        child: Text(_saleError!, style: TextStyle(color: AppColors.greyscaleColor[400])),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Column(
        children: [
          _row(loc.totalSaleAmount, _fmt(_saleData?['total_sale_amount']), isDark),
          _divider(isDark),
          _row(loc.totalPayment, _fmt(_saleData?['total_payment']), isDark),
          // Payment breakdown
          _subRow(loc.cash, _fmt(_saleData?['cash_payment']), isDark),
          _subRow(loc.card, _fmt(_saleData?['credit_card_payment']), isDark),
          _divider(isDark),
          _row(loc.totalSaleReturn, _fmt(_saleData?['total_sale_return']), isDark),
          _divider(isDark),
          _row(loc.totalExpense, _fmt(_saleData?['total_expense']), isDark),
          const SizedBox(height: 16),
          // Total Cash highlighted
          _highlightBox(
            loc.totalCash,
            _fmt(_saleData?['total_cash']),
          ),
        ],
      ),
    );
  }

  Widget _buildProfitTab(bool isDark, BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    if (_isLoadingProfit) {
      return const Center(child: CircularProgressIndicator(strokeWidth: 2));
    }
    if (_profitError != null) {
      return Center(
        child: Text(_profitError!, style: TextStyle(color: AppColors.greyscaleColor[400])),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Column(
        children: [
          _row(loc.productRevenue, _fmt(_profitData?['product_revenue']), isDark),
          _divider(isDark),
          _row(loc.totalCost, _fmt(_profitData?['product_cost']), isDark),
          _divider(isDark),
          _row(loc.expense, _fmt(_profitData?['expense_amount']), isDark),
          const SizedBox(height: 16),
          // Profit highlighted
          _highlightBox(
            loc.todayProfit,
            _fmt(_profitData?['profit']),
          ),
        ],
      ),
    );
  }

  Widget _highlightBox(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF2D71F8).withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF2D71F8).withOpacity(0.3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Geist',
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: Color(0xFF2D71F8),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontFamily: 'Geist',
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Color(0xFF2D71F8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String value, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Geist',
              fontSize: 14,
              color: isDark ? AppColors.greyscaleColor[300] : AppColors.greyscaleColor[600],
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Geist',
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : AppColors.greyscaleColor[900],
            ),
          ),
        ],
      ),
    );
  }

  Widget _subRow(String label, String value, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      margin: const EdgeInsets.only(left: 16, top: 2, bottom: 2),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.greyscaleColor[700]?.withOpacity(0.5)
            : AppColors.greyscaleColor[50],
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Geist',
              fontSize: 12,
              color: AppColors.greyscaleColor[400],
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Geist',
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: isDark ? AppColors.greyscaleColor[300] : AppColors.greyscaleColor[700],
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider(bool isDark) {
    return Divider(
      height: 1,
      color: isDark ? AppColors.greyscaleColor[700] : AppColors.greyscaleColor[100],
    );
  }
}
