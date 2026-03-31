/*
  Product Report Screen
  Matches web UI design with date filtering, warehouse selection, and product list
*/

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:tillmate/l10n/app_localizations.dart';
import 'package:tillmate/utils/get_theme_color.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tillmate/constants/keys.dart';
import 'package:tillmate/widgets/app_bar_actions.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart' show Share, XFile;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:excel/excel.dart' hide Border;

class ProductReportScreen extends StatefulWidget {
  const ProductReportScreen({super.key});

  @override
  State<ProductReportScreen> createState() => _ProductReportScreenState();
}

class _ProductReportScreenState extends State<ProductReportScreen> {
  List<dynamic> _products = [];
  List<dynamic> _warehouses = [];
  bool _isLoading = true;
  bool _isLoadingMore = false;
  DateTime _startDate = DateTime.now().subtract(const Duration(days: 30));
  DateTime _endDate = DateTime.now();
  String _selectedWarehouse = '0';
  String _searchQuery = '';
  
  final ScrollController _scrollController = ScrollController();
  int _currentPage = 0;
  final int _limit = 10;
  bool _hasMore = true;
  bool _isExporting = false;
  final GlobalKey _exportBtnKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _fetchWarehouses();
    _fetchProductData(refresh: true);
    
    _scrollController.addListener(() {
      if (_scrollController.position.pixels == _scrollController.position.maxScrollExtent) {
        if (!_isLoadingMore && _hasMore) {
          _fetchProductData(refresh: false);
        }
      }
    });
  }
  
  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _fetchWarehouses() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final spToken = prefs.getString(AppKeys.saleproSetupToken) ?? '';
      final token = prefs.getString(AppKeys.loginKey) ?? '';
      final serverUrl = prefs.getString(AppKeys.saleproInstallURL) ?? '';

      final response = await http.get(
        Uri.parse('$serverUrl/report/get_warehouses?token=$spToken'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true && data['data'] is List) {
          setState(() {
            _warehouses = List<dynamic>.from(data['data'] as List);
          });
        }
      }
    } catch (e) {
      debugPrint('Error fetching warehouses: $e');
    }
  }

  Future<void> _fetchProductData({bool refresh = false}) async {
    if (refresh) {
      setState(() {
        _isLoading = true;
        _currentPage = 0;
        _hasMore = true;
        _products = [];
      });
    } else {
      setState(() {
        _isLoadingMore = true;
      });
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      final spToken = prefs.getString(AppKeys.saleproSetupToken) ?? '';
      final token = prefs.getString(AppKeys.loginKey) ?? '';
      final serverUrl = prefs.getString(AppKeys.saleproInstallURL) ?? '';

      final response = await http.post(
        Uri.parse('$serverUrl/report/product_report_data?token=$spToken'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'start_date': DateFormat('yyyy-MM-dd').format(_startDate),
          'end_date': DateFormat('yyyy-MM-dd').format(_endDate),
          'warehouse_id': _selectedWarehouse,
          'search': _searchQuery,
          'start': _currentPage * _limit,
          'limit': _limit,
        }),
      );

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        // Accept both API format { success, data } and DataTables format { data, recordsTotal }
        List<dynamic> newProducts = [];
        if (decoded['data'] is List) {
          newProducts = List<dynamic>.from(decoded['data'] as List);
        }
        // Only require success for API format when we have no data (avoid showing web error as empty)
        if (newProducts.isNotEmpty || decoded['success'] == true) {
          setState(() {
            if (refresh) {
              _products = newProducts;
            } else {
              _products.addAll(newProducts);
            }
            if (newProducts.length < _limit) {
              _hasMore = false;
            } else {
              _currentPage++;
            }
          });
        }
      } else {
        debugPrint('Product report response: ${response.statusCode} ${response.body}');
      }
    } catch (e) {
      debugPrint('Error fetching product report data: $e');
    } finally {
      setState(() {
        _isLoading = false;
        _isLoadingMore = false;
      });
    }
  }

  // ── Export helpers ──────────────────────────────────────────────────────────

  /// Fetch ALL records (no pagination) for export.
  Future<List<dynamic>> _fetchAllForExport() async {
    final prefs = await SharedPreferences.getInstance();
    final spToken = prefs.getString(AppKeys.saleproSetupToken) ?? '';
    final token = prefs.getString(AppKeys.loginKey) ?? '';
    final serverUrl = prefs.getString(AppKeys.saleproInstallURL) ?? '';

    final response = await http.post(
      Uri.parse('$serverUrl/report/product_report_data?token=$spToken'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'start_date': DateFormat('yyyy-MM-dd').format(_startDate),
        'end_date': DateFormat('yyyy-MM-dd').format(_endDate),
        'warehouse_id': _selectedWarehouse,
        'search': _searchQuery,
        'start': 0,
        'limit': 99999,
      }),
    );

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);
      if (decoded['data'] is List) return List<dynamic>.from(decoded['data'] as List);
    }
    return _products; // fallback to already loaded
  }

  void _showExportMenu() {
    final loc = AppLocalizations.of(context)!;
    final box = _exportBtnKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return;
    final offset = box.localToGlobal(Offset.zero);
    final size = box.size;
    final screenW = MediaQuery.of(context).size.width;

    showMenu<String>(
      context: context,
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      position: RelativeRect.fromLTRB(
        offset.dx,
        offset.dy + size.height + 4,
        screenW - offset.dx - size.width,
        0,
      ),
      items: [
        _menuItem('csv',   Icons.table_chart_outlined,   loc.exportAsCSV,  const Color(0xFF16A34A)),
        _menuItem('xlsx',  Icons.grid_on_outlined,        loc.exportAsXLSX, const Color(0xFF0EA5E9)),
        _menuItem('pdf',   Icons.picture_as_pdf_outlined, loc.exportAsPDF,  const Color(0xFFDC2626)),
        _menuItem('print', Icons.print_outlined,          loc.print,        const Color(0xFF7C3AED)),
      ],
    ).then((value) {
      switch (value) {
        case 'csv':   _exportCsv();   break;
        case 'xlsx':  _exportXlsx();  break;
        case 'pdf':   _exportPdf();   break;
        case 'print': _printReport(); break;
      }
    });
  }

  PopupMenuItem<String> _menuItem(String value, IconData icon, String label, Color color) {
    return PopupMenuItem<String>(
      value: value,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 32, height: 32,
            decoration: BoxDecoration(
                color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(7)),
            child: Icon(icon, color: color, size: 17),
          ),
          const SizedBox(width: 10),
          Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  static const _csvHeaders = ['Name', 'Category', 'In Stock', 'Purchased Qty', 'Purchased Amount', 'Sold Qty', 'Sold Amount', 'Profit', 'Stock Worth'];
  static const _pdfHeaders = ['Name', 'Category', 'Stock', 'Pur.Qty', 'Pur.Amt', 'Sold Qty', 'Sold Amt', 'Profit', 'Stock Worth'];

  List<String> _rowData(dynamic p) {
    String name = (p['name'] ?? '').toString().replaceAll('<br/>', ' ').replaceAll('&amp;', '&').trim();
    return [
      name,
      p['category']?.toString() ?? '',
      p['in_stock']?.toString() ?? '0',
      p['purchased_qty']?.toString() ?? '0',
      _formatCurrency(p['purchased_amount']),
      p['sold_qty']?.toString() ?? '0',
      _formatCurrency(p['sold_amount']),
      _formatCurrency(p['profit']),
      _formatCurrency(p['stock_worth']),
    ];
  }

  Future<void> _exportCsv() async {
    setState(() => _isExporting = true);
    try {
      final rows = await _fetchAllForExport();
      final buf = StringBuffer();
      String esc(String v) => '"${v.replaceAll('"', '""')}"';
      buf.writeln(_csvHeaders.map(esc).join(','));
      for (final p in rows) buf.writeln(_rowData(p).map(esc).join(','));

      final file = File('${Directory.systemTemp.path}/product_report.csv');
      await file.writeAsString(buf.toString());
      await Share.shareXFiles([XFile(file.path, mimeType: 'text/csv')], subject: 'Product Report');
    } catch (e) {
      debugPrint('CSV export error: $e');
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context)!.reportExportFailed)));
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  Future<void> _exportXlsx() async {
    setState(() => _isExporting = true);
    try {
      final rows = await _fetchAllForExport();
      final excel = Excel.createExcel();
      final sheet = excel['Product Report'];

      for (var i = 0; i < _csvHeaders.length; i++) {
        final cell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0));
        cell.value = TextCellValue(_csvHeaders[i]);
        cell.cellStyle = CellStyle(bold: true);
      }
      for (var r = 0; r < rows.length; r++) {
        final data = _rowData(rows[r]);
        for (var c = 0; c < data.length; c++) {
          sheet.cell(CellIndex.indexByColumnRow(columnIndex: c, rowIndex: r + 1)).value = TextCellValue(data[c]);
        }
      }

      final bytes = excel.save();
      if (bytes == null) throw Exception('Failed to encode xlsx');
      final file = File('${Directory.systemTemp.path}/product_report.xlsx');
      await file.writeAsBytes(bytes);
      await Share.shareXFiles(
        [XFile(file.path, mimeType: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet')],
        subject: 'Product Report',
      );
    } catch (e) {
      debugPrint('XLSX export error: $e');
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context)!.reportExportFailed)));
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  pw.Document _buildPdfDoc(List<dynamic> rows) {
    final doc = pw.Document();
    doc.addPage(pw.MultiPage(
      pageFormat: PdfPageFormat.a4.landscape,
      margin: const pw.EdgeInsets.all(24),
      build: (ctx) => [
        pw.Text('Product Report', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 4),
        pw.Text(
          '${DateFormat('dd MMM yyyy').format(_startDate)} — ${DateFormat('dd MMM yyyy').format(_endDate)}',
          style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
        ),
        pw.SizedBox(height: 16),
        pw.TableHelper.fromTextArray(
          headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 8, color: PdfColors.white),
          headerDecoration: const pw.BoxDecoration(color: PdfColors.blueGrey700),
          cellStyle: const pw.TextStyle(fontSize: 7),
          cellAlignment: pw.Alignment.centerLeft,
          cellPadding: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 3),
          border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
          headers: _pdfHeaders,
          data: rows.map(_rowData).toList(),
        ),
        pw.SizedBox(height: 10),
        pw.Text('Total records: ${rows.length}', style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600)),
      ],
    ));
    return doc;
  }

  Future<void> _exportPdf() async {
    setState(() => _isExporting = true);
    try {
      final rows = await _fetchAllForExport();
      final doc = _buildPdfDoc(rows);
      final bytes = await doc.save();
      final file = File('${Directory.systemTemp.path}/product_report.pdf');
      await file.writeAsBytes(bytes);
      await Share.shareXFiles(
        [XFile(file.path, mimeType: 'application/pdf')],
        subject: 'Product Report',
      );
    } catch (e) {
      debugPrint('PDF export error: $e');
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context)!.reportExportFailed)));
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  Future<void> _printReport() async {
    final rows = await _fetchAllForExport();
    final doc = _buildPdfDoc(rows);
    await Printing.layoutPdf(onLayout: (_) => doc.save());
  }

  // ── Date picker ─────────────────────────────────────────────────────────────

  Future<void> _selectDateRange(BuildContext context) async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: DateTimeRange(start: _startDate, end: _endDate),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: getThemeColor(context) ?? Colors.blue,
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _startDate = picked.start;
        _endDate = picked.end;
      });
      _fetchProductData(refresh: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(loc.productReport),
        actions: kAppBarTrailingWithProfile,
      ),
      body: Column(
        children: [
          // Filter Section
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(
                bottom: BorderSide(color: Color(0xFFE5E7EB)),
              ),
            ),
            child: Column(
              children: [
                // Date Range
                InkWell(
                  onTap: () => _selectDateRange(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      border: Border.all(color: const Color(0xFFD1D5DB)),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today, size: 16, color: Color(0xFF6B7280)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${DateFormat('dd-MM-yyyy').format(_startDate)} - ${DateFormat('dd-MM-yyyy').format(_endDate)}',
                            style: const TextStyle(
                              fontSize: 14,
                              color: Color(0xFF374151),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        const Icon(Icons.arrow_drop_down, color: Color(0xFF6B7280)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                
                // Warehouse & Search
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          border: Border.all(color: const Color(0xFFD1D5DB)),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _selectedWarehouse,
                            isExpanded: true,
                            icon: const Icon(Icons.arrow_drop_down),
                            items: [
                              DropdownMenuItem(value: '0', child: Text(loc.allWarehouse)),
                              ..._warehouses.map((w) => DropdownMenuItem(
                                value: w['id'].toString(),
                                child: Text(w['name']),
                              )),
                            ],
                            onChanged: (value) {
                              if (value != null) {
                                setState(() {
                                  _selectedWarehouse = value;
                                });
                                _fetchProductData(refresh: true);
                              }
                            },
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                
                // Search + Export row
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        decoration: InputDecoration(
                          hintText: loc.productReportSearchHint,
                          prefixIcon: const Icon(Icons.search),
                          contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 12),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
                          ),
                        ),
                        onChanged: (value) => setState(() => _searchQuery = value),
                        onSubmitted: (_) => _fetchProductData(refresh: true),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: _isExporting ? null : _showExportMenu,
                      child: Container(
                        key: _exportBtnKey,
                        height: 44,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: _isExporting
                            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                            : Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.output, size: 18, color: Colors.grey.shade700),
                                  const SizedBox(width: 6),
                                  Text(loc.reportExportPrint, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.grey.shade700)),
                                  const SizedBox(width: 4),
                                  Icon(Icons.keyboard_arrow_down, size: 18, color: Colors.grey.shade600),
                                ],
                              ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Product List
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: () => _fetchProductData(refresh: true),
                    child: _products.isEmpty
                        ? Center(
                            child: Text(
                              loc.productReportNoProducts,
                              style: const TextStyle(color: Color(0xFF6B7280)),
                            ),
                          )
                        : ListView.builder(
                            controller: _scrollController,
                            padding: const EdgeInsets.all(16),
                            itemCount: _products.length + (_hasMore ? 1 : 0),
                            itemBuilder: (context, index) {
                              if (index == _products.length) {
                                return const Center(
                                  child: Padding(
                                    padding: EdgeInsets.all(16),
                                    child: CircularProgressIndicator(),
                                  ),
                                );
                              }
                              
                              final product = _products[index];
                              return _buildProductCard(product);
                            },
                          ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductCard(dynamic product) {
    if (product is! Map) return const SizedBox.shrink();
    final map = Map<String, dynamic>.from(product as Map);
    // Clean up name if it contains HTML like <br/>
    String name = (map['name'] ?? '').toString().replaceAll('<br/>', '\n').replaceAll('&amp;', '&').trim();
    if (name.isEmpty) name = AppLocalizations.of(context)!.productReportUnnamed;
    final inStock = map['in_stock'];
    final category = map['category'] ?? '';
    final purchasedQty = map['purchased_qty'];
    final purchasedAmount = map['purchased_amount'];
    final soldQty = map['sold_qty'];
    final soldAmount = map['sold_amount'];
    final profit = map['profit'];
    final stockWorth = map['stock_worth'];

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE5E7EB)),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          title: col(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      name,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF111827),
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      '${AppLocalizations.of(context)!.inStock}: ${inStock ?? 0}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: getThemeColor(context) ?? Colors.blue,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                category,
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF6B7280),
                ),
              ),
            ],
          ),
          children: [
            const Divider(color: Color(0xFFF3F4F6)),
            const SizedBox(height: 8),
            _buildDetailRow(AppLocalizations.of(context)!.purchased, '${purchasedQty ?? 0} (${_formatCurrency(purchasedAmount)})'),
            _buildDetailRow(AppLocalizations.of(context)!.sold, '${soldQty ?? 0} (${_formatCurrency(soldAmount)})'),
            _buildDetailRow(AppLocalizations.of(context)!.profit, _formatCurrency(profit)),
            _buildDetailRow(AppLocalizations.of(context)!.stockWorth, _formatCurrency(stockWorth)),
          ],
        ),
      ),
    );
  }
  
  // Helper to create column because ExpansionTile title expects a Widget
  Widget col({required CrossAxisAlignment crossAxisAlignment, required List<Widget> children}) {
    return Column(crossAxisAlignment: crossAxisAlignment, children: children);
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF6B7280),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Color(0xFF111827),
            ),
          ),
        ],
      ),
    );
  }

  String _formatCurrency(dynamic value) {
    if (value == null) return '0.00';
    final num = double.tryParse(value.toString()) ?? 0.0;
    return num.toStringAsFixed(2).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    );
  }
}
