/*
  Sales Report Screen
  Matches web UI with tabs and card-based layout
*/

import 'package:flutter/material.dart';
import 'package:tillmate/utils/get_theme_color.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tillmate/constants/keys.dart';
import 'package:tillmate/widgets/pos_menu_button.dart';
import 'package:tillmate/widgets/profile_menu_button.dart';

class SalesReportScreen extends StatefulWidget {
  const SalesReportScreen({super.key});

  @override
  State<SalesReportScreen> createState() => _SalesReportScreenState();
}

class _SalesReportScreenState extends State<SalesReportScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isLoading = true;
  Map<String, dynamic>? _dailySaleData;
  Map<String, dynamic>? _monthlySaleData;
  
  int _currentYear = DateTime.now().year;
  int _currentMonth = DateTime.now().month;
  
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        if (_tabController.index == 0 && _dailySaleData == null) {
          _fetchDailySaleData();
        } else if (_tabController.index == 1 && _monthlySaleData == null) {
          _fetchMonthlySaleData();
        }
      }
    });
    _fetchDailySaleData();
  }
  
  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
  
  Future<void> _fetchDailySaleData() async {
    setState(() {
      _isLoading = true;
    });
    
    try {
      final prefs = await SharedPreferences.getInstance();
      final spToken = prefs.getString(AppKeys.saleproSetupToken) ?? '';
      final token = prefs.getString(AppKeys.loginKey) ?? '';
      final serverUrl = prefs.getString(AppKeys.saleproInstallURL) ?? '';
      
      final response = await http.post(
        Uri.parse('$serverUrl/report/daily_sale_data?token=$spToken'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'year': _currentYear,
          'month': _currentMonth.toString().padLeft(2, '0'),
          'warehouse_id': 0,
        }),
      );
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true && data['data'] != null) {
          setState(() {
            _dailySaleData = Map<String, dynamic>.from(data['data'] as Map);
          });
        }
      } else {
        debugPrint('Daily sale data response: ${response.statusCode} ${response.body}');
      }
      
    } catch (e) {
      debugPrint('Error fetching daily sale data: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }
  
  Future<void> _fetchMonthlySaleData() async {
    setState(() {
      _isLoading = true;
    });
    
    try {
      final prefs = await SharedPreferences.getInstance();
      final spToken = prefs.getString(AppKeys.saleproSetupToken) ?? '';
      final token = prefs.getString(AppKeys.loginKey) ?? '';
      final serverUrl = prefs.getString(AppKeys.saleproInstallURL) ?? '';
      
      final response = await http.post(
        Uri.parse('$serverUrl/report/monthly_sale_data?token=$spToken'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'year': _currentYear,
          'warehouse_id': 0,
        }),
      );
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true && data['data'] != null) {
          setState(() {
            _monthlySaleData = Map<String, dynamic>.from(data['data'] as Map);
          });
        }
      } else {
        debugPrint('Monthly sale data response: ${response.statusCode} ${response.body}');
      }
      
    } catch (e) {
      debugPrint('Error fetching monthly sale data: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sales Reports'),
        actions: const [PosMenuButton(), ProfileMenuButton()],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: getThemeColor(context),
          labelColor: getThemeColor(context),
          unselectedLabelColor: const Color(0xFF6B7280),
          tabs: const [
            Tab(text: 'Daily Sale'),
            Tab(text: 'Monthly Sale'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildDailySaleTab(),
          _buildMonthlySaleTab(),
        ],
      ),
    );
  }
  
  Widget _buildDailySaleTab() {
    if (_isLoading && _dailySaleData == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_dailySaleData == null) {
      return RefreshIndicator(
        onRefresh: _fetchDailySaleData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: SizedBox(
            height: MediaQuery.of(context).size.height * 0.5,
            child: const Center(
              child: Text(
                'Could not load daily sales. Pull to refresh.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF6B7280)),
              ),
            ),
          ),
        ),
      );
    }
    
    final monthName = _getMonthName(_currentMonth);
    final numberOfDaysRaw = _dailySaleData!['number_of_day'];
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
          
          // Daily Sales List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: numberOfDays,
              itemBuilder: (context, index) {
                final day = index + 1;
                final isToday = _isToday(day);
                final orderDiscount = _getDayValue(_dailySaleData?['order_discount'], day);
                final totalTax = _getDayValue(_dailySaleData?['total_tax'], day);
                final orderTax = _getDayValue(_dailySaleData?['order_tax'], day);
                final grandTotal = _getDayValue(_dailySaleData?['grand_total'], day);
                return _buildDaySaleCard(
                  day,
                  orderDiscount,
                  totalTax,
                  orderTax,
                  grandTotal,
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
    if (_monthlySaleData == null) {
      return RefreshIndicator(
        onRefresh: _fetchMonthlySaleData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: SizedBox(
            height: MediaQuery.of(context).size.height * 0.5,
            child: const Center(
              child: Text(
                'Could not load monthly sales. Pull to refresh.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF6B7280)),
              ),
            ),
          ),
        ),
      );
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
                  '$_currentYear Sale',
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
          
          // Monthly Sales List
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
            _buildMetricRow('Order Discount', orderDiscount),
            _buildMetricRow('Product Tax', productTax),
            _buildMetricRow('Order Tax', orderTax),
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
            _buildMetricRow('Order Discount', orderDiscount),
            _buildMetricRow('Product Tax', productTax),
            _buildMetricRow('Order Tax', orderTax),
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

  /// Get value for a day from a map (API returns 1-based day keys; JSON may use string or int).
  dynamic _getDayValue(dynamic map, int day) {
    if (map == null || map is! Map) return null;
    final m = Map<String, dynamic>.from(map as Map);
    final key = day.toString();
    if (m.containsKey(key)) return m[key];
    return m[day];
  }
}
