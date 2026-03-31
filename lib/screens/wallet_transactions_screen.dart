/*
  Wallet Transactions Screen
  Matches web UI design with summary cards and transaction list
*/

import 'package:flutter/material.dart';
import 'package:tillmate/l10n/app_localizations.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tillmate/constants/keys.dart';
import 'package:tillmate/widgets/app_bar_actions.dart';

class WalletTransactionsScreen extends StatefulWidget {
  const WalletTransactionsScreen({super.key});

  @override
  State<WalletTransactionsScreen> createState() => _WalletTransactionsScreenState();
}

class _WalletTransactionsScreenState extends State<WalletTransactionsScreen> {
  bool _isLoading = true;
  List<dynamic> _transactions = [];
  Map<String, dynamic>? _summary;
  String _selectedStatus = '';
  int _currentPage = 1;
  int _totalPages = 1;
  
  @override
  void initState() {
    super.initState();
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
      
      // Fetch transaction data
      final response = await http.post(
        Uri.parse('$serverUrl/wallet/wallet-transaction-data?token=$spToken'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'page': _currentPage,
          'per_page': 20,
        }),
      );
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success']) {
          setState(() {
            _transactions = data['data'];
            _totalPages = data['pagination']['last_page'];
          });
        }
      }
      
      // Fetch summary (you'll need to add this endpoint or calculate from data)
      _calculateSummary();
      
    } catch (e) {
      debugPrint('Error fetching wallet data: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }
  
  void _calculateSummary() {
    if (_transactions.isEmpty) {
      _summary = {
        'total_amount': 0.0,
        'total_count': 0,
        'pending_amount': 0.0,
        'pending_count': 0,
        'processing_amount': 0.0,
        'processing_count': 0,
        'completed_amount': 0.0,
        'completed_count': 0,
      };
      return;
    }
    
    double totalAmount = 0;
    double pendingAmount = 0;
    double processingAmount = 0;
    double completedAmount = 0;
    int pendingCount = 0;
    int processingCount = 0;
    int completedCount = 0;
    
    for (var transaction in _transactions) {
      final amount = double.tryParse(transaction['amount'].toString()) ?? 0.0;
      final status = transaction['status'].toString().toLowerCase();
      
      totalAmount += amount.abs();
      
      if (status == 'pending') {
        pendingAmount += amount.abs();
        pendingCount++;
      } else if (status == 'processing') {
        processingAmount += amount.abs();
        processingCount++;
      } else if (status == 'completed') {
        completedAmount += amount.abs();
        completedCount++;
      }
    }
    
    setState(() {
      _summary = {
        'total_amount': totalAmount,
        'total_count': _transactions.length,
        'pending_amount': pendingAmount,
        'pending_count': pendingCount,
        'processing_amount': processingAmount,
        'processing_count': processingCount,
        'completed_amount': completedAmount,
        'completed_count': completedCount,
      };
    });
  }
  
  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.walletTransactions),
        actions: kAppBarTrailingWithProfile,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _fetchData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  children: [
                    // Summary Card
                    _buildSummaryCard(),
                    
                    // Transactions List
                    _buildTransactionsList(),
                  ],
                ),
              ),
            ),
    );
  }
  
  Widget _buildSummaryCard() {
    if (_summary == null) return const SizedBox.shrink();
    final loc = AppLocalizations.of(context)!;
    
    final total = _summary!['total_amount'] as double;
    final pendingAmount = _summary!['pending_amount'] as double;
    final processingAmount = _summary!['processing_amount'] as double;
    final completedAmount = _summary!['completed_amount'] as double;
    
    // Calculate percentages for progress bar
    final pendingPercent = total > 0 ? (pendingAmount / total) : 0.0;
    final processingPercent = total > 0 ? (processingAmount / total) : 0.0;
    final completedPercent = total > 0 ? (completedAmount / total) : 0.0;
    
    return Container(
      margin: const EdgeInsets.all(16.0),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE5E7EB)),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                loc.walletTransactionCount(_summary!['total_count'].toString()),
                style: const TextStyle(
                  fontSize: 14,
                  color: Color(0xFF6B7280),
                ),
              ),
              Text(
                'USD ${total.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 20),
          
          // Progress Bar
          Container(
            height: 16,
            decoration: BoxDecoration(
              color: const Color(0xFFF3F4F6),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                if (pendingPercent > 0)
                  Flexible(
                    flex: (pendingPercent * 100).toInt(),
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Color(0xFFF97316), // Orange
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(8),
                          bottomLeft: Radius.circular(8),
                        ),
                      ),
                    ),
                  ),
                if (processingPercent > 0)
                  Flexible(
                    flex: (processingPercent * 100).toInt(),
                    child: Container(
                      color: const Color(0xFF3B82F6), // Blue
                    ),
                  ),
                if (completedPercent > 0)
                  Flexible(
                    flex: (completedPercent * 100).toInt(),
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Color(0xFF10B981), // Green
                        borderRadius: BorderRadius.only(
                          topRight: Radius.circular(8),
                          bottomRight: Radius.circular(8),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          
          const SizedBox(height: 20),
          
          // Status Cards
          Row(
            children: [
              Expanded(
                child: _buildStatusCard(
                  loc.pending,
                  pendingAmount,
                  _summary!['pending_count'] as int,
                  _selectedStatus == 'pending',
                  () => setState(() => _selectedStatus = _selectedStatus == 'pending' ? '' : 'pending'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatusCard(
                  loc.processing,
                  processingAmount,
                  _summary!['processing_count'] as int,
                  _selectedStatus == 'processing',
                  () => setState(() => _selectedStatus = _selectedStatus == 'processing' ? '' : 'processing'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatusCard(
                  loc.completed,
                  completedAmount,
                  _summary!['completed_count'] as int,
                  _selectedStatus == 'completed',
                  () => setState(() => _selectedStatus = _selectedStatus == 'completed' ? '' : 'completed'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
  
  Widget _buildStatusCard(String label, double amount, int count, bool isActive, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(
            color: isActive ? const Color(0xFF2563EB) : const Color(0xFFE5E7EB),
            width: isActive ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(8),
          color: isActive ? const Color(0xFFF9FAFB) : Colors.white,
        ),
        child: Column(
          children: [
            Text(
              'USD ${amount.toStringAsFixed(2)}',
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF6B7280),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              count.toString(),
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF6B7280),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildTransactionsList() {
    final loc = AppLocalizations.of(context)!;
    final filteredTransactions = _selectedStatus.isEmpty
        ? _transactions
        : _transactions.where((t) => t['status'].toString().toLowerCase() == _selectedStatus).toList();
    
    if (filteredTransactions.isEmpty) {
      return Padding(
        padding: EdgeInsets.all(40),
        child: Center(
          child: Text(
            loc.walletNoTransactionsFound,
            style: TextStyle(color: Color(0xFF6B7280)),
          ),
        ),
      );
    }
    
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: filteredTransactions.length,
      itemBuilder: (context, index) {
        final transaction = filteredTransactions[index];
        return _buildTransactionCard(transaction);
      },
    );
  }
  
  Widget _buildTransactionCard(Map<String, dynamic> transaction) {
    final loc = AppLocalizations.of(context)!;
    final status = transaction['status'].toString().toLowerCase();
    final amount = double.tryParse(transaction['amount'].toString()) ?? 0.0;
    
    Color statusBgColor;
    Color statusTextColor;
    IconData statusIcon;
    
    switch (status) {
      case 'pending':
        statusBgColor = const Color(0xFFFEF3C7);
        statusTextColor = const Color(0xFF92400E);
        statusIcon = Icons.schedule;
        break;
      case 'processing':
        statusBgColor = const Color(0xFFDBEAFE);
        statusTextColor = const Color(0xFF1E40AF);
        statusIcon = Icons.play_arrow;
        break;
      case 'completed':
        statusBgColor = const Color(0xFFD1FAE5);
        statusTextColor = const Color(0xFF065F46);
        statusIcon = Icons.check;
        break;
      default:
        statusBgColor = const Color(0xFFF3F4F6);
        statusTextColor = const Color(0xFF6B7280);
        statusIcon = Icons.info;
    }
    
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: 16.0,
        vertical: 16.0 * 0.5,
      ),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE5E7EB)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  transaction['reference'] ?? loc.walletNotAvailable,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: statusBgColor,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(statusIcon, size: 14, color: statusTextColor),
                    const SizedBox(width: 6),
                    Text(
                      _statusLabel(loc, status),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: statusTextColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (transaction['description'] != null)
            Text(
              transaction['description'],
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF6B7280),
              ),
            ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                transaction['created_at'] != null
                    ? _formatDate(transaction['created_at'])
                    : loc.walletNotAvailable,
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF6B7280),
                ),
              ),
              Text(
                'USD ${amount.abs().toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
  
  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('d MMM yyyy HH:mm').format(date);
    } catch (e) {
      return dateStr;
    }
  }

  String _statusLabel(AppLocalizations loc, String status) {
    switch (status) {
      case 'pending':
        return loc.pending;
      case 'processing':
        return loc.processing;
      case 'completed':
        return loc.completed;
      default:
        return loc.walletUnknown;
    }
  }
}
