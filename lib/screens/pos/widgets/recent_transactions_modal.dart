/*
  Author Name: Harsh Master
  File Name: recent_transactions_modal
  Description: Modal showing recent sales and held transactions, matching web POS behavior.
*/

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:tillmate/constants/colors.dart';
import 'package:tillmate/utils/is_dark.dart';
import 'package:tillmate/l10n/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:tillmate/screens/pos/widgets/sale_items_modal.dart';

class RecentTransactionsModal extends StatefulWidget {
  final String? serverUrl;
  final String? token;
  final String? setupToken;
  final Function(Map<String, dynamic>)? onHeldTransactionSelected;

  const RecentTransactionsModal({
    Key? key,
    this.serverUrl,
    this.token,
    this.setupToken,
    this.onHeldTransactionSelected,
  }) : super(key: key);

  @override
  State<RecentTransactionsModal> createState() => _RecentTransactionsModalState();
}

class _RecentTransactionsModalState extends State<RecentTransactionsModal>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<Map<String, dynamic>> _sales = [];
  List<Map<String, dynamic>> _drafts = [];
  bool _isLoadingSales = true;
  bool _isLoadingDrafts = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _fetchRecentSales();
    _fetchRecentDrafts();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _fetchRecentSales() async {
    try {
      final uri = Uri.parse('${widget.serverUrl}/sales/recent-sale').replace(
        queryParameters: {'token': widget.setupToken ?? ''},
      );
      final response = await http.get(uri, headers: {
        'Authorization': 'Bearer ${widget.token}',
        'Accept': 'application/json',
      });
      if (response.statusCode == 200 && mounted) {
        final data = jsonDecode(response.body);
        setState(() {
          _sales = List<Map<String, dynamic>>.from(data is List ? data : data['data'] ?? []);
          _isLoadingSales = false;
        });
      } else if (mounted) {
        setState(() => _isLoadingSales = false);
      }
    } catch (e) {
      debugPrint('Error fetching recent sales: $e');
      if (mounted) setState(() => _isLoadingSales = false);
    }
  }

  Future<void> _fetchRecentDrafts() async {
    try {
      final uri = Uri.parse('${widget.serverUrl}/sales/recent-draft').replace(
        queryParameters: {'token': widget.setupToken ?? ''},
      );
      final response = await http.get(uri, headers: {
        'Authorization': 'Bearer ${widget.token}',
        'Accept': 'application/json',
      });
      if (response.statusCode == 200 && mounted) {
        final data = jsonDecode(response.body);
        setState(() {
          _drafts = List<Map<String, dynamic>>.from(data is List ? data : data['data'] ?? []);
          _isLoadingDrafts = false;
        });
      } else if (mounted) {
        setState(() => _isLoadingDrafts = false);
      }
    } catch (e) {
      debugPrint('Error fetching recent drafts: $e');
      if (mounted) setState(() => _isLoadingDrafts = false);
    }
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null) return '';
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('dd MMM yyyy, hh:mm a').format(date);
    } catch (_) {
      return dateStr;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = useThemeMode(context, light: false, dark: true);
    final loc = AppLocalizations.of(context)!;

    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 560, maxHeight: 500),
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
                    loc.recentTransaction,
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
                Tab(text: '${loc.heldTransactions} (${_drafts.length})'),
              ],
            ),

            // Content
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildSalesTab(isDark, context),
                  _buildDraftsTab(isDark, context),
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
    if (_sales.isEmpty) {
      return Center(
        child: Text(loc.saleList, style: TextStyle(color: AppColors.greyscaleColor[400])),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _sales.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final sale = _sales[index];
        return _buildTransactionRow(sale, isDark, context);
      },
    );
  }

  Widget _buildDraftsTab(bool isDark, BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    if (_isLoadingDrafts) {
      return const Center(child: CircularProgressIndicator(strokeWidth: 2));
    }
    if (_drafts.isEmpty) {
      return Center(
        child: Text(loc.heldTransactions, style: TextStyle(color: AppColors.greyscaleColor[400])),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _drafts.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final draft = _drafts[index];
        return _buildTransactionRow(draft, isDark, context, isHeld: true);
      },
    );
  }

  Widget _buildTransactionRow(Map<String, dynamic> item, bool isDark, BuildContext context, {bool isHeld = false}) {
    final loc = AppLocalizations.of(context)!;
    final refNo = item['reference_no'] ?? '';
    final customer = item['name'] ?? item['customer_name'] ?? loc.defaultCustomer;
    final grandTotal = double.tryParse(item['grand_total']?.toString() ?? '0') ?? 0;
    final createdAt = item['created_at']?.toString();
    final date = _formatDate(createdAt);
    final saleId = item['id'];

    return InkWell(
      onTap: () {
        if (isHeld && widget.onHeldTransactionSelected != null) {
          // For held transactions, use the existing callback
          widget.onHeldTransactionSelected!(item);
        } else if (!isHeld && saleId != null) {
          // For completed sales, show the items modal
          debugPrint('[RecentTransactionsModal] Opening sale details for ID: $saleId (${saleId.runtimeType})');
          debugPrint('[RecentTransactionsModal] Item data: $item');

          showDialog(
            context: context,
            builder: (ctx) => SaleItemsModal(
              saleId: int.tryParse(saleId.toString()),
              serverUrl: widget.serverUrl,
              token: widget.token,
              setupToken: widget.setupToken,
            ),
          );
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        child: Row(
          children: [
            // Customer name and reference - flex: 3
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Show customer name prominently for held transactions
                  Text(
                    customer,
                    style: TextStyle(
                      fontFamily: 'Geist',
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : AppColors.greyscaleColor[900],
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    refNo,
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.greyscaleColor[400],
                    ),
                  ),
                ],
              ),
            ),
            // Date/time - flex: 2
            Expanded(
              flex: 2,
              child: Text(
                date,
                style: TextStyle(
                  fontSize: 11,
                  color: AppColors.greyscaleColor[400],
                ),
                textAlign: TextAlign.center,
              ),
            ),
            // Amount and arrow - flex: 1
            Expanded(
              flex: 1,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    '\$${grandTotal.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontFamily: 'Geist',
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF2D71F8),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    Icons.arrow_forward_ios,
                    size: 14,
                    color: AppColors.greyscaleColor[400],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
