/*
  Sales Report Screen
  Matches web UI with tabs and card-based layout
*/

import 'package:flutter/material.dart';
import 'package:tillmate/l10n/app_localizations.dart';
import 'package:tillmate/utils/get_theme_color.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tillmate/constants/keys.dart';
import 'package:tillmate/widgets/app_bar_actions.dart';

class PurchaseReportScreen extends StatefulWidget {
  const PurchaseReportScreen({super.key});

  @override
  State<PurchaseReportScreen> createState() => _PurchaseReportScreenState();
}

class _PurchaseReportScreenState extends State<PurchaseReportScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  String _spToken = '';
  String _token = '';
  String _serverUrl = '';

  // Tab 1 — Daily
  bool _isLoading = true;
  Map<String, dynamic>? _dailySaleData;
  int _currentYear = DateTime.now().year;
  int _currentMonth = DateTime.now().month;

  // Tab 2 — Monthly
  Map<String, dynamic>? _monthlySaleData;

  // Tab 3 — Purchase Report
  bool _isLoadingPR = false;
  bool _prSubmitted = false;
  List<Map<String, dynamic>> _prItems = [];
  DateTime _prStartDate = DateTime(DateTime.now().year, 1, 1);
  DateTime _prEndDate = DateTime.now();
  int _prWarehouseId = 0;

  List<Map<String, dynamic>> _warehouses = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        if (_tabController.index == 0 && _dailySaleData == null) {
          _fetchDailySaleData();
        } else if (_tabController.index == 1 && _monthlySaleData == null) {
          _fetchMonthlySaleData();
        }
      }
    });
    _loadCredentials();
  }

  Future<void> _loadCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    _spToken  = prefs.getString(AppKeys.saleproSetupToken) ?? '';
    _token    = prefs.getString(AppKeys.loginKey) ?? '';
    _serverUrl = prefs.getString(AppKeys.saleproInstallURL) ?? '';
    _fetchWarehouses();
    _fetchDailySaleData();
    _fetchPurchaseReport();
  }

  Map<String, String> get _headers => {
    'Accept': 'application/json',
    'Authorization': 'Bearer $_token',
  };

  Future<void> _fetchWarehouses() async {
    try {
      final uri = Uri.parse('$_serverUrl/report/get_warehouses')
          .replace(queryParameters: {'token': _spToken});
      final res = await http.get(uri, headers: _headers);
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final list = data is List ? data : (data['warehouses'] ?? data['data'] ?? []);
        if (mounted) {
          setState(() {
            _warehouses = (list as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
          });
        }
      }
    } catch (e) {
      debugPrint('Warehouses error: $e');
    }
  }

  Future<void> _fetchPurchaseReport() async {
    setState(() { _isLoadingPR = true; _prSubmitted = true; });
    try {
      final uri = Uri.parse('$_serverUrl/report/purchase_report_data')
          .replace(queryParameters: {'token': _spToken});
      final res = await http.post(uri, headers: _headers, body: {
        'start_date': _formatDate(_prStartDate),
        'end_date': _formatDate(_prEndDate),
        'warehouse_id': _prWarehouseId.toString(),
        'start': '0',
        'length': '500',
        'order[0][column]': '1',
        'order[0][dir]': 'asc',
        'search[value]': '',
      });
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final rows = data['data'] ?? [];
        if (mounted) {
          setState(() {
            _prItems = (rows as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
          });
        }
      }
    } catch (e) {
      debugPrint('PurchaseReport error: $e');
    } finally {
      if (mounted) setState(() => _isLoadingPR = false);
    }
  }

  String _formatDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  String _formatDateDisplay(DateTime d) {
    const ms = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    return '${d.day.toString().padLeft(2,'0')} ${ms[d.month-1]} ${d.year}';
  }
  
  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
  
  Future<void> _fetchDailySaleData() async {
    setState(() => _isLoading = true);
    try {
      final response = await http.post(
        Uri.parse('$_serverUrl/report/daily_purchase_data?token=$_spToken'),
        headers: {..._headers, 'Content-Type': 'application/json'},
        body: jsonEncode({
          'year': _currentYear,
          'month': _currentMonth.toString().padLeft(2, '0'),
          'warehouse_id': 0,
        }),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true && mounted) {
          setState(() => _dailySaleData = Map<String, dynamic>.from(data['data'] as Map));
        }
      }
    } catch (e) {
      debugPrint('Error fetching daily purchase data: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _fetchMonthlySaleData() async {
    setState(() => _isLoading = true);
    try {
      final response = await http.post(
        Uri.parse('$_serverUrl/report/monthly_purchase_data?token=$_spToken'),
        headers: {..._headers, 'Content-Type': 'application/json'},
        body: jsonEncode({'year': _currentYear, 'warehouse_id': 0}),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true && mounted) {
          setState(() => _monthlySaleData = Map<String, dynamic>.from(data['data'] as Map));
        }
      }
    } catch (e) {
      debugPrint('Error fetching monthly purchase data: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
  
  void _previousMonth() {
    setState(() {
      if (_currentMonth == 1) {
        _currentMonth = 12;
        _currentYear--;
      } else {
        _currentMonth--;
      }
    });
    _fetchDailySaleData();
  }
  
  void _nextMonth() {
    setState(() {
      if (_currentMonth == 12) {
        _currentMonth = 1;
        _currentYear++;
      } else {
        _currentMonth++;
      }
    });
    _fetchDailySaleData();
  }
  
  void _previousYear() {
    setState(() {
      _currentYear--;
    });
    _fetchMonthlySaleData();
  }
  
  void _nextYear() {
    setState(() {
      _currentYear++;
    });
    _fetchMonthlySaleData();
  }
  
  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(loc.purchaseReports),
        actions: kAppBarTrailingWithProfile,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: getThemeColor(context),
          labelColor: getThemeColor(context),
          unselectedLabelColor: const Color(0xFF6B7280),
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          tabs: [
            Tab(text: loc.dailyPurchase),
            Tab(text: loc.monthlyPurchase),
            Tab(text: loc.purchaseReport),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildDailySaleTab(),
          _buildMonthlySaleTab(),
          _buildPurchaseReportTab(context),
        ],
      ),
    );
  }
  
  Widget _buildDailySaleTab() {
    if (_isLoading && _dailySaleData == null) {
      return const Center(child: CircularProgressIndicator());
    }
    
    final monthName = _getMonthName(_currentMonth);
    final numberOfDaysRaw = _dailySaleData?['number_of_day'];
    final numberOfDays = numberOfDaysRaw is int 
        ? numberOfDaysRaw 
        : (int.tryParse(numberOfDaysRaw?.toString() ?? '') ?? DateTime(_currentYear, _currentMonth + 1, 0).day);
    
    return RefreshIndicator(
      onRefresh: _fetchDailySaleData,
      child: Column(
        children: [
          // Navigation Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(
                bottom: BorderSide(color: Color(0xFFE5E7EB)),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: _previousMonth,
                ),
                Text(
                  '$monthName $_currentYear',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF111827),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.arrow_forward),
                  onPressed: _nextMonth,
                ),
              ],
            ),
          ),
          
          // Daily Purchases List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: numberOfDays,
              itemBuilder: (context, index) {
                final day = index + 1;
                final isToday = _isToday(day);
                
                return _buildDaySaleCard(
                  day,
                  _dailySaleData?['order_discount']?[day.toString()],
                  _dailySaleData?['total_tax']?[day.toString()],
                  _dailySaleData?['order_tax']?[day.toString()],
                  _dailySaleData?['grand_total']?[day.toString()],
                  isToday,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildMonthlySaleTab() {
    if (_isLoading && _monthlySaleData == null) {
      return const Center(child: CircularProgressIndicator());
    }
    
    return RefreshIndicator(
      onRefresh: _fetchMonthlySaleData,
      child: Column(
        children: [
          // Navigation Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(
                bottom: BorderSide(color: Color(0xFFE5E7EB)),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: _previousYear,
                ),
                Text(
                  '$_currentYear ${AppLocalizations.of(context)!.sale}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF111827),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.arrow_forward),
                  onPressed: _nextYear,
                ),
              ],
            ),
          ),
          
          // Monthly Purchases List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: 12,
              itemBuilder: (context, index) {
                final monthName = _getMonthName(index + 1);
                
                return _buildMonthSaleCard(
                  monthName,
                  _monthlySaleData?['order_discount']?[index],
                  _monthlySaleData?['total_tax']?[index],
                  _monthlySaleData?['order_tax']?[index],
                  _monthlySaleData?['total']?[index],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildDaySaleCard(int day, dynamic orderDiscount, dynamic productTax, dynamic orderTax, dynamic grandTotal, bool isToday) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isToday ? const Color(0xFFEFF6FF) : Colors.white,
        border: Border.all(
          color: isToday ? const Color(0xFF2563EB) : const Color(0xFFE5E7EB),
          width: isToday ? 2 : 1,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  day.toString().padLeft(2, '0'),
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: isToday ? const Color(0xFF2563EB) : const Color(0xFF111827),
                  ),
                ),
                if (grandTotal != null)
                  Text(
                    _formatCurrency(grandTotal),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF111827),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            _buildMetricRow(AppLocalizations.of(context)!.orderDiscount, orderDiscount),
            _buildMetricRow(AppLocalizations.of(context)!.productTax, productTax),
            _buildMetricRow(AppLocalizations.of(context)!.orderTax, orderTax),
          ],
        ),
      ),
    );
  }

  Widget _buildMonthSaleCard(String month, dynamic orderDiscount, dynamic productTax, dynamic orderTax, dynamic total) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE5E7EB)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  month,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF111827),
                  ),
                ),
                if (total != null && (double.tryParse(total.toString()) ?? 0) > 0)
                  Text(
                    _formatCurrency(total),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF111827),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            _buildMetricRow(AppLocalizations.of(context)!.orderDiscount, orderDiscount),
            _buildMetricRow(AppLocalizations.of(context)!.productTax, productTax),
            _buildMetricRow(AppLocalizations.of(context)!.orderTax, orderTax),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricRow(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF6B7280),
            ),
          ),
          Text(
            value != null && value != '-' ? _formatCurrency(value) : '-',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Color(0xFF374151),
            ),
          ),
        ],
      ),
    );
  }
  
  bool _isToday(int day) {
    final now = DateTime.now();
    return now.year == _currentYear && now.month == _currentMonth && now.day == day;
  }
  
  String _getMonthName(int month) {
    const months = ['January', 'February', 'March', 'April', 'May', 'June', 
                    'July', 'August', 'September', 'October', 'November', 'December'];
    return months[month - 1];
  }
  
  String _formatCurrency(dynamic value) {
    if (value == null) return '0.00';
    final num = double.tryParse(value.toString()) ?? 0.0;
    return num.toStringAsFixed(2).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    );
  }

  // ================================================================
  // TAB 3 – Purchase Report
  // ================================================================
  Widget _buildPurchaseReportTab(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final themeColor = getThemeColor(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final border = isDark ? const Color(0xFF4B5563) : const Color(0xFFE5E7EB);
    final cardBg = isDark ? const Color(0xFF374151) : Colors.white;

    return Column(
      children: [
        // Filter panel
        Container(
          color: cardBg,
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
          child: Column(
            children: [
              // Date row
              Row(
                children: [
                  Expanded(child: _buildDateBtn(_formatDateDisplay(_prStartDate), isDark, () async {
                    final d = await showDatePicker(
                      context: context,
                      initialDate: _prStartDate,
                      firstDate: DateTime(2000),
                      lastDate: DateTime.now(),
                    );
                    if (d != null) setState(() => _prStartDate = d);
                  })),
                  const SizedBox(width: 8),
                  Expanded(child: _buildDateBtn(_formatDateDisplay(_prEndDate), isDark, () async {
                    final d = await showDatePicker(
                      context: context,
                      initialDate: _prEndDate,
                      firstDate: DateTime(2000),
                      lastDate: DateTime.now(),
                    );
                    if (d != null) setState(() => _prEndDate = d);
                  })),
                ],
              ),
              const SizedBox(height: 10),
              // Warehouse + submit row
              Row(
                children: [
                  if (_warehouses.isNotEmpty) ...[
                    Expanded(child: _buildWarehouseDrop(isDark, border, cardBg)),
                    const SizedBox(width: 8),
                  ],
                  SizedBox(
                    height: 42,
                    child: ElevatedButton.icon(
                      onPressed: _isLoadingPR ? null : _fetchPurchaseReport,
                      icon: _isLoadingPR
                          ? const SizedBox(width: 16, height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : const Icon(Icons.search, size: 18),
                      label: Text(loc.reportGetReport),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: themeColor?.shade500 ?? Colors.blue,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Divider(height: 1, color: border),
        if (_isLoadingPR) const LinearProgressIndicator(minHeight: 2),

        // Results
        Expanded(
          child: !_prSubmitted
              ? Center(child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.search, size: 48, color: Color(0xFF9CA3AF)),
                    const SizedBox(height: 12),
                    Text(loc.reportSelectDatePrompt,
                        style: const TextStyle(color: Color(0xFF9CA3AF))),
                  ],
                ))
              : _isLoadingPR
                  ? const Center(child: CircularProgressIndicator())
                  : _prItems.isEmpty
                      ? Center(child: Text(loc.reportNoProductsFoundShort,
                          style: const TextStyle(color: Color(0xFF9CA3AF))))
                      : _buildPurchaseReportList(_prItems, isDark, border, cardBg, themeColor),
        ),
      ],
    );
  }

  Widget _buildPurchaseReportList(List<Map<String, dynamic>> items,
      bool isDark, Color border, Color cardBg, dynamic themeColor) {
    final loc = AppLocalizations.of(context)!;
    final totalAmt = items.fold<double>(
        0, (s, e) => s + (double.tryParse(e['purchased_amount']?.toString() ?? '0') ?? 0));
    final totalQty = items.fold<double>(
        0, (s, e) => s + (double.tryParse(e['purchased_qty']?.toString() ?? '0') ?? 0));

    String stripHtml(String? s) =>
        (s ?? '').replaceAll(RegExp(r'<[^>]*>'), '').replaceAll('&amp;', '&').trim();

    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: items.length,
            itemBuilder: (context, i) {
              final item = items[i];
              final name = stripHtml(item['name']?.toString());
              final category = stripHtml(item['category']?.toString());
              final amt = _formatCurrency(item['purchased_amount']);
              final qty = item['purchased_qty']?.toString() ?? '-';
              final inStock = item['in_stock']?.toString() ?? '-';

              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: cardBg,
                  border: Border.all(color: border),
                  borderRadius: BorderRadius.circular(10),
                ),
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
                              Text(name,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600, fontSize: 14,
                                    color: isDark ? Colors.white : const Color(0xFF111827),
                                  )),
                              if (category.isNotEmpty) ...[
                                const SizedBox(height: 2),
                                Text(category,
                                    style: const TextStyle(fontSize: 12, color: Color(0xFF9CA3AF))),
                              ],
                            ],
                          ),
                        ),
                        Text('\$$amt',
                            style: TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 15,
                              color: themeColor?.shade600 ??
                                  (isDark ? Colors.white : const Color(0xFF111827)),
                            )),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _chip('${loc.purchasedQty}: $qty', isDark),
                        const SizedBox(width: 8),
                        _chip('${loc.inStock}: $inStock', isDark),
                      ],
                    ),
                  ],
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
                  style: const TextStyle(fontSize: 13, color: Color(0xFF9CA3AF))),
              Row(
                children: [
                  Text('${loc.total}: ',
                      style: const TextStyle(fontSize: 13, color: Color(0xFF9CA3AF))),
                  Text('\$${_formatCurrency(totalAmt)}',
                      style: TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 14,
                        color: themeColor?.shade600 ??
                            (isDark ? Colors.white : const Color(0xFF111827)),
                      )),
                  const SizedBox(width: 16),
                  Text('${loc.reportQty}: ${totalQty.toStringAsFixed(0)}',
                      style: const TextStyle(fontSize: 13, color: Color(0xFF9CA3AF))),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDateBtn(String label, bool isDark, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 42,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF374151) : const Color(0xFFF9FAFB),
          border: Border.all(
              color: isDark ? const Color(0xFF4B5563) : const Color(0xFFE5E7EB)),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            const Icon(Icons.calendar_today_outlined, size: 16, color: Color(0xFF9CA3AF)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(label,
                  style: TextStyle(
                    fontSize: 13,
                    color: isDark ? Colors.white : const Color(0xFF374151),
                  ),
                  overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWarehouseDrop(bool isDark, Color border, Color cardBg) {
    final loc = AppLocalizations.of(context)!;
    final textColor = isDark ? Colors.white : const Color(0xFF374151);
    return Container(
      height: 42,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: cardBg,
        border: Border.all(color: border),
        borderRadius: BorderRadius.circular(8),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<int>(
          value: _prWarehouseId,
          isExpanded: true,
          dropdownColor: cardBg,
          style: TextStyle(fontSize: 13, color: textColor),
          icon: const Icon(Icons.keyboard_arrow_down, size: 18, color: Color(0xFF9CA3AF)),
          items: [
            DropdownMenuItem(value: 0, child: Text(loc.allLocations, style: TextStyle(color: textColor))),
            ..._warehouses.map((w) {
              final id = int.tryParse(w['id']?.toString() ?? '0') ?? 0;
              return DropdownMenuItem(
                  value: id,
                  child: Text(w['name']?.toString() ?? '', style: TextStyle(color: textColor)));
            }),
          ],
          onChanged: (v) { if (v != null) setState(() => _prWarehouseId = v); },
        ),
      ),
    );
  }

  Widget _chip(String label, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF4B5563) : const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(label,
          style: TextStyle(
            fontSize: 12,
            color: isDark ? const Color(0xFFD1D5DB) : const Color(0xFF4B5563),
          )),
    );
  }
}
