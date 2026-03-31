/*
  Summary Report Screen (Profit & Loss)
  Matches web UI design with metric cards
*/

import 'package:flutter/material.dart';
import 'package:tillmate/l10n/app_localizations.dart';
import 'package:tillmate/utils/get_theme_color.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tillmate/constants/keys.dart';
import 'package:tillmate/widgets/app_bar_actions.dart';

class SummaryReportScreen extends StatefulWidget {
  const SummaryReportScreen({super.key});

  @override
  State<SummaryReportScreen> createState() => _SummaryReportScreenState();
}

class _SummaryReportScreenState extends State<SummaryReportScreen> {
  bool _isLoading = true;
  Map<String, dynamic>? _reportData;
  String _startDate = '';
  String _endDate = '';
  
  @override
  void initState() {
    super.initState();
    // Default to current year
    final now = DateTime.now();
    _startDate = '${now.year}-01-01';
    _endDate = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    _fetchData();
  }
  
  Future<void> _fetchData() async {
    setState(() {
      _isLoading = true;
    });
    
    try {
      final prefs = await SharedPreferences.getInstance();
      final spToken = prefs.getString(AppKeys.saleproSetupToken) ?? '';
      final token = prefs.getString(AppKeys.loginKey) ?? '';
      final serverUrl = prefs.getString(AppKeys.saleproInstallURL) ?? '';
      
      final response = await http.post(
        Uri.parse('$serverUrl/reports/summary?token=$spToken'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'start_date': _startDate,
          'end_date': _endDate,
        }),
      );
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true && data['data'] != null) {
          setState(() {
            _reportData = Map<String, dynamic>.from(data['data'] as Map);
          });
        }
      } else {
        debugPrint('Summary report response: ${response.statusCode}');
      }
      
    } catch (e) {
      debugPrint('Error fetching summary report: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }
  
  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(loc.summaryReport),
        actions: kAppBarTrailingWithProfile,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _reportData == null
              ? RefreshIndicator(
                  onRefresh: _fetchData,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: SizedBox(
                      height: MediaQuery.of(context).size.height * 0.5,
                      child: Center(
                        child: Text(
                          loc.summaryReportCouldNotLoad,
                          style: const TextStyle(color: Color(0xFF6B7280)),
                        ),
                      ),
                    ),
                  ),
                )
              : RefreshIndicator(
              onRefresh: _fetchData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Date range
                    Text(
                      '$_startDate — $_endDate',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF6B7280),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Net Profit/Loss — full width
                    _buildNetProfitCard(),
                    const SizedBox(height: 12),
                    // Metric cards — GridView enforces identical cell dimensions.
                    // mainAxisExtent is set to fit the tallest card (5 breakdown rows).
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                        mainAxisExtent: 172,
                      ),
                      itemCount: 7,
                      itemBuilder: (context, i) {
                        final loc = AppLocalizations.of(context)!;
                        switch (i) {
                          case 0:
                            return _buildMetricCard(
                              loc.expense,
                              _safeNum(_reportData!['expense']),
                              const Color(0xFFFEE9E9),
                              const Color(0xFFE34E4E),
                              Icons.trending_down,
                              breakdown: [
                                _buildBreakdownRow(loc.summaryReportPurchases, _reportData!['purchases']?['grand_total']),
                                _buildBreakdownRow(loc.paid, _reportData!['purchases']?['paid_amount']),
                                _buildBreakdownRow(loc.tax, _reportData!['purchases']?['tax']),
                                _buildBreakdownRow(loc.discount, _reportData!['purchases']?['discount']),
                              ],
                            );
                          case 1:
                            return _buildMetricCard(
                              loc.income,
                              _safeNum(_reportData!['income']),
                              const Color(0xFFD8F9E0),
                              const Color(0xFF25BA48),
                              Icons.attach_money,
                              breakdown: [
                                _buildBreakdownRow(loc.sale, _reportData!['sales']?['grand_total']),
                                _buildBreakdownRow(loc.paid, _reportData!['sales']?['paid_amount']),
                                _buildBreakdownRow(loc.tax, _reportData!['sales']?['tax']),
                                _buildBreakdownRow(loc.discount, _reportData!['sales']?['discount']),
                                _buildBreakdownRow(loc.shipping, _reportData!['sales']?['shipping_cost']),
                              ],
                            );
                          case 2:
                            return _buildMetricCard(
                              loc.payroll,
                              _safeNum(_reportData!['payroll']),
                              const Color(0xFFFBF2D4),
                              const Color(0xFFF3C10C),
                              Icons.account_balance_wallet,
                              breakdown: [
                                _buildBreakdownRow(loc.summaryReportReturns, _reportData!['sale_returns']?['grand_total']),
                                _buildBreakdownRow(loc.tax, _reportData!['sale_returns']?['tax']),
                              ],
                            );
                          case 3:
                            return _buildMetricCard(
                              loc.summaryReportPurchases,
                              _safeNum(_reportData!['purchases']?['grand_total']),
                              const Color(0xFFEDECFF),
                              const Color(0xFF6D63FF),
                              Icons.shopping_cart,
                              breakdown: [
                                _buildBreakdownRow(loc.total, _reportData!['purchases']?['grand_total']),
                                _buildBreakdownRow(loc.paid, _reportData!['purchases']?['paid_amount']),
                                _buildBreakdownRow(loc.tax, _reportData!['purchases']?['tax']),
                                _buildBreakdownRow(loc.discount, _reportData!['purchases']?['discount']),
                              ],
                            );
                          case 4:
                            return _buildMetricCard(
                              loc.summaryReportSales,
                              _safeNum(_reportData!['sales']?['grand_total']),
                              const Color(0xFFE0F5EB),
                              const Color(0xFF4DC289),
                              Icons.trending_up,
                              breakdown: [
                                _buildBreakdownRow(loc.total, _reportData!['sales']?['grand_total']),
                                _buildBreakdownRow(loc.paid, _reportData!['sales']?['paid_amount']),
                                _buildBreakdownRow(loc.tax, _reportData!['sales']?['tax']),
                                _buildBreakdownRow(loc.discount, _reportData!['sales']?['discount']),
                                _buildBreakdownRow(loc.shipping, _reportData!['sales']?['shipping_cost']),
                              ],
                            );
                          case 5:
                            return _buildMetricCard(
                              loc.summaryReportReturnedSales,
                              _safeNum(_reportData!['sale_returns']?['grand_total']),
                              const Color(0xFFF9E9DE),
                              const Color(0xFFFF6600),
                              Icons.undo,
                              breakdown: [
                                _buildBreakdownRow(loc.summaryReportReturns, _reportData!['sale_returns']?['grand_total']),
                                _buildBreakdownRow(loc.tax, _reportData!['sale_returns']?['tax']),
                              ],
                            );
                          default:
                            return _buildMetricCard(
                              loc.summaryReportReturnedStock,
                              _safeNum(_reportData!['purchase_returns']?['grand_total']),
                              const Color(0xFFDEF2FF),
                              const Color(0xFF13A1FF),
                              Icons.replay,
                              breakdown: [
                                _buildBreakdownRow(loc.summaryReportReturns, _reportData!['purchase_returns']?['grand_total']),
                                _buildBreakdownRow(loc.tax, _reportData!['purchase_returns']?['tax']),
                              ],
                            );
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
    );
  }
  
  Widget _buildNetProfitCard() {
    final loc = AppLocalizations.of(context)!;
    final netProfitLoss = _safeNum(_reportData?['net_profit_loss']);
    final isProfit = netProfitLoss >= 0;
    
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEFEFEF)),
        color: Colors.white,
      ),
      child: Column(
        children: [
          // Top Section
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
              color: Color(0xFFF4FFF8),
              border: Border(
                bottom: BorderSide(color: Color(0xFFE8E8E9)),
              ),
            ),
            child: Row(
              children: [
                // Icon
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.15),
                        blurRadius: 1.5,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.eco,
                    color: Color(0xFF3DB365),
                    size: 28,
                  ),
                ),
                const SizedBox(width: 12),
                // Text Section
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        loc.summaryReportNetProfitLoss,
                        style: const TextStyle(
                          color: Color(0xFF5A5C66),
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          letterSpacing: -0.12,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'USD ${_formatCurrency(netProfitLoss)}',
                        style: TextStyle(
                          color: isProfit ? const Color(0xFF3DB365) : const Color(0xFFE34E4E),
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.36,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildMetricCard(
    String title,
    dynamic value,
    Color bgColor,
    Color iconColor,
    IconData icon,
    {List<Widget>? breakdown}
  ) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEFEFEF)),
        color: Colors.white,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Top Section
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
              border: Border(
                bottom: BorderSide(color: Color(0xFFE8E8E9)),
              ),
            ),
            child: Row(
              children: [
                // Icon
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    icon,
                    color: iconColor,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 8),
                // Text Section
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: Color(0xFF5A5C66),
                          fontSize: 11,
                          fontWeight: FontWeight.w400,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _formatCurrency(value),
                        style: const TextStyle(
                          color: Color(0xFF030712),
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Bottom Section - Breakdown (Expanded fills remaining cell height)
          if (breakdown != null && breakdown.isNotEmpty)
            Expanded(
              child: Container(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
                decoration: const BoxDecoration(
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(16),
                    bottomRight: Radius.circular(16),
                  ),
                  color: Color(0xFFFAFAFA),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: breakdown,
                ),
              ),
            ),
        ],
      ),
    );
  }
  
  Widget _buildBreakdownRow(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              label,
              style: const TextStyle(
                color: Color(0xFF5A5C66),
                fontSize: 11,
                fontWeight: FontWeight.w400,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            _formatCurrency(value),
            style: const TextStyle(
              color: Color(0xFF000000),
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
  
  /// Parse value to number (handles null, string, int from JSON).
  double _safeNum(dynamic value) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0.0;
  }

  String _formatCurrency(dynamic value) {
    final num = _safeNum(value);
    return num.toStringAsFixed(2).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    );
  }
}
