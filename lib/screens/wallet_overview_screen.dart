/*
  Wallet Overview Screen
  Matches web UI: summary cards, funding summary with progress bar,
  status cards, recent transactions, Add Balance button
*/

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tillmate/constants/keys.dart';
import 'package:tillmate/l10n/app_localizations.dart';
import 'package:tillmate/providers/common_data_provider.dart';
import 'package:tillmate/screens/wallet_transactions_screen.dart';
import 'package:tillmate/widgets/webview_screen.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class WalletOverviewScreen extends StatefulWidget {
  const WalletOverviewScreen({super.key});

  @override
  State<WalletOverviewScreen> createState() => _WalletOverviewScreenState();
}

class _WalletOverviewScreenState extends State<WalletOverviewScreen> {
  bool _isLoading = true;
  String? _errorMessage;
  Map<String, dynamic>? _data;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    context.read<CommonDataProvider>().getData();

    try {
      final prefs = await SharedPreferences.getInstance();
      final spToken = prefs.getString(AppKeys.saleproSetupToken) ?? '';
      final token = prefs.getString(AppKeys.loginKey) ?? '';
      final serverUrl = prefs.getString(AppKeys.saleproInstallURL) ?? '';

      final response = await http.get(
        Uri.parse('$serverUrl/wallet/overview?token=$spToken'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        if (body['success'] == true) {
          setState(() {
            _data = body['data'] as Map<String, dynamic>?;
            _isLoading = false;
          });
        } else {
          setState(() {
            _errorMessage = body['message'] ?? AppLocalizations.of(context)!.walletFailedToLoad;
            _isLoading = false;
          });
        }
      } else {
        setState(() {
          _errorMessage = AppLocalizations.of(context)!.walletFailedToLoadOverview;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Wallet overview error: $e');
      setState(() {
        _errorMessage = AppLocalizations.of(context)!.walletNetworkError;
        _isLoading = false;
      });
    }
  }

  void _openAddBalance() {
    if (!context.mounted) return;
    final loc = AppLocalizations.of(context)!;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => WebviewScreen(
          title: loc.walletAddBalance,
          url: 'wallet',
        ),
      ),
    ).then((_) => _fetchData());
  }

  void _openFundMyBusiness() {
    if (!context.mounted) return;
    final loc = AppLocalizations.of(context)!;
    final tenantId = _data?['tenant_id']?.toString() ?? '';
    if (tenantId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.walletUnableOpenFundBusiness),
        ),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => WebviewScreen(
          title: loc.walletFundMyBusiness,
          url: 'wallet/fund/$tenantId',
        ),
      ),
    ).then((_) => _fetchData());
  }

  void _openWalletTransactions() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const WalletTransactionsScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      appBar: AppBar(
        title: Text(loc.walletOverview),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? _buildErrorState()
              : RefreshIndicator(
                  onRefresh: _fetchData,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: SizedBox(
                      width: double.infinity,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildActionButtons(),
                          _buildInfoBanner(),
                          _buildSummaryCards(),
                          _buildFundingSummary(),
                          _buildRecentTransactions(),
                        ],
                      ),
                    ),
                  ),
                ),
    );
  }

  Widget _buildErrorState() {
    final loc = AppLocalizations.of(context)!;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 48, color: Colors.grey[600]),
            const SizedBox(height: 16),
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[700], fontSize: 16),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _fetchData,
              child: Text(loc.walletRetry),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    final loc = AppLocalizations.of(context)!;
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: _openFundMyBusiness,
              style: OutlinedButton.styleFrom(
                backgroundColor: const Color(0xFFF3F4F6),
                foregroundColor: Colors.black,
                side: const BorderSide(color: Color(0xFFE5E7EB)),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(loc.walletFundMyBusiness),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton(
              onPressed: _openAddBalance,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(loc.walletAddBalance),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoBanner() {
    final loc = AppLocalizations.of(context)!;
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFBFDBFE)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, color: Colors.grey[600], size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              loc.walletInfoBanner,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[700],
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCards() {
    final loc = AppLocalizations.of(context)!;
    final d = _data ?? {};
    final currency = d['currency'] ?? 'USD';
    // Web uses wallet->balance for Available Store Credits (not available_balance)
    final balance = _parseDouble(d['balance']) ?? 0;
    final spendLimit = _parseDouble(d['digital_product_spend_limit']) ?? 20000;
    final clearing = _parseDouble(d['clearing_amount']) ?? 0;
    final reserved = _parseDouble(d['reserved_balance']) ?? 0;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: LayoutBuilder(
        builder: (context, constraints) {
          const spacing = 12.0;
          final cardWidth = (constraints.maxWidth - spacing) / 2;
          return Wrap(
            spacing: spacing,
            runSpacing: spacing,
            children: [
              SizedBox(
                width: cardWidth,
                child: _buildSummaryCard(loc.walletAvailableStoreCredits, currency, balance),
              ),
              SizedBox(
                width: cardWidth,
                child: _buildSummaryCard(loc.walletDigitalProductSpendLimit, currency, spendLimit),
              ),
              SizedBox(
                width: cardWidth,
                child: _buildSummaryCard(loc.walletClearing24To48Hours, currency, clearing),
              ),
              SizedBox(
                width: cardWidth,
                child: _buildSummaryCard(loc.walletReservedBalance, currency, reserved),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSummaryCard(String title, String currency, double value) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE5E7EB)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFF6B7280),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            currency,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF6B7280),
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            _formatAmount(value),
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFundingSummary() {
    final loc = AppLocalizations.of(context)!;
    final d = _data ?? {};
    final total = _toInt(d['funding_request_total']);
    final completed = _toInt(d['funding_request_completed']);
    final pending = _toInt(d['funding_request_pending']);

    final completedPercent = total > 0 ? (completed / total) : 0.0;
    final pendingPercent = total > 0 ? (pending / total) : 0.0;

    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE5E7EB)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            loc.walletFundingRequestSummary,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                loc.walletRequestSent,
                style: TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
              ),
              Text(
                total.toString(),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Progress bar
          Container(
            height: 16,
            decoration: BoxDecoration(
              color: const Color(0xFFF3F4F6),
              borderRadius: BorderRadius.circular(8),
            ),
            child: total > 0 && (completedPercent > 0 || pendingPercent > 0)
                ? Row(
                    children: [
                      if (completedPercent > 0)
                        Expanded(
                          flex: (completedPercent * 100).round().clamp(1, 99),
                          child: Container(
                            decoration: const BoxDecoration(
                              color: Color(0xFF10B981),
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(8),
                                bottomLeft: Radius.circular(8),
                              ),
                            ),
                          ),
                        ),
                      if (pendingPercent > 0)
                        Expanded(
                          flex: (pendingPercent * 100).round().clamp(1, 99),
                          child: Container(
                            decoration: BoxDecoration(
                              color: const Color(0xFFF97316),
                              borderRadius: completedPercent > 0
                                  ? BorderRadius.zero
                                  : const BorderRadius.only(
                                      topLeft: Radius.circular(8),
                                      bottomLeft: Radius.circular(8),
                                    ),
                            ),
                          ),
                        ),
                    ],
                  )
                : const SizedBox.shrink(),
          ),
          const SizedBox(height: 16),
          // Status cards with color bars
          Row(
            children: [
              Expanded(
                child: _buildStatusCard(
                  loc.completed,
                  completed.toString(),
                  const Color(0xFF049228),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatusCard(
                  loc.pending,
                  pending.toString(),
                  const Color(0xFFF97316),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusCard(String label, String amount, Color barColor) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFE5E7EB)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 40,
            decoration: BoxDecoration(
              color: barColor,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  amount,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    color: Colors.black,
                  ),
                ),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF6A7282),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentTransactions() {
    final loc = AppLocalizations.of(context)!;
    final d = _data ?? {};
    final transactions = (d['recent_transactions'] as List?) ?? [];
    final currency = d['currency'] ?? 'USD';

    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      padding: const EdgeInsets.all(20),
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
              Text(
                loc.walletRecentTransactions,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
              TextButton(
                onPressed: _openWalletTransactions,
                child: Text(
                  loc.walletSeeWalletTransactions,
                  style: TextStyle(
                    color: Color(0xFF2563EB),
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
          if (transactions.isEmpty)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(
                  loc.walletNoRecentTransactions,
                  style: TextStyle(color: Color(0xFF6B7280)),
                ),
              ),
            )
          else
            ...transactions.map((t) => _buildTransactionRow(t, currency)),
        ],
      ),
    );
  }

  Widget _buildTransactionRow(Map<String, dynamic> t, String defaultCurrency) {
    final loc = AppLocalizations.of(context)!;
    final currency = t['currency'] ?? defaultCurrency;
    final status = (t['status'] ?? '').toString().toLowerCase();
    final amount = _parseDouble(t['amount']) ?? 0;

    Color statusBg;
    Color statusFg;
    IconData statusIcon;
    switch (status) {
      case 'pending':
        statusBg = const Color(0xFFFEF3C7);
        statusFg = const Color(0xFF92400E);
        statusIcon = Icons.schedule;
        break;
      case 'processing':
        statusBg = const Color(0xFFDBEAFE);
        statusFg = const Color(0xFF1E40AF);
        statusIcon = Icons.play_arrow;
        break;
      case 'completed':
        statusBg = const Color(0xFFD1FAE5);
        statusFg = const Color(0xFF065F46);
        statusIcon = Icons.check;
        break;
      default:
        statusBg = const Color(0xFFF3F4F6);
        statusFg = const Color(0xFF6B7280);
        statusIcon = Icons.info;
    }

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Color(0xFFE5E7EB)),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              t['description']?.toString() ?? loc.walletTopUp,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.black,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: statusBg,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(statusIcon, size: 14, color: statusFg),
                const SizedBox(width: 6),
                Text(
                  status.isEmpty
                      ? loc.walletUnknown
                      : _statusLabel(loc, status),
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: statusFg),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Text(
            '$currency ${_formatAmount(amount.abs())}',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  double? _parseDouble(dynamic v) {
    if (v == null) return null;
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString());
  }

  int _toInt(dynamic v) {
    if (v == null) return 0;
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse(v.toString()) ?? 0;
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

  String _formatAmount(double n) {
    return n.toStringAsFixed(2).replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (m) => '${m[1]},',
        );
  }
}
