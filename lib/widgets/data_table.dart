import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:countup/countup.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter/material.dart';
import 'package:tillmate/l10n/app_localizations.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:liquid_pull_to_refresh/liquid_pull_to_refresh.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import 'package:tillmate/api/client.dart';
import 'package:tillmate/constants/keys.dart';
import 'package:tillmate/models/message.dart';
import 'package:tillmate/models/nav_link.dart';
import 'package:tillmate/providers/common_data_provider.dart';
import 'package:tillmate/providers/debug_provider.dart';
import 'package:tillmate/screens/pos/add_category_screen.dart';
import 'package:tillmate/screens/transfer/add_transfer_screen.dart';
import 'package:tillmate/screens/adjustment/add_adjustment_screen.dart';
import 'package:tillmate/screens/coupon/add_coupon_screen.dart';
import 'package:tillmate/screens/return_purchase/add_return_purchase_screen.dart';
import 'package:tillmate/screens/income/add_income_screen.dart';
import 'package:tillmate/screens/expense/add_expense_screen.dart';
import 'package:tillmate/screens/transfer/add_money_transfer_screen.dart';
import 'package:tillmate/screens/tax/add_tax_screen.dart';
import 'package:tillmate/screens/hrm/add_supplier_screen.dart';
import 'package:tillmate/screens/sale/add_sale_screen.dart';
import 'package:tillmate/screens/debug_screen.dart';
import 'package:tillmate/utils/get_nav_link.dart';
import 'package:tillmate/utils/show_success_snack_bar.dart';
import 'package:tillmate/utils/control_loading.dart';
import 'package:tillmate/utils/formula_evaluator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_svg/flutter_svg.dart';
import 'package:url_launcher/url_launcher.dart';

import '../constants/colors.dart';
import '../constants/spacing.dart';
import '../utils/get_screensize.dart';
import '../utils/get_theme_color.dart';
import '../utils/is_dark.dart';
import '../widgets/app_loader.dart';
import '../widgets/app_table_scroller.dart';
import '../widgets/checkbox.dart';
import '../widgets/toast_overlay.dart';
import 'add_product_step_modal.dart';
import 'dynamic_form_screen.dart';
import '../widgets/drawer.dart';
import '../widgets/app_bar_actions.dart';
import '../screens/hrm/add_employee_screen.dart';
import '../screens/hrm/add_payroll_screen.dart';
import '../screens/hrm/add_customer_screen.dart';
import '../screens/pos/widgets/sale_items_modal.dart';
import '../widgets/sortable_table.dart';
import '../widgets/text_button.dart';
import 'file_picker.dart';

class DataTableScreen extends StatefulWidget {
  final String apiUrl;
  final String title;
  final bool isEmbedded;

  const DataTableScreen({
    super.key,
    required this.apiUrl,
    required this.title,
    this.isEmbedded = false,
  });

  @override
  State<DataTableScreen> createState() => _DataTableScreenState();
}

class _DataTableScreenState extends State<DataTableScreen> {
  Map<String, dynamic>? jsonData;
  List<bool>? enabledColumns;
  bool isLoading = true;
  bool isListView = true; // Default to ListView for better mobile experience
  
  // Pagination
  int _currentPage = 1;
  bool _isInfiniteLoading = false;
  bool _hasMoreData = true;
  int? _lastPage;
  final ScrollController _scrollController = ScrollController();
  int _perPage = 10; // Default; can be adjusted for product grid (DataTables length)
  bool _didInitialProductFetch = false;
  
  // Search
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  /// True when product list is refetching due to search (keeps list visible, shows thin loader).
  bool _isSearchLoading = false;

  // Sales filters (sale-data)
  DateTimeRange? _salesDateRange;
  bool _isSalesFilterApplying = false;
  String _salesWarehouseId = '0'; // 0 = all warehouses
  String _salesSaleStatus = ''; // '' = all
  String _salesPaymentStatus = ''; // '' = all
  String _salesPaymentMethod = ''; // '' = all
  String _salesSaleType = ''; // '' = all

  // Sale refunds filters (return-sales/return-sale-data)
  DateTimeRange? _returnSalesDateRange;
  bool _isReturnSalesFilterApplying = false;
  String _returnSalesWarehouseId = '0'; // 0 = all warehouses

  // Purchase filters (purchases/purchase-data)
  DateTimeRange? _purchaseDateRange;
  bool _isPurchaseFilterApplying = false;
  String _purchaseWarehouseId = '0'; // 0 = all warehouses
  String _purchaseStatus = '0'; // 0 = all
  String _purchasePaymentStatus = '0'; // 0 = all

  DateTimeRange get _effectivePurchaseDateRange => _purchaseDateRange ?? _defaultLastYearRange();

  // Income filters (incomes/income-data)
  DateTimeRange? _incomeDateRange;
  bool _isIncomeFilterApplying = false;
  String _incomeWarehouseId = '0'; // 0 = all warehouses

  DateTimeRange get _effectiveIncomeDateRange => _incomeDateRange ?? _defaultLastYearRange();

  // Expense filters (expenses/expense-data)
  DateTimeRange? _expenseDateRange;
  bool _isExpenseFilterApplying = false;
  String _expenseWarehouseId = '0'; // 0 = all warehouses

  DateTimeRange get _effectiveExpenseDateRange => _expenseDateRange ?? _defaultLastYearRange();

  Future<List<Map<String, dynamic>>> _fetchActiveTaxes() async {
    final prefs = await SharedPreferences.getInstance();
    final serverUrl = prefs.getString(AppKeys.saleproInstallURL) ?? '';
    final token = prefs.getString(AppKeys.loginKey) ?? '';
    final spToken = prefs.getString(AppKeys.saleproSetupToken) ?? '';

    String cleanUrl = serverUrl.endsWith('/') ? serverUrl.substring(0, serverUrl.length - 1) : serverUrl;
    final apiBase = cleanUrl.endsWith('/api') ? cleanUrl : '$cleanUrl/api';

    final uri = Uri.parse('$apiBase/taxes/tax-data').replace(queryParameters: {
      'token': spToken,
      'page': '1',
      'per_page': '200',
      'sort_by': 'name',
      'sort_order': 'asc',
    });

    final resp = await http.get(uri, headers: {
      'Authorization': 'Bearer $token',
      'Accept': 'application/json',
    });

    if (resp.statusCode != 200) return [];
    final body = jsonDecode(resp.body);
    final data = (body['data'] as List?) ?? [];
    return data.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<List<Map<String, dynamic>>> _fetchActiveSuppliers() async {
    final prefs = await SharedPreferences.getInstance();
    final serverUrl = prefs.getString(AppKeys.saleproInstallURL) ?? '';
    final token = prefs.getString(AppKeys.loginKey) ?? '';
    final spToken = prefs.getString(AppKeys.saleproSetupToken) ?? '';

    String cleanUrl = serverUrl.endsWith('/') ? serverUrl.substring(0, serverUrl.length - 1) : serverUrl;
    final apiBase = cleanUrl.endsWith('/api') ? cleanUrl : '$cleanUrl/api';

    final uri = Uri.parse('$apiBase/suppliers/supplier-data').replace(queryParameters: {
      'token': spToken,
      'page': '1',
      'per_page': '500',
      'sort_by': 'name',
      'sort_order': 'asc',
    });

    final resp = await http.get(uri, headers: {
      'Authorization': 'Bearer $token',
      'Accept': 'application/json',
    });

    if (resp.statusCode != 200) return [];
    final body = jsonDecode(resp.body);
    final data = (body['data'] as List?) ?? [];
    return data.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<List<Map<String, dynamic>>> _searchCustomers(String query) async {
    final q = query.trim();
    if (q.isEmpty) return [];

    final prefs = await SharedPreferences.getInstance();
    final serverUrl = prefs.getString(AppKeys.saleproInstallURL) ?? '';
    final token = prefs.getString(AppKeys.loginKey) ?? '';
    final spToken = prefs.getString(AppKeys.saleproSetupToken) ?? '';

    String cleanUrl = serverUrl.endsWith('/') ? serverUrl.substring(0, serverUrl.length - 1) : serverUrl;
    final apiBase = cleanUrl.endsWith('/api') ? cleanUrl : '$cleanUrl/api';

    final uri = Uri.parse('$apiBase/customers/search').replace(queryParameters: {
      'token': spToken,
      'search': q,
    });

    final resp = await http.get(uri, headers: {
      'Authorization': 'Bearer $token',
      'Accept': 'application/json',
    });

    if (resp.statusCode != 200) return [];
    final body = jsonDecode(resp.body);
    final data = (body['data'] as List?) ?? [];
    return data.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<void> _showSalesImportModal() async {
    final loc = AppLocalizations.of(context)!;
    final provider = context.read<CommonDataProvider>();
    final warehouses = provider.wareHouses;
    final billers = provider.billers;

    int? selectedCustomerId;
    String selectedCustomerLabel = '';
    String selectedWarehouseId = warehouses.isNotEmpty ? warehouses.first.id.toString() : '0';
    String selectedBillerId = billers.isNotEmpty ? billers.first.id.toString() : '0';
    String selectedSaleStatus = '1'; // Completed
    String selectedOrderTaxRate = '0'; // No tax

    final orderDiscountController = TextEditingController(text: '');
    final shippingCostController = TextEditingController(text: '');
    final saleNoteController = TextEditingController(text: '');
    final staffNoteController = TextEditingController(text: '');

    final csvController = TextEditingController(text: 'No file selected...');
    final docController = TextEditingController(text: 'No file selected...');
    File? csvFile;
    File? documentFile;

    final taxesFuture = _fetchActiveTaxes();

    await showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (dialogCtx) {
        bool isUploading = false;
        List<Map<String, dynamic>> customerResults = [];
        Timer? debounce;

        Widget buildInput({
          required String label,
          required Widget child,
        }) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              child,
            ],
          );
        }

        Widget buildDropdown({
          required String value,
          required List<DropdownMenuItem<String>> items,
          required ValueChanged<String?> onChanged,
        }) {
          return Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: useThemeMode(context, light: Colors.white, dark: AppColors.slateSwatch),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                isExpanded: true,
                value: value,
                items: items,
                onChanged: isUploading ? null : onChanged,
              ),
            ),
          );
        }

        Future<void> pickCustomer(StateSetter setDialogState) async {
          final searchController = TextEditingController();
          await showDialog(
            context: dialogCtx,
            barrierColor: Colors.black54,
            builder: (customerCtx) {
              return Dialog(
                backgroundColor: Colors.transparent,
                insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
                child: Container(
                  width: double.infinity,
                  constraints: BoxConstraints(
                    maxWidth: 520,
                    maxHeight: MediaQuery.of(customerCtx).size.height * 0.80,
                  ),
                  decoration: BoxDecoration(
                    color: useThemeMode(context, light: Colors.white, dark: AppColors.slateSwatch),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.20),
                        blurRadius: 24,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),
                  child: StatefulBuilder(
                    builder: (customerCtx, setCustomerState) {
                      return SafeArea(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Text(loc.listOpsSelectCustomerTitle, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                                  const Spacer(),
                                  IconButton(
                                    icon: const Icon(Icons.close, size: 20),
                                    onPressed: () => Navigator.pop(customerCtx),
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              TextField(
                                controller: searchController,
                                decoration: InputDecoration(
                                  prefixIcon: const Icon(Icons.search),
                                  hintText: loc.listOpsSearchCustomersHint,
                                  border: const OutlineInputBorder(),
                                  isDense: true,
                                ),
                                onChanged: (v) {
                                  debounce?.cancel();
                                  debounce = Timer(const Duration(milliseconds: 350), () async {
                                    final res = await _searchCustomers(v);
                                    if (!mounted) return;
                                    setCustomerState(() {
                                      customerResults = res;
                                    });
                                  });
                                },
                              ),
                              const SizedBox(height: 10),
                              Expanded(
                                child: customerResults.isEmpty
                                    ? Center(
                                        child: Text(
                                          loc.listOpsTypeToSearchCustomers,
                                          style: TextStyle(color: Colors.grey.shade600),
                                        ),
                                      )
                                    : ListView.separated(
                                        itemCount: customerResults.length,
                                        separatorBuilder: (_, __) => const Divider(height: 1),
                                        itemBuilder: (_, idx) {
                                          final c = customerResults[idx];
                                          final id = c['id'];
                                          final name = (c['name'] ?? '').toString();
                                          final phone = (c['phone_number'] ?? '').toString();
                                          final email = (c['email'] ?? '').toString();
                                          final subtitle = [phone, email].where((s) => s.isNotEmpty).join(' • ');
                                          return ListTile(
                                            title: Text(name.isEmpty ? 'Customer #$id' : name),
                                            subtitle: subtitle.isEmpty ? null : Text(subtitle),
                                            onTap: () {
                                              setDialogState(() {
                                                selectedCustomerId = int.tryParse(id.toString());
                                                selectedCustomerLabel = name.isEmpty ? 'Customer #$id' : name;
                                              });
                                              Navigator.pop(customerCtx);
                                            },
                                          );
                                        },
                                      ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              );
            },
          );
        }

        Future<void> submitImport(StateSetter setDialogState) async {
          if (selectedCustomerId == null) {
            showSnackBar(loc.listOpsPleaseSelectCustomer, context, type: "error");
            return;
          }
          if (csvFile == null) {
            showSnackBar(loc.listOpsPleaseSelectCsvFile, context, type: "error");
            return;
          }
          if (selectedWarehouseId == '0' || selectedBillerId == '0') {
            showSnackBar(loc.listOpsPleaseSelectWarehouseAndBiller, context, type: "error");
            return;
          }

          setDialogState(() => isUploading = true);

          final prefs = await SharedPreferences.getInstance();
          final serverUrl = prefs.getString(AppKeys.saleproInstallURL) ?? '';
          final token = prefs.getString(AppKeys.loginKey) ?? '';
          final spToken = prefs.getString(AppKeys.saleproSetupToken) ?? '';

          String cleanUrl = serverUrl.endsWith('/') ? serverUrl.substring(0, serverUrl.length - 1) : serverUrl;
          final apiBase = cleanUrl.endsWith('/api') ? cleanUrl : '$cleanUrl/api';

          try {
            final uri = Uri.parse('$apiBase/sales/import').replace(queryParameters: {'token': spToken});
            final req = http.MultipartRequest('POST', uri);
            req.headers['Authorization'] = 'Bearer $token';
            req.headers['Accept'] = 'application/json';

            // Required fields (mirror web)
            req.fields['customer_id'] = selectedCustomerId.toString();
            req.fields['warehouse_id'] = selectedWarehouseId;
            req.fields['biller_id'] = selectedBillerId;
            req.fields['sale_status'] = selectedSaleStatus;

            // Web modal hidden fields/defaults
            req.fields['total_qty'] = '0';
            req.fields['total_discount'] = '0';
            req.fields['total_tax'] = '0';
            req.fields['total_price'] = '0';
            req.fields['item'] = '0';
            req.fields['order_tax'] = '0';
            req.fields['grand_total'] = '0';
            req.fields['paid_amount'] = '0';
            req.fields['payment_status'] = '2';

            // Optional fields (mirror web inputs)
            req.fields['order_tax_rate'] = selectedOrderTaxRate;
            req.fields['order_discount'] = (orderDiscountController.text.trim().isEmpty ? '0' : orderDiscountController.text.trim());
            req.fields['shipping_cost'] = (shippingCostController.text.trim().isEmpty ? '0' : shippingCostController.text.trim());
            if (saleNoteController.text.trim().isNotEmpty) req.fields['sale_note'] = saleNoteController.text.trim();
            if (staffNoteController.text.trim().isNotEmpty) req.fields['staff_note'] = staffNoteController.text.trim();

            req.files.add(await http.MultipartFile.fromPath('file', csvFile!.path));
            if (documentFile != null) {
              req.files.add(await http.MultipartFile.fromPath('document', documentFile!.path));
            }

            final streamed = await req.send();
            final resp = await http.Response.fromStream(streamed);
            final body = jsonDecode(resp.body);
            if (resp.statusCode >= 200 && resp.statusCode < 300 && body['success'] == true) {
              if (mounted) showSnackBar(body['message']?.toString() ?? loc.listOpsImportSuccessDefault, context);
              if (Navigator.of(dialogCtx).canPop()) Navigator.pop(dialogCtx);
              fetchData(repeat: true, page: 1);
            } else {
              final msg = body['message']?.toString() ?? loc.listOpsImportFailedMessage;
              if (mounted) showSnackBar(msg, context, type: "error");
            }
          } catch (e) {
            if (mounted) showSnackBar(loc.listOpsImportFailed('$e'), context, type: "error");
          } finally {
            if (mounted) setDialogState(() => isUploading = false);
          }
        }

        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          child: Container(
            width: double.infinity,
            constraints: BoxConstraints(
              maxWidth: 640,
              maxHeight: MediaQuery.of(dialogCtx).size.height * 0.90,
            ),
            decoration: BoxDecoration(
              color: useThemeMode(context, light: Colors.white, dark: AppColors.slateSwatch),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.20),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: StatefulBuilder(
              builder: (dialogCtx, setDialogState) {
                return SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                loc.importSale,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: useThemeMode(context, light: Colors.black87, dark: Colors.white),
                                ),
                              ),
                              const Spacer(),
                              IconButton(
                                icon: const Icon(Icons.close, size: 20),
                                onPressed: isUploading ? null : () => Navigator.pop(dialogCtx),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                              ),
                            ],
                          ),
                          const Divider(height: 16),

                          // Customer picker
                          buildInput(
                            label: '${loc.customer} *',
                            child: InkWell(
                              borderRadius: BorderRadius.circular(10),
                              onTap: isUploading ? null : () => pickCustomer(setDialogState),
                              child: Container(
                                height: 44,
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                decoration: BoxDecoration(
                                  color: useThemeMode(context, light: Colors.white, dark: AppColors.slateSwatch),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: Colors.grey.shade300),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.person_outline, size: 18),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        selectedCustomerId == null ? loc.listOpsSelectCustomerPlaceholder : selectedCustomerLabel,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    const Icon(Icons.keyboard_arrow_down, size: 18),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Warehouse + Biller
                          buildInput(
                            label: '${loc.warehouse} *',
                            child: buildDropdown(
                              value: selectedWarehouseId,
                              items: [
                                ...warehouses.map((w) => DropdownMenuItem(value: w.id.toString(), child: Text(w.name))),
                              ],
                              onChanged: (v) => setDialogState(() => selectedWarehouseId = v ?? selectedWarehouseId),
                            ),
                          ),
                          const SizedBox(height: 12),
                          buildInput(
                            label: '${loc.biller} *',
                            child: buildDropdown(
                              value: selectedBillerId,
                              items: [
                                ...billers.map((b) => DropdownMenuItem(value: b.id.toString(), child: Text(b.name))),
                              ],
                              onChanged: (v) => setDialogState(() => selectedBillerId = v ?? selectedBillerId),
                            ),
                          ),
                          const SizedBox(height: 12),

                          // CSV file
                          buildInput(
                            label: loc.listOpsUploadCsvRequired,
                            child: AppFilePicker(
                              hintText: loc.listOpsUploadCsvButtonHint,
                              allowMultiple: false,
                              controller: csvController,
                              allowedExtensions: const ['csv'],
                              onChanged: (f) => setDialogState(() => csvFile = f as File),
                              fancy: true,
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Optional document
                          buildInput(
                            label: loc.listOpsAttachDocumentOptional,
                            child: AppFilePicker(
                              hintText: loc.listOpsAttachDocumentHint,
                              allowMultiple: false,
                              controller: docController,
                              allowedExtensions: const ['jpg', 'jpeg', 'png', 'gif', 'pdf', 'csv', 'docx', 'xlsx', 'txt'],
                              onChanged: (f) => setDialogState(() => documentFile = f as File),
                              fancy: true,
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Order Tax
                          buildInput(
                            label: loc.orderTax,
                            child: FutureBuilder<List<Map<String, dynamic>>>(
                              future: taxesFuture,
                              builder: (context, snap) {
                                final taxes = snap.data ?? [];
                                final items = <DropdownMenuItem<String>>[
                                  DropdownMenuItem(value: '0', child: Text(loc.listOpsNoTax)),
                                  ...taxes.map((t) => DropdownMenuItem(
                                        value: (t['rate'] ?? 0).toString(),
                                        child: Text((t['name'] ?? 'Tax').toString()),
                                      )),
                                ];
                                return buildDropdown(
                                  value: selectedOrderTaxRate,
                                  items: items,
                                  onChanged: (v) => setDialogState(() => selectedOrderTaxRate = v ?? '0'),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Discount + Shipping
                          buildInput(
                            label: loc.orderDiscount,
                            child: TextField(
                              controller: orderDiscountController,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              enabled: !isUploading,
                              decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true),
                            ),
                          ),
                          const SizedBox(height: 12),
                          buildInput(
                            label: loc.shippingCost,
                            child: TextField(
                              controller: shippingCostController,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              enabled: !isUploading,
                              decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true),
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Sale Status
                          buildInput(
                            label: '${loc.listOpsSaleStatus} *',
                            child: buildDropdown(
                              value: selectedSaleStatus,
                              items: [
                                DropdownMenuItem(value: '1', child: Text(loc.completed)),
                                DropdownMenuItem(value: '2', child: Text(loc.pending)),
                              ],
                              onChanged: (v) => setDialogState(() => selectedSaleStatus = v ?? '1'),
                            ),
                          ),
                          const SizedBox(height: 12),

                          buildInput(
                            label: loc.saleNote,
                            child: TextField(
                              controller: saleNoteController,
                              enabled: !isUploading,
                              maxLines: 3,
                              decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true),
                            ),
                          ),
                          const SizedBox(height: 12),
                          buildInput(
                            label: loc.staffNote,
                            child: TextField(
                              controller: staffNoteController,
                              enabled: !isUploading,
                              maxLines: 3,
                              decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true),
                            ),
                          ),
                          const SizedBox(height: 14),

                          // Sample download
                          TextButton.icon(
                            onPressed: isUploading
                                ? null
                                : () async {
                                    final prefs = await SharedPreferences.getInstance();
                                    final serverUrl = prefs.getString(AppKeys.saleproInstallURL) ?? '';
                                    String clean = serverUrl.endsWith('/') ? serverUrl.substring(0, serverUrl.length - 1) : serverUrl;
                                    if (clean.endsWith('/api')) clean = clean.substring(0, clean.length - 4);
                                    final sampleUrl = Uri.parse('$clean/sample_file/sample_sale_products.csv');
                                    // ignore: deprecated_member_use
                                    await launchUrl(sampleUrl, mode: LaunchMode.externalApplication);
                                  },
                            icon: const Icon(Icons.download_outlined),
                            label: Text(loc.listOpsDownloadSampleCsv),
                          ),

                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: isUploading ? null : () => Navigator.pop(dialogCtx),
                                  child: Text(loc.cancel),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: isUploading ? null : () => submitImport(setDialogState),
                                  child: isUploading
                                      ? const SizedBox(
                                          height: 18,
                                          width: 18,
                                          child: CircularProgressIndicator(strokeWidth: 2),
                                        )
                                      : Text(loc.listOpsUpload),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  Future<void> _showPurchaseImportModal() async {
    final loc = AppLocalizations.of(context)!;
    final provider = context.read<CommonDataProvider>();
    final warehouses = provider.wareHouses;
    final taxesFuture = _fetchActiveTaxes();
    final suppliersFuture = _fetchActiveSuppliers();

    String selectedWarehouseId = warehouses.isNotEmpty ? warehouses.first.id.toString() : '0';
    String selectedSupplierId = ''; // optional
    String selectedStatus = '1'; // Received
    String selectedOrderTaxRate = '0';

    final orderDiscountController = TextEditingController(text: '');
    final shippingCostController = TextEditingController(text: '');
    final noteController = TextEditingController(text: '');

    final csvController = TextEditingController(text: 'No file selected...');
    final docController = TextEditingController(text: 'No file selected...');
    File? csvFile;
    File? documentFile;

    await showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (dialogCtx) {
        bool isUploading = false;

        Widget buildInput({required String label, required Widget child}) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              child,
            ],
          );
        }

        Widget buildDropdown({
          required String value,
          required List<DropdownMenuItem<String>> items,
          required ValueChanged<String?> onChanged,
        }) {
          return Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: useThemeMode(context, light: Colors.white, dark: AppColors.slateSwatch),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                isExpanded: true,
                value: value,
                items: items,
                onChanged: isUploading ? null : onChanged,
              ),
            ),
          );
        }

        Future<void> submitImport(StateSetter setDialogState, List<Map<String, dynamic>> taxes) async {
          if (csvFile == null) {
            showSnackBar(loc.listOpsPleaseSelectCsvFile, context, type: "error");
            return;
          }
          if (selectedWarehouseId == '0') {
            showSnackBar(loc.listOpsPleaseSelectWarehouse, context, type: "error");
            return;
          }

          setDialogState(() => isUploading = true);

          final prefs = await SharedPreferences.getInstance();
          final serverUrl = prefs.getString(AppKeys.saleproInstallURL) ?? '';
          final token = prefs.getString(AppKeys.loginKey) ?? '';
          final spToken = prefs.getString(AppKeys.saleproSetupToken) ?? '';

          String cleanUrl = serverUrl.endsWith('/') ? serverUrl.substring(0, serverUrl.length - 1) : serverUrl;
          final apiBase = cleanUrl.endsWith('/api') ? cleanUrl : '$cleanUrl/api';

          try {
            final uri = Uri.parse('$apiBase/purchases/import').replace(queryParameters: {'token': spToken});
            final req = http.MultipartRequest('POST', uri);
            req.headers['Authorization'] = 'Bearer $token';
            req.headers['Accept'] = 'application/json';

            req.fields['warehouse_id'] = selectedWarehouseId;
            if (selectedSupplierId.isNotEmpty) req.fields['supplier_id'] = selectedSupplierId;
            req.fields['status'] = selectedStatus;
            req.fields['order_tax_rate'] = selectedOrderTaxRate;
            if (orderDiscountController.text.trim().isNotEmpty) req.fields['order_discount'] = orderDiscountController.text.trim();
            if (shippingCostController.text.trim().isNotEmpty) req.fields['shipping_cost'] = shippingCostController.text.trim();
            if (noteController.text.trim().isNotEmpty) req.fields['note'] = noteController.text.trim();

            req.fields['paid_amount'] = '0';
            req.fields['payment_status'] = '1';

            req.files.add(await http.MultipartFile.fromPath('file', csvFile!.path));
            if (documentFile != null) {
              req.files.add(await http.MultipartFile.fromPath('document', documentFile!.path));
            }

            final streamed = await req.send();
            final resp = await http.Response.fromStream(streamed);

            if (resp.statusCode == 200) {
              final body = jsonDecode(resp.body);
              if (body is Map && body['success'] == true) {
                if (mounted) showSnackBar(body['message']?.toString() ?? loc.listOpsImportSuccessDefault, context);
                if (mounted) Navigator.pop(dialogCtx);
                fetchData(repeat: true);
              } else {
                showSnackBar(body is Map ? (body['message']?.toString() ?? loc.listOpsImportFailedMessage) : loc.listOpsImportFailedMessage, context, type: "error");
              }
            } else {
              String msg = loc.listOpsExportFailedStatus('${resp.statusCode}');
              try {
                final body = jsonDecode(resp.body);
                if (body is Map && body['message'] != null) msg = body['message'].toString();
              } catch (_) {}
              showSnackBar(msg, context, type: "error");
            }
          } catch (e) {
            showSnackBar(loc.listOpsImportFailed('$e'), context, type: "error");
          } finally {
            setDialogState(() => isUploading = false);
          }
        }

        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          child: Container(
            width: double.infinity,
            constraints: BoxConstraints(
              maxWidth: 560,
              maxHeight: MediaQuery.of(dialogCtx).size.height * 0.88,
            ),
            decoration: BoxDecoration(
              color: useThemeMode(context, light: Colors.white, dark: AppColors.slateSwatch),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.20), blurRadius: 24, offset: const Offset(0, 12)),
              ],
            ),
            child: StatefulBuilder(
              builder: (dialogCtx, setDialogState) {
                return SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: FutureBuilder<List<Map<String, dynamic>>>(
                      future: taxesFuture,
                      builder: (ctx, taxSnap) {
                        final taxes = taxSnap.data ?? [];
                        return FutureBuilder<List<Map<String, dynamic>>>(
                          future: suppliersFuture,
                          builder: (ctx, supplierSnap) {
                            final suppliers = supplierSnap.data ?? [];
                            return Column(
                              children: [
                                Row(
                                  children: [
                                    Text(loc.importPurchase, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: useThemeMode(context, light: Colors.black87, dark: Colors.white))),
                                    const Spacer(),
                                    IconButton(
                                      icon: const Icon(Icons.close, size: 20),
                                      onPressed: isUploading ? null : () => Navigator.pop(dialogCtx),
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                const Divider(height: 1),
                                const SizedBox(height: 12),
                                Expanded(
                                  child: SingleChildScrollView(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        buildInput(
                                          label: '${loc.warehouse} *',
                                          child: buildDropdown(
                                            value: selectedWarehouseId,
                                            items: [
                                              ...warehouses.map((w) => DropdownMenuItem(value: w.id.toString(), child: Text(w.name))),
                                            ],
                                            onChanged: (v) => setDialogState(() => selectedWarehouseId = v ?? selectedWarehouseId),
                                          ),
                                        ),
                                        const SizedBox(height: 12),
                                        buildInput(
                                          label: loc.supplier,
                                          child: buildDropdown(
                                            value: selectedSupplierId,
                                            items: [
                                              DropdownMenuItem(value: '', child: Text(loc.listOpsNoSupplier)),
                                              ...suppliers.map((s) => DropdownMenuItem(
                                                    value: (s['id'] ?? '').toString(),
                                                    child: Text((s['name'] ?? '').toString().isEmpty ? 'Supplier #${s['id']}' : (s['name'] ?? '').toString()),
                                                  )),
                                            ],
                                            onChanged: (v) => setDialogState(() => selectedSupplierId = v ?? ''),
                                          ),
                                        ),
                                        const SizedBox(height: 12),
                                        buildInput(
                                          label: loc.purchaseStatus,
                                          child: buildDropdown(
                                            value: selectedStatus,
                                            items: [
                                              DropdownMenuItem(value: '1', child: Text(loc.received)),
                                              DropdownMenuItem(value: '3', child: Text(loc.pending)),
                                              DropdownMenuItem(value: '4', child: Text(loc.ordered)),
                                            ],
                                            onChanged: (v) => setDialogState(() => selectedStatus = v ?? '1'),
                                          ),
                                        ),
                                        const SizedBox(height: 12),

                                        buildInput(
                                          label: loc.attachDocument,
                                          child: AppFilePicker(
                                            hintText: loc.listOpsAttachDocumentHint,
                                            allowMultiple: false,
                                            controller: docController,
                                            allowedExtensions: const ['jpg', 'jpeg', 'png', 'gif', 'pdf', 'csv', 'docx', 'xlsx', 'txt'],
                                            onChanged: (f) => setDialogState(() => documentFile = f as File),
                                            fancy: true,
                                          ),
                                        ),
                                        const SizedBox(height: 12),
                                        buildInput(
                                          label: loc.listOpsUploadCsvRequired,
                                          child: AppFilePicker(
                                            hintText: loc.listOpsUploadCsvButtonHint,
                                            allowMultiple: false,
                                            controller: csvController,
                                            allowedExtensions: const ['csv'],
                                            onChanged: (f) => setDialogState(() => csvFile = f as File),
                                            fancy: true,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          loc.listOpsPurchaseImportCsvColumnsHelp,
                                          style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                                        ),
                                        const SizedBox(height: 12),

                                        buildInput(
                                          label: loc.orderTax,
                                          child: buildDropdown(
                                            value: selectedOrderTaxRate,
                                            items: [
                                              DropdownMenuItem(value: '0', child: Text(loc.listOpsNoTax)),
                                              ...taxes.map((t) => DropdownMenuItem(
                                                    value: (t['rate'] ?? '0').toString(),
                                                    child: Text((t['name'] ?? '').toString()),
                                                  )),
                                            ],
                                            onChanged: (v) => setDialogState(() => selectedOrderTaxRate = v ?? '0'),
                                          ),
                                        ),
                                        const SizedBox(height: 12),
                                        buildInput(
                                          label: loc.discount,
                                          child: TextField(
                                            controller: orderDiscountController,
                                            enabled: !isUploading,
                                            keyboardType: TextInputType.number,
                                            decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true),
                                          ),
                                        ),
                                        const SizedBox(height: 12),
                                        buildInput(
                                          label: loc.shippingCost,
                                          child: TextField(
                                            controller: shippingCostController,
                                            enabled: !isUploading,
                                            keyboardType: TextInputType.number,
                                            decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true),
                                          ),
                                        ),
                                        const SizedBox(height: 12),
                                        buildInput(
                                          label: loc.note,
                                          child: TextField(
                                            controller: noteController,
                                            enabled: !isUploading,
                                            maxLines: 3,
                                            decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true),
                                          ),
                                        ),
                                        const SizedBox(height: 14),

                                        TextButton.icon(
                                          onPressed: isUploading
                                              ? null
                                              : () async {
                                                  final prefs = await SharedPreferences.getInstance();
                                                  final serverUrl = prefs.getString(AppKeys.saleproInstallURL) ?? '';
                                                  String clean = serverUrl.endsWith('/') ? serverUrl.substring(0, serverUrl.length - 1) : serverUrl;
                                                  if (clean.endsWith('/api')) clean = clean.substring(0, clean.length - 4);
                                                  final sampleUrl = Uri.parse('$clean/sample_file/sample_purchase_products.csv');
                                                  // ignore: deprecated_member_use
                                                  await launchUrl(sampleUrl, mode: LaunchMode.externalApplication);
                                                },
                                          icon: const Icon(Icons.download_outlined),
                                          label: Text(loc.listOpsDownloadSampleCsv),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    Expanded(
                                      child: OutlinedButton(
                                        onPressed: isUploading ? null : () => Navigator.pop(dialogCtx),
                                        child: Text(loc.cancel),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: ElevatedButton(
                                        onPressed: (isUploading || taxSnap.connectionState == ConnectionState.waiting || supplierSnap.connectionState == ConnectionState.waiting)
                                            ? null
                                            : () => submitImport(setDialogState, taxes),
                                        child: isUploading
                                            ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2))
                                            : Text(loc.listOpsUpload),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            );
                          },
                        );
                      },
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  DateTimeRange _defaultLast30DaysRange() {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day).subtract(const Duration(days: 30));
    final end = DateTime(now.year, now.month, now.day);
    return DateTimeRange(start: start, end: end);
  }

  String _formatYmd(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  DateTimeRange get _effectiveSalesDateRange => _salesDateRange ?? _defaultLast30DaysRange();

  DateTimeRange get _effectiveReturnSalesDateRange =>
      _returnSalesDateRange ?? _defaultLastYearRange();

  DateTimeRange _defaultLastYearRange() {
    final now = DateTime.now();
    final end = DateTime(now.year, now.month, now.day);
    final start = DateTime(now.year - 1, now.month, now.day);
    return DateTimeRange(start: start, end: end);
  }

  int _productCrossAxisCountForWidth(double width) {
    // Same rule as product grid.
    return width > 900 ? 4 : (width > 600 ? 3 : 2);
  }

  int _productDesiredPerPageForWidth(double width) {
    final crossAxisCount = _productCrossAxisCountForWidth(width);
    return (crossAxisCount * 4).clamp(4, 200);
  }

  void _syncProductPerPageToScreen({required bool allowRefetch}) {
    if (!widget.apiUrl.toLowerCase().contains('product-data')) return;
    final width = MediaQuery.of(context).size.width;
    final desired = _productDesiredPerPageForWidth(width);
    if (desired == _perPage) return;

    if (!allowRefetch) {
      _perPage = desired;
      return;
    }

    setState(() {
      _perPage = desired;
    });
    fetchData(repeat: true, page: 1);
  }

  @override
  void initState() {
    super.initState();
    debugPrint('[MOBILE APP] DataTableScreen: initState called - apiUrl=${widget.apiUrl}, title=${widget.title}');
    // NOTE: keep non-late to avoid hot-reload crashes (initState won't rerun on hot reload)
    _salesDateRange ??= _defaultLast30DaysRange();
    if (!widget.apiUrl.toLowerCase().contains('product-data')) {
      fetchData();
    }

  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Ensure product endpoints request "items per row × 4" on the very first fetch.
    if (widget.apiUrl.toLowerCase().contains('product-data')) {
      if (!_didInitialProductFetch) {
        _syncProductPerPageToScreen(allowRefetch: false);
        _didInitialProductFetch = true;
        fetchData();
      } else {
        // On orientation/size changes.
        _syncProductPerPageToScreen(allowRefetch: true);
      }
    }
  }

  void _onScroll() {
    // Check if we're near the bottom of the scroll view
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      // Load next page if we have more data and aren't already loading
      if (_hasMoreData && !_isInfiniteLoading && !isLoading) {
        fetchData(page: _currentPage + 1, repeat: true);
      }
    }
  }

  Widget _buildPaginationBar() {
    final bool canGoPrev = _currentPage > 1 && !_isInfiniteLoading && !isLoading;
    final bool canGoNext = _hasMoreData && !_isInfiniteLoading && !isLoading;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.kDefaultPadding,
        vertical: AppSpacing.kDefaultPadding,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          ElevatedButton(
            onPressed: canGoPrev
                ? () => fetchData(page: _currentPage - 1, repeat: true)
                : null,
            child: const Text('Previous'),
          ),
          Row(
            children: [
              Text(
                  _lastPage != null
                      ? 'Page $_currentPage / $_lastPage'
                      : 'Page $_currentPage',
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(width: AppSpacing.kDefaultPadding),
              if (_isInfiniteLoading)
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
            ],
          ),
          ElevatedButton(
            onPressed: canGoNext
                ? () => fetchData(page: _currentPage + 1, repeat: true)
                : null,
            child: const Text('Next'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> fetchData({bool repeat = false, int page = 1}) async {
    debugPrint('[MOBILE APP] DataTableScreen: fetchData called - apiUrl=${widget.apiUrl}, title=${widget.title}, repeat=$repeat, page=$page');
    
    // Prevent loading the same page multiple times (only block if requesting the exact same page)
    if (page == _currentPage && _isInfiniteLoading) {
      debugPrint('[MOBILE APP] DataTableScreen: Skipping duplicate page load - currentPage: $_currentPage, requestedPage: $page');
      return;
    }
    
    final isProductSearch = widget.apiUrl.toLowerCase().contains('product-data') &&
        repeat &&
        page == 1 &&
        _searchController.text.trim().isNotEmpty;

    if (page == 1) {
      setState(() {
        if (isProductSearch) {
          _isSearchLoading = true;
        } else {
          isLoading = true;
        }
        _currentPage = 1;
        _hasMoreData = true;
      });
    } else {
      setState(() {
        _isInfiniteLoading = true;
      });
    }

    context.read<CommonDataProvider>().getData();

    final prefs = await SharedPreferences.getInstance();
    String serverUrl =
        prefs.getString(AppKeys.saleproInstallURL) ?? defaultApiURL;
    String spToken = prefs.getString(AppKeys.saleproSetupToken) ?? "";
    String token = prefs.getString(AppKeys.loginKey) ?? "";

    String baseUrlPart = widget.apiUrl.split('?')[0];
    if (baseUrlPart.startsWith('/api/')) {
      baseUrlPart = baseUrlPart.substring(4); // Remove "/api"
    } else if (baseUrlPart.startsWith('api/')) {
      baseUrlPart = baseUrlPart.substring(3); // Remove "api"
    }
    
    // Check if this is a DataTables endpoint (ends with -data like sale-data, purchase-data)
    final isDataTablesEndpoint = baseUrlPart.endsWith('-data') || 
                                  baseUrlPart.contains('/sale-data') || 
                                  baseUrlPart.contains('/purchase-data') ||
                                  baseUrlPart.contains('/product-data') ||
                                  baseUrlPart.contains('/customer-data') ||
                                  baseUrlPart.contains('/supplier-data');
    
    // DataTables endpoints use POST with parameters in body
    // Other endpoints use GET with parameters in query string
    final start = (page - 1) * _perPage;
    final length = _perPage;
    
    String url;
    Map<String, String>? postBody;
    
    if (isDataTablesEndpoint) {
      // DataTables endpoint - use POST with body
      url = "$serverUrl$baseUrlPart?token=$spToken${widget.apiUrl.split('?').length > 1 ? "&${widget.apiUrl.split('?')[1]}" : ""}";
      
      // Prepare POST body with DataTables parameters
      // Format dates as YYYY-MM-DD
      final bool isSaleData = baseUrlPart.contains('sale-data');
      final bool isPurchaseData = baseUrlPart.contains('purchase-data');
      final bool isReturnSaleData = baseUrlPart.contains('return-sale-data');
      final bool isReturnPurchaseData = baseUrlPart.contains('return-purchase-data');
      final bool isIncomeData = baseUrlPart.contains('income-data');
      final bool isExpenseData = baseUrlPart.contains('expense-data');

      // Match web defaults: purchases/returns default to last 1 year; others use last 30 days.
      final defaultRange = (isPurchaseData || isReturnSaleData || isReturnPurchaseData || isIncomeData || isExpenseData)
          ? _defaultLastYearRange()
          : _defaultLast30DaysRange();

      final DateTimeRange rangeToUse = isSaleData
          ? _effectiveSalesDateRange
          : (isReturnSaleData
              ? _effectiveReturnSalesDateRange
              : (isPurchaseData
                  ? _effectivePurchaseDateRange
                  : (isIncomeData ? _effectiveIncomeDateRange : (isExpenseData ? _effectiveExpenseDateRange : defaultRange))));
      final startDateStr = _formatYmd(rangeToUse.start);
      final endDateStr = _formatYmd(rangeToUse.end);
      
      // Set default order column based on endpoint
      String defaultOrderColumn = '1'; // Default for sales/purchases (date column)
      String defaultOrderDir = 'desc';
      
      if (baseUrlPart.contains('product-data')) {
        defaultOrderColumn = '2'; // Products default to column 2 (name)
        defaultOrderDir = 'asc';
      }
      
      postBody = {
        'draw': page.toString(),
        'start': start.toString(),
        'length': length.toString(),
        'order[0][column]': defaultOrderColumn,
        'order[0][dir]': defaultOrderDir,
        'starting_date': startDateStr,
        'ending_date': endDateStr,
        'warehouse_id': isSaleData
            ? _salesWarehouseId
            : (isReturnSaleData
                ? _returnSalesWarehouseId
                : (isPurchaseData
                    ? _purchaseWarehouseId
                    : (isIncomeData ? _incomeWarehouseId : (isExpenseData ? _expenseWarehouseId : '0')))),
        (baseUrlPart.contains('employee-data') || 
         baseUrlPart.contains('payroll-data') || 
         baseUrlPart.contains('category-data') || 
         baseUrlPart.contains('transfer-data') || 
         baseUrlPart.contains('adjustment-data') ||
         baseUrlPart.contains('coupon-data') ||
         baseUrlPart.contains('return-sale-data') ||
         baseUrlPart.contains('return-purchase-data') ||
         baseUrlPart.contains('money-transfer-data') ||
         baseUrlPart.contains('tax-data') ||
         baseUrlPart.contains('account-data') ||
         baseUrlPart.contains('wallet-transaction-data') ? 'search' : 'search[value]'): _searchController.text,
        // Note: all_permission will be added by the API controller if missing
      };
      
      // Add endpoint-specific defaults
      if (baseUrlPart.contains('sale-data')) {
        postBody!['sale_status'] = _salesSaleStatus;
        postBody!['payment_status'] = _salesPaymentStatus;
        postBody!['payment_method'] = _salesPaymentMethod;
        postBody!['sale_type'] = _salesSaleType;
      } else if (baseUrlPart.contains('purchase-data') && !baseUrlPart.contains('return-purchase-data')) {
        // Mirror web purchase filters
        postBody!['purchase_status'] = _purchaseStatus;
        postBody!['payment_status'] = _purchasePaymentStatus;
      } else if (baseUrlPart.contains('product-data')) {
        // warehouse_id already set above, but ensure it's there
        postBody!['warehouse_id'] = '0'; // All warehouses
        // all_permission will be added by the API controller if missing
      }
      
      debugPrint('[MOBILE APP] DataTableScreen: Using POST for DataTables endpoint');
      debugPrint('[MOBILE APP] DataTableScreen: POST URL = $url');
      debugPrint('[MOBILE APP] DataTableScreen: POST body = $postBody');
    } else {
      // Regular endpoint - use GET with query parameters
      url = "$serverUrl$baseUrlPart?token=$spToken${widget.apiUrl.split('?').length > 1 ? "&${widget.apiUrl.split('?')[1]}" : ""}";
      
      if (url.contains('?')) {
        url += "&start=$start&length=$length&draw=$page&search=${Uri.encodeComponent(_searchController.text)}";
      } else {
        url += "?start=$start&length=$length&draw=$page&search=${Uri.encodeComponent(_searchController.text)}";
      }
      
      debugPrint('[MOBILE APP] DataTableScreen: Using GET for regular endpoint');
    }

    debugPrint('[MOBILE APP] DataTableScreen: Request URL = $url');
    debugPrint('[MOBILE APP] DataTableScreen: Bearer token present = ${token.isNotEmpty ? "yes (${token.substring(0, 20)}...)" : "no"}');
    debugPrint('[MOBILE APP] DataTableScreen: Setup token present = ${spToken.isNotEmpty ? "yes (${spToken.substring(0, 15)}...)" : "no"}');

    String? logId;
    final startTime = DateTime.now();

    try {
      // CACHE DISABLED - Always fetch fresh data
      // if (!repeat &&
      //     prefs.getString(widget.apiUrl) != null &&
      //     prefs.getString(widget.apiUrl)!.isNotEmpty) {
      //   jsonData = jsonDecode(prefs.getString(widget.apiUrl)!);
      //   _initEnabledColumns();
      //   setState(() {
      //     isLoading = false;
      //   });
      // }

      http.Response response;
      
      if (isDataTablesEndpoint) {
        // Log POST request
        if (mounted) {
          logId = context.read<DebugProvider>().logRequest(
            method: 'POST',
            url: url,
            headers: {
              'Authorization': 'Bearer $token',
              'Accept': 'application/json',
              'Content-Type': 'application/x-www-form-urlencoded',
            },
            requestBody: postBody.toString(),
          );
        }

        debugPrint('[MOBILE APP] DataTableScreen: Making POST request to $url');
        
        // Convert postBody to form-urlencoded format
        final formData = postBody!.entries.map((e) => '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}').join('&');
        
        response = await http.post(
          Uri.parse(url),
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
            'Content-Type': 'application/x-www-form-urlencoded',
          },
          body: formData,
        );
      } else {
        // Log GET request
        if (mounted) {
          logId = context.read<DebugProvider>().logRequest(
            method: 'GET',
            url: url,
            headers: {
              'Authorization': 'Bearer $token',
              'Accept': 'application/json',
            },
          );
        }

        debugPrint('[MOBILE APP] DataTableScreen: Making GET request to $url');
        
        response = await http.get(
          Uri.parse(url),
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json'
          },
        );
      }

      debugPrint('[MOBILE APP] DataTableScreen: Response status = ${response.statusCode}');
      debugPrint('[MOBILE APP] DataTableScreen: Response body length = ${response.body.length}');
      debugPrint('[MOBILE APP] DataTableScreen: Response body preview = ${response.body.length > 200 ? response.body.substring(0, 200) + "..." : response.body}');

      final duration = DateTime.now().difference(startTime);

      // Log response
      if (mounted && logId != null) {
        context.read<DebugProvider>().logResponse(
              id: logId,
              statusCode: response.statusCode,
              responseBody: response.body,
              duration: duration,
            );
      }

      prefs.setString(AppKeys.noInternetKey, "false");
      await context.read<CommonDataProvider>().checkInternet();

      if (response.statusCode == 200) {
        // CACHE DISABLED - Don't save response to cache
        // prefs.setString(widget.apiUrl, response.body);
        
        try {
          final decoded = jsonDecode(response.body);

          // Helper to update pagination meta from API (DataTables format)
          void _applyPaginationMeta(Map<String, dynamic> data, int requestedPage) {
            // Try Laravel pagination format first
            final currentPage = data['current_page'];
            final lastPage = data['last_page'];
            final nextPageUrl = data['next_page_url'];

            if (currentPage is int && lastPage is int) {
              // Laravel pagination format
              _currentPage = currentPage;
              _lastPage = lastPage;
              _hasMoreData = currentPage < lastPage;
              debugPrint('[MOBILE APP] DataTableScreen: Using Laravel pagination - page $currentPage/$lastPage');
            } else {
              // DataTables format - use recordsTotal and recordsFiltered
              final recordsTotal = data['recordsTotal'] ?? data['records_total'];
              final recordsFiltered = data['recordsFiltered'] ?? data['records_filtered'];
              
              if (recordsTotal != null) {
                final totalRecords = recordsTotal is int ? recordsTotal : int.tryParse(recordsTotal.toString()) ?? 0;
                
                // Calculate last page: ceil(totalRecords / perPage)
                _lastPage = (totalRecords / _perPage).ceil();
                if (_lastPage == 0) _lastPage = 1; // At least page 1
                
                _currentPage = requestedPage;
                _hasMoreData = requestedPage < (_lastPage ?? requestedPage);
                
                debugPrint('[MOBILE APP] DataTableScreen: Using DataTables pagination - recordsTotal: $totalRecords, perPage: $_perPage, page $requestedPage/$_lastPage, hasMore: $_hasMoreData');
              } else {
                // Fallback: use row count
                _currentPage = requestedPage;
                final rowsInResponse = data['rows'] is List ? (data['rows'] as List).length : 
                                      (data['data'] is List ? (data['data'] as List).length : 0);
                if (rowsInResponse < _perPage) {
                  _hasMoreData = false;
                  _lastPage = requestedPage;
                } else {
                  // Can't determine last page without recordsTotal, assume there might be more
                  _hasMoreData = true;
                }
                debugPrint('[MOBILE APP] DataTableScreen: Using fallback pagination - page $requestedPage, rows: $rowsInResponse, hasMore: $_hasMoreData');
              }
            }
          }

          if (page == 1) {
            jsonData = decoded;
            _applyPaginationMeta(jsonData!, page);
            
            // AUTO-TRANSFORM: If 'rows' is missing but 'data' exists, convert it
            // (Same logic as before, but ensuring we handle it for page 1)
             if (jsonData != null && jsonData!['rows'] == null && jsonData!['data'] != null && jsonData!['data'] is List) {
               jsonData!['rows'] = jsonData!['data'];
             }
             
             _initEnabledColumns(); // Generate columns if needed
          } else {
             // For subsequent pages, preserve metadata from page 1 and only update rows/data
             // This ensures columns, title, add_url, etc. are preserved
             final preservedMetadata = <String, dynamic>{};

             if (jsonData != null) {
               // Preserve important metadata fields
               final metadataKeys = ['columns', 'title', 'add_url', 'import_url', 'view', 'totals', 'totals_style', 'row_height', 'debug_bar'];
               for (var key in metadataKeys) {
                 if (jsonData!.containsKey(key)) {
                   preservedMetadata[key] = jsonData![key];
                 }
               }
               // Also preserve enabledColumns state
               if (enabledColumns != null) {
                 preservedMetadata['_enabledColumns'] = enabledColumns;
               }
             }

             // Replace jsonData with new response
             jsonData = decoded;
             _applyPaginationMeta(jsonData!, page);

             // AUTO-TRANSFORM: If 'rows' is missing but 'data' exists, convert it
             if (jsonData != null && jsonData!['rows'] == null && jsonData!['data'] != null && jsonData!['data'] is List) {
               jsonData!['rows'] = jsonData!['data'];
             }

             // Restore preserved metadata (only if not present in new response)
             for (var entry in preservedMetadata.entries) {
               if (entry.key == '_enabledColumns') {
                 // Restore enabledColumns separately
                 if (enabledColumns == null && entry.value is List<bool>) {
                   enabledColumns = List<bool>.from(entry.value as List);
                 }
               } else if (!jsonData!.containsKey(entry.key) || jsonData![entry.key] == null) {
                 // Only restore if missing or null in new response
                 jsonData![entry.key] = entry.value;
               }
             }

             debugPrint('[MOBILE APP] DataTableScreen: Loaded page $page - ${jsonData!['rows'] is List ? (jsonData!['rows'] as List).length : 0} rows');
          }

          // Same helper logic for columns if they were missing in page 1 response (already handled in _initEnabledColumns if jsonData had rows)
           if (page == 1 && jsonData != null && jsonData!['rows'] != null && jsonData!['columns'] == null) {
             // ... existing column generation logic for page 1 ...
              List<dynamic> dataList = jsonData!['rows'];
              if (jsonData!['columns'] == null && dataList.isNotEmpty && dataList.first is Map) {
                Map<String, dynamic> firstRow = dataList.first;
                jsonData!['columns'] = firstRow.keys
                  .where((key) => !['sale', 'purchase', 'return', 'options'].contains(key))
                  .map((key) => {
                    'name': key,
                    'field': key,
                    'label': key.replaceAll('_', ' ').toUpperCase(),
                    'type': (key.contains('status') || key.contains('customer')) ? 'html' : 'text',
                  }).toList();
              }
              _initEnabledColumns();
           }

          setState(() {
            isLoading = false;
            _isSearchLoading = false;
            _isInfiniteLoading = false;
            _isSalesFilterApplying = false;
            _isReturnSalesFilterApplying = false;
            _isPurchaseFilterApplying = false;
            _isIncomeFilterApplying = false;
            _isExpenseFilterApplying = false;
          });
        } catch (e) {
          debugPrint('[MOBILE APP] DataTableScreen: JSON parse error = $e');
          setState(() {
            isLoading = false;
            _isSearchLoading = false;
            _isInfiniteLoading = false;
            _isSalesFilterApplying = false;
            _isReturnSalesFilterApplying = false;
            _isPurchaseFilterApplying = false;
            _isIncomeFilterApplying = false;
            _isExpenseFilterApplying = false;
          });
        }
      } else {
        debugPrint('[MOBILE APP] DataTableScreen: Error response status = ${response.statusCode}');
        debugPrint('[MOBILE APP] DataTableScreen: Error response body = ${response.body}');
        Message message = Message.fromJson(jsonDecode(response.body));
        showSnackBar(message.message, context, type: "error");
        setState(() {
          isLoading = false;
          _isSearchLoading = false;
          _isInfiniteLoading = false;
          _isSalesFilterApplying = false;
          _isReturnSalesFilterApplying = false;
          _isPurchaseFilterApplying = false;
          _isIncomeFilterApplying = false;
          _isExpenseFilterApplying = false;
        });
      }
    } on SocketException catch (e) {
      debugPrint('[MOBILE APP] DataTableScreen: SocketException = ${e.message}');
      // Log error
      if (mounted && logId != null) {
        context.read<DebugProvider>().logResponse(
              id: logId,
              error: 'Network error: ${e.message}',
              duration: DateTime.now().difference(startTime),
            );
      }
      prefs.setString(AppKeys.noInternetKey, "true");
      setState(() {
        isLoading = false;
        _isSearchLoading = false;
        _isInfiniteLoading = false;
        _isSalesFilterApplying = false;
        _isReturnSalesFilterApplying = false;
        _isPurchaseFilterApplying = false;
        _isIncomeFilterApplying = false;
        _isExpenseFilterApplying = false;
      });
    } catch (e, stackTrace) {
      debugPrint('[MOBILE APP] DataTableScreen: Unexpected error = $e');
      debugPrint('[MOBILE APP] DataTableScreen: Stack trace = $stackTrace');
      // Log error
      if (mounted && logId != null) {
        context.read<DebugProvider>().logResponse(
              id: logId,
              error: e.toString(),
              duration: DateTime.now().difference(startTime),
            );
      }
      await context.read<CommonDataProvider>().checkInternet();
      showSnackBar("Something went wrong...", context, type: "error");
      setState(() {
        isLoading = false;
        _isSearchLoading = false;
        _isInfiniteLoading = false;
        _isSalesFilterApplying = false;
        _isReturnSalesFilterApplying = false;
        _isPurchaseFilterApplying = false;
        _isIncomeFilterApplying = false;
        _isExpenseFilterApplying = false;
      });
    }
  }

  void _showSalesFilterSheet() {
    final loc = AppLocalizations.of(context)!;
    final provider = context.read<CommonDataProvider>();
    final warehouses = provider.wareHouses;

    DateTimeRange tempRange = _effectiveSalesDateRange;
    String tempWarehouseId = _salesWarehouseId;
    String tempSaleStatus = _salesSaleStatus;
    String tempPaymentStatus = _salesPaymentStatus;
    String tempPaymentMethod = _salesPaymentMethod;
    String tempSaleType = _salesSaleType;

    showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (dialogCtx) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          child: Container(
            width: double.infinity,
            constraints: BoxConstraints(
              maxWidth: 560,
              maxHeight: MediaQuery.of(dialogCtx).size.height * 0.85,
            ),
            decoration: BoxDecoration(
              color: useThemeMode(context, light: Colors.white, dark: AppColors.slateSwatch),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.20),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: StatefulBuilder(
              builder: (dialogCtx, setDialogState) {
                Widget buildDropdown({
                  required String label,
                  required String value,
                  required List<DropdownMenuItem<String>> items,
                  required ValueChanged<String?> onChanged,
                }) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      Container(
                        height: 44,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: useThemeMode(context, light: Colors.white, dark: AppColors.slateSwatch),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            isExpanded: true,
                            value: value,
                            items: items,
                            onChanged: onChanged,
                          ),
                        ),
                      ),
                    ],
                  );
                }

                return SafeArea(
                  child: Padding(
                    padding: EdgeInsets.only(
                      left: 16,
                      right: 16,
                      top: 12,
                      bottom: 12 + MediaQuery.of(dialogCtx).viewInsets.bottom,
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                loc.listOpsFilterSalesTitle,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: useThemeMode(context, light: Colors.black87, dark: Colors.white),
                                ),
                              ),
                              const Spacer(),
                              IconButton(
                                icon: const Icon(Icons.close, size: 20),
                                onPressed: () => Navigator.pop(dialogCtx),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                              ),
                            ],
                          ),
                          const Divider(height: 16),

                          // Date range
                          Text(loc.listOpsDateRange, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 8),
                          InkWell(
                            borderRadius: BorderRadius.circular(10),
                            onTap: () async {
                              final picked = await showDateRangePicker(
                                context: dialogCtx,
                                firstDate: DateTime(2000),
                                lastDate: DateTime.now(),
                                initialDateRange: tempRange,
                              );
                              if (picked == null) return;
                              setDialogState(() => tempRange = picked);
                            },
                            child: Container(
                              height: 44,
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              decoration: BoxDecoration(
                                color: useThemeMode(context, light: Colors.white, dark: AppColors.slateSwatch),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: Colors.grey.shade300),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.date_range, size: 18),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      '${_formatYmd(tempRange.start)}  →  ${_formatYmd(tempRange.end)}',
                                      style: const TextStyle(fontSize: 13),
                                    ),
                                  ),
                                  const Icon(Icons.keyboard_arrow_down, size: 18),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Warehouse
                          buildDropdown(
                            label: loc.listOpsLocationWarehouse,
                            value: tempWarehouseId,
                            items: [
                              DropdownMenuItem(value: '0', child: Text(loc.listOpsAllWarehouses)),
                              ...warehouses.map(
                                (w) => DropdownMenuItem(value: w.id.toString(), child: Text(w.name)),
                              ),
                            ],
                            onChanged: (v) => setDialogState(() => tempWarehouseId = v ?? '0'),
                          ),
                          const SizedBox(height: 12),

                          // Sale Status
                          buildDropdown(
                            label: loc.listOpsSaleStatus,
                            value: tempSaleStatus,
                            items: [
                              DropdownMenuItem(value: '', child: Text(loc.listOpsAll)),
                              DropdownMenuItem(value: '1', child: Text(loc.completed)),
                              DropdownMenuItem(value: '2', child: Text(loc.pending)),
                              DropdownMenuItem(value: '4', child: Text(loc.listOpsReturned)),
                              DropdownMenuItem(value: '5', child: Text(loc.listOpsProcessing)),
                              DropdownMenuItem(value: '6', child: Text(loc.listOpsCooked)),
                            ],
                            onChanged: (v) => setDialogState(() => tempSaleStatus = v ?? ''),
                          ),
                          const SizedBox(height: 12),

                          // Payment Status
                          buildDropdown(
                            label: loc.listOpsPaymentStatus,
                            value: tempPaymentStatus,
                            items: [
                              DropdownMenuItem(value: '', child: Text(loc.listOpsAll)),
                              DropdownMenuItem(value: '1', child: Text(loc.pending)),
                              DropdownMenuItem(value: '2', child: Text(loc.listOpsDue)),
                              DropdownMenuItem(value: '3', child: Text(loc.listOpsPartial)),
                              DropdownMenuItem(value: '4', child: Text(loc.listOpsPaid)),
                            ],
                            onChanged: (v) => setDialogState(() => tempPaymentStatus = v ?? ''),
                          ),
                          const SizedBox(height: 12),

                          // Payment Method
                          buildDropdown(
                            label: loc.listOpsPaymentMethod,
                            value: tempPaymentMethod,
                            items: [
                              DropdownMenuItem(value: '', child: Text(loc.listOpsAll)),
                              DropdownMenuItem(value: 'Cash', child: Text(loc.cash)),
                              DropdownMenuItem(value: 'Gift Card', child: Text(loc.giftCard)),
                              DropdownMenuItem(value: 'Credit Card', child: Text(loc.hrmPayMethodCreditCard)),
                              DropdownMenuItem(value: 'Cheque', child: Text(loc.hrmPayMethodCheque)),
                              DropdownMenuItem(value: 'Deposit', child: Text(loc.deposit)),
                              DropdownMenuItem(value: 'Points', child: Text(loc.points)),
                              DropdownMenuItem(value: 'Pesapal', child: Text(loc.listOpsPesapal)),
                            ],
                            onChanged: (v) => setDialogState(() => tempPaymentMethod = v ?? ''),
                          ),
                          const SizedBox(height: 12),

                          // Sale Type
                          buildDropdown(
                            label: loc.listOpsSaleType,
                            value: tempSaleType,
                            items: [
                              DropdownMenuItem(value: '', child: Text(loc.listOpsAll)),
                              DropdownMenuItem(value: 'pos', child: Text(loc.listOpsPos)),
                              DropdownMenuItem(value: 'online', child: Text(loc.listOpsECommerce)),
                            ],
                            onChanged: (v) => setDialogState(() => tempSaleType = v ?? ''),
                          ),

                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () {
                                    setState(() {
                                      _isSalesFilterApplying = true;
                                      _salesDateRange = _defaultLast30DaysRange();
                                      _salesWarehouseId = '0';
                                      _salesSaleStatus = '';
                                      _salesPaymentStatus = '';
                                      _salesPaymentMethod = '';
                                      _salesSaleType = '';
                                    });
                                    Navigator.pop(dialogCtx);
                                    fetchData(repeat: true, page: 1);
                                  },
                                  child: Text(loc.clear),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () {
                                    setState(() {
                                      _isSalesFilterApplying = true;
                                      _salesDateRange = tempRange;
                                      _salesWarehouseId = tempWarehouseId;
                                      _salesSaleStatus = tempSaleStatus;
                                      _salesPaymentStatus = tempPaymentStatus;
                                      _salesPaymentMethod = tempPaymentMethod;
                                      _salesSaleType = tempSaleType;
                                    });
                                    Navigator.pop(dialogCtx);
                                    fetchData(repeat: true, page: 1);
                                  },
                                  child: Text(loc.listOpsApply),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  void _showReturnSalesFilterSheet() {
    final loc = AppLocalizations.of(context)!;
    final provider = context.read<CommonDataProvider>();
    final warehouses = provider.wareHouses;

    DateTimeRange tempRange = _effectiveReturnSalesDateRange;
    String tempWarehouseId = _returnSalesWarehouseId;

    showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (dialogCtx) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          child: Container(
            width: double.infinity,
            constraints: BoxConstraints(
              maxWidth: 560,
              maxHeight: MediaQuery.of(dialogCtx).size.height * 0.75,
            ),
            decoration: BoxDecoration(
              color: useThemeMode(context, light: Colors.white, dark: AppColors.slateSwatch),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.20),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: StatefulBuilder(
              builder: (dialogCtx, setDialogState) {
                Widget buildDropdown({
                  required String label,
                  required String value,
                  required List<DropdownMenuItem<String>> items,
                  required ValueChanged<String?> onChanged,
                }) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      Container(
                        height: 44,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: useThemeMode(context, light: Colors.white, dark: AppColors.slateSwatch),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            isExpanded: true,
                            value: value,
                            items: items,
                            onChanged: onChanged,
                          ),
                        ),
                      ),
                    ],
                  );
                }

                return SafeArea(
                  child: Padding(
                    padding: EdgeInsets.only(
                      left: 16,
                      right: 16,
                      top: 12,
                      bottom: 12 + MediaQuery.of(dialogCtx).viewInsets.bottom,
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                loc.listOpsFilterRefundsTitle,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: useThemeMode(context, light: Colors.black87, dark: Colors.white),
                                ),
                              ),
                              const Spacer(),
                              IconButton(
                                icon: const Icon(Icons.close, size: 20),
                                onPressed: () => Navigator.pop(dialogCtx),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                              ),
                            ],
                          ),
                          const Divider(height: 16),

                          // Date range
                          Text(loc.listOpsDateRange, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 8),
                          InkWell(
                            borderRadius: BorderRadius.circular(10),
                            onTap: () async {
                              final picked = await showDateRangePicker(
                                context: dialogCtx,
                                firstDate: DateTime(2000),
                                lastDate: DateTime.now(),
                                initialDateRange: tempRange,
                              );
                              if (picked == null) return;
                              setDialogState(() => tempRange = picked);
                            },
                            child: Container(
                              height: 44,
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              decoration: BoxDecoration(
                                color: useThemeMode(context, light: Colors.white, dark: AppColors.slateSwatch),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: Colors.grey.shade300),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.date_range, size: 18),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      '${_formatYmd(tempRange.start)}  →  ${_formatYmd(tempRange.end)}',
                                      style: const TextStyle(fontSize: 13),
                                    ),
                                  ),
                                  const Icon(Icons.keyboard_arrow_down, size: 18),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Warehouse
                          buildDropdown(
                            label: loc.listOpsLocationWarehouse,
                            value: tempWarehouseId,
                            items: [
                              DropdownMenuItem(value: '0', child: Text(loc.listOpsAllWarehouses)),
                              ...warehouses.map(
                                (w) => DropdownMenuItem(value: w.id.toString(), child: Text(w.name)),
                              ),
                            ],
                            onChanged: (v) => setDialogState(() => tempWarehouseId = v ?? '0'),
                          ),

                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () {
                                    setState(() {
                                      _isReturnSalesFilterApplying = true;
                                      _returnSalesDateRange = _defaultLast30DaysRange();
                                      _returnSalesWarehouseId = '0';
                                    });
                                    Navigator.pop(dialogCtx);
                                    fetchData(repeat: true, page: 1);
                                  },
                                  child: Text(loc.clear),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () {
                                    setState(() {
                                      _isReturnSalesFilterApplying = true;
                                      _returnSalesDateRange = tempRange;
                                      _returnSalesWarehouseId = tempWarehouseId;
                                    });
                                    Navigator.pop(dialogCtx);
                                    fetchData(repeat: true, page: 1);
                                  },
                                  child: Text(loc.listOpsApply),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  void _showPurchaseFilterSheet() {
    final loc = AppLocalizations.of(context)!;
    final provider = context.read<CommonDataProvider>();
    final warehouses = provider.wareHouses;

    DateTimeRange tempRange = _effectivePurchaseDateRange;
    String tempWarehouseId = _purchaseWarehouseId;
    String tempPurchaseStatus = _purchaseStatus;
    String tempPaymentStatus = _purchasePaymentStatus;

    showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (dialogCtx) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          child: Container(
            width: double.infinity,
            constraints: BoxConstraints(
              maxWidth: 560,
              maxHeight: MediaQuery.of(dialogCtx).size.height * 0.85,
            ),
            decoration: BoxDecoration(
              color: useThemeMode(context, light: Colors.white, dark: AppColors.slateSwatch),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.20),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: StatefulBuilder(
              builder: (dialogCtx, setDialogState) {
                Widget buildDropdown({
                  required String label,
                  required String value,
                  required List<DropdownMenuItem<String>> items,
                  required ValueChanged<String?> onChanged,
                }) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      Container(
                        height: 44,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: useThemeMode(context, light: Colors.white, dark: AppColors.slateSwatch),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            isExpanded: true,
                            value: value,
                            items: items,
                            onChanged: onChanged,
                          ),
                        ),
                      ),
                    ],
                  );
                }

                return SafeArea(
                  child: Padding(
                    padding: EdgeInsets.only(
                      left: 16,
                      right: 16,
                      top: 12,
                      bottom: 12 + MediaQuery.of(dialogCtx).viewInsets.bottom,
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                loc.listOpsFilterPurchasesTitle,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: useThemeMode(context, light: Colors.black87, dark: Colors.white),
                                ),
                              ),
                              const Spacer(),
                              IconButton(
                                icon: const Icon(Icons.close, size: 20),
                                onPressed: () => Navigator.pop(dialogCtx),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                              ),
                            ],
                          ),
                          const Divider(height: 16),

                          // Date range
                          Text(loc.listOpsDateRange, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 8),
                          InkWell(
                            borderRadius: BorderRadius.circular(10),
                            onTap: () async {
                              final picked = await showDateRangePicker(
                                context: dialogCtx,
                                firstDate: DateTime(2000),
                                lastDate: DateTime.now(),
                                initialDateRange: tempRange,
                              );
                              if (picked == null) return;
                              setDialogState(() => tempRange = picked);
                            },
                            child: Container(
                              height: 44,
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              decoration: BoxDecoration(
                                color: useThemeMode(context, light: Colors.white, dark: AppColors.slateSwatch),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: Colors.grey.shade300),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.date_range, size: 18),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      '${_formatYmd(tempRange.start)}  →  ${_formatYmd(tempRange.end)}',
                                      style: const TextStyle(fontSize: 13),
                                    ),
                                  ),
                                  const Icon(Icons.keyboard_arrow_down, size: 18),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),

                          buildDropdown(
                            label: loc.listOpsLocationWarehouse,
                            value: tempWarehouseId,
                            items: [
                              DropdownMenuItem(value: '0', child: Text(loc.listOpsAllWarehouses)),
                              ...warehouses.map((w) => DropdownMenuItem(value: w.id.toString(), child: Text(w.name))),
                            ],
                            onChanged: (v) => setDialogState(() => tempWarehouseId = v ?? '0'),
                          ),
                          const SizedBox(height: 12),

                          buildDropdown(
                            label: loc.purchaseStatus,
                            value: tempPurchaseStatus,
                            items: [
                              DropdownMenuItem(value: '0', child: Text(loc.listOpsAll)),
                              DropdownMenuItem(value: '1', child: Text(loc.received)),
                              DropdownMenuItem(value: '2', child: Text(loc.listOpsPartial)),
                              DropdownMenuItem(value: '3', child: Text(loc.pending)),
                              DropdownMenuItem(value: '4', child: Text(loc.ordered)),
                            ],
                            onChanged: (v) => setDialogState(() => tempPurchaseStatus = v ?? '0'),
                          ),
                          const SizedBox(height: 12),

                          buildDropdown(
                            label: loc.listOpsPaymentStatus,
                            value: tempPaymentStatus,
                            items: [
                              DropdownMenuItem(value: '0', child: Text(loc.listOpsAll)),
                              DropdownMenuItem(value: '1', child: Text(loc.listOpsDue)),
                              DropdownMenuItem(value: '2', child: Text(loc.listOpsPaid)),
                            ],
                            onChanged: (v) => setDialogState(() => tempPaymentStatus = v ?? '0'),
                          ),

                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () {
                                    setState(() {
                                      _purchaseDateRange = _defaultLastYearRange();
                                      _purchaseWarehouseId = '0';
                                      _purchaseStatus = '0';
                                      _purchasePaymentStatus = '0';
                                      _isPurchaseFilterApplying = true;
                                    });
                                    Navigator.pop(dialogCtx);
                                    fetchData(repeat: true);
                                  },
                                  child: Text(loc.listOpsReset),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () {
                                    setState(() {
                                      _purchaseDateRange = tempRange;
                                      _purchaseWarehouseId = tempWarehouseId;
                                      _purchaseStatus = tempPurchaseStatus;
                                      _purchasePaymentStatus = tempPaymentStatus;
                                      _isPurchaseFilterApplying = true;
                                    });
                                    Navigator.pop(dialogCtx);
                                    fetchData(repeat: true);
                                  },
                                  child: Text(loc.listOpsApply),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  void _showIncomeFilterSheet() {
    final loc = AppLocalizations.of(context)!;
    final provider = context.read<CommonDataProvider>();
    final warehouses = provider.wareHouses;

    DateTimeRange tempRange = _effectiveIncomeDateRange;
    String tempWarehouseId = _incomeWarehouseId;

    showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (dialogCtx) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          child: Container(
            width: double.infinity,
            constraints: BoxConstraints(
              maxWidth: 560,
              maxHeight: MediaQuery.of(dialogCtx).size.height * 0.85,
            ),
            decoration: BoxDecoration(
              color: useThemeMode(context, light: Colors.white, dark: AppColors.slateSwatch),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.20),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: StatefulBuilder(
              builder: (dialogCtx, setDialogState) {
                Widget buildDropdown({
                  required String label,
                  required String value,
                  required List<DropdownMenuItem<String>> items,
                  required ValueChanged<String?> onChanged,
                }) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      Container(
                        height: 44,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: useThemeMode(context, light: Colors.white, dark: AppColors.slateSwatch),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            isExpanded: true,
                            value: value,
                            items: items,
                            onChanged: onChanged,
                          ),
                        ),
                      ),
                    ],
                  );
                }

                return SafeArea(
                  child: Padding(
                    padding: EdgeInsets.only(
                      left: 16,
                      right: 16,
                      top: 12,
                      bottom: 12 + MediaQuery.of(dialogCtx).viewInsets.bottom,
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                loc.listOpsFilterIncomesTitle,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: useThemeMode(context, light: Colors.black87, dark: Colors.white),
                                ),
                              ),
                              const Spacer(),
                              IconButton(
                                icon: const Icon(Icons.close, size: 20),
                                onPressed: () => Navigator.pop(dialogCtx),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                              ),
                            ],
                          ),
                          const Divider(height: 16),

                          Text(loc.listOpsDateRange, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 8),
                          InkWell(
                            borderRadius: BorderRadius.circular(10),
                            onTap: () async {
                              final picked = await showDateRangePicker(
                                context: dialogCtx,
                                firstDate: DateTime(2000),
                                lastDate: DateTime.now(),
                                initialDateRange: tempRange,
                              );
                              if (picked == null) return;
                              setDialogState(() => tempRange = picked);
                            },
                            child: Container(
                              height: 44,
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              decoration: BoxDecoration(
                                color: useThemeMode(context, light: Colors.white, dark: AppColors.slateSwatch),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: Colors.grey.shade300),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.date_range, size: 18),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      '${_formatYmd(tempRange.start)}  →  ${_formatYmd(tempRange.end)}',
                                      style: const TextStyle(fontSize: 13),
                                    ),
                                  ),
                                  const Icon(Icons.keyboard_arrow_down, size: 18),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),

                          buildDropdown(
                            label: loc.listOpsLocationWarehouse,
                            value: tempWarehouseId,
                            items: [
                              DropdownMenuItem(value: '0', child: Text(loc.listOpsAllWarehouses)),
                              ...warehouses.map((w) => DropdownMenuItem(value: w.id.toString(), child: Text(w.name))),
                            ],
                            onChanged: (v) => setDialogState(() => tempWarehouseId = v ?? '0'),
                          ),

                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () {
                                    setState(() {
                                      _incomeDateRange = _defaultLastYearRange();
                                      _incomeWarehouseId = '0';
                                      _isIncomeFilterApplying = true;
                                    });
                                    Navigator.pop(dialogCtx);
                                    fetchData(repeat: true);
                                  },
                                  child: Text(loc.listOpsReset),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () {
                                    setState(() {
                                      _incomeDateRange = tempRange;
                                      _incomeWarehouseId = tempWarehouseId;
                                      _isIncomeFilterApplying = true;
                                    });
                                    Navigator.pop(dialogCtx);
                                    fetchData(repeat: true);
                                  },
                                  child: Text(loc.listOpsApply),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  void _showExpenseFilterSheet() {
    final loc = AppLocalizations.of(context)!;
    final provider = context.read<CommonDataProvider>();
    final warehouses = provider.wareHouses;

    DateTimeRange tempRange = _effectiveExpenseDateRange;
    String tempWarehouseId = _expenseWarehouseId;

    showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (dialogCtx) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          child: Container(
            width: double.infinity,
            constraints: BoxConstraints(
              maxWidth: 560,
              maxHeight: MediaQuery.of(dialogCtx).size.height * 0.85,
            ),
            decoration: BoxDecoration(
              color: useThemeMode(context, light: Colors.white, dark: AppColors.slateSwatch),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.20),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: StatefulBuilder(
              builder: (dialogCtx, setDialogState) {
                Widget buildDropdown({
                  required String label,
                  required String value,
                  required List<DropdownMenuItem<String>> items,
                  required ValueChanged<String?> onChanged,
                }) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      Container(
                        height: 44,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: useThemeMode(context, light: Colors.white, dark: AppColors.slateSwatch),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            isExpanded: true,
                            value: value,
                            items: items,
                            onChanged: onChanged,
                          ),
                        ),
                      ),
                    ],
                  );
                }

                return SafeArea(
                  child: Padding(
                    padding: EdgeInsets.only(
                      left: 16,
                      right: 16,
                      top: 12,
                      bottom: 12 + MediaQuery.of(dialogCtx).viewInsets.bottom,
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                loc.listOpsFilterExpensesTitle,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: useThemeMode(context, light: Colors.black87, dark: Colors.white),
                                ),
                              ),
                              const Spacer(),
                              IconButton(
                                icon: const Icon(Icons.close, size: 20),
                                onPressed: () => Navigator.pop(dialogCtx),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                              ),
                            ],
                          ),
                          const Divider(height: 16),

                          Text(loc.listOpsDateRange, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 8),
                          InkWell(
                            borderRadius: BorderRadius.circular(10),
                            onTap: () async {
                              final picked = await showDateRangePicker(
                                context: dialogCtx,
                                firstDate: DateTime(2000),
                                lastDate: DateTime.now(),
                                initialDateRange: tempRange,
                              );
                              if (picked == null) return;
                              setDialogState(() => tempRange = picked);
                            },
                            child: Container(
                              height: 44,
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              decoration: BoxDecoration(
                                color: useThemeMode(context, light: Colors.white, dark: AppColors.slateSwatch),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: Colors.grey.shade300),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.date_range, size: 18),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      '${_formatYmd(tempRange.start)}  →  ${_formatYmd(tempRange.end)}',
                                      style: const TextStyle(fontSize: 13),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 12),
                          buildDropdown(
                            label: loc.listOpsLocationWarehouse,
                            value: tempWarehouseId,
                            items: [
                              DropdownMenuItem(value: '0', child: Text(loc.listOpsAllWarehouses)),
                              ...warehouses.map((w) => DropdownMenuItem(value: w.id.toString(), child: Text(w.name))),
                            ],
                            onChanged: (v) => setDialogState(() => tempWarehouseId = v ?? '0'),
                          ),

                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () {
                                    setState(() {
                                      _expenseDateRange = _defaultLastYearRange();
                                      _expenseWarehouseId = '0';
                                      _isExpenseFilterApplying = true;
                                    });
                                    Navigator.pop(dialogCtx);
                                    fetchData(repeat: true);
                                  },
                                  child: Text(loc.listOpsReset),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () {
                                    setState(() {
                                      _expenseDateRange = tempRange;
                                      _expenseWarehouseId = tempWarehouseId;
                                      _isExpenseFilterApplying = true;
                                    });
                                    Navigator.pop(dialogCtx);
                                    fetchData(repeat: true);
                                  },
                                  child: Text(loc.listOpsApply),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  void _initEnabledColumns() {
    if (jsonData != null && jsonData!['columns'] != null) {
      enabledColumns = List.generate(jsonData!['columns'].length, (_) => true);
    }
  }

  /// Calculate totals using formula evaluator
  Map<String, double> _calculateTotals() {
    if (jsonData == null ||
        jsonData!['totals'] == null ||
        jsonData!['rows'] == null) {
      return {};
    }

    final totals = <String, double>{};
    final totalsList = jsonData!['totals'] as List;
    final rows = List<Map<String, dynamic>>.from((jsonData!['rows'] as List)
        .map((row) => Map<String, dynamic>.from(row)));

    for (final totalConfig in totalsList) {
      final name = totalConfig['name'];
      final formula = totalConfig['formula'];

      if (name != null && formula != null) {
        if (formula == 'COUNT(*)') {
          totals[name] = rows.length.toDouble();
        } else if (FormulaEvaluator.hasAggregateFunction(formula)) {
          totals[name] =
              FormulaEvaluator.evaluateAggregateFormula(formula, rows);
        } else {
          totals[name] = 0.0;
        }
      }
    }

    return totals;
  }

  // Helper method to get column label (supports both old and new format)
  String _getColumnLabel(dynamic col) {
    if (col is Map<String, dynamic>) {
      return col['label'] ?? '';
    }
    return col.toString();
  }

  void _showModal(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext ctx) {
        return Material(
          color: Colors.transparent,
          child: Stack(
            children: [
              GestureDetector(
                onTap: () => Navigator.of(ctx).pop(),
                child: Container(
                  color:
                      const Color.fromARGB(255, 0, 0, 0).withOpacity(0.4),
                  width: double.infinity,
                  height: double.infinity,
                ),
              ),
              Align(
                alignment: Alignment.center,
                child: Container(
                  margin: const EdgeInsets.all(AppSpacing.kDefaultPadding),
                  padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.kDefaultPadding,
                      horizontal: AppSpacing.kDefaultPadding * 1.5),
                  decoration: BoxDecoration(
                    color: useThemeMode(context,
                        light: AppColors.white, dark: AppColors.slateSwatch),
                    borderRadius:
                        BorderRadius.circular(AppSpacing.kDefaultPadding),
                  ),
                  child: StatefulBuilder(builder: (context, setModalState) {
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Enable or Disable Table Columns',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            AppTextButton(
                              child: const Icon(Icons.close),
                              onTap: () => Navigator.of(ctx).pop(),
                            ),
                          ],
                        ),
                        const SizedBox(
                            height: AppSpacing.kDefaultPadding * 0.5),
                        ...jsonData!['columns'].map<Widget>((col) {
                          int index = jsonData!['columns'].indexOf(col);
                          return AppCheckBox(
                            hintText: _getColumnLabel(col),
                            value: enabledColumns?[index] ?? true,
                            onChanged: (bool? value) {
                              setModalState(
                                  () => enabledColumns?[index] = value ?? true);
                              setState(
                                  () => enabledColumns?[index] = value ?? true);
                            },
                          );
                        }),
                        const SizedBox(
                            height: AppSpacing.kDefaultPadding * 0.5),
                      ],
                    );
                  }),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Search bar + Add Product button in one row (scrolls with list). Used for product list only.
  Widget _buildProductSearchAndAddRow() {
    final loc = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.kDefaultPadding, 12, AppSpacing.kDefaultPadding, 12),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 44,
              decoration: BoxDecoration(
                color: useThemeMode(context, light: Colors.white, dark: AppColors.slateSwatch),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 12),
                  Icon(Icons.search, color: Colors.grey.shade500, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: loc.catalogSearchByNameOrId,
                        hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 14),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                      style: const TextStyle(fontSize: 14, color: Colors.black87),
                      onChanged: (value) {
                        setState(() {});
                        if (_debounce?.isActive ?? false) _debounce!.cancel();
                        _debounce = Timer(const Duration(milliseconds: 1000), () {
                          fetchData(repeat: true);
                        });
                      },
                    ),
                  ),
                  if (_searchController.text.isNotEmpty)
                    IconButton(
                      icon: Icon(Icons.close, color: Colors.grey.shade400, size: 18),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {});
                        fetchData(repeat: true);
                      },
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  const SizedBox(width: 8),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: () {
              showDialog(
                context: context,
                barrierDismissible: true,
                barrierColor: Colors.black54,
                builder: (ctx) => AddProductStepModal(
                  onSuccess: () => fetchData(repeat: true),
                ),
              ).then((_) => fetchData(repeat: true));
            },
            child: Container(
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: const Color(0xFF2D71F8),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white.withOpacity(0.3), width: 1),
                boxShadow: [
                  BoxShadow(color: const Color(0xFF1F75F6), spreadRadius: 1),
                  BoxShadow(color: const Color(0xFF105AC9), spreadRadius: 2),
                  BoxShadow(color: const Color.fromRGBO(16, 24, 40, 0.05), offset: const Offset(0, 5), blurRadius: 2),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.add, color: Colors.white, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    loc.addProduct,
                    style: const TextStyle(
                      fontFamily: 'Public Sans',
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Export sales data and share via system share sheet.
  Future<void> _exportSales(String format) async {
    final loc = AppLocalizations.of(context)!;
    final prefs = await SharedPreferences.getInstance();
    final serverUrl = prefs.getString(AppKeys.saleproInstallURL) ?? '';
    final token = prefs.getString(AppKeys.loginKey) ?? '';
    final spToken = prefs.getString(AppKeys.saleproSetupToken) ?? '';

    String cleanUrl = serverUrl.endsWith('/') ? serverUrl.substring(0, serverUrl.length - 1) : serverUrl;
    final apiBase = cleanUrl.endsWith('/api') ? cleanUrl : '$cleanUrl/api';

    // Keep exports consistent with currently applied sales filters.
    final Map<String, String> exportFilterParams = {
      'starting_date': _formatYmd(_effectiveSalesDateRange.start),
      'ending_date': _formatYmd(_effectiveSalesDateRange.end),
      'warehouse_id': _salesWarehouseId,
      if (_salesSaleStatus.isNotEmpty) 'sale_status': _salesSaleStatus,
      if (_salesPaymentStatus.isNotEmpty) 'payment_status': _salesPaymentStatus,
      if (_salesPaymentMethod.isNotEmpty) 'payment_method': _salesPaymentMethod,
      if (_salesSaleType.isNotEmpty) 'sale_type': _salesSaleType,
    };

    if (format == 'pdf') {
      // Fetch JSON rows from backend, generate PDF on device using `pdf` + `printing` packages
      final uri = Uri.parse('$apiBase/sales/export').replace(queryParameters: {
        'format': 'pdf',
        'token': spToken,
        'search': _searchController.text.trim(),
        ...exportFilterParams,
      });

      try {
        final response = await http.get(uri, headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        });

        if (response.statusCode != 200) {
          if (mounted) showSnackBar(loc.listOpsExportFailedStatus('${response.statusCode}'), context, type: "error");
          return;
        }

        final data = jsonDecode(response.body);
        final headers = List<String>.from(data['headers'] ?? []);
        final rowsRaw = data['rows'] as List? ?? [];
        final title = (data['title'] ?? loc.listOpsSalesExport).toString();
        final period = data['period'] ?? '';

        // Build PDF using `pdf` package
        final pdfDoc = pw.Document();
        pdfDoc.addPage(
          pw.MultiPage(
            pageTheme: const pw.PageTheme(
              pageFormat: PdfPageFormat.a4,
              margin: pw.EdgeInsets.all(24),
            ),
            build: (ctx) => [
              pw.Text(title, style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
              if (period.isNotEmpty) pw.Text(period, style: const pw.TextStyle(fontSize: 12)),
              pw.SizedBox(height: 12),
              pw.Table.fromTextArray(
                headers: headers,
                data: rowsRaw.map((r) => (r as List).map((e) => e.toString()).toList()).toList(),
                cellAlignment: pw.Alignment.centerLeft,
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
                cellStyle: const pw.TextStyle(fontSize: 9),
                border: pw.TableBorder.all(color: PdfColors.grey400),
                headerDecoration: const pw.BoxDecoration(color: PdfColors.grey200),
              ),
            ],
          ),
        );

        final bytes = await pdfDoc.save();
        await Printing.sharePdf(bytes: bytes, filename: 'sales_export_${DateTime.now().millisecondsSinceEpoch}.pdf');
      } catch (e) {
        if (mounted) showSnackBar(loc.listOpsPdfExportFailed('$e'), context, type: "error");
      }
      return;
    }

    // CSV / XLSX — download raw bytes and share via share_plus
    final ext = format == 'xlsx' ? 'csv' : 'csv'; // backend returns CSV for both
    final uri = Uri.parse('$apiBase/sales/export').replace(queryParameters: {
      'format': format,
      'token': spToken,
      'search': _searchController.text.trim(),
      ...exportFilterParams,
    });

    try {
      final response = await http.get(uri, headers: {
        'Authorization': 'Bearer $token',
        'Accept': '*/*',
      });

      if (response.statusCode != 200) {
        if (mounted) showSnackBar(loc.listOpsExportFailedStatus('${response.statusCode}'), context, type: "error");
        return;
      }

      // Write to temp file and share
      final tmpDir = Directory.systemTemp;
      final file = File('${tmpDir.path}/sales_export_${DateTime.now().millisecondsSinceEpoch}.$ext');
      await file.writeAsBytes(response.bodyBytes);

      await Share.shareXFiles([XFile(file.path)], subject: loc.listOpsSalesExport);
    } catch (e) {
      if (mounted) showSnackBar(loc.listOpsExportFailed('$e'), context, type: "error");
    }
  }

  /// Shows the export format picker bottom sheet.
  void _showExportOptions() {
    final loc = AppLocalizations.of(context)!;
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                  child: Row(
                    children: [
                      Text(
                        loc.listOpsExportSalesSheetTitle,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: useThemeMode(context, light: Colors.black87, dark: Colors.white),
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(Icons.close, size: 20),
                        onPressed: () => Navigator.pop(ctx),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.picture_as_pdf, color: Colors.red),
                  title: Text(loc.listOpsExportRowAsPdf),
                  onTap: () {
                    Navigator.pop(ctx);
                    _exportSales('pdf');
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.table_chart, color: Color(0xFF1D6F42)),
                  title: Text(loc.listOpsExportRowAsCsv),
                  onTap: () {
                    Navigator.pop(ctx);
                    _exportSales('csv');
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.grid_on, color: Color(0xFF1D6F42)),
                  title: Text(loc.listOpsExportRowAsExcelXlsx),
                  onTap: () {
                    Navigator.pop(ctx);
                    _exportSales('xlsx');
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Search bar + Add Sale button + Export button in one row (scrolls with list).
  Widget _buildSalesSearchAndActionsRow() {
    final loc = AppLocalizations.of(context)!;
    final defaultRange = _defaultLast30DaysRange();
    final bool compact = MediaQuery.of(context).size.width < 420;
    final bool hasActiveSalesFilters =
        _salesWarehouseId != '0' ||
        _salesSaleStatus.isNotEmpty ||
        _salesPaymentStatus.isNotEmpty ||
        _salesPaymentMethod.isNotEmpty ||
        _salesSaleType.isNotEmpty ||
        (_effectiveSalesDateRange.start != defaultRange.start || _effectiveSalesDateRange.end != defaultRange.end);

    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.kDefaultPadding, 12, AppSpacing.kDefaultPadding, 12),
      child: Row(
        children: [
          // Search field
          Expanded(
            child: Container(
              height: 44,
              decoration: BoxDecoration(
                color: useThemeMode(context, light: Colors.white, dark: AppColors.slateSwatch),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 12),
                  Icon(Icons.search, color: Colors.grey.shade500, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: loc.listOpsSearchSales,
                        hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 14),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                      style: TextStyle(
                        fontSize: 14,
                        color: useThemeMode(context, light: Colors.black87, dark: Colors.white),
                      ),
                      onChanged: (value) {
                        setState(() {});
                        if (_debounce?.isActive ?? false) _debounce!.cancel();
                        _debounce = Timer(const Duration(milliseconds: 800), () {
                          fetchData(repeat: true);
                        });
                      },
                    ),
                  ),
                  if (_searchController.text.isNotEmpty)
                    IconButton(
                      icon: Icon(Icons.close, color: Colors.grey.shade400, size: 18),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {});
                        fetchData(repeat: true);
                      },
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  const SizedBox(width: 8),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Filter button (sales)
          InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () {
              FocusManager.instance.primaryFocus?.unfocus();
              _showSalesFilterSheet();
            },
            child: Container(
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: useThemeMode(context, light: Colors.white, dark: AppColors.slateSwatch),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Icon(Icons.tune, size: 18, color: Colors.grey.shade600),
                      if (hasActiveSalesFilters)
                        Positioned(
                          right: -2,
                          top: -2,
                          child: Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: Color(0xFF2D71F8),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                  if (!compact) ...[
                    const SizedBox(width: 6),
                    Text(
                      loc.listOpsFilter,
                      style: TextStyle(fontSize: 14, color: Colors.grey.shade700, fontFamily: 'Public Sans'),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Export dropdown button
          InkWell(
            borderRadius: BorderRadius.circular(10),
            onTapDown: (details) async {
              // Ensure a single-tap reliably opens the menu even when a TextField is focused.
              FocusManager.instance.primaryFocus?.unfocus();

              final overlay = Overlay.of(context).context.findRenderObject() as RenderBox;
              final pos = RelativeRect.fromRect(
                Rect.fromPoints(details.globalPosition, details.globalPosition),
                Offset.zero & overlay.size,
              );

              final selected = await showMenu<String>(
                context: context,
                position: pos,
                items: [
                  PopupMenuItem(
                    value: 'pdf',
                    child: Row(children: [
                      const Icon(Icons.picture_as_pdf, color: Colors.red, size: 18),
                      const SizedBox(width: 8),
                      Text(loc.listOpsExportPdf),
                    ]),
                  ),
                  PopupMenuItem(
                    value: 'csv',
                    child: Row(children: [
                      const Icon(Icons.table_chart, color: Color(0xFF1D6F42), size: 18),
                      const SizedBox(width: 8),
                      Text(loc.listOpsExportCsv),
                    ]),
                  ),
                  PopupMenuItem(
                    value: 'xlsx',
                    child: Row(children: [
                      const Icon(Icons.grid_on, color: Color(0xFF1D6F42), size: 18),
                      const SizedBox(width: 8),
                      Text(loc.listOpsExportExcelXlsx),
                    ]),
                  ),
                ],
              );

              if (!mounted || selected == null) return;
              await _exportSales(selected);
            },
            child: Container(
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: useThemeMode(context, light: Colors.white, dark: AppColors.slateSwatch),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.download_outlined, size: 18, color: Colors.grey.shade600),
                  if (!compact) ...[
                    const SizedBox(width: 6),
                    Text(
                      loc.listOpsExport,
                      style: TextStyle(fontSize: 14, color: Colors.grey.shade700, fontFamily: 'Public Sans'),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Import button (sales) - mirrors web Import Sale modal
          InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () {
              FocusManager.instance.primaryFocus?.unfocus();
              _showSalesImportModal();
            },
            child: Container(
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: useThemeMode(context, light: Colors.white, dark: AppColors.slateSwatch),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.file_upload_outlined, size: 18, color: Colors.grey.shade600),
                  if (!compact) ...[
                    const SizedBox(width: 6),
                    Text(
                      loc.listOpsImport,
                      style: TextStyle(fontSize: 14, color: Colors.grey.shade700, fontFamily: 'Public Sans'),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Add Sale button
          GestureDetector(
            onTap: () {
              showDialog(
                context: context,
                barrierColor: Colors.black54,
                builder: (ctx) => Dialog(
                  backgroundColor: Colors.transparent,
                  insetPadding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Container(
                    width: double.infinity,
                    constraints: BoxConstraints(
                      maxWidth: 600,
                      maxHeight: MediaQuery.of(context).size.height * 0.9,
                    ),
                    height: MediaQuery.of(context).size.height * 0.9,
                    decoration: BoxDecoration(
                      color: useThemeMode(context, light: AppColors.white, dark: AppColors.slateSwatch),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.max,
                      children: [
                        Expanded(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.all(AppSpacing.kDefaultPadding),
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 600),
                              child: AddSaleScreen(),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ).then((result) {
                if (result == true) fetchData(repeat: true);
              });
            },
            child: Container(
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: const Color(0xFF2D71F8),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white.withOpacity(0.3), width: 1),
                boxShadow: [
                  const BoxShadow(color: Color(0xFF1F75F6), spreadRadius: 1),
                  const BoxShadow(color: Color(0xFF105AC9), spreadRadius: 2),
                  BoxShadow(color: const Color.fromRGBO(16, 24, 40, 0.05), offset: const Offset(0, 5), blurRadius: 2),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.add, color: Colors.white, size: 18),
                  const SizedBox(width: 6),
                  Text(
                    loc.addSale,
                    style: const TextStyle(
                      fontFamily: 'Public Sans',
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _localizedListTitle(AppLocalizations loc) {
    final api = widget.apiUrl.toLowerCase();
    if (api.contains('money-transfer-data') || api.contains('money-transfers')) {
      return loc.moneyTransfer;
    }
    if (api.contains('tax-data') || api.contains('taxdata')) {
      return loc.tax;
    }
    if (api.contains('account-data') || api.contains('accountdata')) {
      return loc.accountList;
    }
    if (api.contains('customer-data')) return loc.customerList;
    if (api.contains('supplier-data')) return loc.supplierList;
    if (api.contains('product-data')) return loc.productList;
    if (api.contains('category-data')) return loc.categories;
    if (api.contains('return-sale-data') || api.contains('return-sales/return-sale-data')) {
      return loc.saleReturnList;
    }
    if (api.contains('sale-data') && !api.contains('return-sale')) return loc.saleList;
    if (api.contains('transfer-data') && !api.contains('money-transfer')) return loc.transferList;
    if (api.contains('adjustment-data')) return loc.adjustmentList;
    if (api.contains('coupon-data')) return loc.couponList;
    if (api.contains('return-purchase-data') || api.contains('return-purchases/return-purchase-data')) {
      return loc.purchaseReturnList;
    }
    if ((api.contains('purchases/purchase-data') || api.contains('/purchase-data')) &&
        !api.contains('return-purchase')) {
      return loc.purchaseList;
    }
    if (api.contains('income-data')) return loc.incomeList;
    if (api.contains('expense-data')) return loc.expenseList;
    return jsonData?['title']?.toString() ?? widget.title ?? '';
  }

  Widget _buildEmptyStateMessage() {
    final loc = AppLocalizations.of(context)!;
    final isProduct = widget.apiUrl.toLowerCase().contains('product-data');
    final hasSearch = _searchController.text.trim().isNotEmpty;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Center(
        child: Text(
          isProduct && hasSearch ? loc.catalogNoProductsFound : loc.catalogNoDataFound,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: useThemeMode(
              context,
              light: getThemeColor(context)?.shade700 ?? const Color(0xFF374151),
              dark: getThemeColor(context)?.shade300 ?? const Color(0xFFD1D5DB),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildListView(ScrollController controller, {Widget? leadingWidget}) {
    final rows = (jsonData!['rows'] as List?) ?? [];
    final columns = (jsonData!['columns'] as List?) ?? [];
    final hasLeading = leadingWidget != null;
    final isEmpty = rows.isEmpty;
    // Ensure we always show an empty state row (even when no leading widget),
    // so users can still use search/filters/top actions.
    final itemCount = isEmpty
        ? (hasLeading ? 3 : 2) // [leading?] + empty + pagination
        : (hasLeading ? (1 + rows.length + 1) : (rows.length + 1));

    return FutureBuilder<String>(
      future: _getServerUrl(),
      builder: (context, snapshot) {
        final serverUrl = snapshot.data ?? '';
        
        return ListView.builder(
          controller: controller,
          physics: const AlwaysScrollableScrollPhysics(),
          itemCount: itemCount,
          itemBuilder: (context, index) {
            if (hasLeading && index == 0) {
              return leadingWidget!;
            }
            if (isEmpty) {
              // index 0 (no leading) OR index 1 (with leading)
              final emptyIndex = hasLeading ? 1 : 0;
              if (index == emptyIndex) return _buildEmptyStateMessage();
              return _buildPaginationBar();
            }
            final dataIndex = hasLeading ? index - 1 : index;
            if (dataIndex == rows.length) {
              return _buildPaginationBar();
            }
            final row = rows[dataIndex];
            final id = row['id'] ?? index;
            final loc = AppLocalizations.of(context)!;

            // Check if this is a customers or suppliers screen
            final isCustomerScreen = widget.apiUrl.toLowerCase().contains('customer');
            final isSupplierScreen = widget.apiUrl.toLowerCase().contains('supplier');
            final isEmployeeScreen = widget.apiUrl.toLowerCase().contains('employee');
            final isPayrollScreen = widget.apiUrl.toLowerCase().contains('payroll');
            final isCategoryScreen = widget.apiUrl.toLowerCase().contains('categor');
            final isTransferScreen = widget.apiUrl.toLowerCase().contains('transfer');
            final isAdjustmentScreen = widget.apiUrl.toLowerCase().contains('adjustment');
            final isCouponScreen = widget.apiUrl.toLowerCase().contains('coupon');
            final isReturnSaleScreen = widget.apiUrl.toLowerCase().contains('return-sale');
            final isReturnPurchaseScreen = widget.apiUrl.toLowerCase().contains('return-purchase');
            final apiLower = widget.apiUrl.toLowerCase();
            final isIncomeScreen = apiLower.contains('incomes/income-data') || apiLower.endsWith('/income-data') || apiLower.contains('income-data');
            final isExpenseScreen = widget.apiUrl.toLowerCase().contains('expense');
            final isMoneyTransferScreen = widget.apiUrl.toLowerCase().contains('money-transfer');
            final isTaxScreen = widget.apiUrl.toLowerCase().contains('tax');
            final isAccountScreen = widget.apiUrl.toLowerCase().contains('account');
            final isWalletTransactionScreen = widget.apiUrl.toLowerCase().contains('wallet');
            
            // Find reference column or use ID
            String title = "Item #$id";
            String subtitle = "";
            
            if (isCustomerScreen) {
              // For customers, prioritize customer_details (contains name) or name field
              if (row['customer_details'] != null) {
                // customer_details contains HTML with name, company, email, etc.
                // Extract just the first line (name) - handle both <br> and <br />
                final customerDetails = row['customer_details'].toString();
                // Split by <br> or <br /> (case insensitive)
                final lines = customerDetails.split(RegExp(r'<br\s*/?>', caseSensitive: false));
                if (lines.isNotEmpty && lines[0].trim().isNotEmpty) {
                  title = stripTags(lines[0].trim());
                } else {
                  title = stripTags(customerDetails);
                }
              } else if (row['name'] != null) {
                title = stripTags(row['name'].toString());
              }
              
              // For customers, use customer_group as subtitle
              if (row['customer_group'] != null) {
                subtitle = stripTags(row['customer_group'].toString());
              }
            } else if (isSupplierScreen) {
              // For suppliers, use name field
              if (row['name'] != null) {
                title = stripTags(row['name'].toString());
              }
              
              // For suppliers, use company_name as subtitle
              if (row['company_name'] != null && row['company_name'].toString().isNotEmpty) {
                subtitle = stripTags(row['company_name'].toString());
              }
            } else if (isEmployeeScreen) {
              // For employees, use name field
              if (row['name'] != null) {
                title = stripTags(row['name'].toString());
              }
              
              // For employees, use department_name as subtitle
              if (row['department_name'] != null && row['department_name'].toString().isNotEmpty) {
                subtitle = stripTags(row['department_name'].toString());
              } else if (row['staff_id'] != null && row['staff_id'].toString().isNotEmpty) {
                // Fallback to staff_id if no department
                subtitle = loc.hrmStaffIdLine(stripTags(row['staff_id'].toString()));
              }
            } else if (isPayrollScreen) {
              // For payroll, use reference_no as title
              if (row['reference_no'] != null) {
                title = stripTags(row['reference_no'].toString());
              }
              
              // For payroll, use employee_name as subtitle
              if (row['employee_name'] != null && row['employee_name'].toString().isNotEmpty) {
                subtitle = stripTags(row['employee_name'].toString());
              }
              
              // Add amount to subtitle if available
              if (row['amount'] != null) {
                final amount = row['amount'].toString();
                if (subtitle.isNotEmpty) {
                  subtitle = '$subtitle - \$$amount';
                } else {
                  subtitle = '\$$amount';
                }
              }
            } else if (isCategoryScreen) {
              // For categories, use name as title
              if (row['name'] != null) {
                title = stripTags(row['name'].toString());
              }
              
              // For categories, use parent_name as subtitle
              if (row['parent_name'] != null && row['parent_name'].toString().isNotEmpty) {
                subtitle = loc.catalogParentLine(stripTags(row['parent_name'].toString()));
              } else if (row['number_of_products'] != null) {
                // Fallback to product count if no parent
                subtitle = loc.catalogCategoryProductCount('${row['number_of_products']}');
              }
            } else if (isTransferScreen) {
              // For transfers, use reference_no as title
              if (row['reference_no'] != null) {
                title = stripTags(row['reference_no'].toString());
              }
              
              // For transfers, show from/to warehouses and status
              if (row['from_warehouse'] != null && row['to_warehouse'] != null) {
                subtitle = '${stripTags(row['from_warehouse'].toString())} → ${stripTags(row['to_warehouse'].toString())}';
              }
              
              // Add status if available
              if (row['status'] != null && row['status'].toString().isNotEmpty) {
                final status = stripTags(row['status'].toString());
                if (subtitle.isNotEmpty) {
                  subtitle = '$subtitle • $status';
                } else {
                  subtitle = status;
                }
              }
            } else if (isAdjustmentScreen) {
              // For adjustments, use reference_no as title
              if (row['reference_no'] != null) {
                title = stripTags(row['reference_no'].toString());
              }
              
              // For adjustments, show warehouse and total qty
              if (row['warehouse_name'] != null && row['warehouse_name'].toString().isNotEmpty) {
                subtitle = stripTags(row['warehouse_name'].toString());
              }
              
              // Add total qty if available
              if (row['total_qty'] != null) {
                final qty = row['total_qty'].toString();
                if (subtitle.isNotEmpty) {
                  subtitle = '$subtitle • $qty items';
                } else {
                  subtitle = '$qty items';
                }
              }
            } else if (isCouponScreen) {
              // For coupons, use code as title
              if (row['code'] != null) {
                title = stripTags(row['code'].toString());
              }
              
              // For coupons, show type and amount
              if (row['type'] != null && row['amount'] != null) {
                final type = stripTags(row['type'].toString());
                final amount = row['amount'].toString();
                subtitle = '$type - \$$amount';
              }
              
              // Add usage info if available
              if (row['used'] != null && row['quantity'] != null) {
                final used = row['used'].toString();
                final quantity = row['quantity'].toString();
                if (subtitle.isNotEmpty) {
                  subtitle = '$subtitle • $used/$quantity used';
                }
              }
            } else if (isReturnSaleScreen) {
              // For sale returns, use reference_no as title
              if (row['reference_no'] != null) {
                title = stripTags(row['reference_no'].toString());
              }
              
              // For sale returns, show customer and grand total
              if (row['customer'] != null && row['customer'].toString().isNotEmpty) {
                subtitle = stripTags(row['customer'].toString());
              }
              
              if (row['grand_total'] != null) {
                final total = row['grand_total'].toString();
                if (subtitle.isNotEmpty) {
                  subtitle = '$subtitle • \$$total';
                } else {
                  subtitle = '\$$total';
                }
              }
            } else if (isReturnPurchaseScreen) {
              // For purchase returns, use reference_no as title
              if (row['reference_no'] != null) {
                title = stripTags(row['reference_no'].toString());
              }
              
              // For purchase returns, show supplier and grand total
              if (row['supplier'] != null && row['supplier'].toString().isNotEmpty) {
                subtitle = stripTags(row['supplier'].toString());
              }
              
              if (row['grand_total'] != null) {
                final total = row['grand_total'].toString();
                if (subtitle.isNotEmpty) {
                  subtitle = '$subtitle • \$$total';
                } else {
                  subtitle = '\$$total';
                }
              }
            } else if (isIncomeScreen) {
              // For income, use reference_no as title
              if (row['reference_no'] != null) {
                title = stripTags(row['reference_no'].toString());
              }
              
              // For income, show category and amount
              if (row['category_name'] != null && row['category_name'].toString().isNotEmpty) {
                subtitle = stripTags(row['category_name'].toString());
              }
              
              if (row['amount'] != null) {
                final amount = row['amount'].toString();
                if (subtitle.isNotEmpty) {
                  subtitle = '$subtitle • \$$amount';
                } else {
                  subtitle = '\$$amount';
                }
              }
            } else if (isExpenseScreen) {
              // For expense, use reference_no as title
              if (row['reference_no'] != null) {
                title = stripTags(row['reference_no'].toString());
              }
              
              // For expense, show category and amount
              if (row['category_name'] != null && row['category_name'].toString().isNotEmpty) {
                subtitle = stripTags(row['category_name'].toString());
              }
              
              if (row['amount'] != null) {
                final amount = row['amount'].toString();
                if (subtitle.isNotEmpty) {
                  subtitle = '$subtitle • \$$amount';
                } else {
                  subtitle = '\$$amount';
                }
              }
            } else if (isMoneyTransferScreen) {
              // For money transfers, use reference_no as title
              if (row['reference_no'] != null) {
                title = stripTags(row['reference_no'].toString());
              }
              
              // For money transfers, show from/to accounts and amount
              final from = row['from_account_name'] != null ? stripTags(row['from_account_name'].toString()) : '?';
              final to = row['to_account_name'] != null ? stripTags(row['to_account_name'].toString()) : '?';
              subtitle = '$from → $to';
              
              if (row['amount'] != null) {
                final amount = row['amount'].toString();
                if (subtitle.isNotEmpty) {
                  subtitle = '$subtitle • \$$amount';
                } else {
                  subtitle = '\$$amount';
                }
              }
            } else if (isTaxScreen) {
              // For taxes, use name as title
              if (row['name'] != null) {
                title = stripTags(row['name'].toString());
              }
              
              // For taxes, show rate
              if (row['rate'] != null) {
                subtitle = '${row['rate']}%';
              }
            } else if (isAccountScreen) {
              // For accounts, use name as title
              if (row['name'] != null) {
                title = stripTags(row['name'].toString());
              }
              
              // For accounts, show account number and balance
              if (row['account_no'] != null && row['account_no'].toString().isNotEmpty) {
                subtitle = '${loc.accountNo}: ${stripTags(row['account_no'].toString())}';
              }
              
              if (row['total_balance'] != null) {
                final balance = row['total_balance'].toString();
                if (subtitle.isNotEmpty) {
                  subtitle = '$subtitle • \$$balance';
                } else {
                  subtitle = '\$$balance';
                }
              }
            } else if (isWalletTransactionScreen) {
              // For wallet transactions, use reference as title
              if (row['reference'] != null) {
                title = stripTags(row['reference'].toString());
              }
              
              // For wallet transactions, show description and amount
              if (row['description'] != null && row['description'].toString().isNotEmpty) {
                subtitle = stripTags(row['description'].toString());
              }
              
              if (row['amount'] != null) {
                final amount = row['amount'].toString();
                final status = row['status']?.toString() ?? '';
                if (subtitle.isNotEmpty) {
                  subtitle = '$subtitle • \$$amount';
                } else {
                  subtitle = '\$$amount';
                }
                if (status.isNotEmpty) {
                  subtitle = '$subtitle • $status';
                }
              }
            } else {
              // For other screens, use existing logic
              // Try to find a good title (reference_no, name, date)
              final titleKeys = ['reference_no', 'name', 'date', 'reference'];
              for (var key in titleKeys) {
                if (row[key] != null && row[key].toString().isNotEmpty) {
                  title = stripTags(row[key].toString());
                  break;
                }
              }

              // Try to find a good subtitle
              final subtitleKeys = ['customer', 'biller', 'supplier', 'category'];
              for (var key in subtitleKeys) {
                if (row[key] != null && row[key].toString().isNotEmpty) {
                  subtitle = stripTags(row[key].toString());
                  break;
                }
              }
            }

            // Extract image URL (for products, suppliers, employees, etc.)
            String? imageUrl;
            
            // For employees, handle direct image URL (API returns full URL)
            if (isEmployeeScreen && row['image'] != null) {
              final imageValue = row['image'].toString().trim();
              // Check if it's already a full URL (API returns full URL for employees)
              if (imageValue.isNotEmpty && 
                  imageValue != 'null' && 
                  (imageValue.startsWith('http://') || imageValue.startsWith('https://'))) {
                imageUrl = imageValue;
                debugPrint('[MOBILE APP] Employee image URL from API: $imageUrl');
              } else if (imageValue.isNotEmpty && 
                         imageValue != 'null' && 
                         !imageValue.contains('<')) {
                // If it's just a filename, construct the full path
                String cleanServerUrl = serverUrl.endsWith('/') ? serverUrl.substring(0, serverUrl.length - 1) : serverUrl;
                if (cleanServerUrl.endsWith('/api')) {
                  cleanServerUrl = cleanServerUrl.substring(0, cleanServerUrl.length - 4);
                }
                imageUrl = '$cleanServerUrl/images/employee/$imageValue';
                debugPrint('[MOBILE APP] Employee image URL constructed: $imageUrl');
              }
            }
            
            // For categories, handle direct image URL (API returns full URL)
            if (imageUrl == null && isCategoryScreen && row['image'] != null) {
              final imageValue = row['image'].toString().trim();
              // Check if it's already a full URL (API returns full URL for categories)
              if (imageValue.isNotEmpty && 
                  imageValue != 'null' && 
                  (imageValue.startsWith('http://') || imageValue.startsWith('https://'))) {
                imageUrl = imageValue;
                debugPrint('[MOBILE APP] Category image URL from API: $imageUrl');
              }
            }
            
            // For suppliers, handle direct image filename FIRST (stored in images/supplier/)
            if (imageUrl == null && isSupplierScreen && row['image'] != null) {
              final imageValue = row['image'].toString().trim();
              // If it's just a filename (not HTML), construct the full path
              if (imageValue.isNotEmpty && 
                  imageValue != 'null' && 
                  !imageValue.contains('<') && 
                  !imageValue.contains('http')) {
                // Clean server URL (remove trailing slash and /api suffix)
                String cleanServerUrl = serverUrl.endsWith('/') ? serverUrl.substring(0, serverUrl.length - 1) : serverUrl;
                if (cleanServerUrl.endsWith('/api')) {
                  cleanServerUrl = cleanServerUrl.substring(0, cleanServerUrl.length - 4);
                }
                imageUrl = '$cleanServerUrl/images/supplier/$imageValue';
                debugPrint('[MOBILE APP] Supplier image URL constructed: $imageUrl');
              }
            }
            
            // For other screens (products, etc.), try the 'image' field
            if (imageUrl == null && row['image'] != null) {
              imageUrl = extractImageUrl(row['image'].toString(), serverUrl);
            }
            
            // If no image found, try to get from name field (which might contain image HTML)
            if (imageUrl == null && row['name'] != null) {
              final nameValue = row['name'].toString();
              if (nameValue.contains('<img')) {
                imageUrl = extractImageUrl(nameValue, serverUrl);
              }
            }
            
            // Clean title from name field if it contains HTML
            if (row['name'] != null) {
              final nameValue = row['name'].toString();
              if (nameValue.contains('<')) {
                // Extract text content from HTML
                final textMatch = RegExp(r'<span[^>]*>([^<]+)</span>').firstMatch(nameValue);
                if (textMatch != null) {
                  title = textMatch.group(1)?.trim() ?? title;
                } else {
                  // Fallback: strip all HTML tags
                  title = stripTags(nameValue);
                }
              }
            }

            // Apply consistent padding to all row containers (Sales, Purchases, Products, Customers, Suppliers, etc.)
            return Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.kDefaultPadding,
                vertical: AppSpacing.kDefaultPadding * 0.5,
              ),
              child: Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.kDefaultPadding * 0.5,
                  ),
                  child: ExpansionTile(
                  title: Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: subtitle.isNotEmpty ? Text(subtitle) : null,
                  leading: (apiLower.contains('incomes/income-data') ||
                          apiLower.contains('income-categories') ||
                          apiLower.contains('expenses/expense-data') ||
                          apiLower.contains('/expense-data') ||
                          apiLower.contains('expense-categories') ||
                          apiLower.contains('customer'))
                      ? null
                      : Container(
                          width: 56,
                          height: 56,
                          alignment: Alignment.center,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: imageUrl != null
                                ? Image.network(
                                    imageUrl,
                                    width: 56,
                                    height: 56,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Image.asset(
                                        'assets/images/tillmate_placeholder.png',
                                        width: 56,
                                        height: 56,
                                        fit: BoxFit.cover,
                                      );
                                    },
                                    loadingBuilder: (context, child, loadingProgress) {
                                      if (loadingProgress == null) return child;
                                      return Container(
                                        width: 56,
                                        height: 56,
                                        decoration: BoxDecoration(
                                          color: getThemeColor(context)?.shade100,
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Center(
                                          child: SizedBox(
                                            width: 24,
                                            height: 24,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              value: loadingProgress.expectedTotalBytes != null
                                                  ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                                                  : null,
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  )
                                : Image.asset(
                                    'assets/images/tillmate_placeholder.png',
                                    width: 56,
                                    height: 56,
                                    fit: BoxFit.cover,
                                  ),
                          ),
                        ),
            children: [
              Padding(
                padding: const EdgeInsets.all(AppSpacing.kDefaultPadding),
                child: Column(
                  children: [
                    ...columns.where((col) {
                      final name = col is Map ? col['name'] : col.toString();
                      return !['id', 'options', 'sale', 'purchase', 'return'].contains(name);
                    }).map((col) {
                      final name = col is Map ? col['name'] : col.toString();
                      final label = col is Map ? (col['label'] ?? name) : name;
                      final value = row[name];
                      
                      if (value == null || value.toString().isEmpty) return const SizedBox.shrink();
                      
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              label.toString().replaceAll('_', ' ').toUpperCase(),
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Flexible(
                              child: Text(
                                stripTags(value.toString()),
                                textAlign: TextAlign.right,
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.more_vert, color: Colors.black87),
                          onPressed: () => _showActionsBottomSheet(id),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
            ),
              ),
              ),
            );
          },
        );
      },
    );
  }

  /// Landscape-only product grid: cards with image, name, category, price, action dot.
  Widget _buildProductCardsView(ScrollController controller, {Widget? leadingWidget}) {
    final rows = (jsonData!['rows'] as List?) ?? [];
    final hasLeading = leadingWidget != null;

    return FutureBuilder<String>(
      future: _getServerUrl(),
      builder: (context, snapshot) {
        final serverUrl = snapshot.data ?? '';
        final width = MediaQuery.of(context).size.width;
        final crossAxisCount = width > 900 ? 4 : (width > 600 ? 3 : 2);
        const double childAspectRatio = 0.72;

        return CustomScrollView(
          controller: controller,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            if (hasLeading) SliverToBoxAdapter(child: leadingWidget!),
            if (rows.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 32),
                  child: _buildEmptyStateMessage(),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.kDefaultPadding * 0.75),
                sliver: SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    childAspectRatio: childAspectRatio,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final row = rows[index] as Map<String, dynamic>;
                      final id = row['id'] ?? index;

                      String name = 'Item #$id';
                      if (row['name'] != null) {
                        final nameValue = row['name'].toString();
                        if (nameValue.contains('<')) {
                          final textMatch = RegExp(r'<span[^>]*>([^<]+)</span>').firstMatch(nameValue);
                          name = textMatch != null
                              ? (textMatch.group(1)?.trim() ?? stripTags(nameValue))
                              : stripTags(nameValue);
                        } else {
                          name = stripTags(nameValue);
                        }
                      }
                      final category = stripTags(
                        (row['category_name'] ?? row['category'] ?? '').toString(),
                      );
                      final priceObj = row['selling_price'] ?? row['default_sell_price'] ?? row['unit_price'] ?? row['price'];
                      final priceStr = priceObj != null ? priceObj.toString() : '';

                      String? imageUrl;
                      if (row['image'] != null) {
                        imageUrl = extractImageUrl(row['image'].toString(), serverUrl);
                      }
                      if (imageUrl == null && row['name'] != null) {
                        final nameValue = row['name'].toString();
                        if (nameValue.contains('<img')) {
                          imageUrl = extractImageUrl(nameValue, serverUrl);
                        }
                      }

                      return InkWell(
                        onTap: () => _showViewBottomSheet(id),
                        borderRadius: BorderRadius.circular(12),
                        child: Card(
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Stack(
                            children: [
                              Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                ClipRRect(
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(12),
                                  ),
                                  child: AspectRatio(
                                    aspectRatio: 1.0,
                                    child: imageUrl != null
                                        ? Image.network(
                                            imageUrl,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, __, ___) {
                                              return Image.asset(
                                                'assets/images/tillmate_placeholder.png',
                                                fit: BoxFit.cover,
                                              );
                                            },
                                            loadingBuilder: (_, child, loadingProgress) {
                                              if (loadingProgress == null) return child;
                                              return Container(
                                                color: getThemeColor(context)?.shade100,
                                                child: const Center(
                                                  child: SizedBox(
                                                    width: 24,
                                                    height: 24,
                                                    child: CircularProgressIndicator(strokeWidth: 2),
                                                  ),
                                                ),
                                              );
                                            },
                                          )
                                        : Image.asset(
                                            'assets/images/tillmate_placeholder.png',
                                            fit: BoxFit.cover,
                                          ),
                                  ),
                                ),
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.fromLTRB(8, 6, 32, 10),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              name,
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 13,
                                              ),
                                            ),
                                            if (category.isNotEmpty) ...[
                                              const SizedBox(height: 2),
                                              Text(
                                                category,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.grey.shade600,
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                        if (priceStr.isNotEmpty)
                                          Text(
                                            'JMD $priceStr',
                                            style: TextStyle(
                                              fontWeight: FontWeight.w600,
                                              fontSize: 13,
                                              color: useThemeMode(
                                                context,
                                                light: getThemeColor(context)?.shade800,
                                                dark: getThemeColor(context)?.shade200,
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Positioned(
                              top: 4,
                              right: 4,
                              child: PopupMenuButton<String>(
                                icon: Icon(
                                  Icons.more_vert,
                                  size: 22,
                                  color: useThemeMode(
                                    context,
                                    light: Colors.black87,
                                    dark: Colors.white70,
                                  ),
                                ),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(minWidth: 40),
                                onSelected: (value) {
                                  switch (value) {
                                    case 'view':
                                      _showViewBottomSheet(id);
                                      break;
                                    case 'edit':
                                      _handleOnTap(id);
                                      break;
                                    case 'delete':
                                      _showDeleteDialog(context, _getDeleteUrlForRow(id));
                                      break;
                                  }
                                },
                                itemBuilder: (ctx) => [
                                  const PopupMenuItem(
                                    value: 'view',
                                    child: ListTile(
                                      leading: Icon(Icons.visibility, size: 20),
                                      title: Text('View'),
                                      contentPadding: EdgeInsets.zero,
                                    ),
                                  ),
                                  const PopupMenuItem(
                                    value: 'edit',
                                    child: ListTile(
                                      leading: Icon(Icons.edit, size: 20, color: Colors.blue),
                                      title: Text('Edit'),
                                      contentPadding: EdgeInsets.zero,
                                    ),
                                  ),
                                  const PopupMenuItem(
                                    value: 'delete',
                                    child: ListTile(
                                      leading: Icon(Icons.delete, size: 20, color: Colors.red),
                                      title: Text('Delete'),
                                      contentPadding: EdgeInsets.zero,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        ),
                      );
                    },
                    childCount: rows.length,
                  ),
                ),
              ),
            SliverToBoxAdapter(child: _buildPaginationBar()),
          ],
        );
      },
    );
  }

  /// Single sale card for wrap grid; width fits content.
  Widget _buildSalesCard({required Map<String, dynamic> row}) {
    final id = row['id'];
    final saleId = int.tryParse(id?.toString() ?? '');
    final displayId = row['reference_no'] ?? row['invoice_no'] ?? row['id'] ?? '#$id';
    final customer = stripTags((row['customer'] ?? '').toString());
    final biller = stripTags((row['biller'] ?? '').toString());
    final grandTotal = row['grand_total'] ?? row['final_total'] ?? '';
    final paymentStatus = stripTags((row['payment_status'] ?? '').toString());

    return IntrinsicWidth(
      child: InkWell(
        onTap: () {
          if (saleId != null) {
            showDialog(
              context: context,
              builder: (dialogCtx) => SaleItemsModal(saleId: saleId),
            );
          }
        },
        borderRadius: BorderRadius.circular(12),
        child: Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 44, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Text(
                      stripTags(displayId.toString()),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    if (customer.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        customer,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ],
                    if (biller.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        biller,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                    if (grandTotal.toString().isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        grandTotal is num
                            ? 'JMD ${grandTotal.toStringAsFixed(2)}'
                            : 'JMD $grandTotal',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                          color: useThemeMode(
                            context,
                            light: getThemeColor(context)?.shade800,
                            dark: getThemeColor(context)?.shade200,
                          ),
                        ),
                      ),
                    ],
                    if (paymentStatus.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        paymentStatus,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Positioned(
                top: 4,
                right: 4,
                child: PopupMenuButton<String>(
                  icon: Icon(
                    Icons.more_vert,
                    size: 22,
                    color: useThemeMode(
                      context,
                      light: Colors.black87,
                      dark: Colors.white70,
                    ),
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 40),
                  onSelected: (value) {
                    switch (value) {
                      case 'view':
                        _showViewBottomSheet(id);
                        break;
                      case 'view_items':
                        if (saleId != null) {
                          showDialog(
                            context: context,
                            builder: (dialogCtx) => SaleItemsModal(saleId: saleId),
                          );
                        }
                        break;
                      case 'edit':
                        _handleOnTap(id);
                        break;
                      case 'delete':
                        _showDeleteDialog(context, _getDeleteUrlForRow(id));
                        break;
                    }
                  },
                  itemBuilder: (ctx) => [
                    const PopupMenuItem(
                      value: 'view',
                      child: ListTile(
                        leading: Icon(Icons.visibility, size: 20),
                        title: Text('View'),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'view_items',
                      child: ListTile(
                        leading: Icon(Icons.shopping_cart, size: 20),
                        title: Text('View Items'),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'edit',
                      child: ListTile(
                        leading: Icon(Icons.edit, size: 20, color: Colors.blue),
                        title: Text('Edit'),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: ListTile(
                        leading: Icon(Icons.delete, size: 20, color: Colors.red),
                        title: Text('Delete'),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Sales list card layout: id, customer, biller, grand total, payment status; tap = view items modal; action dots.
  Widget _buildSalesCardsView(ScrollController controller) {
    final rows = (jsonData!['rows'] as List?) ?? [];

    return CustomScrollView(
      controller: controller,
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        // Search + Add Sale + Export — scrolls with content (not sticky)
        SliverToBoxAdapter(child: _buildSalesSearchAndActionsRow()),

        if (rows.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: _buildEmptyStateMessage(),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.kDefaultPadding * 0.75,
              0,
              AppSpacing.kDefaultPadding * 0.75,
              AppSpacing.kDefaultPadding,
            ),
            sliver: SliverToBoxAdapter(
              child: Wrap(
                spacing: 10,
                runSpacing: 10,
                alignment: WrapAlignment.start,
                runAlignment: WrapAlignment.start,
                crossAxisAlignment: WrapCrossAlignment.start,
                children: [
                  for (final row in rows)
                    _buildSalesCard(row: row as Map<String, dynamic>),
                ],
              ),
            ),
          ),

        // Pagination bar (Previous / Page N / Next)
        SliverToBoxAdapter(child: _buildPaginationBar()),
      ],
    );
  }

  /// Single income card for wrap grid; used in landscape to match Sales cards UX.
  Widget _buildIncomeCard({required Map<String, dynamic> row}) {
    final id = row['id'];
    final displayId = row['reference_no'] ?? row['reference'] ?? row['id'] ?? '#$id';

    final date = stripTags((row['date'] ?? row['created_at'] ?? '').toString());

    final category = stripTags(
      (row['income_category'] ??
              row['income_category_name'] ??
              row['category'] ??
              row['category_name'] ??
              '')
          .toString(),
    );

    String warehouse = '';
    final wh = row['warehouse'];
    if (wh is Map) {
      warehouse = stripTags((wh['name'] ?? '').toString());
    } else {
      warehouse = stripTags((row['warehouse_name'] ?? row['warehouse'] ?? '').toString());
    }

    final amount = row['amount'] ?? row['income_amount'] ?? row['grand_total'] ?? '';

    return IntrinsicWidth(
      child: InkWell(
        onTap: () => _showViewBottomSheet(id),
        borderRadius: BorderRadius.circular(12),
        child: Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 44, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      stripTags(displayId.toString()),
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    if (amount.toString().isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        amount is num ? 'JMD ${amount.toStringAsFixed(2)}' : 'JMD $amount',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                          color: useThemeMode(
                            context,
                            light: getThemeColor(context)?.shade800,
                            dark: getThemeColor(context)?.shade200,
                          ),
                        ),
                      ),
                    ],
                    if (category.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        category,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                      ),
                    ],
                    if (warehouse.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        warehouse,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                      ),
                    ],
                    if (date.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        date,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                      ),
                    ],
                  ],
                ),
              ),
              Positioned(
                top: 4,
                right: 4,
                child: PopupMenuButton<String>(
                  icon: Icon(
                    Icons.more_vert,
                    size: 22,
                    color: useThemeMode(
                      context,
                      light: Colors.black87,
                      dark: Colors.white70,
                    ),
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 40),
                  onSelected: (value) {
                    switch (value) {
                      case 'view':
                        _showViewBottomSheet(id);
                        break;
                      case 'edit':
                        _handleOnTap(id);
                        break;
                      case 'delete':
                        _showDeleteDialog(context, _getDeleteUrlForRow(id));
                        break;
                    }
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(
                      value: 'view',
                      child: ListTile(
                        leading: Icon(Icons.visibility, size: 20),
                        title: Text('View'),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    PopupMenuItem(
                      value: 'edit',
                      child: ListTile(
                        leading: Icon(Icons.edit, size: 20, color: Colors.blue),
                        title: Text('Edit'),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: ListTile(
                        leading: Icon(Icons.delete, size: 20, color: Colors.red),
                        title: Text('Delete'),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIncomeCardsView(ScrollController controller) {
    final rows = (jsonData!['rows'] as List?) ?? [];

    return CustomScrollView(
      controller: controller,
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        // Search + Add Income + Filter + Export — scrolls with content (not sticky)
        SliverToBoxAdapter(child: _buildIncomeSearchAndActionsRow()),
        if (rows.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: _buildEmptyStateMessage(),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.kDefaultPadding * 0.75,
              0,
              AppSpacing.kDefaultPadding * 0.75,
              AppSpacing.kDefaultPadding,
            ),
            sliver: SliverToBoxAdapter(
              child: Wrap(
                spacing: 10,
                runSpacing: 10,
                alignment: WrapAlignment.start,
                runAlignment: WrapAlignment.start,
                crossAxisAlignment: WrapCrossAlignment.start,
                children: [
                  for (final row in rows) _buildIncomeCard(row: row as Map<String, dynamic>),
                ],
              ),
            ),
          ),
        SliverToBoxAdapter(child: _buildPaginationBar()),
      ],
    );
  }

  Widget _buildExpenseCard({required Map<String, dynamic> row}) {
    final id = row['id'];
    final displayId = row['reference_no'] ?? row['reference'] ?? row['id'] ?? '#$id';
    final date = stripTags((row['date'] ?? row['created_at'] ?? '').toString());

    final category = stripTags((row['category_name'] ?? row['expense_category_name'] ?? '').toString());

    String warehouse = '';
    final wh = row['warehouse'];
    if (wh is Map) {
      warehouse = stripTags((wh['name'] ?? '').toString());
    } else {
      warehouse = stripTags((row['warehouse_name'] ?? '').toString());
    }

    final amount = row['amount'] ?? '';
    final note = stripTags((row['note'] ?? '').toString());

    Future<void> openEdit() async {
      final expenseId = int.tryParse(id?.toString() ?? '');
      if (expenseId == null) return;
      showDialog(
        context: context,
        barrierColor: Colors.black54,
        builder: (ctx) => Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24),
          child: Container(
            width: double.infinity,
            constraints: BoxConstraints(
              maxWidth: 600,
              maxHeight: MediaQuery.of(context).size.height * 0.9,
            ),
            height: MediaQuery.of(context).size.height * 0.9,
            decoration: BoxDecoration(
              color: useThemeMode(context, light: AppColors.white, dark: AppColors.slateSwatch),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.max,
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(AppSpacing.kDefaultPadding),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 600),
                      child: AddExpenseScreen(expenseId: expenseId),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ).then((_) => fetchData(repeat: true));
    }

    return IntrinsicWidth(
      child: InkWell(
        onTap: () => _showViewBottomSheet(id),
        borderRadius: BorderRadius.circular(12),
        child: Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 44, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      stripTags(displayId.toString()),
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    if (amount.toString().isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        amount is num ? 'JMD ${amount.toStringAsFixed(2)}' : 'JMD $amount',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                          color: useThemeMode(
                            context,
                            light: getThemeColor(context)?.shade800,
                            dark: getThemeColor(context)?.shade200,
                          ),
                        ),
                      ),
                    ],
                    if (category.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        category,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                      ),
                    ],
                    if (warehouse.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        warehouse,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                      ),
                    ],
                    if (date.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        date,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                      ),
                    ],
                    if (note.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        note,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                      ),
                    ],
                  ],
                ),
              ),
              Positioned(
                top: 4,
                right: 4,
                child: PopupMenuButton<String>(
                  icon: Icon(
                    Icons.more_vert,
                    size: 22,
                    color: useThemeMode(context, light: Colors.black87, dark: Colors.white70),
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 40),
                  onSelected: (value) async {
                    switch (value) {
                      case 'view':
                        _showViewBottomSheet(id);
                        break;
                      case 'edit':
                        await openEdit();
                        break;
                      case 'delete':
                        _showDeleteDialog(context, _getDeleteUrlForRow(id));
                        break;
                    }
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(
                      value: 'view',
                      child: ListTile(
                        leading: Icon(Icons.visibility, size: 20),
                        title: Text('View'),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    PopupMenuItem(
                      value: 'edit',
                      child: ListTile(
                        leading: Icon(Icons.edit, size: 20, color: Colors.blue),
                        title: Text('Edit'),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: ListTile(
                        leading: Icon(Icons.delete, size: 20, color: Colors.red),
                        title: Text('Delete'),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildExpenseCardsView(ScrollController controller) {
    final rows = (jsonData!['rows'] as List?) ?? [];

    return CustomScrollView(
      controller: controller,
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(child: _buildExpenseSearchAndActionsRow()),
        if (rows.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: _buildEmptyStateMessage(),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.kDefaultPadding * 0.75,
              0,
              AppSpacing.kDefaultPadding * 0.75,
              AppSpacing.kDefaultPadding,
            ),
            sliver: SliverToBoxAdapter(
              child: Wrap(
                spacing: 10,
                runSpacing: 10,
                alignment: WrapAlignment.start,
                runAlignment: WrapAlignment.start,
                crossAxisAlignment: WrapCrossAlignment.start,
                children: [
                  for (final row in rows) _buildExpenseCard(row: row as Map<String, dynamic>),
                ],
              ),
            ),
          ),
        SliverToBoxAdapter(child: _buildPaginationBar()),
      ],
    );
  }

  Widget _buildExpenseCategoryCard({required Map<String, dynamic> row}) {
    final id = row['id'];
    final code = stripTags((row['code'] ?? '').toString());
    final name = stripTags((row['name'] ?? '').toString());

    return IntrinsicWidth(
      child: InkWell(
        onTap: () => _showActionsBottomSheet(id),
        borderRadius: BorderRadius.circular(12),
        child: Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (code.isNotEmpty)
                  Text(
                    code,
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                Text(
                  name.isNotEmpty ? name : 'Category #$id',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildExpenseCategoryCardsView(ScrollController controller) {
    final rows = (jsonData!['rows'] as List?) ?? [];

    return CustomScrollView(
      controller: controller,
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(child: _buildExpenseCategorySearchAndActionsRow()),
        if (rows.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: _buildEmptyStateMessage(),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.kDefaultPadding * 0.75,
              0,
              AppSpacing.kDefaultPadding * 0.75,
              AppSpacing.kDefaultPadding,
            ),
            sliver: SliverToBoxAdapter(
              child: Wrap(
                spacing: 10,
                runSpacing: 10,
                alignment: WrapAlignment.start,
                runAlignment: WrapAlignment.start,
                crossAxisAlignment: WrapCrossAlignment.start,
                children: [
                  for (final row in rows) _buildExpenseCategoryCard(row: row as Map<String, dynamic>),
                ],
              ),
            ),
          ),
        SliverToBoxAdapter(child: _buildPaginationBar()),
      ],
    );
  }

  Future<void> _exportCoupons(String format) async {
    final loc = AppLocalizations.of(context)!;
    final prefs = await SharedPreferences.getInstance();
    final serverUrl = prefs.getString(AppKeys.saleproInstallURL) ?? '';
    final token = prefs.getString(AppKeys.loginKey) ?? '';
    final spToken = prefs.getString(AppKeys.saleproSetupToken) ?? '';

    String cleanUrl = serverUrl.endsWith('/') ? serverUrl.substring(0, serverUrl.length - 1) : serverUrl;
    final apiBase = cleanUrl.endsWith('/api') ? cleanUrl : '$cleanUrl/api';

    // Coupon API expects page/per_page/search (not DataTables start/length)
    final uri = Uri.parse('$apiBase/coupons/coupon-data').replace(queryParameters: {
      'token': spToken,
      'page': '1',
      'per_page': '10000',
      'search': _searchController.text.trim(),
      'sort_by': 'id',
      'sort_order': 'desc',
    });

    try {
      final resp = await http.get(uri, headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      });

      if (resp.statusCode != 200) {
        if (mounted) showSnackBar(loc.listOpsExportFailedStatus('${resp.statusCode}'), context, type: "error");
        return;
      }

      final body = jsonDecode(resp.body);
      final List rows = (body['data'] as List?) ?? [];
      if (rows.isEmpty) {
        if (mounted) showSnackBar(loc.listOpsNoCouponsToExport, context);
        return;
      }

      // PDF export (on-device)
      if (format == 'pdf') {
        try {
          final headers = ['Code', 'Type', 'Amount', 'Minimum Amount', 'Quantity', 'Used', 'Expired Date', 'Active'];
          final data = rows.map((r) {
            final m = Map<String, dynamic>.from(r as Map);
            return [
              (m['code'] ?? '').toString(),
              (m['type'] ?? '').toString(),
              (m['amount'] ?? '').toString(),
              (m['minimum_amount'] ?? '').toString(),
              (m['quantity'] ?? '').toString(),
              (m['used'] ?? '').toString(),
              (m['expired_date'] ?? '').toString(),
              (m['is_active'] ?? '').toString(),
            ];
          }).toList();

          final pdfDoc = pw.Document();
          final search = _searchController.text.trim();
          final subtitle = search.isNotEmpty ? loc.listOpsSearchPrefix(search) : loc.listOpsCouponsSubtitleAll;
          pdfDoc.addPage(
            pw.MultiPage(
              pageTheme: const pw.PageTheme(
                pageFormat: PdfPageFormat.a4,
                margin: pw.EdgeInsets.all(24),
              ),
              build: (ctx) => [
                pw.Text(
                  loc.listOpsCouponsExport,
                  style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
                ),
                pw.SizedBox(height: 4),
                pw.Text(subtitle, style: const pw.TextStyle(fontSize: 11)),
                pw.SizedBox(height: 12),
                pw.Table.fromTextArray(
                  headers: headers,
                  data: data,
                  cellAlignment: pw.Alignment.centerLeft,
                  headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
                  cellStyle: const pw.TextStyle(fontSize: 9),
                  border: pw.TableBorder.all(color: PdfColors.grey400),
                  headerDecoration: const pw.BoxDecoration(color: PdfColors.grey200),
                ),
              ],
            ),
          );

          final bytes = await pdfDoc.save();
          await Printing.sharePdf(
            bytes: bytes,
            filename: 'coupons_export_${DateTime.now().millisecondsSinceEpoch}.pdf',
          );
        } catch (e) {
          if (mounted) showSnackBar(loc.listOpsPdfExportFailed('$e'), context, type: "error");
        }
        return;
      }

      String csvEscape(String v) {
        final needsQuotes = v.contains(',') || v.contains('"') || v.contains('\n') || v.contains('\r');
        var out = v.replaceAll('"', '""');
        return needsQuotes ? '"$out"' : out;
      }

      final headers = ['Code', 'Type', 'Amount', 'Minimum Amount', 'Quantity', 'Used', 'Expired Date', 'Active'];
      final lines = <String>[
        headers.map(csvEscape).join(','),
        ...rows.map((r) {
          final m = Map<String, dynamic>.from(r as Map);
          final values = [
            (m['code'] ?? '').toString(),
            (m['type'] ?? '').toString(),
            (m['amount'] ?? '').toString(),
            (m['minimum_amount'] ?? '').toString(),
            (m['quantity'] ?? '').toString(),
            (m['used'] ?? '').toString(),
            (m['expired_date'] ?? '').toString(),
            (m['is_active'] ?? '').toString(),
          ];
          return values.map((e) => csvEscape(e)).join(',');
        }),
      ];

      final tmpDir = Directory.systemTemp;
      final ext = 'csv'; // keep consistent with other exports
      final file = File('${tmpDir.path}/coupons_export_${DateTime.now().millisecondsSinceEpoch}.$ext');
      await file.writeAsString(lines.join('\n'));
      await Share.shareXFiles([XFile(file.path)], subject: loc.listOpsCouponsExport);
    } catch (e) {
      if (mounted) showSnackBar(loc.listOpsExportFailed('$e'), context, type: "error");
    }
  }

  Future<void> _exportReturnSales(String format) async {
    final loc = AppLocalizations.of(context)!;
    final prefs = await SharedPreferences.getInstance();
    final serverUrl = prefs.getString(AppKeys.saleproInstallURL) ?? '';
    final token = prefs.getString(AppKeys.loginKey) ?? '';
    final spToken = prefs.getString(AppKeys.saleproSetupToken) ?? '';

    String cleanUrl = serverUrl.endsWith('/') ? serverUrl.substring(0, serverUrl.length - 1) : serverUrl;
    final apiBase = cleanUrl.endsWith('/api') ? cleanUrl : '$cleanUrl/api';

    final uri = Uri.parse('$apiBase/return-sales/return-sale-data').replace(queryParameters: {
      'token': spToken,
      'page': '1',
      'per_page': '10000',
      'search': _searchController.text.trim(),
      'sort_by': 'id',
      'sort_order': 'desc',
    });

    try {
      final resp = await http.get(uri, headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      });

      if (resp.statusCode != 200) {
        if (mounted) showSnackBar(loc.listOpsExportFailedStatus('${resp.statusCode}'), context, type: "error");
        return;
      }

      final body = jsonDecode(resp.body);
      final List rows = (body['data'] as List?) ?? [];
      if (rows.isEmpty) {
        if (mounted) showSnackBar(loc.listOpsNoRefundsToExport, context);
        return;
      }

      if (format == 'pdf') {
        try {
          final headers = ['Reference', 'Date', 'Customer', 'Biller', 'Warehouse', 'Grand Total', 'Total Qty'];
          final data = rows.map((r) {
            final m = Map<String, dynamic>.from(r as Map);
            final createdAt = (m['created_at'] ?? '').toString();
            final date = createdAt.isNotEmpty ? createdAt.split('T').first : '';
            return [
              (m['reference_no'] ?? '').toString(),
              date,
              (m['customer'] ?? '').toString(),
              (m['biller'] ?? '').toString(),
              (m['warehouse'] ?? '').toString(),
              (m['grand_total'] ?? '').toString(),
              (m['total_qty'] ?? '').toString(),
            ];
          }).toList();

          final pdfDoc = pw.Document();
          final search = _searchController.text.trim();
          final subtitle = search.isNotEmpty ? loc.listOpsSearchPrefix(search) : loc.listOpsRefundsSubtitleAll;
          pdfDoc.addPage(
            pw.MultiPage(
              pageTheme: const pw.PageTheme(
                pageFormat: PdfPageFormat.a4,
                margin: pw.EdgeInsets.all(24),
              ),
              build: (ctx) => [
                pw.Text(loc.listOpsSaleRefundsExport, style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
                pw.SizedBox(height: 4),
                pw.Text(subtitle, style: const pw.TextStyle(fontSize: 11)),
                pw.SizedBox(height: 12),
                pw.Table.fromTextArray(
                  headers: headers,
                  data: data,
                  cellAlignment: pw.Alignment.centerLeft,
                  headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
                  cellStyle: const pw.TextStyle(fontSize: 9),
                  border: pw.TableBorder.all(color: PdfColors.grey400),
                  headerDecoration: const pw.BoxDecoration(color: PdfColors.grey200),
                ),
              ],
            ),
          );

          final bytes = await pdfDoc.save();
          await Printing.sharePdf(bytes: bytes, filename: 'sale_refunds_export_${DateTime.now().millisecondsSinceEpoch}.pdf');
        } catch (e) {
          if (mounted) showSnackBar(loc.listOpsPdfExportFailed('$e'), context, type: "error");
        }
        return;
      }

      String csvEscape(String v) {
        final needsQuotes = v.contains(',') || v.contains('"') || v.contains('\n') || v.contains('\r');
        var out = v.replaceAll('"', '""');
        return needsQuotes ? '"$out"' : out;
      }

      final headers = ['reference_no', 'created_at', 'customer', 'biller', 'warehouse', 'total_qty', 'total_tax', 'total_price', 'grand_total'];
      final lines = <String>[
        headers.map(csvEscape).join(','),
        ...rows.map((r) {
          final m = Map<String, dynamic>.from(r as Map);
          final values = [
            (m['reference_no'] ?? '').toString(),
            (m['created_at'] ?? '').toString(),
            (m['customer'] ?? '').toString(),
            (m['biller'] ?? '').toString(),
            (m['warehouse'] ?? '').toString(),
            (m['total_qty'] ?? '').toString(),
            (m['total_tax'] ?? '').toString(),
            (m['total_price'] ?? '').toString(),
            (m['grand_total'] ?? '').toString(),
          ];
          return values.map((e) => csvEscape(e)).join(',');
        }),
      ];

      final tmpDir = Directory.systemTemp;
      final file = File('${tmpDir.path}/sale_refunds_export_${DateTime.now().millisecondsSinceEpoch}.csv');
      await file.writeAsString(lines.join('\n'));
      await Share.shareXFiles([XFile(file.path)], subject: loc.listOpsSaleRefundsExport);
    } catch (e) {
      if (mounted) showSnackBar(loc.listOpsExportFailed('$e'), context, type: "error");
    }
  }

  Future<void> _exportPurchases(String format) async {
    final loc = AppLocalizations.of(context)!;
    final prefs = await SharedPreferences.getInstance();
    final serverUrl = prefs.getString(AppKeys.saleproInstallURL) ?? '';
    final token = prefs.getString(AppKeys.loginKey) ?? '';
    final spToken = prefs.getString(AppKeys.saleproSetupToken) ?? '';

    String cleanUrl = serverUrl.endsWith('/') ? serverUrl.substring(0, serverUrl.length - 1) : serverUrl;
    final apiBase = cleanUrl.endsWith('/api') ? cleanUrl : '$cleanUrl/api';

    final exportFilterParams = <String, String>{
      'starting_date': _formatYmd(_effectivePurchaseDateRange.start),
      'ending_date': _formatYmd(_effectivePurchaseDateRange.end),
      'warehouse_id': _purchaseWarehouseId,
      'purchase_status': _purchaseStatus,
      'payment_status': _purchasePaymentStatus,
    };

    if (format == 'pdf') {
      final uri = Uri.parse('$apiBase/purchases/export').replace(queryParameters: {
        'format': 'pdf',
        'token': spToken,
        'search': _searchController.text.trim(),
        ...exportFilterParams,
      });

      try {
        final response = await http.get(uri, headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        });
        if (response.statusCode != 200) {
          if (mounted) showSnackBar(loc.listOpsExportFailedStatus('${response.statusCode}'), context, type: "error");
          return;
        }

        final data = jsonDecode(response.body);
        final headers = List<String>.from(data['headers'] ?? []);
        final rowsRaw = data['rows'] as List? ?? [];
        final title = (data['title'] ?? loc.listOpsPurchasesExport).toString();
        final period = data['period'] ?? '';

        final pdfDoc = pw.Document();
        pdfDoc.addPage(
          pw.MultiPage(
            pageTheme: const pw.PageTheme(
              pageFormat: PdfPageFormat.a4,
              margin: pw.EdgeInsets.all(24),
            ),
            build: (ctx) => [
              pw.Text(title, style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
              if (period.isNotEmpty) pw.Text(period, style: const pw.TextStyle(fontSize: 12)),
              pw.SizedBox(height: 12),
              pw.Table.fromTextArray(
                headers: headers,
                data: rowsRaw.map((r) => (r as List).map((e) => e.toString()).toList()).toList(),
                cellAlignment: pw.Alignment.centerLeft,
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
                cellStyle: const pw.TextStyle(fontSize: 9),
                border: pw.TableBorder.all(color: PdfColors.grey400),
                headerDecoration: const pw.BoxDecoration(color: PdfColors.grey200),
              ),
            ],
          ),
        );

        final bytes = await pdfDoc.save();
        await Printing.sharePdf(bytes: bytes, filename: 'purchases_export_${DateTime.now().millisecondsSinceEpoch}.pdf');
      } catch (e) {
        if (mounted) showSnackBar(loc.listOpsPdfExportFailed('$e'), context, type: "error");
      }
      return;
    }

    final uri = Uri.parse('$apiBase/purchases/export').replace(queryParameters: {
      'format': format,
      'token': spToken,
      'search': _searchController.text.trim(),
      ...exportFilterParams,
    });

    try {
      final response = await http.get(uri, headers: {
        'Authorization': 'Bearer $token',
        'Accept': '*/*',
      });

      if (response.statusCode != 200) {
        if (mounted) showSnackBar(loc.listOpsExportFailedStatus('${response.statusCode}'), context, type: "error");
        return;
      }

      final tmpDir = Directory.systemTemp;
      final file = File('${tmpDir.path}/purchases_export_${DateTime.now().millisecondsSinceEpoch}.csv');
      await file.writeAsBytes(response.bodyBytes);
      await Share.shareXFiles([XFile(file.path)], subject: loc.listOpsPurchasesExport);
    } catch (e) {
      if (mounted) showSnackBar(loc.listOpsExportFailed('$e'), context, type: "error");
    }
  }

  Future<void> _exportIncomes(String format) async {
    final loc = AppLocalizations.of(context)!;
    final prefs = await SharedPreferences.getInstance();
    final serverUrl = prefs.getString(AppKeys.saleproInstallURL) ?? '';
    final token = prefs.getString(AppKeys.loginKey) ?? '';
    final spToken = prefs.getString(AppKeys.saleproSetupToken) ?? '';

    String cleanUrl = serverUrl.endsWith('/') ? serverUrl.substring(0, serverUrl.length - 1) : serverUrl;
    final apiBase = cleanUrl.endsWith('/api') ? cleanUrl : '$cleanUrl/api';

    final exportFilterParams = <String, String>{
      'starting_date': _formatYmd(_effectiveIncomeDateRange.start),
      'ending_date': _formatYmd(_effectiveIncomeDateRange.end),
      'warehouse_id': _incomeWarehouseId,
    };

    if (format == 'pdf') {
      final uri = Uri.parse('$apiBase/incomes/export').replace(queryParameters: {
        'format': 'pdf',
        'token': spToken,
        'search': _searchController.text.trim(),
        ...exportFilterParams,
      });

      try {
        final response = await http.get(uri, headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        });
        if (response.statusCode != 200) {
          if (mounted) showSnackBar(loc.listOpsExportFailedStatus('${response.statusCode}'), context, type: "error");
          return;
        }

        final data = jsonDecode(response.body);
        final headers = List<String>.from(data['headers'] ?? []);
        final rowsRaw = data['rows'] as List? ?? [];
        final title = (data['title'] ?? loc.listOpsIncomesExport).toString();
        final period = data['period'] ?? '';

        final pdfDoc = pw.Document();
        pdfDoc.addPage(
          pw.MultiPage(
            pageTheme: const pw.PageTheme(
              pageFormat: PdfPageFormat.a4,
              margin: pw.EdgeInsets.all(24),
            ),
            build: (ctx) => [
              pw.Text(title, style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
              if (period.isNotEmpty) pw.Text(period, style: const pw.TextStyle(fontSize: 12)),
              pw.SizedBox(height: 12),
              pw.Table.fromTextArray(
                headers: headers,
                data: rowsRaw.map((r) => (r as List).map((e) => e.toString()).toList()).toList(),
                cellAlignment: pw.Alignment.centerLeft,
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
                cellStyle: const pw.TextStyle(fontSize: 9),
                border: pw.TableBorder.all(color: PdfColors.grey400),
                headerDecoration: const pw.BoxDecoration(color: PdfColors.grey200),
              ),
            ],
          ),
        );

        final bytes = await pdfDoc.save();
        await Printing.sharePdf(bytes: bytes, filename: 'incomes_export_${DateTime.now().millisecondsSinceEpoch}.pdf');
      } catch (e) {
        if (mounted) showSnackBar(loc.listOpsPdfExportFailed('$e'), context, type: "error");
      }
      return;
    }

    final uri = Uri.parse('$apiBase/incomes/export').replace(queryParameters: {
      'format': format,
      'token': spToken,
      'search': _searchController.text.trim(),
      ...exportFilterParams,
    });

    try {
      final response = await http.get(uri, headers: {
        'Authorization': 'Bearer $token',
        'Accept': '*/*',
      });

      if (response.statusCode != 200) {
        if (mounted) showSnackBar(loc.listOpsExportFailedStatus('${response.statusCode}'), context, type: "error");
        return;
      }

      final tmpDir = Directory.systemTemp;
      final file = File('${tmpDir.path}/incomes_export_${DateTime.now().millisecondsSinceEpoch}.csv');
      await file.writeAsBytes(response.bodyBytes);
      await Share.shareXFiles([XFile(file.path)], subject: loc.listOpsIncomesExport);
    } catch (e) {
      if (mounted) showSnackBar(loc.listOpsExportFailed('$e'), context, type: "error");
    }
  }

  Future<void> _exportExpenses(String format) async {
    final loc = AppLocalizations.of(context)!;
    final prefs = await SharedPreferences.getInstance();
    final serverUrl = prefs.getString(AppKeys.saleproInstallURL) ?? '';
    final token = prefs.getString(AppKeys.loginKey) ?? '';
    final spToken = prefs.getString(AppKeys.saleproSetupToken) ?? '';

    String cleanUrl = serverUrl.endsWith('/') ? serverUrl.substring(0, serverUrl.length - 1) : serverUrl;
    final apiBase = cleanUrl.endsWith('/api') ? cleanUrl : '$cleanUrl/api';

    final exportFilterParams = <String, String>{
      'starting_date': _formatYmd(_effectiveExpenseDateRange.start),
      'ending_date': _formatYmd(_effectiveExpenseDateRange.end),
      'warehouse_id': _expenseWarehouseId,
    };

    if (format == 'pdf') {
      final uri = Uri.parse('$apiBase/expenses/export').replace(queryParameters: {
        'format': 'pdf',
        'token': spToken,
        'search': _searchController.text.trim(),
        ...exportFilterParams,
      });

      try {
        final response = await http.get(uri, headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        });
        if (response.statusCode != 200) {
          if (mounted) showSnackBar(loc.listOpsExportFailedStatus('${response.statusCode}'), context, type: "error");
          return;
        }

        final data = jsonDecode(response.body);
        final headers = List<String>.from(data['headers'] ?? []);
        final rowsRaw = data['rows'] as List? ?? [];
        final title = (data['title'] ?? loc.listOpsExpensesExport).toString();
        final period = data['period'] ?? '';

        final pdfDoc = pw.Document();
        pdfDoc.addPage(
          pw.MultiPage(
            pageTheme: const pw.PageTheme(
              pageFormat: PdfPageFormat.a4,
              margin: pw.EdgeInsets.all(24),
            ),
            build: (ctx) => [
              pw.Text(title, style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
              if (period.isNotEmpty) pw.Text(period, style: const pw.TextStyle(fontSize: 12)),
              pw.SizedBox(height: 12),
              pw.Table.fromTextArray(
                headers: headers,
                data: rowsRaw.map((r) => (r as List).map((e) => e.toString()).toList()).toList(),
                cellAlignment: pw.Alignment.centerLeft,
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
                cellStyle: const pw.TextStyle(fontSize: 9),
                border: pw.TableBorder.all(color: PdfColors.grey400),
                headerDecoration: const pw.BoxDecoration(color: PdfColors.grey200),
              ),
            ],
          ),
        );

        final bytes = await pdfDoc.save();
        await Printing.sharePdf(bytes: bytes, filename: 'expenses_export_${DateTime.now().millisecondsSinceEpoch}.pdf');
      } catch (e) {
        if (mounted) showSnackBar(loc.listOpsPdfExportFailed('$e'), context, type: "error");
      }
      return;
    }

    final uri = Uri.parse('$apiBase/expenses/export').replace(queryParameters: {
      'format': format,
      'token': spToken,
      'search': _searchController.text.trim(),
      ...exportFilterParams,
    });

    try {
      final response = await http.get(uri, headers: {
        'Authorization': 'Bearer $token',
        'Accept': '*/*',
      });

      if (response.statusCode != 200) {
        if (mounted) showSnackBar(loc.listOpsExportFailedStatus('${response.statusCode}'), context, type: "error");
        return;
      }

      final tmpDir = Directory.systemTemp;
      final file = File('${tmpDir.path}/expenses_export_${DateTime.now().millisecondsSinceEpoch}.csv');
      await file.writeAsBytes(response.bodyBytes);
      await Share.shareXFiles([XFile(file.path)], subject: loc.listOpsExpensesExport);
    } catch (e) {
      if (mounted) showSnackBar(loc.listOpsExportFailed('$e'), context, type: "error");
    }
  }

  Widget _buildReturnSaleSearchAndActionsRow() {
    final loc = AppLocalizations.of(context)!;
    final bool compact = MediaQuery.of(context).size.width < 420;

    Future<void> openAddRefund() async {
      // Web flow: small modal asks sale reference, then opens refund form.
      final prefs = await SharedPreferences.getInstance();
      final serverUrl = prefs.getString(AppKeys.saleproInstallURL) ?? '';
      final spToken = prefs.getString(AppKeys.saleproSetupToken) ?? '';
      final token = prefs.getString(AppKeys.loginKey) ?? '';

      String cleanBase = serverUrl.endsWith('/') ? serverUrl.substring(0, serverUrl.length - 1) : serverUrl;
      final apiBase = cleanBase.endsWith('/api') ? cleanBase : '$cleanBase/api';

      final refController = TextEditingController();
      try {
        final referenceNo = await showDialog<String>(
          context: context,
          barrierColor: Colors.black54,
          builder: (ctx) => Padding(
            // Keep the dialog stable when keyboard opens (avoid layout glitches/overlaps).
            padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
            child: AlertDialog(
              scrollable: true,
              title: Text(loc.listOpsAddRefundDialogTitle),
              content: TextField(
                controller: refController,
                decoration: InputDecoration(
                  labelText: loc.listOpsSaleReference,
                  hintText: loc.listOpsSaleReferenceHint,
                  floatingLabelBehavior: FloatingLabelBehavior.always,
                  border: const OutlineInputBorder(),
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                ),
                autofocus: true,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => Navigator.of(ctx).pop(refController.text.trim()),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: Text(loc.cancel),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.of(ctx).pop(refController.text.trim()),
                  child: Text(loc.listOpsContinue),
                ),
              ],
            ),
          ),
        );

        if (referenceNo == null || referenceNo.trim().isEmpty) return;

        if (!mounted) return;
        await Loading.start(context);
        final uri = Uri.parse('$apiBase/return-sale/resolve-reference')
            .replace(queryParameters: {'token': spToken});

        final resp = await http.post(
          uri,
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({'reference_no': referenceNo.trim()}),
        );
        if (mounted) await Loading.stop(context);

        final body = jsonDecode(resp.body);
        if (resp.statusCode != 200 || body is! Map || body['success'] != true) {
          showSnackBar(
            body is Map ? (body['message']?.toString() ?? loc.listOpsFailedResolveSaleReference) : loc.listOpsFailedResolveSaleReference,
            context,
            type: 'error',
          );
          return;
        }

        final navigateUrl = (body['navigate_url'] ?? '').toString();
        final uriNavigate = Uri.tryParse(navigateUrl);
        final saleId = uriNavigate?.queryParameters['sale_id'];
        if (saleId == null || saleId.isEmpty) {
          showSnackBar(loc.listOpsMissingSaleId, context, type: 'error');
          return;
        }

        final formApiUrl = 'return-sale/create?sale_id=$saleId';
        if (!mounted) return;
        final formTitle = '${loc.add} ${(jsonData?['title'] ?? widget.title ?? '').toString().trim()}'.trim();
        showDialog(
          context: context,
          barrierColor: Colors.black54,
          builder: (ctx) => Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: const EdgeInsets.symmetric(horizontal: 24),
            child: Container(
              width: double.infinity,
              constraints: BoxConstraints(
                maxWidth: 600,
                maxHeight: MediaQuery.of(context).size.height * 0.9,
              ),
              height: MediaQuery.of(context).size.height * 0.9,
              decoration: BoxDecoration(
                color: useThemeMode(context, light: AppColors.white, dark: AppColors.slateSwatch),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.max,
                children: [
                  Expanded(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 600),
                      child: DynamicFormScreen(
                        apiUrl: formApiUrl,
                        title: formTitle,
                        isModal: true,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ).then((_) => fetchData(repeat: true));
      } catch (e) {
        if (mounted) await Loading.stop(context);
        showSnackBar(loc.listOpsAddRefundFailed('$e'), context, type: "error");
      } finally {
        // Don't dispose immediately: dialog exit animation may still rebuild the TextField.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          refController.dispose();
        });
      }
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.kDefaultPadding, 12, AppSpacing.kDefaultPadding, 12),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 44,
              decoration: BoxDecoration(
                color: useThemeMode(context, light: Colors.white, dark: AppColors.slateSwatch),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 12),
                  Icon(Icons.search, color: Colors.grey.shade500, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: loc.listOpsSearchRefunds,
                        hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 14),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                      style: TextStyle(
                        fontSize: 14,
                        color: useThemeMode(context, light: Colors.black87, dark: Colors.white),
                      ),
                      onChanged: (value) {
                        setState(() {});
                        if (_debounce?.isActive ?? false) _debounce!.cancel();
                        _debounce = Timer(const Duration(milliseconds: 700), () {
                          fetchData(repeat: true);
                        });
                      },
                    ),
                  ),
                  if (_searchController.text.isNotEmpty)
                    IconButton(
                      icon: Icon(Icons.close, color: Colors.grey.shade400, size: 18),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {});
                        fetchData(repeat: true);
                      },
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  const SizedBox(width: 8),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),

          // Filter (Date + Warehouse)
          InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () => _showReturnSalesFilterSheet(),
            child: Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: useThemeMode(context, light: Colors.white, dark: AppColors.slateSwatch),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Row(
                children: [
                  const Icon(Icons.filter_list, size: 18),
                  if (!compact) ...[
                    const SizedBox(width: 8),
                    Text(loc.listOpsFilter, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),

          InkWell(
            borderRadius: BorderRadius.circular(10),
            onTapDown: (details) async {
              FocusManager.instance.primaryFocus?.unfocus();
              final overlay = Overlay.of(context).context.findRenderObject() as RenderBox;
              final pos = RelativeRect.fromRect(
                Rect.fromPoints(details.globalPosition, details.globalPosition),
                Offset.zero & overlay.size,
              );

              final selected = await showMenu<String>(
                context: context,
                position: pos,
                items: [
                  PopupMenuItem(value: 'pdf', child: Text(loc.listOpsExportPdfMenu)),
                  PopupMenuItem(value: 'csv', child: Text(loc.listOpsExportCsvMenu)),
                ],
              );

              if (!mounted || selected == null) return;
              await _exportReturnSales(selected);
            },
            child: Container(
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: useThemeMode(context, light: Colors.white, dark: AppColors.slateSwatch),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.download_outlined, size: 18, color: Colors.grey.shade600),
                  if (!compact) ...[
                    const SizedBox(width: 6),
                    Text(loc.listOpsExport, style: TextStyle(fontSize: 14, color: Colors.grey.shade700, fontFamily: 'Public Sans')),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),

          GestureDetector(
            onTap: openAddRefund,
            child: Container(
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: const Color(0xFF2D71F8),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white.withOpacity(0.3), width: 1),
                boxShadow: [
                  const BoxShadow(color: Color(0xFF1F75F6), spreadRadius: 1),
                  const BoxShadow(color: Color(0xFF105AC9), spreadRadius: 2),
                  BoxShadow(color: const Color.fromRGBO(16, 24, 40, 0.05), offset: const Offset(0, 5), blurRadius: 2),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.add, color: Colors.white, size: 18),
                  if (!compact) ...[
                    const SizedBox(width: 8),
                    Text(
                      loc.listOpsAddRefund,
                      style: const TextStyle(
                        fontFamily: 'Public Sans',
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReturnSaleCard({required Map<String, dynamic> row}) {
    final id = row['id'];
    final displayId = row['reference_no'] ?? row['id'] ?? '#$id';
    final customer = stripTags((row['customer'] ?? '').toString());
    final biller = stripTags((row['biller'] ?? '').toString());
    final grandTotal = row['grand_total'] ?? '';
    final dateRaw = (row['created_at'] ?? '').toString();
    final date = dateRaw.isNotEmpty ? dateRaw.split('T').first : '';

    return IntrinsicWidth(
      child: InkWell(
        onTap: () => _showViewBottomSheet(id),
        borderRadius: BorderRadius.circular(12),
        child: Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 44, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      stripTags(displayId.toString()),
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    if (date.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(date, style: TextStyle(fontSize: 12, color: Colors.grey.shade700)),
                    ],
                    if (customer.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(customer, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                    ],
                    if (biller.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(biller, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                    ],
                    if (grandTotal.toString().isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        grandTotal is num ? 'JMD ${grandTotal.toStringAsFixed(2)}' : 'JMD $grandTotal',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                          color: useThemeMode(context, light: getThemeColor(context)?.shade800, dark: getThemeColor(context)?.shade200),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Positioned(
                top: 4,
                right: 4,
                child: PopupMenuButton<String>(
                  icon: Icon(Icons.more_vert, size: 22, color: useThemeMode(context, light: Colors.black87, dark: Colors.white70)),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 40),
                  onSelected: (value) {
                    switch (value) {
                      case 'view':
                        _showViewBottomSheet(id);
                        break;
                      case 'edit':
                        _handleOnTap(id);
                        break;
                      case 'delete':
                        _showDeleteDialog(context, _getDeleteUrlForRow(id));
                        break;
                    }
                  },
                  itemBuilder: (ctx) => const [
                    PopupMenuItem(
                      value: 'view',
                      child: ListTile(
                        leading: Icon(Icons.visibility, size: 20),
                        title: Text('View'),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    PopupMenuItem(
                      value: 'edit',
                      child: ListTile(
                        leading: Icon(Icons.edit, size: 20, color: Colors.blue),
                        title: Text('Edit'),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: ListTile(
                        leading: Icon(Icons.delete, size: 20, color: Colors.red),
                        title: Text('Delete'),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPurchaseCard({required Map<String, dynamic> row}) {
    final id = row['id'];
    final purchaseId = int.tryParse(id?.toString() ?? '');
    final reference = stripTags((row['reference_no'] ?? row['id'] ?? '#$id').toString());
    final supplier = stripTags((row['supplier'] ?? '').toString());
    final date = stripTags((row['date'] ?? '').toString());
    final purchaseStatus = stripTags((row['purchase_status'] ?? '').toString());
    final paymentStatus = stripTags((row['payment_status'] ?? '').toString());
    final grandTotal = stripTags((row['grand_total'] ?? '').toString());
    final due = stripTags((row['due'] ?? '').toString());

    return InkWell(
      onTap: () {
        if (purchaseId != null) {
          _showViewBottomSheet(purchaseId);
        }
      },
      borderRadius: BorderRadius.circular(12),
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 44, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    reference,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  if (supplier.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      supplier,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                    ),
                  ],
                  if (date.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      date,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                    ),
                  ],
                  const Spacer(),
                  if (grandTotal.isNotEmpty)
                    Text(
                      'JMD $grandTotal',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                        color: useThemeMode(
                          context,
                          light: getThemeColor(context)?.shade800,
                          dark: getThemeColor(context)?.shade200,
                        ),
                      ),
                    ),
                  if (due.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      'Due: $due',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                    ),
                  ],
                  if (purchaseStatus.isNotEmpty || paymentStatus.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        if (purchaseStatus.isNotEmpty) _chip(purchaseStatus),
                        if (paymentStatus.isNotEmpty) _chip(paymentStatus),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            Positioned(
              right: 4,
              top: 0,
              child: IconButton(
                icon: const Icon(Icons.more_vert, size: 18),
                onPressed: () => _showActionsBottomSheet(purchaseId ?? id),
              ),
            ),
          ],
        ),
      ),
    );
  }

  int _purchaseCrossAxisCountForWidth(double width) {
    if (width >= 1100) return 4;
    if (width >= 820) return 3;
    if (width >= 520) return 2;
    return 1;
  }

  Widget _chip(String text) {
    final t = text.trim();
    final isNegative = t.toLowerCase().contains('due') ||
        t.toLowerCase().contains('pending') ||
        t.toLowerCase().contains('ordered');
    final bg = isNegative ? Colors.red.shade50 : Colors.green.shade50;
    final fg = isNegative ? Colors.red.shade700 : Colors.green.shade700;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        t,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: fg),
      ),
    );
  }

  Widget _buildPurchaseSearchAndActionsRow() {
    final loc = AppLocalizations.of(context)!;
    final bool compact = MediaQuery.of(context).size.width < 420;
    final defaultRange = _defaultLastYearRange();
    final bool hasActivePurchaseFilters =
        _purchaseWarehouseId != '0' ||
        _purchaseStatus != '0' ||
        _purchasePaymentStatus != '0' ||
        (_effectivePurchaseDateRange.start != defaultRange.start || _effectivePurchaseDateRange.end != defaultRange.end);

    Future<void> openAddPurchase() async {
      final dynamic addUrl = jsonData?['add_url'] ?? '/api/purchases/create-form';
      if (addUrl == null || addUrl.toString().trim().isEmpty) {
        showSnackBar(loc.listOpsAddPurchaseUnavailable, context, type: "error");
        return;
      }

      String cleanAddApiUrl = addUrl.toString();
      if (cleanAddApiUrl.startsWith('/api/')) {
        cleanAddApiUrl = cleanAddApiUrl.substring(4);
      } else if (cleanAddApiUrl.startsWith('api/')) {
        cleanAddApiUrl = cleanAddApiUrl.substring(3);
      }
      // Avoid double slashes when the base URL already ends with '/api/'.
      // Some servers may send add_url like '/purchase/create-form' (no /api prefix).
      if (cleanAddApiUrl.startsWith('/')) {
        cleanAddApiUrl = cleanAddApiUrl.substring(1);
      }

      showDialog(
        context: context,
        barrierColor: Colors.black54,
        builder: (ctx) => Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24),
          child: Container(
            width: double.infinity,
            constraints: BoxConstraints(
              maxWidth: 600,
              maxHeight: MediaQuery.of(context).size.height * 0.9,
            ),
            height: MediaQuery.of(context).size.height * 0.9,
            decoration: BoxDecoration(
              color: useThemeMode(context, light: AppColors.white, dark: AppColors.slateSwatch),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.max,
              children: [
                Expanded(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 600),
                    child: DynamicFormScreen(
                      apiUrl: cleanAddApiUrl,
                      title: loc.addPurchase,
                      isModal: true,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ).then((_) => fetchData(repeat: true));
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.kDefaultPadding, 12, AppSpacing.kDefaultPadding, 12),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 44,
              decoration: BoxDecoration(
                color: useThemeMode(context, light: Colors.white, dark: AppColors.slateSwatch),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 12),
                  Icon(Icons.search, color: Colors.grey.shade500, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: loc.listOpsSearchPurchasesHint,
                        hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 14),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                      style: TextStyle(
                        fontSize: 14,
                        color: useThemeMode(context, light: Colors.black87, dark: Colors.white),
                      ),
                      onChanged: (value) {
                        setState(() {});
                        if (_debounce?.isActive ?? false) _debounce!.cancel();
                        _debounce = Timer(const Duration(milliseconds: 700), () {
                          fetchData(repeat: true);
                        });
                      },
                    ),
                  ),
                  if (_searchController.text.isNotEmpty)
                    IconButton(
                      icon: Icon(Icons.close, color: Colors.grey.shade400, size: 18),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {});
                        fetchData(repeat: true);
                      },
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  const SizedBox(width: 8),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Filter button (purchases)
          InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () {
              FocusManager.instance.primaryFocus?.unfocus();
              _showPurchaseFilterSheet();
            },
            child: Container(
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: useThemeMode(context, light: Colors.white, dark: AppColors.slateSwatch),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Icon(Icons.tune, size: 18, color: Colors.grey.shade600),
                      if (hasActivePurchaseFilters)
                        Positioned(
                          right: -2,
                          top: -2,
                          child: Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: Color(0xFF2D71F8),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                  if (!compact) ...[
                    const SizedBox(width: 6),
                    Text(loc.listOpsFilter, style: TextStyle(fontSize: 14, color: Colors.grey.shade700, fontFamily: 'Public Sans')),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Export dropdown button (purchases)
          InkWell(
            borderRadius: BorderRadius.circular(10),
            onTapDown: (details) async {
              FocusManager.instance.primaryFocus?.unfocus();
              final overlay = Overlay.of(context).context.findRenderObject() as RenderBox;
              final pos = RelativeRect.fromRect(
                Rect.fromPoints(details.globalPosition, details.globalPosition),
                Offset.zero & overlay.size,
              );

              final selected = await showMenu<String>(
                context: context,
                position: pos,
                items: [
                  PopupMenuItem(
                    value: 'pdf',
                    child: Row(children: [
                      const Icon(Icons.picture_as_pdf, color: Colors.red, size: 18),
                      const SizedBox(width: 8),
                      Text(loc.listOpsExportPdf),
                    ]),
                  ),
                  PopupMenuItem(
                    value: 'csv',
                    child: Row(children: [
                      const Icon(Icons.table_chart, color: Color(0xFF1D6F42), size: 18),
                      const SizedBox(width: 8),
                      Text(loc.listOpsExportCsv),
                    ]),
                  ),
                  PopupMenuItem(
                    value: 'xlsx',
                    child: Row(children: [
                      const Icon(Icons.grid_on, color: Color(0xFF1D6F42), size: 18),
                      const SizedBox(width: 8),
                      Text(loc.listOpsExportExcelXlsx),
                    ]),
                  ),
                ],
              );

              if (!mounted || selected == null) return;
              await _exportPurchases(selected);
            },
            child: Container(
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: useThemeMode(context, light: Colors.white, dark: AppColors.slateSwatch),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.download_outlined, size: 18, color: Colors.grey.shade600),
                  if (!compact) ...[
                    const SizedBox(width: 6),
                    Text(loc.listOpsExport, style: TextStyle(fontSize: 14, color: Colors.grey.shade700, fontFamily: 'Public Sans')),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Import button (purchases)
          InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () {
              FocusManager.instance.primaryFocus?.unfocus();
              _showPurchaseImportModal();
            },
            child: Container(
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: useThemeMode(context, light: Colors.white, dark: AppColors.slateSwatch),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.file_upload_outlined, size: 18, color: Colors.grey.shade600),
                  if (!compact) ...[
                    const SizedBox(width: 6),
                    Text(loc.listOpsImport, style: TextStyle(fontSize: 14, color: Colors.grey.shade700, fontFamily: 'Public Sans')),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          InkWell(
            onTap: openAddPurchase,
            borderRadius: BorderRadius.circular(10),
            child: Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: const Color(0xFF2D71F8),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(Icons.add, color: Colors.white, size: 18),
                  if (!compact) ...[
                    const SizedBox(width: 8),
                    Text(
                      loc.addPurchase,
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIncomeSearchAndActionsRow() {
    final loc = AppLocalizations.of(context)!;
    final bool compact = MediaQuery.of(context).size.width < 420;
    final defaultRange = _defaultLastYearRange();
    final bool hasActiveIncomeFilters =
        _incomeWarehouseId != '0' ||
        (_effectiveIncomeDateRange.start != defaultRange.start || _effectiveIncomeDateRange.end != defaultRange.end);

    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.kDefaultPadding, 12, AppSpacing.kDefaultPadding, 12),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 44,
              decoration: BoxDecoration(
                color: useThemeMode(context, light: Colors.white, dark: AppColors.slateSwatch),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 12),
                  Icon(Icons.search, color: Colors.grey.shade500, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: loc.listOpsSearchIncomesHint,
                        hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 14),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                      style: TextStyle(
                        fontSize: 14,
                        color: useThemeMode(context, light: Colors.black87, dark: Colors.white),
                      ),
                      onChanged: (value) {
                        setState(() {});
                        if (_debounce?.isActive ?? false) _debounce!.cancel();
                        _debounce = Timer(const Duration(milliseconds: 700), () {
                          fetchData(repeat: true);
                        });
                      },
                    ),
                  ),
                  if (_searchController.text.isNotEmpty)
                    IconButton(
                      icon: Icon(Icons.close, color: Colors.grey.shade400, size: 18),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {});
                        fetchData(repeat: true);
                      },
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  const SizedBox(width: 8),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () {
              FocusManager.instance.primaryFocus?.unfocus();
              _showIncomeFilterSheet();
            },
            child: Container(
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: useThemeMode(context, light: Colors.white, dark: AppColors.slateSwatch),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Icon(Icons.tune, size: 18, color: Colors.grey.shade600),
                      if (hasActiveIncomeFilters)
                        Positioned(
                          right: -2,
                          top: -2,
                          child: Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: Color(0xFF2D71F8),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                  if (!compact) ...[
                    const SizedBox(width: 6),
                    Text(loc.listOpsFilter, style: TextStyle(fontSize: 14, color: Colors.grey.shade700, fontFamily: 'Public Sans')),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          InkWell(
            borderRadius: BorderRadius.circular(10),
            onTapDown: (details) async {
              FocusManager.instance.primaryFocus?.unfocus();
              final overlay = Overlay.of(context).context.findRenderObject() as RenderBox;
              final pos = RelativeRect.fromRect(
                Rect.fromPoints(details.globalPosition, details.globalPosition),
                Offset.zero & overlay.size,
              );

              final selected = await showMenu<String>(
                context: context,
                position: pos,
                items: [
                  PopupMenuItem(
                    value: 'pdf',
                    child: Row(children: [
                      const Icon(Icons.picture_as_pdf, color: Colors.red, size: 18),
                      const SizedBox(width: 8),
                      Text(loc.listOpsExportPdf),
                    ]),
                  ),
                  PopupMenuItem(
                    value: 'csv',
                    child: Row(children: [
                      const Icon(Icons.table_chart, color: Color(0xFF1D6F42), size: 18),
                      const SizedBox(width: 8),
                      Text(loc.listOpsExportCsv),
                    ]),
                  ),
                  PopupMenuItem(
                    value: 'xlsx',
                    child: Row(children: [
                      const Icon(Icons.grid_on, color: Color(0xFF1D6F42), size: 18),
                      const SizedBox(width: 8),
                      Text(loc.listOpsExportExcelXlsx),
                    ]),
                  ),
                ],
              );

              if (!mounted || selected == null) return;
              await _exportIncomes(selected);
            },
            child: Container(
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: useThemeMode(context, light: Colors.white, dark: AppColors.slateSwatch),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.download_outlined, size: 18, color: Colors.grey.shade600),
                  if (!compact) ...[
                    const SizedBox(width: 6),
                    Text(loc.listOpsExport, style: TextStyle(fontSize: 14, color: Colors.grey.shade700, fontFamily: 'Public Sans')),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () {
              FocusManager.instance.primaryFocus?.unfocus();
              showDialog(
                context: context,
                barrierColor: Colors.black54,
                builder: (ctx) => Dialog(
                  backgroundColor: Colors.transparent,
                  insetPadding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Container(
                    width: double.infinity,
                    constraints: BoxConstraints(
                      maxWidth: 600,
                      maxHeight: MediaQuery.of(context).size.height * 0.9,
                    ),
                    height: MediaQuery.of(context).size.height * 0.9,
                    decoration: BoxDecoration(
                      color: useThemeMode(context, light: AppColors.white, dark: AppColors.slateSwatch),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.max,
                      children: [
                        Expanded(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.all(AppSpacing.kDefaultPadding),
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 600),
                              child: AddIncomeScreen(),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ).then((_) => fetchData(repeat: true));
            },
            child: Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: const Color(0xFF2D71F8),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(Icons.add, color: Colors.white, size: 18),
                  if (!compact) ...[
                    const SizedBox(width: 8),
                    Text(loc.addIncome, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white)),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpenseSearchAndActionsRow() {
    final loc = AppLocalizations.of(context)!;
    final bool compact = MediaQuery.of(context).size.width < 420;
    final defaultRange = _defaultLastYearRange();
    final bool hasActiveExpenseFilters =
        _expenseWarehouseId != '0' ||
        (_effectiveExpenseDateRange.start != defaultRange.start || _effectiveExpenseDateRange.end != defaultRange.end);

    Future<void> openAddExpense() async {
      showDialog(
        context: context,
        barrierColor: Colors.black54,
        builder: (ctx) => Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 24),
          child: Container(
            width: double.infinity,
            constraints: BoxConstraints(
              maxWidth: 600,
              maxHeight: MediaQuery.of(context).size.height * 0.9,
            ),
            height: MediaQuery.of(context).size.height * 0.9,
            decoration: BoxDecoration(
              color: useThemeMode(context, light: AppColors.white, dark: AppColors.slateSwatch),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.max,
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(AppSpacing.kDefaultPadding),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 600),
                      child: AddExpenseScreen(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ).then((_) => fetchData(repeat: true));
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.kDefaultPadding, 12, AppSpacing.kDefaultPadding, 12),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 44,
              decoration: BoxDecoration(
                color: useThemeMode(context, light: Colors.white, dark: AppColors.slateSwatch),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 12),
                  Icon(Icons.search, color: Colors.grey.shade500, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: loc.listOpsSearchExpensesHint,
                        hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 14),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                      style: TextStyle(
                        fontSize: 14,
                        color: useThemeMode(context, light: Colors.black87, dark: Colors.white),
                      ),
                      onChanged: (value) {
                        setState(() {});
                        if (_debounce?.isActive ?? false) _debounce!.cancel();
                        _debounce = Timer(const Duration(milliseconds: 700), () {
                          fetchData(repeat: true);
                        });
                      },
                    ),
                  ),
                  if (_searchController.text.isNotEmpty)
                    IconButton(
                      icon: Icon(Icons.close, color: Colors.grey.shade400, size: 18),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {});
                        fetchData(repeat: true);
                      },
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  const SizedBox(width: 8),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () {
              FocusManager.instance.primaryFocus?.unfocus();
              _showExpenseFilterSheet();
            },
            child: Container(
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: useThemeMode(context, light: Colors.white, dark: AppColors.slateSwatch),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Icon(Icons.tune, size: 18, color: Colors.grey.shade600),
                      if (hasActiveExpenseFilters)
                        Positioned(
                          right: -2,
                          top: -2,
                          child: Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: Color(0xFF2D71F8),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                  if (!compact) ...[
                    const SizedBox(width: 6),
                    Text(loc.listOpsFilter, style: TextStyle(fontSize: 14, color: Colors.grey.shade700, fontFamily: 'Public Sans')),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          InkWell(
            borderRadius: BorderRadius.circular(10),
            onTapDown: (details) async {
              FocusManager.instance.primaryFocus?.unfocus();
              final overlay = Overlay.of(context).context.findRenderObject() as RenderBox;
              final pos = RelativeRect.fromRect(
                Rect.fromPoints(details.globalPosition, details.globalPosition),
                Offset.zero & overlay.size,
              );

              final selected = await showMenu<String>(
                context: context,
                position: pos,
                items: [
                  PopupMenuItem(
                    value: 'pdf',
                    child: Row(children: [
                      const Icon(Icons.picture_as_pdf, color: Colors.red, size: 18),
                      const SizedBox(width: 8),
                      Text(loc.listOpsExportPdf),
                    ]),
                  ),
                  PopupMenuItem(
                    value: 'csv',
                    child: Row(children: [
                      const Icon(Icons.table_chart, color: Color(0xFF1D6F42), size: 18),
                      const SizedBox(width: 8),
                      Text(loc.listOpsExportCsv),
                    ]),
                  ),
                  PopupMenuItem(
                    value: 'xlsx',
                    child: Row(children: [
                      const Icon(Icons.grid_on, color: Color(0xFF1D6F42), size: 18),
                      const SizedBox(width: 8),
                      Text(loc.listOpsExportExcelXlsx),
                    ]),
                  ),
                ],
              );

              if (!mounted || selected == null) return;
              await _exportExpenses(selected);
            },
            child: Container(
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: useThemeMode(context, light: Colors.white, dark: AppColors.slateSwatch),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.download_outlined, size: 18, color: Colors.grey.shade600),
                  if (!compact) ...[
                    const SizedBox(width: 6),
                    Text(loc.listOpsExport, style: TextStyle(fontSize: 14, color: Colors.grey.shade700, fontFamily: 'Public Sans')),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          InkWell(
            onTap: openAddExpense,
            borderRadius: BorderRadius.circular(10),
            child: Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: const Color(0xFF2D71F8),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(Icons.add, color: Colors.white, size: 18),
                  if (!compact) ...[
                    const SizedBox(width: 8),
                    Text(loc.addExpense, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white)),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpenseCategorySearchAndActionsRow() {
    final bool compact = MediaQuery.of(context).size.width < 420;

    Future<void> openAddExpenseCategory() async {
      final nameController = TextEditingController();
      final codeController = TextEditingController();

      await showDialog(
        context: context,
        barrierColor: Colors.black54,
        builder: (dialogCtx) {
          bool saving = false;
          return StatefulBuilder(
            builder: (dialogCtx, setDialogState) {
              Future<void> submit() async {
                final name = nameController.text.trim();
                final code = codeController.text.trim();
                if (name.isEmpty) {
                  showSnackBar('Name is required', context, type: "error");
                  return;
                }
                setDialogState(() => saving = true);
                try {
                  final prefs = await SharedPreferences.getInstance();
                  final serverUrl = prefs.getString(AppKeys.saleproInstallURL) ?? '';
                  final token = prefs.getString(AppKeys.loginKey) ?? '';
                  final spToken = prefs.getString(AppKeys.saleproSetupToken) ?? '';

                  String cleanUrl = serverUrl.endsWith('/') ? serverUrl.substring(0, serverUrl.length - 1) : serverUrl;
                  final apiBase = cleanUrl.endsWith('/api') ? cleanUrl : '$cleanUrl/api';

                  final uri = Uri.parse('$apiBase/expense-categories').replace(queryParameters: {'token': spToken});
                  final resp = await http.post(
                    uri,
                    headers: {
                      'Authorization': 'Bearer $token',
                      'Accept': 'application/json',
                      'Content-Type': 'application/json',
                    },
                    body: jsonEncode({'name': name, if (code.isNotEmpty) 'code': code}),
                  );

                  if (resp.statusCode == 201 || resp.statusCode == 200) {
                    Navigator.pop(dialogCtx);
                    fetchData(repeat: true);
                    return;
                  }

                  String msg = 'Failed (${resp.statusCode})';
                  try {
                    final body = jsonDecode(resp.body);
                    if (body is Map && body['message'] != null) msg = body['message'].toString();
                  } catch (_) {}
                  showSnackBar(msg, context, type: "error");
                } catch (e) {
                  showSnackBar('Failed: $e', context, type: "error");
                } finally {
                  setDialogState(() => saving = false);
                }
              }

              return Dialog(
                backgroundColor: Colors.transparent,
                insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
                child: Container(
                  width: double.infinity,
                  constraints: BoxConstraints(maxWidth: 520, maxHeight: MediaQuery.of(dialogCtx).size.height * 0.70),
                  decoration: BoxDecoration(
                    color: useThemeMode(context, light: Colors.white, dark: AppColors.slateSwatch),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withOpacity(0.20), blurRadius: 24, offset: const Offset(0, 12)),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text('Add Expense Category', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: useThemeMode(context, light: Colors.black87, dark: Colors.white))),
                            const Spacer(),
                            IconButton(
                              icon: const Icon(Icons.close, size: 20),
                              onPressed: saving ? null : () => Navigator.pop(dialogCtx),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        const Divider(height: 1),
                        const SizedBox(height: 12),
                        const Text('Name *', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 8),
                        TextField(
                          controller: nameController,
                          enabled: !saving,
                          decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true),
                        ),
                        const SizedBox(height: 12),
                        const Text('Code', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 8),
                        TextField(
                          controller: codeController,
                          enabled: !saving,
                          decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: saving ? null : () => Navigator.pop(dialogCtx),
                                child: const Text('Cancel'),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: saving ? null : submit,
                                child: saving
                                    ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2))
                                    : const Text('Save'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.kDefaultPadding, 12, AppSpacing.kDefaultPadding, 12),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 44,
              decoration: BoxDecoration(
                color: useThemeMode(context, light: Colors.white, dark: AppColors.slateSwatch),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 12),
                  Icon(Icons.search, color: Colors.grey.shade500, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: "Search categories...",
                        hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 14),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                      style: TextStyle(
                        fontSize: 14,
                        color: useThemeMode(context, light: Colors.black87, dark: Colors.white),
                      ),
                      onChanged: (value) {
                        setState(() {});
                        if (_debounce?.isActive ?? false) _debounce!.cancel();
                        _debounce = Timer(const Duration(milliseconds: 700), () {
                          fetchData(repeat: true);
                        });
                      },
                    ),
                  ),
                  if (_searchController.text.isNotEmpty)
                    IconButton(
                      icon: Icon(Icons.close, color: Colors.grey.shade400, size: 18),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {});
                        fetchData(repeat: true);
                      },
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  const SizedBox(width: 8),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          InkWell(
            onTap: openAddExpenseCategory,
            borderRadius: BorderRadius.circular(10),
            child: Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: const Color(0xFF2D71F8),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(Icons.add, color: Colors.white, size: 18),
                  if (!compact) ...[
                    const SizedBox(width: 8),
                    const Text("Add Category", style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white)),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIncomeCategorySearchAndActionsRow() {
    final bool compact = MediaQuery.of(context).size.width < 420;

    Future<void> openAddIncomeCategory() async {
      final nameController = TextEditingController();
      final codeController = TextEditingController();

      await showDialog(
        context: context,
        barrierColor: Colors.black54,
        builder: (dialogCtx) {
          bool saving = false;
          return StatefulBuilder(
            builder: (dialogCtx, setDialogState) {
              Future<void> submit() async {
                final name = nameController.text.trim();
                final code = codeController.text.trim();
                if (name.isEmpty) {
                  showSnackBar('Name is required', context, type: "error");
                  return;
                }
                setDialogState(() => saving = true);
                try {
                  final prefs = await SharedPreferences.getInstance();
                  final serverUrl = prefs.getString(AppKeys.saleproInstallURL) ?? '';
                  final token = prefs.getString(AppKeys.loginKey) ?? '';
                  final spToken = prefs.getString(AppKeys.saleproSetupToken) ?? '';

                  String cleanUrl = serverUrl.endsWith('/') ? serverUrl.substring(0, serverUrl.length - 1) : serverUrl;
                  final apiBase = cleanUrl.endsWith('/api') ? cleanUrl : '$cleanUrl/api';

                  final uri = Uri.parse('$apiBase/income-categories').replace(queryParameters: {'token': spToken});
                  final resp = await http.post(
                    uri,
                    headers: {
                      'Authorization': 'Bearer $token',
                      'Accept': 'application/json',
                      'Content-Type': 'application/json',
                    },
                    body: jsonEncode({'name': name, if (code.isNotEmpty) 'code': code}),
                  );

                  if (resp.statusCode == 201 || resp.statusCode == 200) {
                    Navigator.pop(dialogCtx);
                    fetchData(repeat: true);
                    return;
                  }

                  String msg = 'Failed (${resp.statusCode})';
                  try {
                    final body = jsonDecode(resp.body);
                    if (body is Map && body['message'] != null) msg = body['message'].toString();
                  } catch (_) {}
                  showSnackBar(msg, context, type: "error");
                } catch (e) {
                  showSnackBar('Failed: $e', context, type: "error");
                } finally {
                  setDialogState(() => saving = false);
                }
              }

              return Dialog(
                backgroundColor: Colors.transparent,
                insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
                child: Container(
                  width: double.infinity,
                  constraints: BoxConstraints(maxWidth: 520, maxHeight: MediaQuery.of(dialogCtx).size.height * 0.70),
                  decoration: BoxDecoration(
                    color: useThemeMode(context, light: Colors.white, dark: AppColors.slateSwatch),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withOpacity(0.20), blurRadius: 24, offset: const Offset(0, 12)),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text('Add Income Category', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: useThemeMode(context, light: Colors.black87, dark: Colors.white))),
                            const Spacer(),
                            IconButton(
                              icon: const Icon(Icons.close, size: 20),
                              onPressed: saving ? null : () => Navigator.pop(dialogCtx),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        const Divider(height: 1),
                        const SizedBox(height: 12),
                        const Text('Name *', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 8),
                        TextField(
                          controller: nameController,
                          enabled: !saving,
                          decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true),
                        ),
                        const SizedBox(height: 12),
                        const Text('Code', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 8),
                        TextField(
                          controller: codeController,
                          enabled: !saving,
                          decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: saving ? null : () => Navigator.pop(dialogCtx),
                                child: const Text('Cancel'),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: saving ? null : submit,
                                child: saving
                                    ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2))
                                    : const Text('Save'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.kDefaultPadding, 12, AppSpacing.kDefaultPadding, 12),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 44,
              decoration: BoxDecoration(
                color: useThemeMode(context, light: Colors.white, dark: AppColors.slateSwatch),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 12),
                  Icon(Icons.search, color: Colors.grey.shade500, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: "Search categories...",
                        hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 14),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                      style: TextStyle(
                        fontSize: 14,
                        color: useThemeMode(context, light: Colors.black87, dark: Colors.white),
                      ),
                      onChanged: (value) {
                        setState(() {});
                        if (_debounce?.isActive ?? false) _debounce!.cancel();
                        _debounce = Timer(const Duration(milliseconds: 700), () {
                          fetchData(repeat: true);
                        });
                      },
                    ),
                  ),
                  if (_searchController.text.isNotEmpty)
                    IconButton(
                      icon: Icon(Icons.close, color: Colors.grey.shade400, size: 18),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {});
                        fetchData(repeat: true);
                      },
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  const SizedBox(width: 8),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          InkWell(
            onTap: openAddIncomeCategory,
            borderRadius: BorderRadius.circular(10),
            child: Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: const Color(0xFF2D71F8),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(Icons.add, color: Colors.white, size: 18),
                  if (!compact) ...[
                    const SizedBox(width: 8),
                    const Text("Add Category", style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white)),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPurchaseCardsView(ScrollController controller) {
    final rows = (jsonData!['rows'] as List?) ?? [];
    final width = MediaQuery.of(context).size.width;
    final crossAxisCount = _purchaseCrossAxisCountForWidth(width);

    return CustomScrollView(
      controller: controller,
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(child: _buildPurchaseSearchAndActionsRow()),
        if (_isPurchaseFilterApplying || _isSearchLoading)
          const SliverToBoxAdapter(
            child: LinearProgressIndicator(minHeight: 2),
          ),
        if (rows.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: _buildEmptyStateMessage(),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.kDefaultPadding * 0.75,
              0,
              AppSpacing.kDefaultPadding * 0.75,
              AppSpacing.kDefaultPadding,
            ),
            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final row = rows[index] as Map<String, dynamic>;
                  return _buildPurchaseCard(row: row);
                },
                childCount: rows.length,
              ),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                mainAxisExtent: 160,
              ),
            ),
          ),
        SliverToBoxAdapter(child: _buildPaginationBar()),
      ],
    );
  }

  Widget _buildReturnSaleCardsView(ScrollController controller) {
    final rows = (jsonData!['rows'] as List?) ?? [];

    return CustomScrollView(
      controller: controller,
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(child: _buildReturnSaleSearchAndActionsRow()),
        if (rows.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: _buildEmptyStateMessage(),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.kDefaultPadding * 0.75,
              0,
              AppSpacing.kDefaultPadding * 0.75,
              AppSpacing.kDefaultPadding,
            ),
            sliver: SliverToBoxAdapter(
              child: Wrap(
                spacing: 10,
                runSpacing: 10,
                alignment: WrapAlignment.start,
                runAlignment: WrapAlignment.start,
                crossAxisAlignment: WrapCrossAlignment.start,
                children: [
                  for (final row in rows) _buildReturnSaleCard(row: row as Map<String, dynamic>),
                ],
              ),
            ),
          ),
        SliverToBoxAdapter(child: _buildPaginationBar()),
      ],
    );
  }

  Widget _buildCouponSearchAndActionsRow() {
    final loc = AppLocalizations.of(context)!;
    final bool compact = MediaQuery.of(context).size.width < 420;

    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.kDefaultPadding, 12, AppSpacing.kDefaultPadding, 12),
      child: Row(
        children: [
          // Search field
          Expanded(
            child: Container(
              height: 44,
              decoration: BoxDecoration(
                color: useThemeMode(context, light: Colors.white, dark: AppColors.slateSwatch),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 12),
                  Icon(Icons.search, color: Colors.grey.shade500, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: loc.listOpsSearchCoupons,
                        hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 14),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                      style: TextStyle(
                        fontSize: 14,
                        color: useThemeMode(context, light: Colors.black87, dark: Colors.white),
                      ),
                      onChanged: (value) {
                        setState(() {});
                        if (_debounce?.isActive ?? false) _debounce!.cancel();
                        _debounce = Timer(const Duration(milliseconds: 700), () {
                          fetchData(repeat: true);
                        });
                      },
                    ),
                  ),
                  if (_searchController.text.isNotEmpty)
                    IconButton(
                      icon: Icon(Icons.close, color: Colors.grey.shade400, size: 18),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {});
                        fetchData(repeat: true);
                      },
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  const SizedBox(width: 8),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),

          // Export button
          InkWell(
            borderRadius: BorderRadius.circular(10),
            onTapDown: (details) async {
              FocusManager.instance.primaryFocus?.unfocus();
              final overlay = Overlay.of(context).context.findRenderObject() as RenderBox;
              final pos = RelativeRect.fromRect(
                Rect.fromPoints(details.globalPosition, details.globalPosition),
                Offset.zero & overlay.size,
              );

              final selected = await showMenu<String>(
                context: context,
                position: pos,
                items: [
                  PopupMenuItem(value: 'pdf', child: Text(loc.listOpsExportPdfMenu)),
                  PopupMenuItem(value: 'csv', child: Text(loc.listOpsExportCsvMenu)),
                  PopupMenuItem(value: 'xlsx', child: Text(loc.listOpsExportExcelCsvMenu)),
                ],
              );

              if (!mounted || selected == null) return;
              await _exportCoupons(selected);
            },
            child: Container(
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: useThemeMode(context, light: Colors.white, dark: AppColors.slateSwatch),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.download_outlined, size: 18, color: Colors.grey.shade600),
                  if (!compact) ...[
                    const SizedBox(width: 6),
                    Text(loc.listOpsExport, style: TextStyle(fontSize: 14, color: Colors.grey.shade700, fontFamily: 'Public Sans')),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),

          // Add Coupon button
          GestureDetector(
            onTap: () {
              showDialog(
                context: context,
                barrierColor: Colors.black54,
                builder: (ctx) => Dialog(
                  backgroundColor: Colors.transparent,
                  insetPadding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Container(
                    width: double.infinity,
                    constraints: BoxConstraints(
                      maxWidth: 600,
                      maxHeight: MediaQuery.of(context).size.height * 0.9,
                    ),
                    height: MediaQuery.of(context).size.height * 0.9,
                    decoration: BoxDecoration(
                      color: useThemeMode(context, light: AppColors.white, dark: AppColors.slateSwatch),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.max,
                      children: [
                        Expanded(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.all(AppSpacing.kDefaultPadding),
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 600),
                              child: AddCouponScreen(),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ).then((_) => fetchData(repeat: true));
            },
            child: Container(
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: const Color(0xFF2D71F8),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white.withOpacity(0.3), width: 1),
                boxShadow: [
                  const BoxShadow(color: Color(0xFF1F75F6), spreadRadius: 1),
                  const BoxShadow(color: Color(0xFF105AC9), spreadRadius: 2),
                  BoxShadow(color: const Color.fromRGBO(16, 24, 40, 0.05), offset: const Offset(0, 5), blurRadius: 2),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.add, color: Colors.white, size: 18),
                  if (!compact) ...[
                    const SizedBox(width: 8),
                    Text(
                      loc.addCoupon,
                      style: const TextStyle(
                        fontFamily: 'Public Sans',
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCouponCard({required Map<String, dynamic> row}) {
    final id = row['id'];
    final code = stripTags((row['code'] ?? row['name'] ?? row['id'] ?? '').toString());
    final type = stripTags((row['type'] ?? '').toString());
    final amount = (row['amount'] ?? '').toString();
    final minAmount = (row['minimum_amount'] ?? '').toString();
    final qty = (row['quantity'] ?? '').toString();
    final used = (row['used'] ?? '').toString();
    final expiry = (row['expired_date'] ?? '').toString();
    final active = row['is_active'];

    return IntrinsicWidth(
      child: InkWell(
        onTap: () => _showViewBottomSheet(id),
        borderRadius: BorderRadius.circular(12),
        child: Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 44, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      code.isEmpty ? 'Coupon #$id' : code,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    if (type.isNotEmpty || amount.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        [type, amount.isNotEmpty ? '\$$amount' : ''].where((e) => e.isNotEmpty).join(' - '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                      ),
                    ],
                    if (minAmount.isNotEmpty && minAmount != '0') ...[
                      const SizedBox(height: 2),
                      Text('Min: \$$minAmount', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                    ],
                    if (qty.isNotEmpty || used.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        (qty.isNotEmpty && used.isNotEmpty) ? '$used/$qty used' : (qty.isNotEmpty ? 'Qty: $qty' : 'Used: $used'),
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                      ),
                    ],
                    if (expiry.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text('Expires: $expiry', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                    ],
                    if (active != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        (active == true || active.toString() == '1') ? 'Active' : 'Inactive',
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                      ),
                    ],
                  ],
                ),
              ),
              Positioned(
                top: 4,
                right: 4,
                child: PopupMenuButton<String>(
                  icon: Icon(
                    Icons.more_vert,
                    size: 22,
                    color: useThemeMode(context, light: Colors.black87, dark: Colors.white70),
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 40),
                  onSelected: (value) {
                    switch (value) {
                      case 'view':
                        _showViewBottomSheet(id);
                        break;
                      case 'edit':
                        _handleOnTap(id);
                        break;
                      case 'delete':
                        _showDeleteDialog(context, _getDeleteUrlForRow(id));
                        break;
                    }
                  },
                  itemBuilder: (ctx) => const [
                    PopupMenuItem(
                      value: 'view',
                      child: ListTile(
                        leading: Icon(Icons.visibility, size: 20),
                        title: Text('View'),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    PopupMenuItem(
                      value: 'edit',
                      child: ListTile(
                        leading: Icon(Icons.edit, size: 20, color: Colors.blue),
                        title: Text('Edit'),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: ListTile(
                        leading: Icon(Icons.delete, size: 20, color: Colors.red),
                        title: Text('Delete'),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCouponCardsView(ScrollController controller) {
    final rows = (jsonData!['rows'] as List?) ?? [];

    return CustomScrollView(
      controller: controller,
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(child: _buildCouponSearchAndActionsRow()),
        if (rows.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: _buildEmptyStateMessage(),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.kDefaultPadding * 0.75,
              0,
              AppSpacing.kDefaultPadding * 0.75,
              AppSpacing.kDefaultPadding,
            ),
            sliver: SliverToBoxAdapter(
              child: Wrap(
                spacing: 10,
                runSpacing: 10,
                alignment: WrapAlignment.start,
                runAlignment: WrapAlignment.start,
                crossAxisAlignment: WrapCrossAlignment.start,
                children: [
                  for (final row in rows) _buildCouponCard(row: row as Map<String, dynamic>),
                ],
              ),
            ),
          ),
        SliverToBoxAdapter(child: _buildPaginationBar()),
      ],
    );
  }

  Widget _buildEmployeeCard({required Map<String, dynamic> row, required String serverUrl}) {
    final loc = AppLocalizations.of(context)!;
    final id = row['id'];
    final name = stripTags((row['name'] ?? '').toString());
    final email = stripTags((row['email'] ?? '').toString());
    final phone = stripTags((row['phone_number'] ?? row['phone'] ?? '').toString());
    final department = stripTags((row['department'] ?? row['department_name'] ?? '').toString());
    final designation = stripTags((row['designation'] ?? '').toString());
    final employeeId = stripTags((row['employee_id'] ?? '').toString());

    // Extract employee image URL (API returns full URL or filename)
    String? imageUrl;
    if (row['image'] != null) {
      final imageValue = row['image'].toString().trim();
      if (imageValue.isNotEmpty &&
          imageValue != 'null' &&
          (imageValue.startsWith('http://') || imageValue.startsWith('https://'))) {
        imageUrl = imageValue;
      } else if (imageValue.isNotEmpty && imageValue != 'null' && !imageValue.contains('<')) {
        String cleanServerUrl = serverUrl.endsWith('/') ? serverUrl.substring(0, serverUrl.length - 1) : serverUrl;
        if (cleanServerUrl.endsWith('/api')) {
          cleanServerUrl = cleanServerUrl.substring(0, cleanServerUrl.length - 4);
        }
        imageUrl = '$cleanServerUrl/images/employee/$imageValue';
      }
      if (imageUrl == null) {
        imageUrl = extractImageUrl(row['image'].toString(), serverUrl);
      }
    }

    return InkWell(
      onTap: () {
        // Show view modal instead of trying to edit
        _showViewBottomSheet(id);
      },
      borderRadius: BorderRadius.circular(12),
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Avatar Image
                  Container(
                    width: 50,
                    height: 50,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: getThemeColor(context)?.shade100,
                      ),
                      child: ClipOval(
                        child: imageUrl != null
                            ? Image.network(
                                imageUrl,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) {
                                  return Icon(
                                    Icons.person,
                                    size: 32,
                                    color: getThemeColor(context)?.shade400,
                                  );
                                },
                                loadingBuilder: (_, child, loadingProgress) {
                                  if (loadingProgress == null) return child;
                                  return Center(
                                    child: SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        value: loadingProgress.expectedTotalBytes != null
                                            ? loadingProgress.cumulativeBytesLoaded /
                                                loadingProgress.expectedTotalBytes!
                                            : null,
                                      ),
                                    ),
                                  );
                                },
                              )
                            : Icon(
                                Icons.person,
                                size: 32,
                                color: getThemeColor(context)?.shade400,
                              ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Employee Details
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(right: 32),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              name.isNotEmpty ? name : loc.hrmEmployeeNumber('$id'),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            if (employeeId.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                loc.hrmEmployeeIdLine(employeeId),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade700,
                                ),
                              ),
                            ],
                            if (department.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                department,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                            if (designation.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                designation,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                            if (email.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                email,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: useThemeMode(
                                    context,
                                    light: getThemeColor(context)?.shade700,
                                    dark: getThemeColor(context)?.shade300,
                                  ),
                                ),
                              ),
                            ],
                            if (phone.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                phone,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                top: 4,
                right: 4,
                child: PopupMenuButton<String>(
                  icon: Icon(
                    Icons.more_vert,
                    size: 22,
                    color: useThemeMode(
                      context,
                      light: Colors.black87,
                      dark: Colors.white70,
                    ),
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 40),
                  onSelected: (value) {
                    switch (value) {
                      case 'view':
                        _showViewBottomSheet(id);
                        break;
                      case 'edit':
                        // Use custom edit modal for employees to avoid DynamicFormScreen rebuild issues
                        if (widget.apiUrl.toLowerCase().contains('employee-data')) {
                          _showEmployeeEditBottomSheet(id);
                        } else {
                          _handleOnTap(id);
                        }
                        break;
                      case 'delete':
                        _showDeleteDialog(context, _getDeleteUrlForRow(id));
                        break;
                    }
                  },
                  itemBuilder: (ctx) => [
                    const PopupMenuItem(
                      value: 'view',
                      child: ListTile(
                        leading: Icon(Icons.visibility, size: 20),
                        title: Text('View Details'),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'edit',
                      child: ListTile(
                        leading: Icon(Icons.edit, size: 20, color: Colors.blue),
                        title: Text('Edit'),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: ListTile(
                        leading: Icon(Icons.delete, size: 20, color: Colors.red),
                        title: Text('Delete'),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ],
                ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmployeeCardsView(ScrollController controller) {
    final rows = (jsonData!['rows'] as List?) ?? [];

    return FutureBuilder<String>(
      future: _getServerUrl(),
      builder: (context, snapshot) {
        final serverUrl = snapshot.data ?? '';
        final width = MediaQuery.of(context).size.width;
        // Responsive grid: 4 columns on large screens, 3 on medium, 2 on small
        final crossAxisCount = width > 1200 ? 4 : (width > 800 ? 3 : 2);

        return CustomScrollView(
          controller: controller,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            if (rows.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 32),
                  child: _buildEmptyStateMessage(),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.kDefaultPadding * 0.75),
                sliver: SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    childAspectRatio: 2.8, // Width:Height ratio for horizontal cards
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final row = rows[index] as Map<String, dynamic>;
                      return _buildEmployeeCard(
                        row: row,
                        serverUrl: serverUrl,
                      );
                    },
                    childCount: rows.length,
                  ),
                ),
              ),
            SliverToBoxAdapter(child: _buildPaginationBar()),
          ],
        );
      },
    );
  }

  /// Extracts title, subtitle, and image URL from a row based on current apiUrl context.
  /// Reused by both _buildListView and _buildGenericCardsView.
  Map<String, String?> _extractRowInfo(Map<String, dynamic> row, String serverUrl) {
    final loc = AppLocalizations.of(context)!;
    final apiLower = widget.apiUrl.toLowerCase();
    final id = row['id'] ?? '';
    String title = 'Item #$id';
    String subtitle = '';
    String? imageUrl;

    // --- Title & Subtitle ---
    if (apiLower.contains('customer')) {
      if (row['customer_details'] != null) {
        final lines = row['customer_details'].toString().split(RegExp(r'<br\s*/?>', caseSensitive: false));
        title = lines.isNotEmpty && lines[0].trim().isNotEmpty ? stripTags(lines[0].trim()) : stripTags(row['customer_details'].toString());
      } else if (row['name'] != null) {
        title = stripTags(row['name'].toString());
      }
      if (row['customer_group'] != null) subtitle = stripTags(row['customer_group'].toString());
    } else if (apiLower.contains('supplier')) {
      if (row['name'] != null) title = stripTags(row['name'].toString());
      if (row['company_name'] != null && row['company_name'].toString().isNotEmpty) subtitle = stripTags(row['company_name'].toString());
    } else if (apiLower.contains('employee')) {
      if (row['name'] != null) title = stripTags(row['name'].toString());
      if (row['department_name'] != null && row['department_name'].toString().isNotEmpty) {
        subtitle = stripTags(row['department_name'].toString());
      } else if (row['staff_id'] != null && row['staff_id'].toString().isNotEmpty) {
        subtitle = loc.hrmStaffIdLine(stripTags(row['staff_id'].toString()));
      }
    } else if (apiLower.contains('payroll')) {
      if (row['reference_no'] != null) title = stripTags(row['reference_no'].toString());
      if (row['employee_name'] != null && row['employee_name'].toString().isNotEmpty) subtitle = stripTags(row['employee_name'].toString());
      if (row['amount'] != null) {
        final a = row['amount'].toString();
        subtitle = subtitle.isNotEmpty ? '$subtitle - \$$a' : '\$$a';
      }
    } else if (apiLower.contains('categor')) {
      if (row['name'] != null) title = stripTags(row['name'].toString());
      if (row['parent_name'] != null && row['parent_name'].toString().isNotEmpty) {
        subtitle = loc.catalogParentLine(stripTags(row['parent_name'].toString()));
      } else if (row['number_of_products'] != null) {
        subtitle = loc.catalogCategoryProductCount('${row['number_of_products']}');
      }
    } else if (apiLower.contains('transfer') && !apiLower.contains('money-transfer')) {
      if (row['reference_no'] != null) title = stripTags(row['reference_no'].toString());
      if (row['from_warehouse'] != null && row['to_warehouse'] != null) {
        subtitle = '${stripTags(row['from_warehouse'].toString())} → ${stripTags(row['to_warehouse'].toString())}';
      }
      if (row['status'] != null && row['status'].toString().isNotEmpty) {
        final s = stripTags(row['status'].toString());
        subtitle = subtitle.isNotEmpty ? '$subtitle • $s' : s;
      }
    } else if (apiLower.contains('adjustment')) {
      if (row['reference_no'] != null) title = stripTags(row['reference_no'].toString());
      if (row['warehouse_name'] != null && row['warehouse_name'].toString().isNotEmpty) subtitle = stripTags(row['warehouse_name'].toString());
      if (row['total_qty'] != null) {
        final q = row['total_qty'].toString();
        subtitle = subtitle.isNotEmpty ? '$subtitle • $q items' : '$q items';
      }
    } else if (apiLower.contains('coupon')) {
      if (row['code'] != null) title = stripTags(row['code'].toString());
      if (row['type'] != null && row['amount'] != null) subtitle = '${stripTags(row['type'].toString())} - \$${row['amount']}';
      if (row['used'] != null && row['quantity'] != null) {
        final u = '${row['used']}/${row['quantity']} used';
        subtitle = subtitle.isNotEmpty ? '$subtitle • $u' : u;
      }
    } else if (apiLower.contains('return-sale')) {
      if (row['reference_no'] != null) title = stripTags(row['reference_no'].toString());
      if (row['customer'] != null && row['customer'].toString().isNotEmpty) subtitle = stripTags(row['customer'].toString());
      if (row['grand_total'] != null) {
        final t = row['grand_total'].toString();
        subtitle = subtitle.isNotEmpty ? '$subtitle • \$$t' : '\$$t';
      }
    } else if (apiLower.contains('return-purchase')) {
      if (row['reference_no'] != null) title = stripTags(row['reference_no'].toString());
      if (row['supplier'] != null && row['supplier'].toString().isNotEmpty) subtitle = stripTags(row['supplier'].toString());
      if (row['grand_total'] != null) {
        final t = row['grand_total'].toString();
        subtitle = subtitle.isNotEmpty ? '$subtitle • \$$t' : '\$$t';
      }
    } else if (apiLower.contains('income')) {
      if (row['reference_no'] != null) title = stripTags(row['reference_no'].toString());
      if (row['category_name'] != null && row['category_name'].toString().isNotEmpty) subtitle = stripTags(row['category_name'].toString());
      if (row['amount'] != null) {
        final a = row['amount'].toString();
        subtitle = subtitle.isNotEmpty ? '$subtitle • \$$a' : '\$$a';
      }
    } else if (apiLower.contains('expense')) {
      if (row['reference_no'] != null) title = stripTags(row['reference_no'].toString());
      if (row['category_name'] != null && row['category_name'].toString().isNotEmpty) subtitle = stripTags(row['category_name'].toString());
      if (row['amount'] != null) {
        final a = row['amount'].toString();
        subtitle = subtitle.isNotEmpty ? '$subtitle • \$$a' : '\$$a';
      }
    } else if (apiLower.contains('money-transfer')) {
      if (row['reference_no'] != null) title = stripTags(row['reference_no'].toString());
      final from = row['from_account_name'] != null ? stripTags(row['from_account_name'].toString()) : '?';
      final to = row['to_account_name'] != null ? stripTags(row['to_account_name'].toString()) : '?';
      subtitle = '$from → $to';
      if (row['amount'] != null) {
        final a = row['amount'].toString();
        subtitle = '$subtitle • \$$a';
      }
    } else if (apiLower.contains('tax')) {
      if (row['name'] != null) title = stripTags(row['name'].toString());
      if (row['rate'] != null) subtitle = '${row['rate']}%';
    } else if (apiLower.contains('account')) {
      if (row['name'] != null) title = stripTags(row['name'].toString());
      if (row['account_no'] != null && row['account_no'].toString().isNotEmpty) subtitle = 'A/C: ${stripTags(row['account_no'].toString())}';
      if (row['total_balance'] != null) {
        final b = row['total_balance'].toString();
        subtitle = subtitle.isNotEmpty ? '$subtitle • \$$b' : '\$$b';
      }
    } else if (apiLower.contains('wallet')) {
      if (row['reference'] != null) title = stripTags(row['reference'].toString());
      if (row['description'] != null && row['description'].toString().isNotEmpty) subtitle = stripTags(row['description'].toString());
      if (row['amount'] != null) {
        final a = row['amount'].toString();
        subtitle = subtitle.isNotEmpty ? '$subtitle • \$$a' : '\$$a';
        if (row['status'] != null && row['status'].toString().isNotEmpty) {
          subtitle = '$subtitle • ${row['status']}';
        }
      }
    } else if (apiLower.contains('purchase') && !apiLower.contains('return')) {
      if (row['reference_no'] != null) title = stripTags(row['reference_no'].toString());
      if (row['supplier'] != null && row['supplier'].toString().isNotEmpty) subtitle = stripTags(row['supplier'].toString());
      if (row['grand_total'] != null) {
        final t = row['grand_total'].toString();
        subtitle = subtitle.isNotEmpty ? '$subtitle • \$$t' : '\$$t';
      }
    } else {
      final titleKeys = ['reference_no', 'name', 'date', 'reference'];
      for (var key in titleKeys) {
        if (row[key] != null && row[key].toString().isNotEmpty) {
          title = stripTags(row[key].toString());
          break;
        }
      }
      final subtitleKeys = ['customer', 'biller', 'supplier', 'category'];
      for (var key in subtitleKeys) {
        if (row[key] != null && row[key].toString().isNotEmpty) {
          subtitle = stripTags(row[key].toString());
          break;
        }
      }
    }

    // --- Image URL ---
    if (apiLower.contains('employee') && row['image'] != null) {
      final iv = row['image'].toString().trim();
      if (iv.isNotEmpty && iv != 'null' && (iv.startsWith('http://') || iv.startsWith('https://'))) {
        imageUrl = iv;
      } else if (iv.isNotEmpty && iv != 'null' && !iv.contains('<')) {
        String cs = serverUrl.endsWith('/') ? serverUrl.substring(0, serverUrl.length - 1) : serverUrl;
        if (cs.endsWith('/api')) cs = cs.substring(0, cs.length - 4);
        imageUrl = '$cs/images/employee/$iv';
      }
    }
    if (imageUrl == null && apiLower.contains('categor') && row['image'] != null) {
      final iv = row['image'].toString().trim();
      if (iv.isNotEmpty && iv != 'null' && (iv.startsWith('http://') || iv.startsWith('https://'))) imageUrl = iv;
    }
    if (imageUrl == null && apiLower.contains('supplier') && row['image'] != null) {
      final iv = row['image'].toString().trim();
      if (iv.isNotEmpty && iv != 'null' && (iv.startsWith('http://') || iv.startsWith('https://'))) {
        imageUrl = iv;
      } else if (iv.isNotEmpty && iv != 'null' && !iv.contains('<')) {
        String cs = serverUrl.endsWith('/') ? serverUrl.substring(0, serverUrl.length - 1) : serverUrl;
        if (cs.endsWith('/api')) cs = cs.substring(0, cs.length - 4);
        imageUrl = '$cs/images/supplier/$iv';
      }
    }
    if (imageUrl == null && row['image'] != null) imageUrl = extractImageUrl(row['image'].toString(), serverUrl);
    if (imageUrl == null && row['name'] != null && row['name'].toString().contains('<img')) {
      imageUrl = extractImageUrl(row['name'].toString(), serverUrl);
    }

    // Clean title from HTML
    if (row['name'] != null && row['name'].toString().contains('<')) {
      final nameValue = row['name'].toString();
      final textMatch = RegExp(r'<span[^>]*>([^<]+)</span>').firstMatch(nameValue);
      if (textMatch != null) {
        title = textMatch.group(1)?.trim() ?? title;
      } else {
        title = stripTags(nameValue);
      }
    }

    return {'title': title, 'subtitle': subtitle, 'imageUrl': imageUrl};
  }

  /// Generic landscape card grid view that works for any DataTableScreen.
  /// Shows each row as a card with title, subtitle, image, and action menu.
  Widget _buildGenericCardsView(ScrollController controller) {
    final rows = (jsonData!['rows'] as List?) ?? [];
    final columns = (jsonData!['columns'] as List?) ?? [];

    return FutureBuilder<String>(
      future: _getServerUrl(),
      builder: (context, snapshot) {
        final serverUrl = snapshot.data ?? '';
        final width = MediaQuery.of(context).size.width;
        final crossAxisCount = width > 1200 ? 4 : (width > 800 ? 3 : 2);

        if (rows.isEmpty) {
          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: _buildEmptyStateMessage(),
            ),
          );
        }

        return CustomScrollView(
          controller: controller,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.all(AppSpacing.kDefaultPadding * 0.75),
              sliver: SliverGrid(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  childAspectRatio: 2.8,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final row = rows[index] as Map<String, dynamic>;
                    final id = row['id'] ?? index;
                    final info = _extractRowInfo(row, serverUrl);
                    final title = info['title'] ?? 'Item #$id';
                    final subtitle = info['subtitle'] ?? '';
                    final imageUrl = info['imageUrl'];
                    final isCustomerScreen = widget.apiUrl.toLowerCase().contains('customer');

                    return Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => _showViewBottomSheet(id),
                        child: Stack(
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(12),
                              child: Row(
                                children: [
                                  if (!isCustomerScreen) ...[
                                    // Avatar / Image (hidden for customers)
                                    Container(
                                      width: 50,
                                      height: 50,
                                      decoration: BoxDecoration(
                                        color: useThemeMode(context,
                                            light: getThemeColor(context)?.shade100,
                                            dark: getThemeColor(context)?.shade900),
                                        shape: BoxShape.circle,
                                      ),
                                      child: ClipOval(
                                        child: imageUrl != null
                                            ? Image.network(
                                                imageUrl,
                                                width: 50,
                                                height: 50,
                                                fit: BoxFit.cover,
                                                errorBuilder: (_, __, ___) => Icon(
                                                  Icons.description,
                                                  color: useThemeMode(context,
                                                      light: getThemeColor(context)?.shade700,
                                                      dark: getThemeColor(context)?.shade300),
                                                  size: 24,
                                                ),
                                              )
                                            : Icon(
                                                Icons.description,
                                                color: useThemeMode(context,
                                                    light: getThemeColor(context)?.shade700,
                                                    dark: getThemeColor(context)?.shade300),
                                                size: 24,
                                              ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                  ],
                                  // Title & Subtitle
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          title,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        if (subtitle.isNotEmpty) ...[
                                          const SizedBox(height: 4),
                                          Text(
                                            subtitle,
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: useThemeMode(context,
                                                  light: Colors.grey.shade600,
                                                  dark: Colors.grey.shade400),
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                        // Show extra data fields from columns (up to 2)
                                        ..._buildExtraFields(row, columns, title, subtitle),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            // Action dots
                            Positioned(
                              top: 4,
                              right: 4,
                              child: Builder(
                                builder: (context) {
                                  final apiLower = widget.apiUrl.toLowerCase();
                                  // Read-only screens: no edit/delete
                                  final isReadOnly = apiLower.contains('wallet-transaction') ||
                                      apiLower.contains('balance-sheet');
                                  // Screens that support edit
                                  final supportsEdit = !isReadOnly;
                                  // Screens that support delete
                                  final supportsDelete = !isReadOnly;

                                  return PopupMenuButton<String>(
                                    icon: Icon(
                                      Icons.more_vert,
                                      size: 20,
                                      color: useThemeMode(context,
                                          light: Colors.black54, dark: Colors.white70),
                                    ),
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(minWidth: 36),
                                    onSelected: (value) {
                                      switch (value) {
                                        case 'view':
                                          _showViewBottomSheet(id);
                                          break;
                                        case 'edit':
                                          if (apiLower.contains('employee-data')) {
                                            _showEmployeeEditBottomSheet(id);
                                          } else {
                                            _handleOnTap(id);
                                          }
                                          break;
                                        case 'delete':
                                          _showDeleteDialog(context, _getDeleteUrlForRow(id));
                                          break;
                                      }
                                    },
                                    itemBuilder: (ctx) => [
                                      const PopupMenuItem(
                                        value: 'view',
                                        child: ListTile(
                                          leading: Icon(Icons.visibility, size: 20),
                                          title: Text('View'),
                                          contentPadding: EdgeInsets.zero,
                                        ),
                                      ),
                                      if (supportsEdit)
                                        const PopupMenuItem(
                                          value: 'edit',
                                          child: ListTile(
                                            leading: Icon(Icons.edit, size: 20, color: Colors.blue),
                                            title: Text('Edit'),
                                            contentPadding: EdgeInsets.zero,
                                          ),
                                        ),
                                      if (supportsDelete)
                                        const PopupMenuItem(
                                          value: 'delete',
                                          child: ListTile(
                                            leading: Icon(Icons.delete, size: 20, color: Colors.red),
                                            title: Text('Delete'),
                                            contentPadding: EdgeInsets.zero,
                                          ),
                                        ),
                                    ],
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                  childCount: rows.length,
                ),
              ),
            ),
            // Pagination bar at the bottom
            SliverToBoxAdapter(child: _buildPaginationBar()),
          ],
        );
      },
    );
  }

  /// Builds extra data fields for the generic card from the columns/row data.
  /// Returns up to 2 small text widgets showing additional info not already in title/subtitle.
  List<Widget> _buildExtraFields(Map<String, dynamic> row, List columns, String title, String subtitle) {
    final List<Widget> extras = [];
    final skip = {'id', 'options', 'sale', 'purchase', 'return', 'image', 'name'};
    int count = 0;

    for (var col in columns) {
      if (count >= 2) break;
      final name = col is Map ? (col['name'] ?? '') : col.toString();
      if (skip.contains(name)) continue;
      if (col is Map && col['type'] == 'row') continue;

      final value = row[name];
      if (value == null || value.toString().isEmpty) continue;

      final cleanVal = stripTags(value.toString());
      // Skip if the value is already shown in title or subtitle
      if (cleanVal == title || cleanVal == subtitle) continue;
      if (title.contains(cleanVal) || subtitle.contains(cleanVal)) continue;

      final label = col is Map ? (col['label'] ?? name) : name;

      extras.add(
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Text(
            '$label: $cleanVal',
            style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      );
      count++;
    }
    return extras;
  }

  /// Get server URL from SharedPreferences
  /// Returns the base URL without /api suffix (for image URLs)
  Future<String> _getServerUrl() async {
    final prefs = await SharedPreferences.getInstance();
    String serverUrl = prefs.getString(AppKeys.saleproInstallURL) ?? defaultApiURL;
    // Remove /api suffix if present (for image URLs, we need the base URL)
    serverUrl = serverUrl.trim();
    if (serverUrl.endsWith('/api/')) {
      serverUrl = serverUrl.substring(0, serverUrl.length - 5);
    } else if (serverUrl.endsWith('/api')) {
      serverUrl = serverUrl.substring(0, serverUrl.length - 4);
    }
    // Remove trailing slash
    if (serverUrl.endsWith('/')) {
      serverUrl = serverUrl.substring(0, serverUrl.length - 1);
    }
    debugPrint('[MOBILE APP] _getServerUrl: Cleaned server URL = $serverUrl');
    return serverUrl;
  }

  String stripTags(String html) {
    return html.replaceAll(RegExp(r'<[^>]*>|&[^;]+;'), ' ').trim();
  }

  /// Extract image URL from HTML img tag or return null
  String? extractImageUrl(String? imageHtml, String serverUrl) {
    if (imageHtml == null || imageHtml.isEmpty) return null;
    final trimmed = imageHtml.trim();
    if (trimmed == 'null') return null;
    // Backend often returns full URL for employee/category images — use as-is
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    
    // Clean server URL (remove trailing slash and /api suffix for image URLs)
    String cleanServerUrl = serverUrl.endsWith('/') ? serverUrl.substring(0, serverUrl.length - 1) : serverUrl;
    // Remove /api suffix if present (images are served from public directory, not API)
    if (cleanServerUrl.endsWith('/api')) {
      cleanServerUrl = cleanServerUrl.substring(0, cleanServerUrl.length - 4);
    }
    
    // Try to extract from HTML img tag
    // Match src="..." or src='...'
    // Use regular string to properly escape quotes
    final imgTagRegex = RegExp('<img[^>]+src=(["\'])([^"\']+)\\1', caseSensitive: false);
    final match = imgTagRegex.firstMatch(imageHtml);
    if (match != null) {
      String imagePath = match.group(2)!; // group(2) is the URL, group(1) is the quote
      
      // If it's already an absolute URL (http/https), return as is
      if (imagePath.startsWith('http://') || imagePath.startsWith('https://')) {
        return imagePath;
      }
      
      // Check if it's the placeholder image
      if (imagePath.contains('zummXD2dvAtI.png')) {
        return null;
      }
      
      // If it's a relative path starting with /, make it absolute
      if (imagePath.startsWith('/')) {
        return '$cleanServerUrl$imagePath';
      }
      
      // Relative path - if it already starts with "images/", use it as is
      if (imagePath.startsWith('images/')) {
        return '$cleanServerUrl/$imagePath';
      }
      
      // Otherwise, assume it's just a filename and prepend the product image path
      return '$cleanServerUrl/images/product/small/$imagePath';
    }
    
    // If not HTML, treat as direct image filename
    if (!imageHtml.contains('<') && !imageHtml.contains('http')) {
      // Handle comma-separated images (take first one)
      String filename = imageHtml.split(',')[0].trim();
      
      // Skip placeholder image or empty
      if (filename == 'zummXD2dvAtI.png' || filename.isEmpty) {
        return null;
      }
      
      return '$cleanServerUrl/images/product/small/$filename';
    }
    
    return null;
  }


  /// Slide-up detail view for a row
  Future<void> _showViewBottomSheet(dynamic rowId) async {
    if (jsonData == null || jsonData!['rows'] == null) return;

    final rows = jsonData!['rows'] as List;
    Map<String, dynamic>? row;
    for (final r in rows) {
      if (r is Map && r['id'] == rowId) {
        row = Map<String, dynamic>.from(r);
        break;
      }
    }
    if (row == null) {
      showSnackBar('Unable to load details', context, type: 'error');
      return;
    }

    final cols = jsonData!['columns'] as List;
    final isEmployeeView = widget.apiUrl.toLowerCase().contains('employee');
    final isSupplierView = widget.apiUrl.toLowerCase().contains('supplier');

    // Get image URL for employee or supplier
    String? imageUrl;
    if (row!['image'] != null) {
      final imageValue = row['image'].toString().trim();
      if (imageValue.isNotEmpty && imageValue != 'null') {
        if (imageValue.startsWith('http://') || imageValue.startsWith('https://')) {
          // Full URL (like employee API returns)
          imageUrl = imageValue;
        } else if (isEmployeeView || isSupplierView) {
          // Filename - construct full URL
          final prefs = await SharedPreferences.getInstance();
          String serverUrl = prefs.getString(AppKeys.saleproInstallURL) ?? defaultApiURL;
          if (!serverUrl.endsWith('/')) serverUrl = '$serverUrl/';
          if (serverUrl.endsWith('/api/')) serverUrl = serverUrl.substring(0, serverUrl.length - 4);
          final imageDir = isEmployeeView ? 'employee' : 'supplier';
          imageUrl = '$serverUrl/images/$imageDir/$imageValue';
        }
      }
    }

    showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: Container(
          constraints: BoxConstraints(
            maxWidth: 500,
            maxHeight: MediaQuery.of(context).size.height * 0.85,
          ),
          decoration: BoxDecoration(
            color: useThemeMode(context,
                light: AppColors.white, dark: AppColors.slateSwatch),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        jsonData?['title'] ?? widget.title,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
              ),
              if (imageUrl != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Center(
                    child: ClipOval(
                      child: Image.network(
                        imageUrl,
                        width: 80,
                        height: 80,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          width: 80,
                          height: 80,
                          color: getThemeColor(context)?.shade100,
                          child: Icon(
                            isEmployeeView ? Icons.person : Icons.business,
                            size: 40,
                            color: getThemeColor(context)?.shade400,
                          ),
                        ),
                        loadingBuilder: (_, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return SizedBox(
                            width: 80,
                            height: 80,
                            child: Center(
                              child: CircularProgressIndicator(
                                value: loadingProgress.expectedTotalBytes != null
                                    ? loadingProgress.cumulativeBytesLoaded /
                                        loadingProgress.expectedTotalBytes!
                                    : null,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 4),
              SizedBox(
                height: (MediaQuery.of(context).size.height * 0.5).clamp(200.0, 400.0),
                child: ListView.builder(
                  itemCount: cols.length,
                  itemBuilder: (_, index) {
                    final col = cols[index];
                    final name = col is Map ? col['name'] : col.toString();
                    if (name == 'options' || name == 'sale' || name == 'purchase' || name == 'return') {
                      return const SizedBox.shrink();
                    }
                    if ((isEmployeeView || isSupplierView) && name == 'image') return const SizedBox.shrink();
                    final label = col is Map ? (col['label'] ?? name) : name;
                    final value = row?[name];
                    if (value == null || value.toString().isEmpty) {
                      return const SizedBox.shrink();
                    }
                    return Container(
                      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
                      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                      decoration: BoxDecoration(
                        color: useThemeMode(context,
                            light: Colors.grey.shade100, dark: Colors.grey.shade900),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 2,
                            child: Text(
                              label.toString().toUpperCase(),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            flex: 3,
                            child: Text(
                              stripTags(value.toString()),
                              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  /// Employee edit modal (custom implementation to avoid DynamicFormScreen rebuild issues)
  Future<void> _showEmployeeEditBottomSheet(dynamic employeeId) async {
    final loc = AppLocalizations.of(context)!;
    final prefs = await SharedPreferences.getInstance();
    String serverUrl = prefs.getString(AppKeys.saleproInstallURL) ?? defaultApiURL;
    String spToken = prefs.getString(AppKeys.saleproSetupToken) ?? "";
    String token = prefs.getString(AppKeys.loginKey) ?? "";

    // Ensure server URL ends with /
    if (!serverUrl.endsWith('/')) {
      serverUrl = '$serverUrl/';
    }

    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => const Center(child: CircularProgressIndicator()),
    );

    try {
      // Fetch employee edit form data
      final url = Uri.parse('${serverUrl}employee/$employeeId/edit?token=$spToken');
      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      // Hide loading dialog
      if (mounted) Navigator.pop(context);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['success'] == true && data['fields'] != null) {
          final fields = data['fields'] as List;
          final submitUrl = data['submit_url'] as String?;
          final method = data['method'] as String? ?? 'PUT';

          // Create controllers for form fields (skip auto-managed fields)
          final Map<String, TextEditingController> controllers = {};
          for (var field in fields) {
            final name = field['name'] as String;

            // Skip auto-managed fields
            if (name == 'staff_id') continue;

            final value = field['value']?.toString() ?? '';
            controllers[name] = TextEditingController(text: value);
          }

          // Show edit form dialog
          if (mounted) {
            showDialog(
              context: context,
              barrierColor: Colors.black54,
              builder: (dialogCtx) => Dialog(
                backgroundColor: Colors.transparent,
                insetPadding: const EdgeInsets.symmetric(horizontal: 24),
                child: Container(
                  constraints: BoxConstraints(
                    maxWidth: 500,
                    maxHeight: MediaQuery.of(context).size.height * 0.85,
                  ),
                  decoration: BoxDecoration(
                    color: useThemeMode(context,
                        light: AppColors.white, dark: AppColors.slateSwatch),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Header
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              data['title']?.toString() ?? loc.hrmEditEmployee,
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close),
                              onPressed: () {
                                // Dispose controllers
                                for (var controller in controllers.values) {
                                  controller.dispose();
                                }
                                Navigator.pop(dialogCtx);
                              },
                            ),
                          ],
                        ),
                      ),
                      const Divider(height: 1),

                      // Employee photo (from edit API data)
                      if (data['data'] is Map && data['data']['image'] != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 16),
                          child: Center(
                            child: ClipOval(
                              child: Image.network(
                                data['data']['image'].toString().trim(),
                                width: 80,
                                height: 80,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Container(
                                  width: 80,
                                  height: 80,
                                  color: getThemeColor(context)?.shade100,
                                  child: Icon(
                                    Icons.person,
                                    size: 40,
                                    color: getThemeColor(context)?.shade400,
                                  ),
                                ),
                                loadingBuilder: (_, child, loadingProgress) {
                                  if (loadingProgress == null) return child;
                                  return SizedBox(
                                    width: 80,
                                    height: 80,
                                    child: Center(
                                      child: CircularProgressIndicator(
                                        value: loadingProgress.expectedTotalBytes != null
                                            ? loadingProgress.cumulativeBytesLoaded /
                                                loadingProgress.expectedTotalBytes!
                                            : null,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        ),

                      // Form fields
                      Expanded(
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: fields.length,
                          itemBuilder: (_, index) {
                            final field = fields[index];
                            final name = field['name'] as String;
                            final label = field['label'] as String;
                            final type = field['type'] as String? ?? 'text';
                            final required = field['required'] as bool? ?? false;
                            final options = field['options'] as List?;

                            // Skip auto-managed fields
                            if (name == 'staff_id') {
                              return const SizedBox.shrink();
                            }

                            Widget inputWidget;

                            if (type == 'select' && options != null) {
                              // Dropdown field
                              final currentValue = controllers[name]?.text ?? '';
                              final optionValues = options.map((opt) => opt['value']?.toString() ?? '').toList();

                              // Check if current value exists in options
                              String? validValue;
                              if (currentValue.isNotEmpty && optionValues.contains(currentValue)) {
                                validValue = currentValue;
                              }

                              inputWidget = DropdownButtonFormField<String>(
                                value: validValue,
                                decoration: InputDecoration(
                                  labelText: label + (required ? ' *' : ''),
                                  border: const OutlineInputBorder(),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                ),
                                items: options.map((opt) {
                                  final value = opt['value']?.toString() ?? '';
                                  final optLabel = opt['label']?.toString() ?? value;
                                  return DropdownMenuItem<String>(
                                    value: value,
                                    child: Text(optLabel),
                                  );
                                }).toList(),
                                onChanged: (value) {
                                  controllers[name]?.text = value ?? '';
                                },
                              );
                            } else if (type == 'textarea') {
                              // Text area field
                              inputWidget = TextField(
                                controller: controllers[name],
                                decoration: InputDecoration(
                                  labelText: label + (required ? ' *' : ''),
                                  border: const OutlineInputBorder(),
                                  contentPadding: const EdgeInsets.all(12),
                                ),
                                maxLines: 3,
                              );
                            } else {
                              // Regular text/email field
                              inputWidget = TextField(
                                controller: controllers[name],
                                decoration: InputDecoration(
                                  labelText: label + (required ? ' *' : ''),
                                  border: const OutlineInputBorder(),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                ),
                                keyboardType: type == 'email' ? TextInputType.emailAddress : TextInputType.text,
                              );
                            }

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: inputWidget,
                            );
                          },
                        ),
                      ),

                      // Save button
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: useThemeMode(context,
                                  light: getThemeColor(context)?.shade900,
                                  dark: getThemeColor(context)?.shade300),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: () async {
                              // Collect form data
                              final Map<String, dynamic> formData = {};
                              for (var entry in controllers.entries) {
                                final value = entry.value.text.trim();
                                // Convert empty strings to null for nullable fields
                                if (value.isEmpty) {
                                  formData[entry.key] = null;
                                } else {
                                  formData[entry.key] = value;
                                }
                              }

                              // Show loading
                              showDialog(
                                context: dialogCtx,
                                barrierDismissible: false,
                                builder: (ctx) => const Center(child: CircularProgressIndicator()),
                              );

                              try {
                                // Build submit URL - ensure no double slashes
                                String cleanSubmitUrl = submitUrl ?? 'employee/$employeeId';
                                if (cleanSubmitUrl.startsWith('/')) {
                                  cleanSubmitUrl = cleanSubmitUrl.substring(1);
                                }
                                final submitUri = Uri.parse('$serverUrl$cleanSubmitUrl?token=$spToken');

                                print('Employee update - URL: $submitUri');
                                print('Employee update - Data: ${jsonEncode(formData)}');

                                final submitResponse = await http.put(
                                  submitUri,
                                  headers: {
                                    'Authorization': 'Bearer $token',
                                    'Accept': 'application/json',
                                    'Content-Type': 'application/json',
                                  },
                                  body: jsonEncode(formData),
                                );

                                print('Employee update - Status: ${submitResponse.statusCode}');
                                print('Employee update - Response: ${submitResponse.body}');

                                // Hide loading
                                if (mounted) Navigator.pop(dialogCtx);

                                if (submitResponse.statusCode == 200) {
                                  final result = jsonDecode(submitResponse.body);
                                  if (result['success'] == true) {
                                    // Dispose controllers
                                    for (var controller in controllers.values) {
                                      controller.dispose();
                                    }

                                    // Close dialog
                                    if (mounted) Navigator.pop(dialogCtx);

                                    // Show success message
                                    showSnackBar(
                                      result['message']?.toString() ?? loc.hrmEmployeeUpdatedSuccess,
                                      context,
                                      type: 'success',
                                    );

                                    // Refresh data
                                    fetchData(repeat: true);
                                  } else {
                                    showSnackBar(
                                      result['message']?.toString() ?? loc.hrmFailedToUpdateEmployee,
                                      context,
                                      type: 'error',
                                    );
                                  }
                                } else if (submitResponse.statusCode == 422) {
                                  // Validation error
                                  final result = jsonDecode(submitResponse.body);
                                  final errors = result['errors'] as Map<String, dynamic>?;
                                  if (errors != null && errors.isNotEmpty) {
                                    final firstError = errors.values.first;
                                    final errorMessage = firstError is List ? firstError.first : firstError.toString();
                                    showSnackBar(
                                      errorMessage,
                                      context,
                                      type: 'error',
                                    );
                                  } else {
                                    showSnackBar(
                                      result['message']?.toString() ?? loc.hrmValidationFailed,
                                      context,
                                      type: 'error',
                                    );
                                  }
                                } else if (submitResponse.statusCode == 403) {
                                  showSnackBar(
                                    loc.hrmNoPermissionEditEmployees,
                                    context,
                                    type: 'error',
                                  );
                                } else {
                                  // Try to parse error message from response
                                  try {
                                    final result = jsonDecode(submitResponse.body);
                                    showSnackBar(
                                      result['message']?.toString() ??
                                          loc.hrmFailedToUpdateEmployeeStatus('${submitResponse.statusCode}'),
                                      context,
                                      type: 'error',
                                    );
                                  } catch (_) {
                                    showSnackBar(
                                      loc.hrmFailedToUpdateEmployeeStatus('${submitResponse.statusCode}'),
                                      context,
                                      type: 'error',
                                    );
                                  }
                                }
                              } catch (e) {
                                // Hide loading
                                if (mounted) Navigator.pop(dialogCtx);

                                showSnackBar(
                                  loc.hrmErrorUpdatingEmployee('$e'),
                                  context,
                                  type: 'error',
                                );
                                print('Employee update error: $e');
                              }
                            },
                            child: Text(
                              loc.hrmSaveChanges,
                              style: TextStyle(
                                color: useThemeMode(context,
                                    light: Colors.white, dark: Colors.black),
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }
        } else {
          showSnackBar(
            data['message']?.toString() ?? loc.hrmFailedToLoadEmployeeData,
            context,
            type: 'error',
          );
        }
      } else {
        showSnackBar(
          loc.hrmFailedToLoadEmployeeDataRetry,
          context,
          type: 'error',
        );
      }
    } catch (e) {
      // Hide loading dialog
      if (mounted) Navigator.pop(context);

      showSnackBar(
        loc.hrmErrorLoadingEmployeeData('$e'),
        context,
        type: 'error',
      );
    }
  }

  /// Popup action sheet for a row (View / Edit / Delete)
  void _showActionsBottomSheet(dynamic rowId) {
    showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 400),
          decoration: BoxDecoration(
            color: useThemeMode(context,
                light: AppColors.white, dark: AppColors.slateSwatch),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.visibility, color: Colors.black87),
                  title: const Text('View'),
                  onTap: () {
                    Navigator.pop(ctx);
                    _showViewBottomSheet(rowId);
                  },
                ),
                if (widget.apiUrl.toLowerCase().contains('sale-data') &&
                    !widget.apiUrl.toLowerCase().contains('return-sale'))
                  ListTile(
                    leading: const Icon(Icons.shopping_cart, color: Colors.black87),
                    title: const Text('View Items'),
                    onTap: () {
                      Navigator.pop(ctx);
                      final saleId = int.tryParse(rowId.toString());
                      if (saleId != null) {
                        showDialog(
                          context: context,
                          builder: (dialogCtx) => SaleItemsModal(
                            saleId: saleId,
                          ),
                        );
                      }
                    },
                  ),
                ListTile(
                  leading: const Icon(Icons.edit, color: Colors.blue),
                  title: const Text('Edit'),
                  onTap: () {
                    Navigator.pop(ctx);
                    // Use custom edit modal for employees to avoid DynamicFormScreen rebuild issues
                    if (widget.apiUrl.toLowerCase().contains('employee-data')) {
                      _showEmployeeEditBottomSheet(rowId);
                    } else if (widget.apiUrl.toLowerCase().contains('expenses/expense-data') ||
                        widget.apiUrl.toLowerCase().contains('/expense-data')) {
                      final expenseId = int.tryParse(rowId.toString());
                      if (expenseId != null) {
                        showDialog(
                          context: context,
                          barrierColor: Colors.black54,
                          builder: (ctx2) => Dialog(
                            backgroundColor: Colors.transparent,
                            insetPadding: const EdgeInsets.symmetric(horizontal: 24),
                            child: Container(
                              width: double.infinity,
                              constraints: BoxConstraints(
                                maxWidth: 600,
                                maxHeight: MediaQuery.of(context).size.height * 0.9,
                              ),
                              height: MediaQuery.of(context).size.height * 0.9,
                              decoration: BoxDecoration(
                                color: useThemeMode(context, light: AppColors.white, dark: AppColors.slateSwatch),
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.2),
                                    blurRadius: 20,
                                    offset: const Offset(0, 10),
                                  ),
                                ],
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.max,
                                children: [
                                  Expanded(
                                    child: SingleChildScrollView(
                                      padding: const EdgeInsets.all(AppSpacing.kDefaultPadding),
                                      child: ConstrainedBox(
                                        constraints: const BoxConstraints(maxWidth: 600),
                                        child: AddExpenseScreen(expenseId: expenseId),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ).then((_) => fetchData(repeat: true));
                      }
                    } else if (widget.apiUrl.toLowerCase().contains('expense-categories')) {
                      // Reuse existing "Add Expense Category" modal for editing.
                      final rows = (jsonData?['rows'] as List?) ?? [];
                      final row = rows.cast<dynamic>().firstWhere(
                            (r) => (r is Map && r['id']?.toString() == rowId.toString()),
                            orElse: () => null,
                          );
                      final existingName = row is Map ? (row['name']?.toString() ?? '') : '';
                      final existingCode = row is Map ? (row['code']?.toString() ?? '') : '';
                      // Use the search/actions row modal pattern (inline, no new screen).
                      final nameController = TextEditingController(text: existingName);
                      final codeController = TextEditingController(text: existingCode);
                      showDialog(
                        context: context,
                        barrierColor: Colors.black54,
                        builder: (dialogCtx) {
                          bool saving = false;
                          return StatefulBuilder(
                            builder: (dialogCtx, setDialogState) {
                              Future<void> submit() async {
                                final name = nameController.text.trim();
                                final code = codeController.text.trim();
                                if (name.isEmpty) {
                                  showSnackBar('Name is required', context, type: "error");
                                  return;
                                }
                                setDialogState(() => saving = true);
                                try {
                                  final prefs = await SharedPreferences.getInstance();
                                  final serverUrl = prefs.getString(AppKeys.saleproInstallURL) ?? '';
                                  final token = prefs.getString(AppKeys.loginKey) ?? '';
                                  final spToken = prefs.getString(AppKeys.saleproSetupToken) ?? '';

                                  String cleanUrl = serverUrl.endsWith('/') ? serverUrl.substring(0, serverUrl.length - 1) : serverUrl;
                                  final apiBase = cleanUrl.endsWith('/api') ? cleanUrl : '$cleanUrl/api';

                                  final uri = Uri.parse('$apiBase/expense-categories/$rowId').replace(queryParameters: {'token': spToken});
                                  final resp = await http.put(
                                    uri,
                                    headers: {
                                      'Authorization': 'Bearer $token',
                                      'Accept': 'application/json',
                                      'Content-Type': 'application/json',
                                    },
                                    body: jsonEncode({'name': name, if (code.isNotEmpty) 'code': code}),
                                  );

                                  if (resp.statusCode == 200) {
                                    Navigator.pop(dialogCtx);
                                    fetchData(repeat: true);
                                    return;
                                  }

                                  String msg = 'Failed (${resp.statusCode})';
                                  try {
                                    final body = jsonDecode(resp.body);
                                    if (body is Map && body['message'] != null) msg = body['message'].toString();
                                  } catch (_) {}
                                  showSnackBar(msg, context, type: "error");
                                } catch (e) {
                                  showSnackBar('Failed: $e', context, type: "error");
                                } finally {
                                  setDialogState(() => saving = false);
                                }
                              }

                              return Dialog(
                                backgroundColor: Colors.transparent,
                                insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
                                child: Container(
                                  width: double.infinity,
                                  constraints: BoxConstraints(maxWidth: 520, maxHeight: MediaQuery.of(dialogCtx).size.height * 0.70),
                                  decoration: BoxDecoration(
                                    color: useThemeMode(context, light: Colors.white, dark: AppColors.slateSwatch),
                                    borderRadius: BorderRadius.circular(16),
                                    boxShadow: [
                                      BoxShadow(color: Colors.black.withOpacity(0.20), blurRadius: 24, offset: const Offset(0, 12)),
                                    ],
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Text('Edit Expense Category', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: useThemeMode(context, light: Colors.black87, dark: Colors.white))),
                                            const Spacer(),
                                            IconButton(
                                              icon: const Icon(Icons.close, size: 20),
                                              onPressed: saving ? null : () => Navigator.pop(dialogCtx),
                                              padding: EdgeInsets.zero,
                                              constraints: const BoxConstraints(),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 10),
                                        const Divider(height: 1),
                                        const SizedBox(height: 12),
                                        const Text('Name *', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                                        const SizedBox(height: 8),
                                        TextField(
                                          controller: nameController,
                                          enabled: !saving,
                                          decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true),
                                        ),
                                        const SizedBox(height: 12),
                                        const Text('Code', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                                        const SizedBox(height: 8),
                                        TextField(
                                          controller: codeController,
                                          enabled: !saving,
                                          decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true),
                                        ),
                                        const SizedBox(height: 16),
                                        Row(
                                          children: [
                                            Expanded(
                                              child: OutlinedButton(
                                                onPressed: saving ? null : () => Navigator.pop(dialogCtx),
                                                child: const Text('Cancel'),
                                              ),
                                            ),
                                            const SizedBox(width: 10),
                                            Expanded(
                                              child: ElevatedButton(
                                                onPressed: saving ? null : submit,
                                                child: saving
                                                    ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2))
                                                    : const Text('Save'),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      );
                    } else {
                      _handleOnTap(rowId);
                    }
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.delete, color: Colors.red),
                  title: const Text('Delete'),
                  onTap: () async {
                    Navigator.pop(ctx);
                    await _showDeleteDialog(context, _getDeleteUrlForRow(rowId));
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _handleOnTap(dynamic rowId) {
    // Re-use logic from SortableTable onTap in DataTableScreen
    // Copying the logic from line 766 onwards
    
    // First, check if jsonData has a 'view' object
    if (jsonData!['view'] != null && jsonData!['view'] is Map) {
      final viewAction = jsonData!['view'] as Map<String, dynamic>;
      final apiUrlValue = viewAction['api_url'];
      final typeValue = viewAction['type'];

      if (apiUrlValue != null && typeValue != null) {
        final row = (jsonData!['rows'] as List).firstWhere(
          (r) => r['id'] == rowId,
          orElse: () => null,
        );

        if (row != null) {
          String apiUrl = apiUrlValue.toString();
          final regex = RegExp(r'\{([a-zA-Z0-9_]+)\}');
          apiUrl = apiUrl.replaceAllMapped(regex, (match) {
            String fieldName = match.group(1)!;
            return row[fieldName]?.toString() ?? match.group(0)!;
          });

          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => getNavScreen(
                context,
                NavLink(
                  title: "",
                  group: false,
                  apiUrl: apiUrl,
                  type: typeValue.toString(),
                ),
              ),
            ),
          ).then((_) => fetchData(repeat: true));
        }
        return;
      }
    }

    // Fallback to edit action search
    Map<String, dynamic>? editAction;
    for (var column in jsonData!['columns']) {
      if (column is Map<String, dynamic> &&
          column['type'] == 'row' &&
          column['children'] != null) {
        for (var child in column['children']) {
          if (child is Map<String, dynamic> &&
              child['type'] == 'action' &&
              child['icon'] == 'edit' &&
              child['action'] != null &&
              child['action'] is Map) {
            editAction = child['action'] as Map<String, dynamic>;
            break;
          }
        }
        if (editAction != null) break;
      }
    }

    if (editAction != null) {
      final apiUrlValue = editAction['api_url'];
      final typeValue = editAction['type'];

      if (apiUrlValue != null && typeValue != null) {
        final row = (jsonData!['rows'] as List).firstWhere(
          (r) => r['id'] == rowId,
          orElse: () => null,
        );

        if (row != null) {
          String apiUrl = apiUrlValue.toString();
          final regex = RegExp(r'\{([a-zA-Z0-9_]+)\}');
          apiUrl = apiUrl.replaceAllMapped(regex, (match) {
            String fieldName = match.group(1)!;
            return row[fieldName]?.toString() ?? match.group(0)!;
          });

          // Check if this should be opened in a bottom sheet
          // For sales edit, we want a slide up drawer modal
          final apiLower = widget.apiUrl.toLowerCase();
          final isSaleDataScreen = apiLower.contains('sale-data') && !apiLower.contains('return-sale');
          if (typeValue.toString().toLowerCase() == 'form' || isSaleDataScreen) {
            // Clean apiUrl before passing to DynamicFormScreen
            String cleanEditApiUrl = apiUrl;
            if (cleanEditApiUrl.startsWith('/api/')) {
              cleanEditApiUrl = cleanEditApiUrl.substring(4);
            } else if (cleanEditApiUrl.startsWith('api/')) {
              cleanEditApiUrl = cleanEditApiUrl.substring(3);
            }

            showDialog(
              context: context,
              barrierColor: Colors.black54,
              builder: (ctx) => Dialog(
                backgroundColor: Colors.transparent,
                insetPadding: const EdgeInsets.symmetric(horizontal: 24),
                child: Container(
                  width: double.infinity,
                  constraints: BoxConstraints(
                    maxWidth: 600,
                    maxHeight: MediaQuery.of(context).size.height * 0.9,
                  ),
                  height: MediaQuery.of(context).size.height * 0.9,
                  decoration: BoxDecoration(
                    color: useThemeMode(context,
                        light: AppColors.white, dark: AppColors.slateSwatch),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.max,
                    children: [
                      Expanded(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 600),
                          child: DynamicFormScreen(
                            apiUrl: cleanEditApiUrl,
                            title: "Edit " + (jsonData?['title'] ?? widget.title),
                            isModal: true,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ).then((_) => fetchData(repeat: true));
          } else {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => getNavScreen(
                  context,
                  NavLink(
                    title: "",
                    group: false,
                    apiUrl: apiUrl,
                    type: typeValue.toString(),
                  ),
                ),
              ),
            ).then((_) => fetchData(repeat: true));
          }
        }
      }
    }

    if (editAction == null) {
      final row = (jsonData!['rows'] as List).firstWhere(
        (r) => r['id'] == rowId,
        orElse: () => null,
      );
      if (row != null) {
        // Build the edit URL: use resource base (e.g. "products") not list endpoint (e.g. "products/product-data")
        String fallbackBase = widget.apiUrl.split('?')[0];
        if (fallbackBase.startsWith('/api/')) {
          fallbackBase = fallbackBase.substring(4);
        } else if (fallbackBase.startsWith('api/')) {
          fallbackBase = fallbackBase.substring(3);
        }
        // Strip leading slash if present
        if (fallbackBase.startsWith('/')) {
          fallbackBase = fallbackBase.substring(1);
        }
        // For list endpoints like products/product-data, sales/sale-data, use resource base only
        const dataPathSuffixes = [
          '/product-data', '/sale-data', '/purchase-data', '/customer-data',
          '/supplier-data', '/expense-data', '/income-data', '/transfer-data',
          '/adjustment-data', '/coupon-data', '/return-sale-data', '/return-purchase-data',
          '/money-transfer-data', '/employee-data', '/payroll-data', '/category-data',
        ];
        for (final suffix in dataPathSuffixes) {
          if (fallbackBase.endsWith(suffix)) {
            fallbackBase = fallbackBase.substring(0, fallbackBase.length - suffix.length);
            break;
          }
        }
        final fallbackApiUrl = '$fallbackBase/$rowId';
        final isProductList = widget.apiUrl.toLowerCase().contains('product-data');

        if (isProductList) {
          showDialog(
            context: context,
            barrierDismissible: true,
            barrierColor: Colors.black54,
            builder: (ctx) => AddProductStepModal(
              productId: rowId,
              onSuccess: () => fetchData(repeat: true),
            ),
          ).then((_) => fetchData(repeat: true));
        } else {
          showDialog(
            context: context,
            barrierColor: Colors.black54,
            builder: (ctx) => Dialog(
              backgroundColor: Colors.transparent,
              insetPadding: const EdgeInsets.symmetric(horizontal: 24),
              child: Container(
                width: double.infinity,
                constraints: BoxConstraints(
                  maxWidth: 600,
                  maxHeight: MediaQuery.of(context).size.height * 0.9,
                ),
                height: MediaQuery.of(context).size.height * 0.9,
                decoration: BoxDecoration(
                  color: useThemeMode(context,
                      light: AppColors.white, dark: AppColors.slateSwatch),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.max,
                  children: [
                    Expanded(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 600),
                        child: DynamicFormScreen(
                          apiUrl: fallbackApiUrl,
                          title: "Edit " + (jsonData?['title'] ?? widget.title),
                          isModal: true,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ).then((_) => fetchData(repeat: true));
        }
      }
    }
  }

  Future<void> deleteItem(String deleteUrl) async {
    // Show loading dialog
    if (mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        barrierColor: Colors.black26,
        builder: (_) => PopScope(
          canPop: false,
          child: Center(
            child: Material(
              borderRadius: BorderRadius.circular(12),
              elevation: 4,
              color: Theme.of(context).colorScheme.surface,
              child: const Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 32,
                      height: 32,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    SizedBox(height: 12),
                    Text('Deleting...', style: TextStyle(fontSize: 12)),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    final prefs = await SharedPreferences.getInstance();
    String serverUrl =
        prefs.getString(AppKeys.saleproInstallURL) ?? defaultApiURL;
    String spToken = prefs.getString(AppKeys.saleproSetupToken) ?? "";
    String token = prefs.getString(AppKeys.loginKey) ?? "";

    String? requestId;
    final startTime = DateTime.now();

    try {
      // Clean URL: remove /api/ prefix if present
      String cleanApiUrl = deleteUrl;
      if (cleanApiUrl.startsWith('/api/')) {
        cleanApiUrl = cleanApiUrl.substring(4);
      } else if (cleanApiUrl.startsWith('api/')) {
        cleanApiUrl = cleanApiUrl.substring(3);
      }
      if (cleanApiUrl.startsWith('/')) {
        cleanApiUrl = cleanApiUrl.substring(1);
      }
      // Fix list-endpoint in path: e.g. products/product-data/115 -> products/115
      final listSuffixes = ['/product-data/', '/productdata/', '/sale-data/', '/saledata/',
          '/purchase-data/', '/purchasedata/', '/customer-data/', '/customerdata/'];
      final cleanLower = cleanApiUrl.toLowerCase();
      for (final suffix in listSuffixes) {
        final idx = cleanLower.indexOf(suffix.toLowerCase());
        if (idx != -1) {
          cleanApiUrl = '${cleanApiUrl.substring(0, idx)}/${cleanApiUrl.substring(idx + suffix.length)}';
          break;
        }
      }
      // Ensure URL starts with / for proper path construction
      if (!cleanApiUrl.startsWith('/')) {
        cleanApiUrl = '/$cleanApiUrl';
      }

      final url = "$serverUrl$cleanApiUrl?token=$spToken";

      // Log DELETE request
      if (mounted) {
        requestId = context.read<DebugProvider>().logRequest(
          method: 'DELETE',
          url: url,
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        );
      }

      final response = await http.delete(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json'
        },
      );

      // Log DELETE response
      if (mounted && requestId != null) {
        context.read<DebugProvider>().logResponse(
              id: requestId,
              statusCode: response.statusCode,
              responseBody: response.body,
              duration: DateTime.now().difference(startTime),
            );
      }

      if (response.statusCode == 200 || response.statusCode == 204) {
        // Try to parse JSON response for custom message
        String successMessage = 'Deleted successfully';
        try {
          final responseData = jsonDecode(response.body);
          if (responseData is Map && responseData.containsKey('message')) {
            successMessage = responseData['message'];
          }
        } catch (e) {
          // Use default message if response is not JSON
        }

        // Refresh data first (while loading dialog is still showing)
        await fetchData(repeat: true);

        // Also refresh common data provider (products, categories, etc.)
        if (mounted) {
          try {
            await context.read<CommonDataProvider>().getData();
          } catch (e) {
            // CommonDataProvider refresh failed, but table data already refreshed
          }
        }

        // Hide loading dialog AFTER refresh completes
        if (mounted && Navigator.canPop(context)) {
          Navigator.of(context, rootNavigator: false).pop();
        }

        // Show success toast after loading is hidden
        if (mounted) {
          showSuccessToast(context, successMessage);
        }
      } else {
        // Hide loading dialog for error case
        if (mounted && Navigator.canPop(context)) {
          Navigator.of(context, rootNavigator: false).pop();
        }

        // Handle error response
        String errorMessage = 'Failed to delete';
        try {
          final responseData = jsonDecode(response.body);
          errorMessage = responseData['message'] ??
                         responseData['error'] ??
                         'Failed to delete';
        } catch (e) {
          // Use default error message
        }
        if (mounted) {
          showErrorToast(context, errorMessage);
        }
      }
    } on SocketException catch (e) {
      // Hide loading dialog
      if (mounted && Navigator.canPop(context)) {
        Navigator.of(context, rootNavigator: false).pop();
      }

      // Log error
      if (mounted && requestId != null) {
        context.read<DebugProvider>().logResponse(
              id: requestId,
              error: 'Network error: ${e.message}',
              duration: DateTime.now().difference(startTime),
            );
      }
      if (mounted) {
        showErrorToast(context, "You are in offline mode. Cannot delete.");
      }
    } catch (e) {
      // Hide loading dialog
      if (mounted && Navigator.canPop(context)) {
        Navigator.of(context, rootNavigator: false).pop();
      }

      // Log error
      if (mounted && requestId != null) {
        context.read<DebugProvider>().logResponse(
              id: requestId,
              error: e.toString(),
              duration: DateTime.now().difference(startTime),
            );
      }
      if (mounted) {
        showErrorToast(context, "An error occurred while deleting");
      }
    }
  }

  /// Builds delete URL for a row: strips /api/, trailing slash, and -data list suffix
  /// so e.g. api/products/product-data or api/products/productdata becomes products, then "products/115".
  String _getDeleteUrlForRow(dynamic rowId) {
    String base = widget.apiUrl.split('?')[0].trim();
    if (base.startsWith('/api/')) {
      base = base.substring(4);
    } else if (base.startsWith('api/')) {
      base = base.substring(3);
    }
    if (base.startsWith('/')) {
      base = base.substring(1);
    }
    if (base.endsWith('/')) {
      base = base.substring(0, base.length - 1);
    }
    // Strip list-endpoint suffix (case-insensitive); include both -data and data variants
    const dataPathSuffixes = [
      '/product-data', '/productdata', '/sale-data', '/saledata',
      '/purchase-data', '/purchasedata', '/customer-data', '/customerdata',
      '/supplier-data', '/supplierdata', '/expense-data', '/income-data',
      '/transfer-data', '/adjustment-data', '/coupon-data', '/return-sale-data',
      '/return-purchase-data', '/money-transfer-data', '/employee-data',
      '/payroll-data', '/category-data', '/tax-data', '/taxdata',
      '/account-data', '/accountdata', '/wallet-transaction-data',
      '/quotation-data', '/quotationdata',
    ];
    final baseLower = base.toLowerCase();
    for (final suffix in dataPathSuffixes) {
      if (baseLower.endsWith(suffix.toLowerCase())) {
        base = base.substring(0, base.length - suffix.length);
        break;
      }
    }

    // Fix plural/singular mismatches to match backend apiResource routes
    final lowerBase = base.toLowerCase();
    if (lowerBase == 'employees') {
      base = 'employee';
    } else if (lowerBase == 'return-sales') {
      base = 'return-sale';
    } else if (lowerBase == 'return-purchases') {
      base = 'return-purchase';
    }

    return '$base/$rowId';
  }

  Future<void> _showDeleteDialog(BuildContext context, String deleteUrl) async {
    // Match web confirmation message: "Are you sure want to delete?"
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Confirm Delete"),
          content: const Text("Are you sure want to delete?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false), // Cancel
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true), // Confirm
              child: const Text("Delete", style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      // User confirmed deletion
      await deleteItem(deleteUrl);
    }
  }

  /// Build the totals section widget
  Widget _buildTotalsSection() {
    final totals = _calculateTotals();
    final totalsList = jsonData!['totals'] as List;
    final totalsStyle = jsonData!['totals_style'] as Map<String, dynamic>?;

    return Container(
      width: getScreenSize(context, type: "width"),
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.kDefaultPadding,
        vertical: AppSpacing.kDefaultPadding,
      ),
      padding: const EdgeInsets.all(AppSpacing.kDefaultPadding * 1.2),
      decoration: BoxDecoration(
        color: totalsStyle?['background_color'] != null
            ? Color(int.parse(totalsStyle!['background_color']
                .toString()
                .replaceFirst('#', '0xff')))
            : useThemeMode(
                context,
                light: getThemeColor(context)?.shade100,
                dark: getThemeColor(context)?.shade800,
              ),
        borderRadius: BorderRadius.circular(AppSpacing.kDefaultPadding * 0.8),
        border: Border.all(
          width: 1.0,
          color: useThemeMode(
            context,
            light: getThemeColor(context)!.shade300,
            dark: getThemeColor(context)!.shade600,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Summary',
            style: TextStyle(
              fontSize: AppSpacing.kDefaultPadding * 1.1,
              fontWeight: FontWeight.bold,
              color: useThemeMode(
                context,
                light: getThemeColor(context)?.shade900,
                dark: getThemeColor(context)?.shade100,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.kDefaultPadding * 0.8),
          ...totalsList.map((totalConfig) {
            final name = totalConfig['name'];
            final label = totalConfig['label'];
            final value = totals[name] ?? 0.0;
            final decimalPlaces = totalConfig['decimal_places'] ?? 2;
            final style = totalConfig['style'] as Map<String, dynamic>?;

            // Determine if this is a count/qty field
            final isCountField =
                name.toString().toLowerCase().contains('count') ||
                    name.toString().toLowerCase().contains('qty') ||
                    totalConfig['formula'] == 'COUNT(*)';

            String displayValue;
            if (isCountField) {
              displayValue = value.toInt().toString();
            } else {
              displayValue = value.toStringAsFixed(decimalPlaces);
            }

            return Container(
              margin: const EdgeInsets.only(
                  bottom: AppSpacing.kDefaultPadding * 0.5),
              padding: const EdgeInsets.symmetric(
                vertical: AppSpacing.kDefaultPadding * 0.6,
                horizontal: AppSpacing.kDefaultPadding * 0.8,
              ),
              decoration: BoxDecoration(
                color: style?['background_color'] != null
                    ? Color(int.parse(style!['background_color']
                        .toString()
                        .replaceFirst('#', '0xff')))
                    : Colors.transparent,
                borderRadius:
                    BorderRadius.circular(AppSpacing.kDefaultPadding * 0.5),
                border: style?['border_top'] != null
                    ? Border(
                        top: BorderSide(
                          width: 2.0,
                          color: Color(int.parse(style!['border_top']
                              .toString()
                              .split(' ')
                              .last
                              .replaceFirst('#', '0xff'))),
                        ),
                      )
                    : null,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: AppSpacing.kDefaultPadding * 0.95,
                      fontWeight: style?['font_weight'] == 'bold'
                          ? FontWeight.bold
                          : FontWeight.w500,
                      color: useThemeMode(
                        context,
                        light: getThemeColor(context)?.shade800,
                        dark: getThemeColor(context)?.shade200,
                      ),
                    ),
                  ),
                  Text(
                    displayValue,
                    style: TextStyle(
                      fontSize: AppSpacing.kDefaultPadding * 0.95,
                      fontWeight: FontWeight.bold,
                      color: useThemeMode(
                        context,
                        light: getThemeColor(context)?.shade900,
                        dark: getThemeColor(context)?.shade100,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    debugPrint('[DATA TABLE BUILD] apiUrl: ${widget.apiUrl}, title: ${widget.title}');
    debugPrint('[DATA TABLE BUILD] Contains sale-data? ${widget.apiUrl.toLowerCase().contains('sale-data')}');

    return Scaffold(
      appBar: widget.isEmbedded ? null : AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.max,
          children: [
            Text(
              _localizedListTitle(loc),
            ).animate().slideX(
                  begin: -1.0,
                  end: 0.0,
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.easeInOut,
                ),
            if (jsonData != null && jsonData!['rows'] != null)
              IconButton(
                icon: FittedBox(
                  child: Countup(
                    begin: 0,
                    end: jsonData!['rows'].length.toDouble(),
                    prefix: "(",
                    suffix: ")",
                    style: TextStyle(
                      fontSize: AppSpacing.kDefaultPadding * 1.2,
                    ),
                  ),
                ),
                onPressed: () {},
                tooltip: "Total Rows",
              ).animate().slideX(
                    begin: 1.0,
                    end: 0.0,
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeInOut,
                  ),
          ],
        ),
        actions: [
          // Debug icon button
          if (jsonData?['debug_bar'] == true)
            IconButton(
              icon: const Icon(Icons.bug_report),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const DebugScreen()),
                );
              },
              tooltip: "Debug Console",
            ).animate().slideX(
                  begin: 1.0,
                  end: 0.0,
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.easeInOut,
                ),
          if (jsonData?['import_url'] != null)
            IconButton(
              icon: const Icon(FontAwesomeIcons.fileImport),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => DynamicFormScreen(
                      apiUrl: jsonData!['import_url'],
                      title: "Import",
                    ),
                  ),
                ).then((_) => fetchData(repeat: true));
              },
            ).animate().slideX(
                  begin: 1.0,
                  end: 0.0,
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.easeInOut,
                ),
          ...kAppBarTrailingWithProfile,
        ],
      ),
      drawer: widget.isEmbedded ? null : const AppDrawer(),
      body: AppLoader(
        isSyncing: isLoading,
        isForm: false,
        includeScrollView: false,
        child: Expanded(
          child: Column(
            children: [
              // sale-data is excluded here — its search/add/export row scrolls with content inside _buildSalesCardsView
              if (widget.apiUrl.toLowerCase().contains('employee') ||
                  widget.apiUrl.toLowerCase().contains('payroll') ||
                  widget.apiUrl.toLowerCase().contains('customer-data') ||
                  widget.apiUrl.toLowerCase().contains('supplier-data') ||
                  widget.apiUrl.toLowerCase().contains('category-data') ||
                  widget.apiUrl.toLowerCase().contains('transfer-data') ||
                  widget.apiUrl.toLowerCase().contains('adjustment-data') ||
                  widget.apiUrl.toLowerCase().contains('return-purchase-data') ||
                  widget.apiUrl.toLowerCase().contains('money-transfer-data') ||
                  widget.apiUrl.toLowerCase().contains('tax-data'))
                Builder(
                  builder: (context) {
                    final loc = AppLocalizations.of(context)!;
                    debugPrint('[BUTTON CONTAINER] Showing button container for: ${widget.apiUrl}');
                    return Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.kDefaultPadding),
                  color: useThemeMode(context, light: Colors.white, dark: AppColors.slateSwatch),
                  child: Column(
                    children: [
                      // Add Employee Button
                      if (widget.apiUrl.toLowerCase().contains('employee'))
                      Align(
                        alignment: Alignment.centerRight,
                        child: GestureDetector(
                          onTap: () {
                             showDialog(
                              context: context,
                              barrierColor: Colors.black54,
                              builder: (ctx) => Dialog(
                                backgroundColor: Colors.transparent,
                                insetPadding: const EdgeInsets.symmetric(horizontal: 24),
                                child: Container(
                                  width: double.infinity,
                                  constraints: BoxConstraints(
                                    maxWidth: 600,
                                    maxHeight: MediaQuery.of(context).size.height * 0.9,
                                  ),
                                  height: MediaQuery.of(context).size.height * 0.9,
                                  decoration: BoxDecoration(
                                    color: useThemeMode(context,
                                        light: AppColors.white, dark: AppColors.slateSwatch),
                                    borderRadius: BorderRadius.circular(20),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.2),
                                        blurRadius: 20,
                                        offset: const Offset(0, 10),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.max,
                                    children: [
                                      Expanded(
                                        child: SingleChildScrollView(
                                            padding: const EdgeInsets.all(AppSpacing.kDefaultPadding),
                                            child: ConstrainedBox(
                                              constraints: const BoxConstraints(maxWidth: 600),
                                              child: const AddEmployeeScreen(),
                                            ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ).then((_) => fetchData(repeat: true));
                          },
                          child: Container(
                            height: 40,
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            decoration: BoxDecoration(
                              color: const Color(0xFF2D71F8), // Primary-500
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.white.withOpacity(0.3), width: 1), 
                              boxShadow: [
                                 BoxShadow(color: const Color(0xFF1F75F6), spreadRadius: 1),
                                 BoxShadow(color: const Color(0xFF105AC9), spreadRadius: 2),
                                 BoxShadow(color: const Color.fromRGBO(16, 24, 40, 0.05), offset: const Offset(0, 5), blurRadius: 2),
                              ],
                            ),
                            child: Row(
                               mainAxisSize: MainAxisSize.min,
                               children: [
                                 const Icon(Icons.add, color: Colors.white, size: 18),
                                 const SizedBox(width: 8),
                                 Text(
                                   loc.addEmployee,
                                   style: const TextStyle(
                                     fontFamily: 'Public Sans',
                                     fontSize: 14,
                                     fontWeight: FontWeight.w500,
                                     color: Colors.white,
                                   ),
                                 ),
                               ],
                            ),
                          ),
                        ),
                      ),

                      // Add Payroll Button
                      if (widget.apiUrl.toLowerCase().contains('payroll'))
                      Align(
                        alignment: Alignment.centerRight,
                        child: GestureDetector(
                          onTap: () {
                             showDialog(
                               context: context,
                               barrierColor: Colors.black54,
                               builder: (ctx) => Dialog(
                                 backgroundColor: Colors.transparent,
                                 insetPadding: const EdgeInsets.symmetric(horizontal: 24),
                                 child: Container(
                                   width: double.infinity,
                                   constraints: BoxConstraints(
                                     maxWidth: 600,
                                     maxHeight: MediaQuery.of(context).size.height * 0.9,
                                   ),
                                   height: MediaQuery.of(context).size.height * 0.9,
                                   decoration: BoxDecoration(
                                     color: useThemeMode(context,
                                         light: AppColors.white, dark: AppColors.slateSwatch),
                                     borderRadius: BorderRadius.circular(20),
                                     boxShadow: [
                                       BoxShadow(
                                         color: Colors.black.withOpacity(0.2),
                                         blurRadius: 20,
                                         offset: const Offset(0, 10),
                                       ),
                                     ],
                                   ),
                                   child: Column(
                                     mainAxisSize: MainAxisSize.max,
                                     children: [
                                       Expanded(
                                         child: SingleChildScrollView(
                                             padding: const EdgeInsets.all(AppSpacing.kDefaultPadding),
                                             child: ConstrainedBox(
                                               constraints: const BoxConstraints(maxWidth: 600),
                                               child: const AddPayrollScreen(),
                                             ),
                                         ),
                                       ),
                                     ],
                                   ),
                                 ),
                               ),
                             ).then((_) => fetchData(repeat: true));
                          },
                          child: Container(
                            height: 40,
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            decoration: BoxDecoration(
                              color: const Color(0xFF2D71F8), // Primary-500
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.white.withOpacity(0.3), width: 1), 
                              boxShadow: [
                                 BoxShadow(color: const Color(0xFF1F75F6), spreadRadius: 1),
                                 BoxShadow(color: const Color(0xFF105AC9), spreadRadius: 2),
                                 BoxShadow(color: const Color.fromRGBO(16, 24, 40, 0.05), offset: const Offset(0, 5), blurRadius: 2),
                              ],
                            ),
                            child: Row(
                               mainAxisSize: MainAxisSize.min,
                               children: [
                                 const Icon(Icons.add, color: Colors.white, size: 18),
                                 const SizedBox(width: 8),
                                 Text(
                                   loc.addPayroll,
                                   style: const TextStyle(
                                     fontFamily: 'Public Sans',
                                     fontSize: 14,
                                     fontWeight: FontWeight.w500,
                                     color: Colors.white,
                                   ),
                                 ),
                               ],
                            ),
                          ),
                        ),
                      ),

                      // Add Customer Button
                      if (widget.apiUrl.toLowerCase().contains('customer-data'))
                      Align(
                        alignment: Alignment.centerRight,
                        child: GestureDetector(
                          onTap: () {
                             showDialog(
                               context: context,
                               barrierColor: Colors.black54,
                               builder: (ctx) => Dialog(
                                 backgroundColor: Colors.transparent,
                                 insetPadding: const EdgeInsets.symmetric(horizontal: 24),
                                 child: Container(
                                   width: double.infinity,
                                   constraints: BoxConstraints(
                                     maxWidth: 600,
                                     maxHeight: MediaQuery.of(context).size.height * 0.9,
                                   ),
                                   height: MediaQuery.of(context).size.height * 0.9,
                                   decoration: BoxDecoration(
                                     color: useThemeMode(context,
                                         light: AppColors.white, dark: AppColors.slateSwatch),
                                     borderRadius: BorderRadius.circular(20),
                                     boxShadow: [
                                       BoxShadow(
                                         color: Colors.black.withOpacity(0.2),
                                         blurRadius: 20,
                                         offset: const Offset(0, 10),
                                       ),
                                     ],
                                   ),
                                   child: Column(
                                     mainAxisSize: MainAxisSize.max,
                                     children: [
                                       Expanded(
                                        child: SingleChildScrollView(
                                           padding: const EdgeInsets.all(AppSpacing.kDefaultPadding),
                                           child: ConstrainedBox(
                                             constraints: const BoxConstraints(maxWidth: 600),
                                             child: const AddCustomerScreen(),
                                           ),
                                       ),
                                       ),
                                     ],
                                   ),
                                 ),
                               ),
                             ).then((_) => fetchData(repeat: true));
                          },
                          child: Container(
                            height: 40,
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            decoration: BoxDecoration(
                              color: const Color(0xFF2D71F8), // Primary-500
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.white.withOpacity(0.3), width: 1), 
                              boxShadow: [
                                 BoxShadow(color: const Color(0xFF1F75F6), spreadRadius: 1),
                                 BoxShadow(color: const Color(0xFF105AC9), spreadRadius: 2),
                                 BoxShadow(color: const Color.fromRGBO(16, 24, 40, 0.05), offset: const Offset(0, 5), blurRadius: 2),
                              ],
                            ),
                            child: Row(
                               mainAxisSize: MainAxisSize.min,
                               children: [
                                 const Icon(Icons.add, color: Colors.white, size: 18),
                                 const SizedBox(width: 8),
                                 Text(
                                   loc.addCustomer,
                                   style: const TextStyle(
                                     fontFamily: 'Public Sans',
                                     fontSize: 14,
                                     fontWeight: FontWeight.w500,
                                     color: Colors.white,
                                   ),
                                 ),
                               ],
                            ),
                          ),
                        ),
                      ),
                      

                      // Add Supplier Button
                      if (widget.apiUrl.toLowerCase().contains('supplier-data'))
                      Align(
                        alignment: Alignment.centerRight,
                        child: GestureDetector(
                          onTap: () {
                             showDialog(
                               context: context,
                               barrierColor: Colors.black54,
                               builder: (ctx) => Dialog(
                                 backgroundColor: Colors.transparent,
                                 insetPadding: const EdgeInsets.symmetric(horizontal: 24),
                                 child: Container(
                                   width: double.infinity,
                                   constraints: BoxConstraints(
                                     maxWidth: 600,
                                     maxHeight: MediaQuery.of(context).size.height * 0.9,
                                   ),
                                   height: MediaQuery.of(context).size.height * 0.9,
                                   decoration: BoxDecoration(
                                     color: useThemeMode(context,
                                         light: AppColors.white, dark: AppColors.slateSwatch),
                                     borderRadius: BorderRadius.circular(20),
                                     boxShadow: [
                                       BoxShadow(
                                         color: Colors.black.withOpacity(0.2),
                                         blurRadius: 20,
                                         offset: const Offset(0, 10),
                                       ),
                                     ],
                                   ),
                                   child: Column(
                                     mainAxisSize: MainAxisSize.max,
                                     children: [
                                       Expanded(
                                        child: SingleChildScrollView(
                                           padding: const EdgeInsets.all(AppSpacing.kDefaultPadding),
                                           child: ConstrainedBox(
                                             constraints: const BoxConstraints(maxWidth: 600),
                                             child: const AddSupplierScreen(),
                                           ),
                                       ),
                                       ),
                                     ],
                                   ),
                                 ),
                               ),
                             ).then((_) => fetchData(repeat: true));
                          },
                          child: Container(
                            height: 40,
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            decoration: BoxDecoration(
                              color: const Color(0xFF2D71F8), // Primary-500
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.white.withOpacity(0.3), width: 1), 
                              boxShadow: [
                                 BoxShadow(color: const Color(0xFF1F75F6), spreadRadius: 1),
                                 BoxShadow(color: const Color(0xFF105AC9), spreadRadius: 2),
                                 BoxShadow(color: const Color.fromRGBO(16, 24, 40, 0.05), offset: const Offset(0, 5), blurRadius: 2),
                              ],
                            ),
                            child: Row(
                               mainAxisSize: MainAxisSize.min,
                               children: [
                                 const Icon(Icons.add, color: Colors.white, size: 18),
                                 const SizedBox(width: 8),
                                 Text(
                                   loc.addSupplier,
                                   style: const TextStyle(
                                     fontFamily: 'Public Sans',
                                     fontSize: 14,
                                     fontWeight: FontWeight.w500,
                                     color: Colors.white,
                                   ),
                                 ),
                               ],
                            ),
                          ),
                        ),
                      ),
                      
                      const SizedBox(height: 12),
                      


                      // Add Category Button
                      if (widget.apiUrl.toLowerCase().contains('category-data'))
                      Align(
                        alignment: Alignment.centerRight,
                        child: GestureDetector(
                          onTap: () {
                             showDialog(
                               context: context,
                               barrierColor: Colors.black54,
                               builder: (ctx) => Dialog(
                                 backgroundColor: Colors.transparent,
                                 insetPadding: const EdgeInsets.symmetric(horizontal: 24),
                                 child: Container(
                                   width: double.infinity,
                                   constraints: BoxConstraints(
                                     maxWidth: 600,
                                     maxHeight: MediaQuery.of(context).size.height * 0.9,
                                   ),
                                   height: MediaQuery.of(context).size.height * 0.9,
                                   decoration: BoxDecoration(
                                     color: useThemeMode(context,
                                         light: AppColors.white, dark: AppColors.slateSwatch),
                                     borderRadius: BorderRadius.circular(20),
                                     boxShadow: [
                                       BoxShadow(
                                         color: Colors.black.withOpacity(0.2),
                                         blurRadius: 20,
                                         offset: const Offset(0, 10),
                                       ),
                                     ],
                                   ),
                                   child: Column(
                                     mainAxisSize: MainAxisSize.max,
                                     children: [
                                       Expanded(
                                        child: SingleChildScrollView(
                                           padding: const EdgeInsets.all(AppSpacing.kDefaultPadding),
                                           child: ConstrainedBox(
                                             constraints: const BoxConstraints(maxWidth: 600),
                                             child: const AddCategoryScreen(),
                                           ),
                                       ),
                                       ),
                                     ],
                                   ),
                                 ),
                               ),
                             ).then((_) => fetchData(repeat: true));
                          },
                          child: Container(
                            height: 40,
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            decoration: BoxDecoration(
                              color: const Color(0xFF2D71F8), // Primary-500
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.white.withOpacity(0.3), width: 1), 
                              boxShadow: [
                                 BoxShadow(color: const Color(0xFF1F75F6), spreadRadius: 1),
                                 BoxShadow(color: const Color(0xFF105AC9), spreadRadius: 2),
                                 BoxShadow(color: const Color.fromRGBO(16, 24, 40, 0.05), offset: const Offset(0, 5), blurRadius: 2),
                              ],
                            ),
                            child: Row(
                               mainAxisSize: MainAxisSize.min,
                               children: [
                                 const Icon(Icons.add, color: Colors.white, size: 18),
                                 const SizedBox(width: 8),
                                 Text(
                                   loc.addCategory,
                                   style: const TextStyle(
                                     fontFamily: 'Public Sans',
                                     fontSize: 14,
                                     fontWeight: FontWeight.w500,
                                     color: Colors.white,
                                   ),
                                 ),
                               ],
                            ),
                          ),
                        ),
                      ),

                      // Add Sale Button
                      if (widget.apiUrl.toLowerCase().contains('sale-data') &&
                          !widget.apiUrl.toLowerCase().contains('return-sale'))
                      Builder(
                        builder: (context) {
                          debugPrint('[ADD SALE BUTTON] Rendering Add Sale button for apiUrl: ${widget.apiUrl}');
                          return Align(
                            alignment: Alignment.centerRight,
                            child: GestureDetector(
                              onTap: () {
                                 showDialog(
                                   context: context,
                                   barrierColor: Colors.black54,
                                   builder: (ctx) => Dialog(
                                     backgroundColor: Colors.transparent,
                                     insetPadding: const EdgeInsets.symmetric(horizontal: 24),
                                     child: Container(
                                       width: double.infinity,
                                       constraints: BoxConstraints(
                                         maxWidth: 600,
                                         maxHeight: MediaQuery.of(context).size.height * 0.9,
                                       ),
                                       height: MediaQuery.of(context).size.height * 0.9,
                                       decoration: BoxDecoration(
                                         color: useThemeMode(context,
                                             light: AppColors.white, dark: AppColors.slateSwatch),
                                         borderRadius: BorderRadius.circular(20),
                                         boxShadow: [
                                           BoxShadow(
                                             color: Colors.black.withOpacity(0.2),
                                             blurRadius: 20,
                                             offset: const Offset(0, 10),
                                           ),
                                         ],
                                       ),
                                       child: Column(
                                         mainAxisSize: MainAxisSize.max,
                                         children: [
                                           Expanded(
                                            child: SingleChildScrollView(
                                               padding: const EdgeInsets.all(AppSpacing.kDefaultPadding),
                                               child: ConstrainedBox(
                                                 constraints: const BoxConstraints(maxWidth: 600),
                                                 child: const AddSaleScreen(),
                                               ),
                                           ),
                                           ),
                                         ],
                                       ),
                                     ),
                                   ),
                                 ).then((result) {
                                   if (result == true) {
                                     fetchData(repeat: true);
                                   }
                                 });
                              },
                              child: Container(
                                height: 40,
                                padding: const EdgeInsets.symmetric(horizontal: 20),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF2D71F8), // Primary-500
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: Colors.white.withOpacity(0.3), width: 1), 
                                  boxShadow: [
                                     BoxShadow(color: const Color(0xFF1F75F6), spreadRadius: 1),
                                     BoxShadow(color: const Color(0xFF105AC9), spreadRadius: 2),
                                     BoxShadow(color: const Color.fromRGBO(16, 24, 40, 0.05), offset: const Offset(0, 5), blurRadius: 2),
                                  ],
                                ),
                                child: Row(
                                   mainAxisSize: MainAxisSize.min,
                                   children: [
                                     const Icon(Icons.add, color: Colors.white, size: 18),
                                     const SizedBox(width: 8),
                                     Text(
                                       loc.addSale,
                                       style: const TextStyle(
                                         fontFamily: 'Public Sans',
                                         fontSize: 14,
                                         fontWeight: FontWeight.w500,
                                         color: Colors.white,
                                       ),
                                     ),
                                   ],
                                ),
                              ),
                            ),
                          );
                        }
                      ),

                      // Add Transfer Button
                      if (widget.apiUrl.toLowerCase().contains('transfer-data') && !widget.apiUrl.toLowerCase().contains('money-transfer-data'))
                      Align(
                        alignment: Alignment.centerRight,
                        child: GestureDetector(
                          onTap: () {
                             showDialog(
                               context: context,
                               barrierColor: Colors.black54,
                               builder: (ctx) => Dialog(
                                 backgroundColor: Colors.transparent,
                                 insetPadding: const EdgeInsets.symmetric(horizontal: 24),
                                 child: Container(
                                   width: double.infinity,
                                   constraints: BoxConstraints(
                                     maxWidth: 600,
                                     maxHeight: MediaQuery.of(context).size.height * 0.9,
                                   ),
                                   height: MediaQuery.of(context).size.height * 0.9,
                                   decoration: BoxDecoration(
                                     color: useThemeMode(context,
                                         light: AppColors.white, dark: AppColors.slateSwatch),
                                     borderRadius: BorderRadius.circular(20),
                                     boxShadow: [
                                       BoxShadow(
                                         color: Colors.black.withOpacity(0.2),
                                         blurRadius: 20,
                                         offset: const Offset(0, 10),
                                       ),
                                     ],
                                   ),
                                   child: Column(
                                     mainAxisSize: MainAxisSize.max,
                                     children: [
                                       Expanded(
                                        child: SingleChildScrollView(
                                           padding: const EdgeInsets.all(AppSpacing.kDefaultPadding),
                                           child: ConstrainedBox(
                                             constraints: const BoxConstraints(maxWidth: 600),
                                             child: const AddTransferScreen(),
                                           ),
                                       ),
                                       ),
                                     ],
                                   ),
                                 ),
                               ),
                             ).then((_) => fetchData(repeat: true));
                          },
                          child: Container(
                            height: 40,
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            decoration: BoxDecoration(
                              color: const Color(0xFF2D71F8), // Primary-500
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.white.withOpacity(0.3), width: 1), 
                              boxShadow: [
                                 BoxShadow(color: const Color(0xFF1F75F6), spreadRadius: 1),
                                 BoxShadow(color: const Color(0xFF105AC9), spreadRadius: 2),
                                 BoxShadow(color: const Color.fromRGBO(16, 24, 40, 0.05), offset: const Offset(0, 5), blurRadius: 2),
                              ],
                            ),
                            child: Row(
                               mainAxisSize: MainAxisSize.min,
                               children: [
                                 const Icon(Icons.add, color: Colors.white, size: 18),
                                 const SizedBox(width: 8),
                                 Text(
                                   loc.addTransfer,
                                   style: const TextStyle(
                                     fontFamily: 'Public Sans',
                                     fontSize: 14,
                                     fontWeight: FontWeight.w500,
                                     color: Colors.white,
                                   ),
                                 ),
                               ],
                            ),
                          ),
                        ),
                      ),
                      
                      // Add Adjustment Button
                      if (widget.apiUrl.toLowerCase().contains('adjustment-data'))
                      Align(
                        alignment: Alignment.centerRight,
                        child: GestureDetector(
                          onTap: () {
                             showDialog(
                               context: context,
                               barrierColor: Colors.black54,
                               builder: (ctx) => Dialog(
                                 backgroundColor: Colors.transparent,
                                 insetPadding: const EdgeInsets.symmetric(horizontal: 24),
                                 child: Container(
                                   width: double.infinity,
                                   constraints: BoxConstraints(
                                     maxWidth: 600,
                                     maxHeight: MediaQuery.of(context).size.height * 0.9,
                                   ),
                                   height: MediaQuery.of(context).size.height * 0.9,
                                   decoration: BoxDecoration(
                                     color: useThemeMode(context,
                                         light: AppColors.white, dark: AppColors.slateSwatch),
                                     borderRadius: BorderRadius.circular(20),
                                     boxShadow: [
                                       BoxShadow(
                                         color: Colors.black.withOpacity(0.2),
                                         blurRadius: 20,
                                         offset: const Offset(0, 10),
                                       ),
                                     ],
                                   ),
                                   child: Column(
                                     mainAxisSize: MainAxisSize.max,
                                     children: [
                                       Expanded(
                                        child: SingleChildScrollView(
                                           padding: const EdgeInsets.all(AppSpacing.kDefaultPadding),
                                           child: ConstrainedBox(
                                             constraints: const BoxConstraints(maxWidth: 600),
                                             child: const AddAdjustmentScreen(),
                                           ),
                                       ),
                                       ),
                                     ],
                                   ),
                                 ),
                               ),
                             ).then((_) => fetchData(repeat: true));
                          },
                          child: Container(
                            height: 40,
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            decoration: BoxDecoration(
                              color: const Color(0xFF2D71F8), // Primary-500
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.white.withOpacity(0.3), width: 1), 
                              boxShadow: [
                                 BoxShadow(color: const Color(0xFF1F75F6), spreadRadius: 1),
                                 BoxShadow(color: const Color(0xFF105AC9), spreadRadius: 2),
                                 BoxShadow(color: const Color.fromRGBO(16, 24, 40, 0.05), offset: const Offset(0, 5), blurRadius: 2),
                              ],
                            ),
                            child: Row(
                               mainAxisSize: MainAxisSize.min,
                               children: [
                                 const Icon(Icons.add, color: Colors.white, size: 18),
                                 const SizedBox(width: 8),
                                 Text(
                                   loc.addAdjustment,
                                   style: const TextStyle(
                                     fontFamily: 'Public Sans',
                                     fontSize: 14,
                                     fontWeight: FontWeight.w500,
                                     color: Colors.white,
                                   ),
                                 ),
                               ],
                            ),
                          ),
                        ),
                      ),
                      
                      // Add Coupon Button
                      if (widget.apiUrl.toLowerCase().contains('coupon-data'))
                      Align(
                        alignment: Alignment.centerRight,
                        child: GestureDetector(
                          onTap: () {
                             showDialog(
                               context: context,
                               barrierColor: Colors.black54,
                               builder: (ctx) => Dialog(
                                 backgroundColor: Colors.transparent,
                                 insetPadding: const EdgeInsets.symmetric(horizontal: 24),
                                 child: Container(
                                   width: double.infinity,
                                   constraints: BoxConstraints(
                                     maxWidth: 600,
                                     maxHeight: MediaQuery.of(context).size.height * 0.9,
                                   ),
                                   height: MediaQuery.of(context).size.height * 0.9,
                                   decoration: BoxDecoration(
                                     color: useThemeMode(context,
                                         light: AppColors.white, dark: AppColors.slateSwatch),
                                     borderRadius: BorderRadius.circular(20),
                                     boxShadow: [
                                       BoxShadow(
                                         color: Colors.black.withOpacity(0.2),
                                         blurRadius: 20,
                                         offset: const Offset(0, 10),
                                       ),
                                     ],
                                   ),
                                   child: Column(
                                     mainAxisSize: MainAxisSize.max,
                                     children: [
                                       Expanded(
                                        child: SingleChildScrollView(
                                           padding: const EdgeInsets.all(AppSpacing.kDefaultPadding),
                                           child: ConstrainedBox(
                                             constraints: const BoxConstraints(maxWidth: 600),
                                             child: const AddCouponScreen(),
                                           ),
                                       ),
                                       ),
                                     ],
                                   ),
                                 ),
                               ),
                             ).then((_) => fetchData(repeat: true));
                          },
                          child: Container(
                            height: 40,
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            decoration: BoxDecoration(
                              color: const Color(0xFF2D71F8), // Primary-500
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.white.withOpacity(0.3), width: 1), 
                              boxShadow: [
                                 BoxShadow(color: const Color(0xFF1F75F6), spreadRadius: 1),
                                 BoxShadow(color: const Color(0xFF105AC9), spreadRadius: 2),
                                 BoxShadow(color: const Color.fromRGBO(16, 24, 40, 0.05), offset: const Offset(0, 5), blurRadius: 2),
                              ],
                            ),
                            child: Row(
                               mainAxisSize: MainAxisSize.min,
                               children: [
                                 const Icon(Icons.add, color: Colors.white, size: 18),
                                 const SizedBox(width: 8),
                                 Text(
                                   loc.addCoupon,
                                   style: const TextStyle(
                                     fontFamily: 'Public Sans',
                                     fontSize: 14,
                                     fontWeight: FontWeight.w500,
                                     color: Colors.white,
                                   ),
                                 ),
                               ],
                            ),
                          ),
                        ),
                      ),
                      
                      // Add Purchase Return Button
                      if (widget.apiUrl.toLowerCase().contains('return-purchase-data'))
                      Align(
                        alignment: Alignment.centerRight,
                        child: GestureDetector(
                          onTap: () {
                             showDialog(
                               context: context,
                               barrierColor: Colors.black54,
                               builder: (ctx) => Dialog(
                                 backgroundColor: Colors.transparent,
                                 insetPadding: const EdgeInsets.symmetric(horizontal: 24),
                                 child: Container(
                                   width: double.infinity,
                                   constraints: BoxConstraints(
                                     maxWidth: 600,
                                     maxHeight: MediaQuery.of(context).size.height * 0.9,
                                   ),
                                   height: MediaQuery.of(context).size.height * 0.9,
                                   decoration: BoxDecoration(
                                     color: useThemeMode(context,
                                         light: AppColors.white, dark: AppColors.slateSwatch),
                                     borderRadius: BorderRadius.circular(20),
                                     boxShadow: [
                                       BoxShadow(
                                         color: Colors.black.withOpacity(0.2),
                                         blurRadius: 20,
                                         offset: const Offset(0, 10),
                                       ),
                                     ],
                                   ),
                                   child: Column(
                                     mainAxisSize: MainAxisSize.max,
                                     children: [
                                       Expanded(
                                        child: SingleChildScrollView(
                                           padding: const EdgeInsets.all(AppSpacing.kDefaultPadding),
                                           child: ConstrainedBox(
                                             constraints: const BoxConstraints(maxWidth: 600),
                                             child: const AddReturnPurchaseScreen(),
                                           ),
                                       ),
                                       ),
                                     ],
                                   ),
                                 ),
                               ),
                             ).then((_) => fetchData(repeat: true));
                          },
                          child: Container(
                            height: 40,
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            decoration: BoxDecoration(
                              color: const Color(0xFF2D71F8), // Primary-500
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.white.withOpacity(0.3), width: 1), 
                              boxShadow: [
                                 BoxShadow(color: const Color(0xFF1F75F6), spreadRadius: 1),
                                 BoxShadow(color: const Color(0xFF105AC9), spreadRadius: 2),
                                 BoxShadow(color: const Color.fromRGBO(16, 24, 40, 0.05), offset: const Offset(0, 5), blurRadius: 2),
                              ],
                            ),
                            child: Row(
                               mainAxisSize: MainAxisSize.min,
                               children: [
                                 const Icon(Icons.add, color: Colors.white, size: 18),
                                 const SizedBox(width: 8),
                                 Text(
                                   loc.addPurchaseReturn,
                                   style: const TextStyle(
                                     fontFamily: 'Public Sans',
                                     fontSize: 14,
                                     fontWeight: FontWeight.w500,
                                     color: Colors.white,
                                   ),
                                 ),
                               ],
                            ),
                          ),
                        ),
                      ),
                      
                      // Add Expense Button
                      if (widget.apiUrl.toLowerCase().contains('expense-data'))
                      Align(
                        alignment: Alignment.centerRight,
                        child: GestureDetector(
                          onTap: () {
                             showDialog(
                               context: context,
                               barrierColor: Colors.black54,
                               builder: (ctx) => Dialog(
                                 backgroundColor: Colors.transparent,
                                 insetPadding: const EdgeInsets.symmetric(horizontal: 24),
                                 child: Container(
                                   width: double.infinity,
                                   constraints: BoxConstraints(
                                     maxWidth: 600,
                                     maxHeight: MediaQuery.of(context).size.height * 0.9,
                                   ),
                                   height: MediaQuery.of(context).size.height * 0.9,
                                   decoration: BoxDecoration(
                                     color: useThemeMode(context,
                                         light: AppColors.white, dark: AppColors.slateSwatch),
                                     borderRadius: BorderRadius.circular(20),
                                     boxShadow: [
                                       BoxShadow(
                                         color: Colors.black.withOpacity(0.2),
                                         blurRadius: 20,
                                         offset: const Offset(0, 10),
                                       ),
                                     ],
                                   ),
                                   child: Column(
                                     mainAxisSize: MainAxisSize.max,
                                     children: [
                                       Expanded(
                                        child: SingleChildScrollView(
                                           padding: const EdgeInsets.all(AppSpacing.kDefaultPadding),
                                           child: ConstrainedBox(
                                             constraints: const BoxConstraints(maxWidth: 600),
                                             child: const AddExpenseScreen(),
                                           ),
                                       ),
                                       ),
                                     ],
                                   ),
                                 ),
                               ),
                             ).then((_) => fetchData(repeat: true));
                          },
                          child: Container(
                            height: 40,
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            decoration: BoxDecoration(
                              color: const Color(0xFF2D71F8), // Primary-500
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.white.withOpacity(0.3), width: 1), 
                              boxShadow: [
                                 BoxShadow(color: const Color(0xFF1F75F6), spreadRadius: 1),
                                 BoxShadow(color: const Color(0xFF105AC9), spreadRadius: 2),
                                 BoxShadow(color: const Color.fromRGBO(16, 24, 40, 0.05), offset: const Offset(0, 5), blurRadius: 2),
                              ],
                            ),
                            child: Row(
                               mainAxisSize: MainAxisSize.min,
                               children: [
                                 const Icon(Icons.add, color: Colors.white, size: 18),
                                 const SizedBox(width: 8),
                                 Text(
                                   loc.addExpense,
                                   style: const TextStyle(
                                     fontFamily: 'Public Sans',
                                     fontSize: 14,
                                     fontWeight: FontWeight.w500,
                                     color: Colors.white,
                                   ),
                                 ),
                               ],
                            ),
                          ),
                        ),
                      ),
                      
                      // Add Money Transfer Button
                      if (widget.apiUrl.toLowerCase().contains('money-transfer-data'))
                      Align(
                        alignment: Alignment.centerRight,
                        child: GestureDetector(
                          onTap: () {
                             showDialog(
                               context: context,
                               barrierColor: Colors.black54,
                               builder: (ctx) => Dialog(
                                 backgroundColor: Colors.transparent,
                                 insetPadding: const EdgeInsets.symmetric(horizontal: 24),
                                 child: Container(
                                   width: double.infinity,
                                   constraints: BoxConstraints(
                                     maxWidth: 600,
                                     maxHeight: MediaQuery.of(context).size.height * 0.9,
                                   ),
                                   height: MediaQuery.of(context).size.height * 0.9,
                                   decoration: BoxDecoration(
                                     color: useThemeMode(context,
                                         light: AppColors.white, dark: AppColors.slateSwatch),
                                     borderRadius: BorderRadius.circular(20),
                                     boxShadow: [
                                       BoxShadow(
                                         color: Colors.black.withOpacity(0.2),
                                         blurRadius: 20,
                                         offset: const Offset(0, 10),
                                       ),
                                     ],
                                   ),
                                   child: Column(
                                     mainAxisSize: MainAxisSize.max,
                                     children: [
                                       Expanded(
                                        child: SingleChildScrollView(
                                           padding: const EdgeInsets.all(AppSpacing.kDefaultPadding),
                                           child: ConstrainedBox(
                                             constraints: const BoxConstraints(maxWidth: 600),
                                             child: const AddMoneyTransferScreen(),
                                           ),
                                       ),
                                       ),
                                     ],
                                   ),
                                 ),
                               ),
                             ).then((_) => fetchData(repeat: true));
                          },
                          child: Container(
                            height: 40,
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            decoration: BoxDecoration(
                              color: const Color(0xFF2D71F8), // Primary-500
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.white.withOpacity(0.3), width: 1), 
                              boxShadow: [
                                 BoxShadow(color: const Color(0xFF1F75F6), spreadRadius: 1),
                                 BoxShadow(color: const Color(0xFF105AC9), spreadRadius: 2),
                                 BoxShadow(color: const Color.fromRGBO(16, 24, 40, 0.05), offset: const Offset(0, 5), blurRadius: 2),
                              ],
                            ),
                            child: Row(
                               mainAxisSize: MainAxisSize.min,
                               children: [
                                 Icon(Icons.add, color: Colors.white, size: 18),
                                 SizedBox(width: 8),
                                 Text(
                                   loc.addMoneyTransfer,
                                   style: TextStyle(
                                     fontFamily: 'Public Sans',
                                     fontSize: 14,
                                     fontWeight: FontWeight.w500,
                                     color: Colors.white,
                                   ),
                                 ),
                               ],
                            ),
                          ),
                        ),
                      ),
                      
                      // Add Tax Button
                      if (widget.apiUrl.toLowerCase().contains('tax-data'))
                      Align(
                        alignment: Alignment.centerRight,
                        child: GestureDetector(
                          onTap: () {
                             showDialog(
                               context: context,
                               barrierColor: Colors.black54,
                               builder: (ctx) => Dialog(
                                 backgroundColor: Colors.transparent,
                                 insetPadding: const EdgeInsets.symmetric(horizontal: 24),
                                 child: Container(
                                   width: double.infinity,
                                   constraints: BoxConstraints(
                                     maxWidth: 600,
                                     maxHeight: MediaQuery.of(context).size.height * 0.9,
                                   ),
                                   height: MediaQuery.of(context).size.height * 0.9,
                                   decoration: BoxDecoration(
                                     color: useThemeMode(context,
                                         light: AppColors.white, dark: AppColors.slateSwatch),
                                     borderRadius: BorderRadius.circular(20),
                                     boxShadow: [
                                       BoxShadow(
                                         color: Colors.black.withOpacity(0.2),
                                         blurRadius: 20,
                                         offset: const Offset(0, 10),
                                       ),
                                     ],
                                   ),
                                   child: Column(
                                     mainAxisSize: MainAxisSize.max,
                                     children: [
                                       Expanded(
                                        child: SingleChildScrollView(
                                           padding: const EdgeInsets.all(AppSpacing.kDefaultPadding),
                                           child: ConstrainedBox(
                                             constraints: const BoxConstraints(maxWidth: 600),
                                             child: const AddTaxScreen(),
                                           ),
                                       ),
                                       ),
                                     ],
                                   ),
                                 ),
                               ),
                             ).then((_) => fetchData(repeat: true));
                          },
                          child: Container(
                            height: 40,
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            decoration: BoxDecoration(
                              color: const Color(0xFF2D71F8), // Primary-500
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.white.withOpacity(0.3), width: 1), 
                              boxShadow: [
                                 BoxShadow(color: const Color(0xFF1F75F6), spreadRadius: 1),
                                 BoxShadow(color: const Color(0xFF105AC9), spreadRadius: 2),
                                 BoxShadow(color: const Color.fromRGBO(16, 24, 40, 0.05), offset: const Offset(0, 5), blurRadius: 2),
                              ],
                            ),
                            child: Row(
                               mainAxisSize: MainAxisSize.min,
                               children: [
                                 Icon(Icons.add, color: Colors.white, size: 18),
                                 SizedBox(width: 8),
                                 Text(
                                   loc.addTax,
                                   style: TextStyle(
                                     fontFamily: 'Public Sans',
                                     fontSize: 14,
                                     fontWeight: FontWeight.w500,
                                     color: Colors.white,
                                   ),
                                 ),
                               ],
                            ),
                          ),
                        ),
                      ),
                      
                      const SizedBox(height: 12),
                      
                      // Search Bar
                      Container(
                        height: 44,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: Row(
                          children: [
                            const SizedBox(width: 12),
                            Icon(Icons.search, color: Colors.grey.shade500, size: 20),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextField(
                                controller: _searchController,
                                decoration: InputDecoration(
                                  hintText: loc.catalogSearchByNameOrId,
                                  hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 14),
                                  border: InputBorder.none,
                                  isDense: true,
                                  contentPadding: EdgeInsets.zero,
                                ),
                                style: const TextStyle(fontSize: 14, color: Colors.black87),
                                onChanged: (value) {
                                  if (_debounce?.isActive ?? false) _debounce!.cancel();
                                  _debounce = Timer(const Duration(milliseconds: 500), () {
                                    fetchData(repeat: true);
                                  });
                                },
                              ),
                            ),
                            if (_searchController.text.isNotEmpty)
                              IconButton(
                                icon: Icon(Icons.close, color: Colors.grey.shade400, size: 18),
                                onPressed: () {
                                  _searchController.clear();
                                  fetchData(repeat: true);
                                },
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                              ),
                            const SizedBox(width: 8),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 12),
                      
                      /*
                      // Export Button
                      GestureDetector(
                        onTap: () {
                          showModalBottomSheet(
                            context: context,
                            builder: (BuildContext context) {
                              return SafeArea(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(vertical: 20),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      ListTile(
                                        leading: const Icon(Icons.picture_as_pdf),
                                        title: const Text('Export as .PDF'),
                                        onTap: () {
                                          Navigator.pop(context);
                                          showSnackBar("Export to PDF functionality not available yet", context);
                                        },
                                      ),
                                      ListTile(
                                        leading: const Icon(FontAwesomeIcons.fileExcel),
                                        title: const Text('Export as .XLSX'),
                                        onTap: () {
                                          Navigator.pop(context);
                                          showSnackBar("Export to Excel functionality not available yet", context);
                                        },
                                      ),
                                      ListTile(
                                        leading: const Icon(FontAwesomeIcons.fileCsv),
                                        title: const Text('Export as .CSV'),
                                        onTap: () {
                                          Navigator.pop(context);
                                          showSnackBar("Export to CSV functionality not available yet", context);
                                        },
                                      ),
                                      ListTile(
                                        leading: const Icon(Icons.print),
                                        title: const Text('Print Employee List'),
                                        onTap: () {
                                          Navigator.pop(context);
                                          showSnackBar("Print functionality not available yet", context);
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          );
                        },
                        child: Container(
                          height: 44,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.grey.shade300),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.output, size: 20, color: Colors.grey.shade700),
                                  const SizedBox(width: 8),
                                  Text(
                                    "Export/Print List",
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.grey.shade800,
                                    ),
                                  ),
                                ],
                              ),
                              Icon(Icons.keyboard_arrow_down, color: Colors.grey.shade700, size: 20),
                            ],
                          ),
                        ),
                      ),
                      */
                    ],
                  ),
                );
                  }
                ),
              Expanded(
                child: LiquidPullToRefresh(
                  color: useThemeMode(
                    context,
                    light: getThemeColor(context)?.shade400.withOpacity(0.2),
                    dark: getThemeColor(context)?.shade900.withOpacity(0.2),
                  ),
                  backgroundColor: useThemeMode(
                    context,
                    light: getThemeColor(context),
                    dark: getThemeColor(context)?.shade100,
                  ),
                  onRefresh: () => fetchData(repeat: true),
                  child: jsonData == null && !_isSearchLoading
                      ? Center(
                          child: CircularProgressIndicator.adaptive(),
                        )
                      : (jsonData!['rows'] == null ||
                              // Only fall back when user is in table mode but columns are unavailable.
                              (!isListView &&
                                  (jsonData!['columns'] == null ||
                                      (jsonData!['columns'] as List).isEmpty)))
                              ? Builder(
                                  builder: (context) {
                                    final apiLower = widget.apiUrl.toLowerCase();

                                    // Keep top actions visible on these card-style screens even when empty.
                                    if (apiLower.contains('return-sale-data') ||
                                        apiLower.contains('return-sales/return-sale-data')) {
                                      return Column(
                                        children: [
                                          if (_isReturnSalesFilterApplying || (isLoading && _currentPage == 1))
                                            const LinearProgressIndicator(
                                              backgroundColor: Color(0xFFE5E7EB),
                                              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF2D71F8)),
                                            ),
                                          Expanded(child: _buildReturnSaleCardsView(_scrollController)),
                                        ],
                                      );
                                    }
                                    if (apiLower.contains('coupon-data')) {
                                      return Column(
                                        children: [
                                          Expanded(child: _buildCouponCardsView(_scrollController)),
                                        ],
                                      );
                                    }
                                    if (apiLower.contains('sale-data')) {
                                      return Column(
                                        children: [
                                          if (_isSalesFilterApplying || (isLoading && _currentPage == 1))
                                            const LinearProgressIndicator(
                                              backgroundColor: Color(0xFFE5E7EB),
                                              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF2D71F8)),
                                            ),
                                          Expanded(child: _buildSalesCardsView(_scrollController)),
                                        ],
                                      );
                                    }
                                    final bool isPurchaseData = (apiLower.contains('purchases/purchase-data') ||
                                            apiLower.contains('/purchase-data')) &&
                                        !apiLower.contains('return-purchase-data');
                                    if (isPurchaseData) {
                                      return Column(
                                        children: [
                                          Expanded(child: _buildPurchaseCardsView(_scrollController)),
                                        ],
                                      );
                                    }

                                    // Product list already has its own search/add leading UI.
                                    if (apiLower.contains('product-data')) {
                                      return Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          if (_isSearchLoading)
                                            const LinearProgressIndicator(
                                              backgroundColor: Color(0xFFE5E7EB),
                                              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF2D71F8)),
                                            ),
                                          Expanded(
                                            child: _buildListView(
                                              _scrollController,
                                              leadingWidget: _buildProductSearchAndAddRow(),
                                            ),
                                          ),
                                        ],
                                      );
                                    }

                                    if (apiLower.contains('incomes/income-data') || apiLower.endsWith('/income-data') || apiLower.contains('/income-data')) {
                                      final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;
                                      return Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          if (_isIncomeFilterApplying || (isLoading && _currentPage == 1))
                                            const LinearProgressIndicator(
                                              backgroundColor: Color(0xFFE5E7EB),
                                              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF2D71F8)),
                                            ),
                                          Expanded(
                                            child: isLandscape
                                                ? _buildIncomeCardsView(_scrollController)
                                                : _buildListView(
                                                    _scrollController,
                                                    leadingWidget: _buildIncomeSearchAndActionsRow(),
                                                  ),
                                          ),
                                        ],
                                      );
                                    }

                                    if (apiLower.contains('expenses/expense-data') || apiLower.endsWith('/expense-data') || apiLower.contains('/expense-data')) {
                                      final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;
                                      return Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          if (_isExpenseFilterApplying || (isLoading && _currentPage == 1))
                                            const LinearProgressIndicator(
                                              backgroundColor: Color(0xFFE5E7EB),
                                              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF2D71F8)),
                                            ),
                                          Expanded(
                                            child: isLandscape
                                                ? _buildExpenseCardsView(_scrollController)
                                                : _buildListView(
                                                    _scrollController,
                                                    leadingWidget: _buildExpenseSearchAndActionsRow(),
                                                  ),
                                          ),
                                        ],
                                      );
                                    }

                                    if (apiLower.contains('income-categories')) {
                                      return Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Expanded(
                                            child: _buildListView(
                                              _scrollController,
                                              leadingWidget: _buildIncomeCategorySearchAndActionsRow(),
                                            ),
                                          ),
                                        ],
                                      );
                                    }

                                    if (apiLower.contains('expense-categories')) {
                                      return Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Expanded(
                                            child: _buildExpenseCategoryCardsView(_scrollController),
                                          ),
                                        ],
                                      );
                                    }

                                    // Generic fallback: show list/cards (never a full-screen blocker).
                                    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;
                                    return isLandscape
                                        ? _buildGenericCardsView(_scrollController)
                                        : _buildListView(_scrollController);
                                  },
                                )
                              : isListView
                                ? (widget.apiUrl.toLowerCase().contains('product-data')
                                    ? Builder(
                                        builder: (context) {
                                          final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;
                                          return Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              if (_isSearchLoading)
                                                const LinearProgressIndicator(
                                                  backgroundColor: Color(0xFFE5E7EB),
                                                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF2D71F8)),
                                                ),
                                              Expanded(
                                                child: isLandscape
                                                    ? _buildProductCardsView(_scrollController, leadingWidget: _buildProductSearchAndAddRow())
                                                    : _buildListView(_scrollController, leadingWidget: _buildProductSearchAndAddRow()),
                                              ),
                                            ],
                                          );
                                        },
                                      )
                                    : (widget.apiUrl.toLowerCase().contains('incomes/income-data') ||
                                            widget.apiUrl.toLowerCase().endsWith('/income-data') ||
                                            widget.apiUrl.toLowerCase().contains('/income-data'))
                                        ? Builder(
                                            builder: (context) {
                                              final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;
                                              return Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              if (_isIncomeFilterApplying || (isLoading && _currentPage == 1))
                                                const LinearProgressIndicator(
                                                  backgroundColor: Color(0xFFE5E7EB),
                                                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF2D71F8)),
                                                ),
                                              Expanded(
                                                child: isLandscape
                                                    ? _buildIncomeCardsView(_scrollController)
                                                    : _buildListView(
                                                        _scrollController,
                                                        leadingWidget: _buildIncomeSearchAndActionsRow(),
                                                      ),
                                              ),
                                            ],
                                          );
                                            },
                                          )
                                    : (widget.apiUrl.toLowerCase().contains('expenses/expense-data') ||
                                            widget.apiUrl.toLowerCase().endsWith('/expense-data') ||
                                            widget.apiUrl.toLowerCase().contains('/expense-data'))
                                        ? Builder(
                                            builder: (context) {
                                              final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;
                                              return Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  if (_isExpenseFilterApplying || (isLoading && _currentPage == 1))
                                                    const LinearProgressIndicator(
                                                      backgroundColor: Color(0xFFE5E7EB),
                                                      valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF2D71F8)),
                                                    ),
                                                  Expanded(
                                                    child: isLandscape
                                                        ? _buildExpenseCardsView(_scrollController)
                                                        : _buildListView(
                                                            _scrollController,
                                                            leadingWidget: _buildExpenseSearchAndActionsRow(),
                                                          ),
                                                  ),
                                                ],
                                              );
                                            },
                                          )
                                    : widget.apiUrl.toLowerCase().contains('income-categories')
                                        ? Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Expanded(
                                                child: _buildListView(
                                                  _scrollController,
                                                  leadingWidget: _buildIncomeCategorySearchAndActionsRow(),
                                                ),
                                              ),
                                            ],
                                          )
                                    : widget.apiUrl.toLowerCase().contains('expense-categories')
                                        ? Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Expanded(child: _buildExpenseCategoryCardsView(_scrollController)),
                                            ],
                                          )
                                    : widget.apiUrl.toLowerCase().contains('employee-data')
                                    ? Builder(
                                        builder: (context) {
                                          final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;
                                          return Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Expanded(
                                                child: isLandscape
                                                    ? _buildEmployeeCardsView(_scrollController)
                                                    : _buildListView(_scrollController),
                                              ),
                                            ],
                                          );
                                        },
                                      )
                                    : widget.apiUrl.toLowerCase().contains('coupon-data')
                                        ? Column(
                                            children: [
                                              Expanded(child: _buildCouponCardsView(_scrollController)),
                                            ],
                                          )
                                    : widget.apiUrl.toLowerCase().contains('return-sale-data') ||
                                            widget.apiUrl.toLowerCase().contains('return-sales/return-sale-data')
                                        ? Column(
                                            children: [
                                              if (_isReturnSalesFilterApplying || (isLoading && _currentPage == 1))
                                                const LinearProgressIndicator(
                                                  backgroundColor: Color(0xFFE5E7EB),
                                                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF2D71F8)),
                                                ),
                                              Expanded(child: _buildReturnSaleCardsView(_scrollController)),
                                            ],
                                          )
                                    : widget.apiUrl.toLowerCase().contains('sale-data')
                                        ? Column(
                                            children: [
                                              if (_isSalesFilterApplying || (isLoading && _currentPage == 1))
                                                const LinearProgressIndicator(
                                                  backgroundColor: Color(0xFFE5E7EB),
                                                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF2D71F8)),
                                                ),
                                              Expanded(child: _buildSalesCardsView(_scrollController)),
                                            ],
                                          )
                                        : ((widget.apiUrl.toLowerCase().contains('purchases/purchase-data') ||
                                                    widget.apiUrl.toLowerCase().contains('/purchase-data')) &&
                                                !widget.apiUrl.toLowerCase().contains('return-purchase-data'))
                                            ? Column(
                                                children: [
                                                  Expanded(child: _buildPurchaseCardsView(_scrollController)),
                                                ],
                                              )
                                        : Builder(
                                            builder: (context) {
                                              final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;
                                              return isLandscape
                                                  ? _buildGenericCardsView(_scrollController)
                                                  : _buildListView(_scrollController);
                                            },
                                          ))
                                : Column(
                                    children: [
                                      Expanded(
                                        child: AppTableScroller(
                                          controller: _scrollController,
                                          child: Column(
                                            mainAxisSize: MainAxisSize.max,
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              SortableTable(
                                                rows: jsonData!['rows'],
                                                columns: jsonData!['columns'],
                                                enabledColumns: enabledColumns,
                                                dataRowHeight:
                                                    jsonData!['row_height']?.toDouble() ?? 56.0,
                                                onTap: (rowId) {
                                                  _handleOnTap(rowId);
                                                },
                                                onDelete: (apiUrl) async {
                                                  await _showDeleteDialog(context, apiUrl);
                                                },
                                              ),
                                              
                                              // Totals Section
                                              if (jsonData!['totals'] != null &&
                                                  (jsonData!['totals'] as List).isNotEmpty)
                                                _buildTotalsSection(),
  
                                              SizedBox(
                                                height: (jsonData!['rows'] != null &&
                                                        (jsonData!['rows'] as List).length > 20)
                                                    ? AppSpacing.kDefaultPadding * 12
                                                    : AppSpacing.kDefaultPadding * 20,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      _buildPaginationBar(),
                                    ],
                                  ),
                ),
              ),
            ],
          ),
        ),
      ).animate().fade(
            duration: Duration(
              seconds: 1,
            ),
            curve: Curves.easeInExpo,
          ),
      floatingActionButton: (jsonData != null && jsonData!['add_url'] != null)
          ? FloatingActionButton(
              backgroundColor: useThemeMode(
                context,
                light: getThemeColor(context)?.shade900,
                dark: getThemeColor(context)?.shade300,
              ),
              child: const Icon(Icons.add),
              onPressed: () {
                final apiLower = widget.apiUrl.toLowerCase();
                final isSaleDataScreen = apiLower.contains('sale-data') && !apiLower.contains('return-sale');
                if (isSaleDataScreen) {
                  // Clean add_url before passing to DynamicFormScreen
                  String cleanAddApiUrl = jsonData!['add_url'];
                  if (cleanAddApiUrl.startsWith('/api/')) {
                    cleanAddApiUrl = cleanAddApiUrl.substring(4);
                  } else if (cleanAddApiUrl.startsWith('api/')) {
                    cleanAddApiUrl = cleanAddApiUrl.substring(3);
                  }

                  showDialog(
                    context: context,
                    barrierColor: Colors.black54,
                    builder: (ctx) => Dialog(
                      backgroundColor: Colors.transparent,
                      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Container(
                        width: double.infinity,
                        constraints: BoxConstraints(
                          maxWidth: 600,
                          maxHeight: MediaQuery.of(context).size.height * 0.9,
                        ),
                        height: MediaQuery.of(context).size.height * 0.9,
                        decoration: BoxDecoration(
                          color: useThemeMode(context,
                              light: AppColors.white, dark: AppColors.slateSwatch),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.max,
                          children: [
                            Expanded(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(maxWidth: 600),
                                child: DynamicFormScreen(
                                  apiUrl: cleanAddApiUrl,
                                  title: "Add " + (jsonData?['title'] ?? widget.title),
                                  isModal: true,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ).then((_) => fetchData(repeat: true));
                } else {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => DynamicFormScreen(
                        apiUrl: jsonData!['add_url'],
                        title: "Add",
                      ),
                    ),
                  ).then((_) => fetchData(repeat: true));
                }
              },
            ).animate().slideY(
                begin: 1.0,
                end: 0.0,
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeInOut,
              )
          : null,
    );
  }
}
