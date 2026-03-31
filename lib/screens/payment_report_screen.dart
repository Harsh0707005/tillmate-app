/*
  Payment Report Screen
  Matches web UI: date filter, search, export (CSV / PDF)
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

class PaymentReportScreen extends StatefulWidget {
  const PaymentReportScreen({super.key});

  @override
  State<PaymentReportScreen> createState() => _PaymentReportScreenState();
}

class _PaymentReportScreenState extends State<PaymentReportScreen> {
  List<dynamic> _payments = [];
  bool _isLoading = true;
  bool _isExporting = false;
  DateTime _startDate = DateTime.now().subtract(const Duration(days: 30));
  DateTime _endDate = DateTime.now();

  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  final GlobalKey _exportBtnKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _fetchPaymentData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<dynamic> get _filtered {
    if (_searchQuery.isEmpty) return _payments;
    return _payments.where((p) {
      return [
        p['payment_reference'],
        p['sale_reference'],
        p['purchase_reference'],
        p['paid_by'],
        p['created_by'],
        p['date'],
        p['amount']?.toString(),
      ].any((v) => (v ?? '').toString().toLowerCase().contains(_searchQuery));
    }).toList();
  }

  Future<void> _fetchPaymentData() async {
    setState(() => _isLoading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final spToken = prefs.getString(AppKeys.saleproSetupToken) ?? '';
      final token = prefs.getString(AppKeys.loginKey) ?? '';
      final serverUrl = prefs.getString(AppKeys.saleproInstallURL) ?? '';

      final response = await http.post(
        Uri.parse('$serverUrl/report/payment_report_data?token=$spToken'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'start_date': DateFormat('yyyy-MM-dd').format(_startDate),
          'end_date': DateFormat('yyyy-MM-dd').format(_endDate),
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true && mounted) {
          setState(() => _payments = data['data'] ?? []);
        }
      }
    } catch (e) {
      debugPrint('Error fetching payment report: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _selectDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: DateTimeRange(start: _startDate, end: _endDate),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: ColorScheme.light(
            primary: getThemeColor(context) ?? Colors.blue,
            onPrimary: Colors.white,
            onSurface: Colors.black,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() {
        _startDate = picked.start;
        _endDate = picked.end;
      });
      _fetchPaymentData();
    }
  }

  // ----------------------------------------------------------------
  // Export helpers
  // ----------------------------------------------------------------

  void _showExportSheet() {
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
        _menuItem('csv',   Icons.table_chart_outlined,    loc.exportAsCSV,  const Color(0xFF16A34A)),
        _menuItem('xlsx',  Icons.grid_on_outlined,         loc.exportAsXLSX, const Color(0xFF0EA5E9)),
        _menuItem('pdf',   Icons.picture_as_pdf_outlined,  loc.exportAsPDF,  const Color(0xFFDC2626)),
        _menuItem('print', Icons.print_outlined,           loc.print,        const Color(0xFF7C3AED)),
      ],
    ).then((value) {
      switch (value) {
        case 'csv':   _exportCsv();    break;
        case 'xlsx':  _exportXlsx();   break;
        case 'pdf':   _exportPdf();    break;
        case 'print': _printReport();  break;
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

  Future<void> _exportCsv() async {
    final exportFailedMsg = AppLocalizations.of(context)!.reportExportFailed;
    setState(() => _isExporting = true);
    try {
      final rows = _filtered;
      final buf = StringBuffer();
      buf.writeln('Date,Reference,Sale Ref,Purchase Ref,Paid By,Created By,Amount');
      for (final p in rows) {
        String esc(dynamic v) {
          final s = (v ?? '').toString().replaceAll('"', '""');
          return '"$s"';
        }
        buf.writeln([
          esc(p['date']),
          esc(p['payment_reference']),
          esc(p['sale_reference']),
          esc(p['purchase_reference']),
          esc(p['paid_by']),
          esc(p['created_by']),
          esc(p['amount']),
        ].join(','));
      }

      final file = File('${Directory.systemTemp.path}/payment_report.csv');
      await file.writeAsString(buf.toString());
      await Share.shareXFiles(
        [XFile(file.path, mimeType: 'text/csv')],
        subject: 'Payment Report',
      );
    } catch (e) {
      debugPrint('CSV export error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(exportFailedMsg)));
      }
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  Future<void> _exportXlsx() async {
    final exportFailedMsg = AppLocalizations.of(context)!.reportExportFailed;
    setState(() => _isExporting = true);
    try {
      final rows = _filtered;
      final excel = Excel.createExcel();
      final sheet = excel['Payment Report'];

      // Header row
      final headers = ['Date', 'Reference', 'Sale Ref', 'Purchase Ref', 'Paid By', 'Created By', 'Amount'];
      for (var i = 0; i < headers.length; i++) {
        final cell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0));
        cell.value = TextCellValue(headers[i]);
        cell.cellStyle = CellStyle(bold: true);
      }

      // Data rows
      for (var r = 0; r < rows.length; r++) {
        final p = rows[r];
        final rowData = [
          p['date'] ?? '',
          p['payment_reference'] ?? '',
          p['sale_reference'] ?? '',
          p['purchase_reference'] ?? '',
          p['paid_by'] ?? '',
          p['created_by'] ?? '',
          p['amount']?.toString() ?? '',
        ];
        for (var c = 0; c < rowData.length; c++) {
          sheet
              .cell(CellIndex.indexByColumnRow(columnIndex: c, rowIndex: r + 1))
              .value = TextCellValue(rowData[c]);
        }
      }

      final bytes = excel.save();
      if (bytes == null) throw Exception('Failed to encode xlsx');
      final file = File('${Directory.systemTemp.path}/payment_report.xlsx');
      await file.writeAsBytes(bytes);
      await Share.shareXFiles(
        [XFile(file.path, mimeType: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet')],
        subject: 'Payment Report',
      );
    } catch (e) {
      debugPrint('XLSX export error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(exportFailedMsg)));
      }
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  Future<void> _exportPdf() async {
    final exportFailedMsg = AppLocalizations.of(context)!.reportExportFailed;
    setState(() => _isExporting = true);
    try {
      final rows = _filtered;
      final doc = pw.Document();

      doc.addPage(pw.MultiPage(
        pageFormat: PdfPageFormat.a4.landscape,
        margin: const pw.EdgeInsets.all(24),
        build: (ctx) => [
          pw.Text('Payment Report',
              style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 4),
          pw.Text(
            '${DateFormat('dd MMM yyyy').format(_startDate)} — ${DateFormat('dd MMM yyyy').format(_endDate)}',
            style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
          ),
          pw.SizedBox(height: 16),
          pw.TableHelper.fromTextArray(
            headerStyle: pw.TextStyle(
                fontWeight: pw.FontWeight.bold, fontSize: 9, color: PdfColors.white),
            headerDecoration: const pw.BoxDecoration(color: PdfColors.blueGrey700),
            cellStyle: const pw.TextStyle(fontSize: 8),
            cellAlignment: pw.Alignment.centerLeft,
            cellPadding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
            headers: ['Date', 'Reference', 'Sale Ref', 'Purchase Ref', 'Paid By', 'Created By', 'Amount'],
            data: rows.map((p) => [
              p['date'] ?? '',
              p['payment_reference'] ?? '',
              p['sale_reference'] ?? '',
              p['purchase_reference'] ?? '',
              p['paid_by'] ?? '',
              p['created_by'] ?? '',
              p['amount']?.toString() ?? '',
            ]).toList(),
          ),
          pw.SizedBox(height: 12),
          pw.Text('Total records: ${rows.length}',
              style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600)),
        ],
      ));

      final bytes = await doc.save();
      final file = File('${Directory.systemTemp.path}/payment_report.pdf');
      await file.writeAsBytes(bytes);
      await Share.shareXFiles(
        [XFile(file.path, mimeType: 'application/pdf')],
        subject: 'Payment Report',
      );
    } catch (e) {
      debugPrint('PDF export error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(exportFailedMsg)));
      }
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  // ----------------------------------------------------------------
  // Build
  // ----------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final themeColor = getThemeColor(context);
    final filtered = _filtered;

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.paymentReport),
        actions: kAppBarTrailingWithProfile,
      ),
      body: Column(
        children: [
          // Filter + Search panel
          Container(
            color: Theme.of(context).brightness == Brightness.dark
                ? const Color(0xFF1F2937)
                : Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(
              children: [
                // Date range picker
                InkWell(
                  onTap: _selectDateRange,
                  borderRadius: BorderRadius.circular(8),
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
                            '${DateFormat('dd MMM yyyy').format(_startDate)}  —  ${DateFormat('dd MMM yyyy').format(_endDate)}',
                            style: const TextStyle(fontSize: 13, color: Color(0xFF374151)),
                          ),
                        ),
                        const Icon(Icons.arrow_drop_down, color: Color(0xFF6B7280)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                // Search + Export row
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        onChanged: (v) => setState(() => _searchQuery = v.toLowerCase()),
                        style: const TextStyle(fontSize: 13),
                        decoration: InputDecoration(
                          hintText: loc.reportSearchHint,
                          hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF9CA3AF)),
                          prefixIcon: const Icon(Icons.search, size: 18, color: Color(0xFF9CA3AF)),
                          suffixIcon: _searchQuery.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.close, size: 16, color: Color(0xFF9CA3AF)),
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() => _searchQuery = '');
                                  },
                                )
                              : null,
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(vertical: 10),
                          border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(color: Color(0xFFD1D5DB))),
                          enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: const BorderSide(color: Color(0xFFD1D5DB))),
                          focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(
                                  color: themeColor?.shade400 ?? Colors.blue)),
                          filled: true,
                          fillColor: Theme.of(context).brightness == Brightness.dark
                              ? const Color(0xFF374151)
                              : const Color(0xFFF9FAFB),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Export/Print button
                    GestureDetector(
                      onTap: _isExporting ? null : _showExportSheet,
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
                            ? const SizedBox(
                                width: 20, height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.output, size: 18, color: Colors.grey.shade700),
                                  const SizedBox(width: 6),
                                  Text(
                                    loc.reportExportPrint,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.grey.shade700,
                                    ),
                                  ),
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
          // Result count bar
          if (!_isLoading && _payments.isNotEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              color: Theme.of(context).brightness == Brightness.dark
                  ? const Color(0xFF111827)
                  : const Color(0xFFF9FAFB),
              child: Text(
                _searchQuery.isEmpty
                    ? loc.reportRecordsCount(_payments.length)
                    : loc.reportRecordsOf(filtered.length, _payments.length),
                style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
              ),
            ),
          Divider(height: 1, color: const Color(0xFFE5E7EB)),

          // List
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: _fetchPaymentData,
                    child: filtered.isEmpty
                        ? SingleChildScrollView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            child: SizedBox(
                              height: 300,
                              child: Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(Icons.receipt_long_outlined,
                                        size: 48, color: Color(0xFF9CA3AF)),
                                    const SizedBox(height: 12),
                                    Text(
                                      _searchQuery.isNotEmpty
                                          ? loc.reportNoResults(_searchQuery)
                                          : loc.reportNoPaymentsFound,
                                      style: const TextStyle(color: Color(0xFF9CA3AF)),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(12),
                            itemCount: filtered.length,
                            itemBuilder: (context, index) =>
                                _buildPaymentCard(filtered[index]),
                          ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentCard(dynamic payment) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1F2937) : Colors.white,
        border: Border.all(
            color: isDark ? const Color(0xFF374151) : const Color(0xFFE5E7EB)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
          title: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      payment['payment_reference'] ?? '—',
                      style: TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white : const Color(0xFF111827),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      payment['date'] ?? '',
                      style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
                    ),
                  ],
                ),
              ),
              Text(
                '\$${_formatCurrency(payment['amount'])}',
                style: TextStyle(
                  fontSize: 15, fontWeight: FontWeight.w700,
                  color: getThemeColor(context)?.shade600 ??
                      (isDark ? Colors.white : const Color(0xFF111827)),
                ),
              ),
            ],
          ),
          children: [
            Divider(height: 1,
                color: isDark ? const Color(0xFF374151) : const Color(0xFFF3F4F6)),
            const SizedBox(height: 10),
            _detailRow(AppLocalizations.of(context)!.saleReference, payment['sale_reference'], isDark),
            _detailRow(AppLocalizations.of(context)!.purchaseReference, payment['purchase_reference'], isDark),
            _detailRow(AppLocalizations.of(context)!.paidBy, payment['paid_by'], isDark),
            _detailRow(AppLocalizations.of(context)!.createdBy, payment['created_by'], isDark),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(String label, String? value, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w500, color: Color(0xFF6B7280))),
          Flexible(
            child: Text(
              value ?? 'N/A',
              style: TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w500,
                  color: isDark ? Colors.white70 : const Color(0xFF111827)),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _printReport() async {
    final rows = _filtered;
    final doc = pw.Document();

    doc.addPage(pw.MultiPage(
      pageFormat: PdfPageFormat.a4.landscape,
      margin: const pw.EdgeInsets.all(24),
      build: (ctx) => [
        pw.Text('Payment Report',
            style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 4),
        pw.Text(
          '${DateFormat('dd MMM yyyy').format(_startDate)} — ${DateFormat('dd MMM yyyy').format(_endDate)}',
          style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
        ),
        pw.SizedBox(height: 16),
        pw.TableHelper.fromTextArray(
          headerStyle: pw.TextStyle(
              fontWeight: pw.FontWeight.bold, fontSize: 9, color: PdfColors.white),
          headerDecoration: const pw.BoxDecoration(color: PdfColors.blueGrey700),
          cellStyle: const pw.TextStyle(fontSize: 8),
          cellAlignment: pw.Alignment.centerLeft,
          cellPadding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
          headers: ['Date', 'Reference', 'Sale Ref', 'Purchase Ref', 'Paid By', 'Created By', 'Amount'],
          data: rows.map((p) => [
            p['date'] ?? '',
            p['payment_reference'] ?? '',
            p['sale_reference'] ?? '',
            p['purchase_reference'] ?? '',
            p['paid_by'] ?? '',
            p['created_by'] ?? '',
            p['amount']?.toString() ?? '',
          ]).toList(),
        ),
        pw.SizedBox(height: 12),
        pw.Text('Total records: ${rows.length}',
            style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600)),
      ],
    ));

    await Printing.layoutPdf(onLayout: (_) => doc.save());
  }

  String _formatCurrency(dynamic value) {
    if (value == null) return '0.00';
    final n = double.tryParse(value.toString()) ?? 0.0;
    return n.toStringAsFixed(2).replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},');
  }
}
