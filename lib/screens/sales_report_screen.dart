/*
  Sales Report Screen
  4 tabs matching web: Daily Sale, Monthly Sale, Sale Report, Sale Report Chart
*/

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:tillmate/l10n/app_localizations.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tillmate/constants/colors.dart';
import 'package:tillmate/constants/keys.dart';
import 'package:tillmate/utils/get_theme_color.dart';
import 'package:tillmate/widgets/app_bar_actions.dart';

class SalesReportScreen extends StatefulWidget {
  const SalesReportScreen({super.key});

  @override
  State<SalesReportScreen> createState() => _SalesReportScreenState();
}

class _SalesReportScreenState extends State<SalesReportScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Credentials (loaded once)
  String _spToken = '';
  String _token = '';
  String _serverUrl = '';

  // ---------- Tab 1: Daily Sale ----------
  bool _isLoadingDaily = true;
  Map<String, dynamic>? _dailySaleData;
  int _dailyYear = DateTime.now().year;
  int _dailyMonth = DateTime.now().month;
  int _dailyWarehouseId = 0;

  // ---------- Tab 2: Monthly Sale ----------
  bool _isLoadingMonthly = false;
  Map<String, dynamic>? _monthlySaleData;
  int _monthlyYear = DateTime.now().year;
  int _monthlyWarehouseId = 0;

  // ---------- Tab 3: Sale Report ----------
  bool _isLoadingSaleReport = false;
  bool _saleReportSubmitted = false;
  List<Map<String, dynamic>> _saleReportItems = [];
  DateTime _srStartDate = DateTime(DateTime.now().year, 1, 1);
  DateTime _srEndDate = DateTime.now();
  int _srWarehouseId = 0;

  // ---------- Tab 4: Sale Report Chart ----------
  bool _isLoadingChart = false;
  bool _chartSubmitted = false;
  List<double> _chartSoldQty = [];
  List<double> _chartGrandTotal = [];
  List<String> _chartDatePoints = [];
  DateTime _chartStartDate = DateTime(DateTime.now().year, 1, 1);
  DateTime _chartEndDate = DateTime.now();
  String _chartTimePeriod = 'monthly';
  int _chartWarehouseId = 0;
  final TextEditingController _chartProductListController =
      TextEditingController();

  // ---------- Shared: Warehouses ----------
  List<Map<String, dynamic>> _warehouses = [];

  // ---------------------------------------------------------------
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(_onTabChanged);
    _loadCredentialsThen(() {
      _fetchWarehouses();
      _fetchDailySaleData();
      _fetchSaleReport();
      _fetchChartData();
    });
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    _chartProductListController.dispose();
    super.dispose();
  }

  void _onTabChanged() {
    if (_tabController.indexIsChanging) return;
    switch (_tabController.index) {
      case 1:
        if (_monthlySaleData == null) _fetchMonthlySaleData();
        break;
      // Chart tab is user-submitted; no auto-fetch on switch
    }
  }

  Future<void> _loadCredentialsThen(VoidCallback cb) async {
    final prefs = await SharedPreferences.getInstance();
    _spToken = prefs.getString(AppKeys.saleproSetupToken) ?? '';
    _token = prefs.getString(AppKeys.loginKey) ?? '';
    _serverUrl = prefs.getString(AppKeys.saleproInstallURL) ?? '';
    cb();
  }

  Map<String, String> get _headers => {
        'Accept': 'application/json',
        'Authorization': 'Bearer $_token',
      };

  // ---------------------------------------------------------------
  // Warehouses
  // ---------------------------------------------------------------
  Future<void> _fetchWarehouses() async {
    try {
      final uri = Uri.parse('$_serverUrl/report/get_warehouses')
          .replace(queryParameters: {'token': _spToken});
      final res = await http.get(uri, headers: _headers);
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        List<dynamic> list =
            data is List ? data : (data['warehouses'] ?? data['data'] ?? []);
        if (mounted) {
          setState(() {
            _warehouses =
                list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
          });
        }
      }
    } catch (e) {
      debugPrint('Warehouses error: $e');
    }
  }

  // ---------------------------------------------------------------
  // Tab 1: Daily Sale
  // ---------------------------------------------------------------
  Future<void> _fetchDailySaleData() async {
    setState(() => _isLoadingDaily = true);
    try {
      final uri = Uri.parse('$_serverUrl/report/daily_sale_data')
          .replace(queryParameters: {'token': _spToken});
      final res = await http.post(uri,
          headers: {..._headers, 'Content-Type': 'application/json'},
          body: jsonEncode({
            'year': _dailyYear,
            'month': _dailyMonth.toString().padLeft(2, '0'),
            'warehouse_id': _dailyWarehouseId,
          }));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data['success'] == true && data['data'] != null) {
          if (mounted)
            setState(() => _dailySaleData =
                Map<String, dynamic>.from(data['data'] as Map));
        }
      }
    } catch (e) {
      debugPrint('Daily error: $e');
    } finally {
      if (mounted) setState(() => _isLoadingDaily = false);
    }
  }

  // ---------------------------------------------------------------
  // Tab 2: Monthly Sale
  // ---------------------------------------------------------------
  Future<void> _fetchMonthlySaleData() async {
    setState(() => _isLoadingMonthly = true);
    try {
      final uri = Uri.parse('$_serverUrl/report/monthly_sale_data')
          .replace(queryParameters: {'token': _spToken});
      final res = await http.post(uri,
          headers: {..._headers, 'Content-Type': 'application/json'},
          body: jsonEncode({
            'year': _monthlyYear,
            'warehouse_id': _monthlyWarehouseId,
          }));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data['success'] == true && data['data'] != null) {
          if (mounted)
            setState(() => _monthlySaleData =
                Map<String, dynamic>.from(data['data'] as Map));
        }
      }
    } catch (e) {
      debugPrint('Monthly error: $e');
    } finally {
      if (mounted) setState(() => _isLoadingMonthly = false);
    }
  }

  // ---------------------------------------------------------------
  // Tab 3: Sale Report
  // ---------------------------------------------------------------
  Future<void> _fetchSaleReport() async {
    setState(() {
      _isLoadingSaleReport = true;
      _saleReportSubmitted = true;
    });
    try {
      final uri = Uri.parse('$_serverUrl/report/sale_report_data')
          .replace(queryParameters: {'token': _spToken});
      // Sale report uses DataTable server-side format
      final res = await http.post(uri, headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $_token'
      }, body: {
        'start_date': _formatDate(_srStartDate),
        'end_date': _formatDate(_srEndDate),
        'warehouse_id': _srWarehouseId.toString(),
        'start': '0',
        'length': '500',
        'order[0][column]': '1',
        'order[0][dir]': 'asc',
        'search[value]': '',
      });
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final List<dynamic> rows = data['data'] ?? [];
        if (mounted) {
          setState(() {
            _saleReportItems =
                rows.map((e) => Map<String, dynamic>.from(e as Map)).toList();
          });
        }
      } else {
        debugPrint('SaleReport error: ${res.statusCode} ${res.body}');
      }
    } catch (e) {
      debugPrint('SaleReport exception: $e');
    } finally {
      if (mounted) setState(() => _isLoadingSaleReport = false);
    }
  }

  // ---------------------------------------------------------------
  // Tab 4: Sale Report Chart
  // ---------------------------------------------------------------
  Future<void> _fetchChartData() async {
    setState(() {
      _isLoadingChart = true;
      _chartSubmitted = true;
    });
    try {
      final uri = Uri.parse('$_serverUrl/report/sale-report-chart')
          .replace(queryParameters: {'token': _spToken});
      final res = await http.post(uri, headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $_token'
      }, body: {
        'start_date': _formatDate(_chartStartDate),
        'end_date': _formatDate(_chartEndDate),
        'warehouse_id': _chartWarehouseId.toString(),
        'time_period': _chartTimePeriod,
        'product_list': _chartProductListController.text.trim(),
      });
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data['success'] == true) {
          final List<dynamic> soldQtyRaw = data['sold_qty'] ?? [];
          final List<dynamic> grandTotalRaw = data['grand_total'] ?? [];
          final List<dynamic> datePointsRaw = data['date_points'] ?? [];
          if (mounted) {
            setState(() {
              _chartSoldQty = soldQtyRaw
                  .map((e) => double.tryParse(e?.toString() ?? '0') ?? 0.0)
                  .toList();
              _chartGrandTotal = grandTotalRaw
                  .map((e) => double.tryParse(e?.toString() ?? '0') ?? 0.0)
                  .toList();
              _chartDatePoints =
                  datePointsRaw.map((e) => e?.toString() ?? '').toList();
            });
          }
        }
      } else {
        debugPrint('Chart error: ${res.statusCode} ${res.body}');
      }
    } catch (e) {
      debugPrint('Chart exception: $e');
    } finally {
      if (mounted) setState(() => _isLoadingChart = false);
    }
  }

  // ---------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------
  String _formatDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  String _formatDateDisplay(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')} ${_monthShort(d.month)} ${d.year}';

  String _monthName(int m) => const [
        'January',
        'February',
        'March',
        'April',
        'May',
        'June',
        'July',
        'August',
        'September',
        'October',
        'November',
        'December'
      ][m - 1];

  String _monthShort(int m) => const [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec'
      ][m - 1];

  bool _isToday(int day) {
    final n = DateTime.now();
    return n.year == _dailyYear && n.month == _dailyMonth && n.day == day;
  }

  dynamic _getDayValue(dynamic map, int day) {
    if (map == null || map is! Map) return null;
    final m = Map<String, dynamic>.from(map as Map);
    return m[day.toString()] ?? m[day];
  }

  String _fmtCurrency(dynamic v) {
    if (v == null) return '-';
    final n = double.tryParse(v.toString()) ?? 0.0;
    if (n == 0) return '-';
    return n.toStringAsFixed(2).replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},');
  }

  String _stripHtml(String? s) => (s ?? '')
      .replaceAll(RegExp(r'<[^>]*>'), '')
      .replaceAll('&amp;', '&')
      .trim();

  // ---------------------------------------------------------------
  // Scaffold
  // ---------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final themeColor = getThemeColor(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.salesReports),
        actions: kAppBarTrailingWithProfile,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: themeColor,
          labelColor: themeColor,
          unselectedLabelColor: const Color(0xFF6B7280),
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          tabs: [
            Tab(text: loc.dailySale),
            Tab(text: loc.monthlySale),
            Tab(text: loc.saleReport),
            Tab(text: loc.saleReportChart),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildDailySaleTab(isDark, themeColor),
          _buildMonthlySaleTab(isDark, themeColor),
          _buildSaleReportTab(isDark, themeColor),
          _buildSaleReportChartTab(isDark, themeColor),
        ],
      ),
    );
  }

  // ================================================================
  // TAB 1 – Daily Sale
  // ================================================================
  Widget _buildDailySaleTab(bool isDark, dynamic themeColor) {
    if (_isLoadingDaily && _dailySaleData == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final int days = () {
      if (_dailySaleData == null)
        return DateTime(_dailyYear, _dailyMonth + 1, 0).day;
      final raw = _dailySaleData!['number_of_day'];
      return raw is int
          ? raw
          : (int.tryParse(raw?.toString() ?? '') ??
              DateTime(_dailyYear, _dailyMonth + 1, 0).day);
    }();

    return Column(
      children: [
        _buildWarehouseAndNavRow(
          title: '${_monthName(_dailyMonth)} $_dailyYear',
          onPrev: () {
            setState(() {
              if (_dailyMonth == 1) {
                _dailyMonth = 12;
                _dailyYear--;
              } else {
                _dailyMonth--;
              }
            });
            _fetchDailySaleData();
          },
          onNext: () {
            setState(() {
              if (_dailyMonth == 12) {
                _dailyMonth = 1;
                _dailyYear++;
              } else {
                _dailyMonth++;
              }
            });
            _fetchDailySaleData();
          },
          warehouseId: _dailyWarehouseId,
          onWarehouseChanged: (id) {
            setState(() => _dailyWarehouseId = id);
            _fetchDailySaleData();
          },
          isDark: isDark,
        ),
        if (_isLoadingDaily) const LinearProgressIndicator(minHeight: 2),
        Expanded(
          child: _dailySaleData == null
              ? _buildEmptyState(
                  AppLocalizations.of(context)!.reportCouldNotLoadDailySales,
                  _fetchDailySaleData)
              : RefreshIndicator(
                  onRefresh: _fetchDailySaleData,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final crossAxisCount =
                          _reportGridCrossAxisCount(constraints.maxWidth);
                      return GridView.builder(
                        padding: const EdgeInsets.all(16),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          mainAxisExtent: 170,
                        ),
                        itemCount: days,
                        itemBuilder: (context, i) {
                          final day = i + 1;
                          return _buildDayCard(
                            day: day,
                            isToday: _isToday(day),
                            orderDiscount: _getDayValue(
                                _dailySaleData!['order_discount'], day),
                            productTax:
                                _getDayValue(_dailySaleData!['total_tax'], day),
                            orderTax:
                                _getDayValue(_dailySaleData!['order_tax'], day),
                            grandTotal: _getDayValue(
                                _dailySaleData!['grand_total'], day),
                            isDark: isDark,
                            themeColor: themeColor,
                          );
                        },
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }

  // ================================================================
  // TAB 2 – Monthly Sale
  // ================================================================
  Widget _buildMonthlySaleTab(bool isDark, dynamic themeColor) {
    if (_isLoadingMonthly && _monthlySaleData == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      children: [
        _buildWarehouseAndNavRow(
          title: '$_monthlyYear',
          onPrev: () {
            setState(() => _monthlyYear--);
            _fetchMonthlySaleData();
          },
          onNext: () {
            setState(() => _monthlyYear++);
            _fetchMonthlySaleData();
          },
          warehouseId: _monthlyWarehouseId,
          onWarehouseChanged: (id) {
            setState(() => _monthlyWarehouseId = id);
            _fetchMonthlySaleData();
          },
          isDark: isDark,
        ),
        if (_isLoadingMonthly) const LinearProgressIndicator(minHeight: 2),
        Expanded(
          child: _monthlySaleData == null
              ? _buildEmptyState(
                  AppLocalizations.of(context)!.reportCouldNotLoadMonthlySales,
                  _fetchMonthlySaleData)
              : RefreshIndicator(
                  onRefresh: _fetchMonthlySaleData,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final crossAxisCount =
                          _reportGridCrossAxisCount(constraints.maxWidth);
                      return GridView.builder(
                        padding: const EdgeInsets.all(16),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          mainAxisExtent: 170,
                        ),
                        itemCount: 12,
                        itemBuilder: (context, i) {
                          return _buildMonthCard(
                            month: _monthName(i + 1),
                            orderDiscount:
                                _monthlySaleData!['order_discount'] is List
                                    ? (_monthlySaleData!['order_discount']
                                        as List)[i]
                                    : null,
                            productTax: _monthlySaleData!['total_tax'] is List
                                ? (_monthlySaleData!['total_tax'] as List)[i]
                                : null,
                            orderTax: _monthlySaleData!['order_tax'] is List
                                ? (_monthlySaleData!['order_tax'] as List)[i]
                                : null,
                            total: _monthlySaleData!['total'] is List
                                ? (_monthlySaleData!['total'] as List)[i]
                                : null,
                            isDark: isDark,
                          );
                        },
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }

  // ================================================================
  // TAB 3 – Sale Report
  // ================================================================
  Widget _buildSaleReportTab(bool isDark, dynamic themeColor) {
    final loc = AppLocalizations.of(context)!;
    final bg =
        isDark ? AppColors.greyscaleColor[800]! : const Color(0xFFF9FAFB);
    final cardBg = isDark ? AppColors.greyscaleColor[700]! : Colors.white;
    final border =
        isDark ? AppColors.greyscaleColor[600]! : const Color(0xFFE5E7EB);

    return Column(
      children: [
        // Filter card
        Container(
          color: cardBg,
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Date range row
              Row(
                children: [
                  Expanded(
                    child: _DateButton(
                      label: _formatDateDisplay(_srStartDate),
                      isDark: isDark,
                      onTap: () async {
                        final d = await showDatePicker(
                          context: context,
                          initialDate: _srStartDate,
                          firstDate: DateTime(2000),
                          lastDate: DateTime.now(),
                        );
                        if (d != null) setState(() => _srStartDate = d);
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _DateButton(
                      label: _formatDateDisplay(_srEndDate),
                      isDark: isDark,
                      onTap: () async {
                        final d = await showDatePicker(
                          context: context,
                          initialDate: _srEndDate,
                          firstDate: DateTime(2000),
                          lastDate: DateTime.now(),
                        );
                        if (d != null) setState(() => _srEndDate = d);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              // Warehouse + submit row
              Row(
                children: [
                  Expanded(
                    child: _warehouses.isEmpty
                        ? const SizedBox.shrink()
                        : _WarehouseDropdown(
                            warehouses: _warehouses,
                            value: _srWarehouseId,
                            onChanged: (v) =>
                                setState(() => _srWarehouseId = v),
                            isDark: isDark,
                          ),
                  ),
                  if (_warehouses.isNotEmpty) const SizedBox(width: 8),
                  SizedBox(
                    height: 42,
                    child: ElevatedButton.icon(
                      onPressed: _isLoadingSaleReport ? null : _fetchSaleReport,
                      icon: _isLoadingSaleReport
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white))
                          : const Icon(Icons.search, size: 18),
                      label: Text(loc.reportGetReport),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: themeColor?.shade500 ?? Colors.blue,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Divider(height: 1, color: border),

        // Results
        Expanded(
          child: !_saleReportSubmitted
              ? _buildPromptState(loc.reportSelectDatePrompt)
              : _isLoadingSaleReport
                  ? const Center(child: CircularProgressIndicator())
                  : _saleReportItems.isEmpty
                      ? _buildEmptyState(
                          loc.reportNoProductsFound, _fetchSaleReport)
                      : _buildSaleReportList(_saleReportItems, isDark, bg,
                          cardBg, border, themeColor),
        ),
      ],
    );
  }

  Widget _buildSaleReportList(List<Map<String, dynamic>> items, bool isDark,
      Color bg, Color cardBg, Color border, dynamic themeColor) {
    final loc = AppLocalizations.of(context)!;
    // Totals
    final totalSold = items.fold<double>(
        0,
        (s, e) =>
            s + (double.tryParse(e['sold_amount']?.toString() ?? '0') ?? 0));
    final totalQty = items.fold<double>(0,
        (s, e) => s + (double.tryParse(e['sold_qty']?.toString() ?? '0') ?? 0));

    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: items.length,
            itemBuilder: (context, i) {
              final item = items[i];
              final name = _stripHtml(item['name']?.toString());
              final category = _stripHtml(item['category']?.toString());
              final soldAmt = _fmtCurrency(item['sold_amount']);
              final soldQty = item['sold_qty']?.toString() ?? '-';
              final inStock = item['in_stock']?.toString() ?? '-';

              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: cardBg,
                  border: Border.all(color: border),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                    color: isDark
                                        ? Colors.white
                                        : const Color(0xFF111827),
                                  ),
                                ),
                                if (category.isNotEmpty) ...[
                                  const SizedBox(height: 2),
                                  Text(category,
                                      style: TextStyle(
                                          fontSize: 12,
                                          color:
                                              AppColors.greyscaleColor[400])),
                                ],
                              ],
                            ),
                          ),
                          Text(
                            '\$$soldAmt',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                              color: themeColor?.shade600 ??
                                  (isDark
                                      ? Colors.white
                                      : const Color(0xFF111827)),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _buildChip('${loc.soldQty}: $soldQty', isDark),
                          const SizedBox(width: 8),
                          _buildChip('${loc.inStock}: $inStock', isDark),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        // Summary footer
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: cardBg,
            border: Border(top: BorderSide(color: border)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(loc.reportProductsCount(items.length),
                  style: TextStyle(
                      fontSize: 13, color: AppColors.greyscaleColor[400])),
              Row(
                children: [
                  Text('${loc.reportTotalSold} ',
                      style: TextStyle(
                          fontSize: 13, color: AppColors.greyscaleColor[400])),
                  Text('\$${_fmtCurrency(totalSold)}',
                      style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: themeColor?.shade600 ??
                              (isDark
                                  ? Colors.white
                                  : const Color(0xFF111827)))),
                  const SizedBox(width: 16),
                  Text('${loc.reportQty}: ${totalQty.toStringAsFixed(0)}',
                      style: TextStyle(
                          fontSize: 13, color: AppColors.greyscaleColor[400])),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildChip(String label, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.greyscaleColor[600]
            : AppColors.greyscaleColor[100],
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          color: isDark
              ? AppColors.greyscaleColor[200]
              : AppColors.greyscaleColor[600],
        ),
      ),
    );
  }

  // ================================================================
  // TAB 4 – Sale Report Chart
  // ================================================================
  Widget _buildSaleReportChartTab(bool isDark, dynamic themeColor) {
    final loc = AppLocalizations.of(context)!;
    final cardBg = isDark ? AppColors.greyscaleColor[700]! : Colors.white;
    final border =
        isDark ? AppColors.greyscaleColor[600]! : const Color(0xFFE5E7EB);

    return Column(
      children: [
        // Filter panel
        Container(
          color: cardBg,
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Date range row
              Row(
                children: [
                  Expanded(
                    child: _DateButton(
                      label: _formatDateDisplay(_chartStartDate),
                      isDark: isDark,
                      onTap: () async {
                        final d = await showDatePicker(
                          context: context,
                          initialDate: _chartStartDate,
                          firstDate: DateTime(2000),
                          lastDate: DateTime.now(),
                        );
                        if (d != null) setState(() => _chartStartDate = d);
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _DateButton(
                      label: _formatDateDisplay(_chartEndDate),
                      isDark: isDark,
                      onTap: () async {
                        final d = await showDatePicker(
                          context: context,
                          initialDate: _chartEndDate,
                          firstDate: DateTime(2000),
                          lastDate: DateTime.now(),
                        );
                        if (d != null) setState(() => _chartEndDate = d);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              // Time period toggle
              Row(
                children: [
                  Text(
                    '${loc.reportPeriodLabel}:',
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark ? Colors.white70 : const Color(0xFF374151),
                    ),
                  ),
                  const SizedBox(width: 10),
                  _TimePeriodToggle(
                    value: _chartTimePeriod,
                    isDark: isDark,
                    themeColor: themeColor,
                    onChanged: (v) => setState(() => _chartTimePeriod = v),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              // Product list field
              TextField(
                controller: _chartProductListController,
                style: TextStyle(
                  fontSize: 13,
                  color: isDark ? Colors.white : const Color(0xFF374151),
                ),
                decoration: InputDecoration(
                  hintText: loc.reportProductCodesHint,
                  hintStyle: TextStyle(
                    fontSize: 13,
                    color: AppColors.greyscaleColor[400],
                  ),
                  isDense: true,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  filled: true,
                  fillColor: isDark
                      ? AppColors.greyscaleColor[800]
                      : const Color(0xFFF9FAFB),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide:
                        BorderSide(color: themeColor?.shade400 ?? Colors.blue),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              // Warehouse + submit row
              Row(
                children: [
                  if (_warehouses.isNotEmpty) ...[
                    Expanded(
                      child: _WarehouseDropdown(
                        warehouses: _warehouses,
                        value: _chartWarehouseId,
                        onChanged: (v) => setState(() => _chartWarehouseId = v),
                        isDark: isDark,
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  SizedBox(
                    height: 42,
                    child: ElevatedButton.icon(
                      onPressed: _isLoadingChart ? null : _fetchChartData,
                      icon: _isLoadingChart
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white))
                          : const Icon(Icons.bar_chart, size: 18),
                      label: Text(loc.reportGetReport),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: themeColor?.shade500 ?? Colors.blue,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Divider(height: 1, color: border),
        if (_isLoadingChart) const LinearProgressIndicator(minHeight: 2),

        // Results
        Expanded(
          child: !_chartSubmitted
              ? _buildPromptState(loc.reportSelectDatePrompt)
              : _isLoadingChart
                  ? const Center(child: CircularProgressIndicator())
                  : _chartSoldQty.isEmpty
                      ? _buildEmptyState(loc.reportNoDataFound, _fetchChartData)
                      : SingleChildScrollView(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              // Summary chips
                              Row(
                                children: [
                                  Expanded(
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 16, vertical: 14),
                                      decoration: BoxDecoration(
                                        color: cardBg,
                                        border: Border.all(color: border),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            loc.summaryReportSales
                                                .toUpperCase(),
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                              letterSpacing: 0.8,
                                              color:
                                                  AppColors.greyscaleColor[400],
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            '\$${_fmtCurrency(_chartGrandTotal.fold(0.0, (a, b) => a + b))}',
                                            style: const TextStyle(
                                              fontSize: 20,
                                              fontWeight: FontWeight.w700,
                                              color: Color(0xFF733BEA),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 16, vertical: 14),
                                      decoration: BoxDecoration(
                                        color: cardBg,
                                        border: Border.all(color: border),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            loc.soldQty.toUpperCase(),
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                              letterSpacing: 0.8,
                                              color:
                                                  AppColors.greyscaleColor[400],
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            _chartSoldQty
                                                .fold(0.0, (a, b) => a + b)
                                                .toStringAsFixed(0),
                                            style: TextStyle(
                                              fontSize: 20,
                                              fontWeight: FontWeight.w700,
                                              color: isDark
                                                  ? Colors.white
                                                  : const Color(0xFF111827),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              // Line chart card
                              Container(
                                decoration: BoxDecoration(
                                  color: cardBg,
                                  border: Border.all(color: border),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                padding:
                                    const EdgeInsets.fromLTRB(12, 20, 16, 12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.only(
                                          left: 4, bottom: 16),
                                      child: Text(
                                        loc.reportSoldQtyOverTime,
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 14,
                                          color: isDark
                                              ? Colors.white
                                              : const Color(0xFF111827),
                                        ),
                                      ),
                                    ),
                                    SizedBox(
                                      height: 220,
                                      child: _buildLineChart(isDark),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),
                              // Data points list
                              Container(
                                decoration: BoxDecoration(
                                  color: cardBg,
                                  border: Border.all(color: border),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Column(
                                  children: [
                                    // Header row
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 12, vertical: 8),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            flex: 3,
                                            child: Text(
                                              loc.reportPeriodLabel,
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w600,
                                                color: AppColors
                                                    .greyscaleColor[400],
                                              ),
                                            ),
                                          ),
                                          Text(
                                            loc.summaryReportSales,
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                              color:
                                                  AppColors.greyscaleColor[400],
                                            ),
                                          ),
                                          const SizedBox(width: 16),
                                          SizedBox(
                                            width: 52,
                                            child: Text(
                                              loc.reportQty,
                                              textAlign: TextAlign.right,
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w600,
                                                color: AppColors
                                                    .greyscaleColor[400],
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Divider(height: 1, color: border),
                                    ListView.separated(
                                      shrinkWrap: true,
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      itemCount: _chartDatePoints.length,
                                      separatorBuilder: (_, __) =>
                                          Divider(height: 1, color: border),
                                      itemBuilder: (context, i) {
                                        final qty = i < _chartSoldQty.length
                                            ? _chartSoldQty[i]
                                            : 0.0;
                                        final sales =
                                            i < _chartGrandTotal.length
                                                ? _chartGrandTotal[i]
                                                : 0.0;
                                        return Padding(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 12, vertical: 10),
                                          child: Row(
                                            children: [
                                              Expanded(
                                                flex: 3,
                                                child: Text(
                                                  _chartDatePoints[i],
                                                  style: TextStyle(
                                                    fontSize: 13,
                                                    color: isDark
                                                        ? Colors.white
                                                        : const Color(
                                                            0xFF111827),
                                                  ),
                                                ),
                                              ),
                                              Text(
                                                sales > 0
                                                    ? '\$${_fmtCurrency(sales)}'
                                                    : '-',
                                                style: TextStyle(
                                                  fontWeight: FontWeight.w600,
                                                  fontSize: 13,
                                                  color: sales > 0
                                                      ? const Color(0xFF733BEA)
                                                      : AppColors
                                                          .greyscaleColor[400],
                                                ),
                                              ),
                                              const SizedBox(width: 16),
                                              SizedBox(
                                                width: 52,
                                                child: Text(
                                                  qty > 0
                                                      ? qty.toStringAsFixed(0)
                                                      : '-',
                                                  textAlign: TextAlign.right,
                                                  style: TextStyle(
                                                    fontSize: 13,
                                                    color: isDark
                                                        ? AppColors
                                                            .greyscaleColor[200]
                                                        : const Color(
                                                            0xFF374151),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
        ),
      ],
    );
  }

  Widget _buildLineChart(bool isDark) {
    final lineColor = const Color(0xFF733BEA);
    final fillColor = const Color(0xFF733BEA).withOpacity(0.15);
    final gridColor =
        isDark ? AppColors.greyscaleColor[600]! : const Color(0xFFE5E7EB);
    final labelColor = isDark
        ? AppColors.greyscaleColor[300]!
        : AppColors.greyscaleColor[500]!;
    final maxVal = _chartSoldQty.isEmpty
        ? 10.0
        : _chartSoldQty.reduce((a, b) => a > b ? a : b);

    String _shortVal(double v) {
      if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}M';
      if (v >= 1000) return '${(v / 1000).toStringAsFixed(1)}k';
      return v.toStringAsFixed(0);
    }

    final spots = List.generate(
      _chartSoldQty.length,
      (i) => FlSpot(i.toDouble(), _chartSoldQty[i]),
    );

    return LineChart(
      LineChartData(
        minY: 0,
        maxY: maxVal > 0 ? maxVal * 1.2 : 10,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) =>
              FlLine(color: gridColor, strokeWidth: 1),
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              interval: _chartDatePoints.length > 10
                  ? (_chartDatePoints.length / 5).ceilToDouble()
                  : 1,
              getTitlesWidget: (value, meta) {
                final idx = value.toInt();
                if (idx < 0 || idx >= _chartDatePoints.length) {
                  return const SizedBox.shrink();
                }
                // Trim long labels
                final raw = _chartDatePoints[idx];
                final label = raw.length > 8 ? raw.substring(0, 8) : raw;
                return Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    label,
                    style: TextStyle(fontSize: 9, color: labelColor),
                  ),
                );
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 44,
              getTitlesWidget: (value, meta) {
                if (value == 0) return const SizedBox.shrink();
                return Text(
                  _shortVal(value),
                  style: TextStyle(fontSize: 10, color: labelColor),
                );
              },
            ),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            curveSmoothness: 0.3,
            color: lineColor,
            barWidth: 2.5,
            dotData: FlDotData(
              show: _chartSoldQty.length <= 20,
              getDotPainter: (spot, percent, barData, index) =>
                  FlDotCirclePainter(
                radius: 3,
                color: lineColor,
                strokeWidth: 1.5,
                strokeColor: Colors.white,
              ),
            ),
            belowBarData: BarAreaData(
              show: true,
              color: fillColor,
            ),
          ),
        ],
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipItems: (touchedSpots) {
              return touchedSpots.map((spot) {
                final idx = spot.x.toInt();
                final label =
                    idx < _chartDatePoints.length ? _chartDatePoints[idx] : '';
                return LineTooltipItem(
                  '$label\n${spot.y.toStringAsFixed(0)} units',
                  const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                );
              }).toList();
            },
          ),
        ),
      ),
    );
  }

  // ================================================================
  // Shared UI components
  // ================================================================

  Widget _buildWarehouseAndNavRow({
    required String title,
    required VoidCallback onPrev,
    required VoidCallback onNext,
    required int warehouseId,
    required ValueChanged<int> onWarehouseChanged,
    required bool isDark,
  }) {
    final border =
        isDark ? AppColors.greyscaleColor[600]! : const Color(0xFFE5E7EB);
    final cardBg = isDark ? AppColors.greyscaleColor[700]! : Colors.white;

    return Container(
      color: cardBg,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Column(
        children: [
          // Navigation row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                  icon: const Icon(Icons.chevron_left), onPressed: onPrev),
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : const Color(0xFF111827),
                ),
              ),
              IconButton(
                  icon: const Icon(Icons.chevron_right), onPressed: onNext),
            ],
          ),
          // Warehouse filter (only shown when warehouses are loaded)
          if (_warehouses.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 4),
              child: _WarehouseDropdown(
                warehouses: _warehouses,
                value: warehouseId,
                onChanged: onWarehouseChanged,
                isDark: isDark,
              ),
            ),
          Divider(height: 1, color: border),
        ],
      ),
    );
  }

  Widget _buildDayCard({
    required int day,
    required bool isToday,
    required dynamic orderDiscount,
    required dynamic productTax,
    required dynamic orderTax,
    required dynamic grandTotal,
    required bool isDark,
    required dynamic themeColor,
  }) {
    final hasSales =
        grandTotal != null && (double.tryParse(grandTotal.toString()) ?? 0) > 0;

    return Container(
      decoration: BoxDecoration(
        color: isToday
            ? (isDark ? const Color(0xFF1E3A5F) : const Color(0xFFEFF6FF))
            : (isDark ? AppColors.greyscaleColor[700]! : Colors.white),
        border: Border.all(
          color: isToday
              ? const Color(0xFF2563EB)
              : (isDark
                  ? AppColors.greyscaleColor[600]!
                  : const Color(0xFFE5E7EB)),
          width: isToday ? 2 : 1,
        ),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Text(
                day.toString().padLeft(2, '0'),
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: isToday
                      ? const Color(0xFF2563EB)
                      : (isDark ? Colors.white : const Color(0xFF111827)),
                ),
              ),
            ),
            if (hasSales) ...[
              const SizedBox(height: 6),
              Center(
                child: Text(
                  '\$${_fmtCurrency(grandTotal)}',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: themeColor?.shade600 ??
                        (isDark ? Colors.white : const Color(0xFF111827)),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 10),
            _metricRow(AppLocalizations.of(context)!.orderDiscount,
                orderDiscount, isDark),
            _metricRow(
                AppLocalizations.of(context)!.productTax, productTax, isDark),
            _metricRow(
                AppLocalizations.of(context)!.orderTax, orderTax, isDark),
          ],
        ),
      ),
    );
  }

  Widget _buildMonthCard({
    required String month,
    required dynamic orderDiscount,
    required dynamic productTax,
    required dynamic orderTax,
    required dynamic total,
    required bool isDark,
  }) {
    final hasTotal =
        total != null && (double.tryParse(total.toString()) ?? 0) > 0;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.greyscaleColor[700]! : Colors.white,
        border: Border.all(
          color:
              isDark ? AppColors.greyscaleColor[600]! : const Color(0xFFE5E7EB),
        ),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    month,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : const Color(0xFF111827),
                    ),
                  ),
                ),
                if (hasTotal)
                  Flexible(
                    child: Text(
                      '\$${_fmtCurrency(total)}',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        color: isDark ? Colors.white : const Color(0xFF111827),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            _metricRow(AppLocalizations.of(context)!.orderDiscount,
                orderDiscount, isDark),
            _metricRow(
                AppLocalizations.of(context)!.productTax, productTax, isDark),
            _metricRow(
                AppLocalizations.of(context)!.orderTax, orderTax, isDark),
          ],
        ),
      ),
    );
  }

  Widget _metricRow(String label, dynamic value, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1.5),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                color: AppColors.greyscaleColor[400],
              ),
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 72,
            child: Text(
              _fmtCurrency(value),
              textAlign: TextAlign.right,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: isDark
                    ? AppColors.greyscaleColor[200]!
                    : const Color(0xFF374151),
              ),
            ),
          ),
        ],
      ),
    );
  }

  int _reportGridCrossAxisCount(double width) {
    if (width >= 1200) return 4;
    if (width >= 900) return 3;
    return 2;
  }

  Widget _buildEmptyState(String message, VoidCallback onRetry) {
    return RefreshIndicator(
      onRefresh: () async => onRetry(),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: SizedBox(
          height: 300,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.bar_chart_outlined,
                    size: 48, color: AppColors.greyscaleColor[300]),
                const SizedBox(height: 12),
                Text(message,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.greyscaleColor[400])),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh, size: 16),
                  label: Text(AppLocalizations.of(context)!.posRetry),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPromptState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search, size: 48, color: AppColors.greyscaleColor[300]),
          const SizedBox(height: 12),
          Text(message,
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.greyscaleColor[400])),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------
// Helper widgets
// -----------------------------------------------------------------------

class _DateButton extends StatelessWidget {
  final String label;
  final bool isDark;
  final VoidCallback onTap;

  const _DateButton(
      {required this.label, required this.isDark, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final border =
        isDark ? AppColors.greyscaleColor[600]! : const Color(0xFFE5E7EB);
    final bg =
        isDark ? AppColors.greyscaleColor[700]! : const Color(0xFFF9FAFB);
    final textColor = isDark ? Colors.white : const Color(0xFF374151);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 42,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: bg,
          border: Border.all(color: border),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(Icons.calendar_today_outlined,
                size: 16, color: AppColors.greyscaleColor[400]),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: TextStyle(fontSize: 13, color: textColor),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WarehouseDropdown extends StatelessWidget {
  final List<Map<String, dynamic>> warehouses;
  final int value;
  final ValueChanged<int> onChanged;
  final bool isDark;

  const _WarehouseDropdown({
    required this.warehouses,
    required this.value,
    required this.onChanged,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final border =
        isDark ? AppColors.greyscaleColor[600]! : const Color(0xFFE5E7EB);
    final bg =
        isDark ? AppColors.greyscaleColor[700]! : const Color(0xFFF9FAFB);
    final textColor = isDark ? Colors.white : const Color(0xFF374151);

    return Container(
      height: 42,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: bg,
        border: Border.all(color: border),
        borderRadius: BorderRadius.circular(8),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<int>(
          value: value,
          isExpanded: true,
          dropdownColor: bg,
          style: TextStyle(fontSize: 13, color: textColor),
          icon: Icon(Icons.keyboard_arrow_down,
              size: 18, color: AppColors.greyscaleColor[400]),
          items: [
            DropdownMenuItem(
              value: 0,
              child: Text(loc.allLocations, style: TextStyle(color: textColor)),
            ),
            ...warehouses.map((w) {
              final id = int.tryParse(w['id']?.toString() ?? '0') ?? 0;
              final name = w['name']?.toString() ?? 'Warehouse';
              return DropdownMenuItem(
                value: id,
                child: Text(name, style: TextStyle(color: textColor)),
              );
            }),
          ],
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ),
    );
  }
}

class _TimePeriodToggle extends StatelessWidget {
  final String value;
  final bool isDark;
  final dynamic themeColor;
  final ValueChanged<String> onChanged;

  const _TimePeriodToggle({
    required this.value,
    required this.isDark,
    required this.themeColor,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final border =
        isDark ? AppColors.greyscaleColor[600]! : const Color(0xFFE5E7EB);
    final bg =
        isDark ? AppColors.greyscaleColor[700]! : const Color(0xFFF9FAFB);
    final activeColor = themeColor?.shade500 ?? const Color(0xFF733BEA);
    final activeText = Colors.white;
    final inactiveText = isDark ? Colors.white70 : const Color(0xFF374151);

    Widget _pill(String label, String id) {
      final selected = value == id;
      return GestureDetector(
        onTap: () => onChanged(id),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
          decoration: BoxDecoration(
            color: selected ? activeColor : bg,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: selected ? activeColor : border),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: selected ? activeText : inactiveText,
            ),
          ),
        ),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _pill(loc.weekly, 'weekly'),
        const SizedBox(width: 6),
        _pill(loc.monthly, 'monthly'),
      ],
    );
  }
}
