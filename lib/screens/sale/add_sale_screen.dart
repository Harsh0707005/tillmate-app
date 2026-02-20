import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:tillmate/constants/colors.dart';
import 'package:tillmate/constants/keys.dart';
import 'package:tillmate/constants/spacing.dart';
import 'package:tillmate/utils/get_theme_color.dart';
import 'package:tillmate/utils/is_dark.dart';
import 'package:tillmate/utils/show_success_snack_bar.dart';
import 'package:tillmate/widgets/button.dart';
import 'package:tillmate/widgets/input.dart';
import 'package:tillmate/widgets/select.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AddSaleScreen extends StatefulWidget {
  const AddSaleScreen({super.key});

  @override
  State<AddSaleScreen> createState() => _AddSaleScreenState();
}

class _AddSaleScreenState extends State<AddSaleScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool isLoading = false;
  bool isInitializing = true;

  // Controllers
  final TextEditingController orderDiscountController = TextEditingController(text: '0');
  final TextEditingController orderTaxController = TextEditingController(text: '0');
  final TextEditingController shippingCostController = TextEditingController(text: '0');
  final TextEditingController paidAmountController = TextEditingController();
  final TextEditingController noteController = TextEditingController();
  final TextEditingController productSearchController = TextEditingController();

  // State
  String? warehouseId;
  String? customerId;
  String? billerId;
  String paymentMethod = 'cash';
  String saleStatus = '1'; // 1=Completed, 2=Pending, 3=Draft
  
  List<Map<String, dynamic>> warehouses = [];
  List<Map<String, dynamic>> billers = [];
  List<Map<String, dynamic>> selectedProducts = [];

  // Customer autocomplete state
  final TextEditingController _customerSearchController = TextEditingController();
  Map<String, dynamic>? _selectedCustomer;
  List<Map<String, dynamic>> _customerSuggestions = [];
  bool _isCustomerSearchLoading = false;
  bool _showCustomerSuggestions = false;
  Timer? _customerSearchDebounce;

  // Cached auth/config for API calls
  String _token = '';
  String _spToken = '';
  String _apiBase = '';

  // Product autocomplete state
  Timer? _productSearchDebounce;
  bool _isProductSearchLoading = false;
  String? _productSearchError;
  List<Map<String, dynamic>> _productSuggestions = [];
  
  Map<String, List<dynamic>> formErrors = {};

  List<Map<String, dynamic>> _extractListFromResponseBody(dynamic decoded) {
    try {
      if (decoded is List) {
        return decoded
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
      }

      if (decoded is Map) {
        // Common API shapes:
        // - { data: [...] }
        // - { data: { data: [...] } } (Laravel paginator)
        // - { customers: [...] } / { items: [...] }
        dynamic data = decoded['data'] ?? decoded['customers'] ?? decoded['items'];
        if (data is List) {
          return data
              .whereType<Map>()
              .map((e) => Map<String, dynamic>.from(e))
              .toList();
        }
        if (data is Map) {
          dynamic inner = data['data'] ?? data['customers'] ?? data['items'];
          if (inner is List) {
            return inner
                .whereType<Map>()
                .map((e) => Map<String, dynamic>.from(e))
                .toList();
          }
        }
      }
    } catch (_) {
      // ignore and fall through
    }
    return [];
  }

  String? _firstId(List<Map<String, dynamic>> list) {
    for (final item in list) {
      final id = item['id'];
      if (id != null && id.toString().trim().isNotEmpty) {
        return id.toString();
      }
    }
    return null;
  }

  // Payment methods
  final List<Map<String, dynamic>> paymentMethods = [
    {'label': 'Cash', 'value': 'cash'},
    {'label': 'Card', 'value': 'card'},
    {'label': 'QR Payment', 'value': 'qr'},
    {'label': 'Wallet/Deposit', 'value': 'wallet'},
    {'label': 'Gift Card', 'value': 'gift_card'},
  ];

  // Sale status options
  final List<Map<String, dynamic>> saleStatusOptions = [
    {'label': 'Completed', 'value': '1'},
    {'label': 'Pending', 'value': '2'},
    {'label': 'Draft/Hold', 'value': '3'},
  ];

  @override
  void initState() {
    super.initState();
    _fetchDependencies();
    productSearchController.addListener(_onProductSearchChanged);
    _customerSearchController.addListener(_onCustomerSearchChanged);
  }

  @override
  void dispose() {
    orderDiscountController.dispose();
    orderTaxController.dispose();
    shippingCostController.dispose();
    paidAmountController.dispose();
    noteController.dispose();
    productSearchController.removeListener(_onProductSearchChanged);
    _productSearchDebounce?.cancel();
    productSearchController.dispose();
    _customerSearchController.removeListener(_onCustomerSearchChanged);
    _customerSearchDebounce?.cancel();
    _customerSearchController.dispose();
    super.dispose();
  }

  Future<void> _fetchDependencies() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      String serverUrl = prefs.getString(AppKeys.saleproInstallURL) ?? "";
      String token = prefs.getString(AppKeys.loginKey) ?? "";
      String spToken = prefs.getString(AppKeys.saleproSetupToken) ?? "";

      if (serverUrl.isEmpty) { 
        if (mounted) setState(() => isInitializing = false);
        return; 
      }

      String cleanServerUrl = serverUrl;
      if (cleanServerUrl.endsWith('/')) {
         cleanServerUrl = cleanServerUrl.substring(0, cleanServerUrl.length - 1);
      }
      
      String apiBase = cleanServerUrl.endsWith('/api') ? cleanServerUrl : "$cleanServerUrl/api";

      // Cache for later (product search, etc.)
      _token = token;
      _spToken = spToken;
      _apiBase = apiBase;
      
      // Parallel requests for warehouses and billers
      final responses = await Future.wait([
        http.get(
          Uri.parse("$apiBase/warehouses?token=$spToken&paginate=false"),
          headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
        ),
        http.get(
          Uri.parse("$apiBase/billers?token=$spToken"),
          headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
        ),
      ]);

      final parsedWarehouses = responses[0].statusCode == 200
          ? _extractListFromResponseBody(jsonDecode(responses[0].body))
          : <Map<String, dynamic>>[];
      final parsedBillers = responses[1].statusCode == 200
          ? _extractListFromResponseBody(jsonDecode(responses[1].body))
          : <Map<String, dynamic>>[];

      if (mounted) {
        setState(() {
          warehouses = parsedWarehouses;
          billers = parsedBillers;

          // Set default warehouse if not already set
          warehouseId = warehouseId ?? _firstId(warehouses);

          isInitializing = false;
        });
      }
    } catch (e) {
      debugPrint("Error loading dependencies: $e");
      if (mounted) {
        setState(() => isInitializing = false);
        showSnackBar("Failed to load details", context, type: "error");
      }
    }
  }

  void _onCustomerSearchChanged() {
    // Don't search again after a customer has been selected
    if (_selectedCustomer != null) return;

    final query = _customerSearchController.text.trim();

    if (query.length < 2) {
      _customerSearchDebounce?.cancel();
      if (_customerSuggestions.isNotEmpty || _showCustomerSuggestions) {
        setState(() {
          _customerSuggestions = [];
          _showCustomerSuggestions = false;
        });
      }
      return;
    }

    _customerSearchDebounce?.cancel();
    _customerSearchDebounce = Timer(const Duration(milliseconds: 300), () {
      _searchCustomers(query);
    });
  }

  Future<void> _searchCustomers(String query) async {
    if (_apiBase.isEmpty) return;
    setState(() {
      _isCustomerSearchLoading = true;
      _showCustomerSuggestions = false;
    });

    try {
      final uri = Uri.parse("$_apiBase/customers/search").replace(
        queryParameters: {'token': _spToken, 'search': query},
      );
      final response = await http.get(
        uri,
        headers: {'Authorization': 'Bearer $_token', 'Accept': 'application/json'},
      );

      if (!mounted) return;

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        final list = (decoded['data'] is List) ? decoded['data'] as List : [];
        setState(() {
          _customerSuggestions =
              list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
          _showCustomerSuggestions = _customerSuggestions.isNotEmpty;
        });
      }
    } catch (e) {
      debugPrint("Customer search error: $e");
    } finally {
      if (mounted) setState(() => _isCustomerSearchLoading = false);
    }
  }

  void _selectCustomer(Map<String, dynamic> customer) {
    FocusScope.of(context).unfocus();
    setState(() {
      _selectedCustomer = customer;
      customerId = customer['id']?.toString();
      _customerSearchController.text = customer['name'] ?? '';
      _customerSuggestions = [];
      _showCustomerSuggestions = false;
    });
  }

  void _clearCustomer() {
    setState(() {
      _selectedCustomer = null;
      customerId = null;
      _customerSearchController.clear();
      _customerSuggestions = [];
      _showCustomerSuggestions = false;
    });
  }

  void _onProductSearchChanged() {
    final query = productSearchController.text.trim();

    // Clear immediately for short queries
    if (query.length < 2) {
      if (_productSuggestions.isNotEmpty ||
          _isProductSearchLoading ||
          _productSearchError != null) {
        setState(() {
          _productSuggestions = [];
          _isProductSearchLoading = false;
          _productSearchError = null;
        });
      }
      return;
    }

    _productSearchDebounce?.cancel();
    _productSearchDebounce = Timer(const Duration(milliseconds: 350), () {
      _searchProductsInline(query);
    });
  }

  Future<void> _searchProductsInline(String query) async {
    // Avoid searching before dependencies are loaded
    if (_apiBase.isEmpty || _spToken.isEmpty) return;

    setState(() {
      _isProductSearchLoading = true;
      _productSearchError = null;
    });

    try {
      final uri = Uri.parse("$_apiBase/products/search").replace(
        queryParameters: {
          'token': _spToken,
          'query': query,
        },
      );

      final response = await http.get(
        uri,
        headers: {
          'Authorization': 'Bearer $_token',
          'Accept': 'application/json',
        },
      );

      if (!mounted) return;

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        List<dynamic> list;
        if (decoded is List) {
          list = decoded;
        } else if (decoded is Map && decoded['data'] is List) {
          list = decoded['data'];
        } else if (decoded is Map && decoded['products'] is List) {
          list = decoded['products'];
        } else {
          list = [];
        }

        setState(() {
          _productSuggestions =
              list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
        });
      } else {
        setState(() {
          _productSuggestions = [];
          _productSearchError = "Failed to search products (${response.statusCode})";
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _productSuggestions = [];
        _productSearchError = "Failed to search products";
      });
    } finally {
      if (mounted) {
        setState(() => _isProductSearchLoading = false);
      }
    }
  }

  void _selectProductSuggestion(Map<String, dynamic> product) {
    _addProduct(product);
    setState(() {
      _productSuggestions = [];
      _productSearchError = null;
    });
    productSearchController.clear();
    FocusScope.of(context).unfocus();
  }

  void _addProduct(Map<String, dynamic> product) {
    setState(() {
      // Check if already exists
      int index = selectedProducts.indexWhere((p) => p['id'] == product['id']);
      if (index >= 0) {
        double currentQty = (selectedProducts[index]['qty'] ?? 1).toDouble();
        selectedProducts[index]['qty'] = currentQty + 1;
        _recalculateProductTotal(index);
      } else {
        double price = double.tryParse(product['price']?.toString() ?? '0') ?? 0;
        selectedProducts.add({
          'id': product['id'],
          'name': product['name'],
          'code': product['code'],
          'qty': 1.0,
          'price': price,
          'discount': 0.0,
          'tax_rate': 0.0,
          'tax': 0.0,
          'subtotal': price,
          'unit': product['unit_name'] ?? 'pc',
        });
      }
      _updatePaidAmount();
    });
  }

  void _recalculateProductTotal(int index) {
    double qty = selectedProducts[index]['qty'].toDouble();
    double price = selectedProducts[index]['price'].toDouble();
    double discount = selectedProducts[index]['discount'].toDouble();
    double tax = selectedProducts[index]['tax'].toDouble();
    
    selectedProducts[index]['subtotal'] = (qty * price) - discount + tax;
  }

  void _updateQty(int index, String val) {
    double qty = double.tryParse(val) ?? 0;
    if (qty < 0.01) qty = 0.01;
    
    setState(() {
      selectedProducts[index]['qty'] = qty;
      _recalculateProductTotal(index);
      _updatePaidAmount();
    });
  }

  void _updatePrice(int index, String val) {
    double price = double.tryParse(val) ?? 0;
    if (price < 0) price = 0;
    
    setState(() {
      selectedProducts[index]['price'] = price;
      _recalculateProductTotal(index);
      _updatePaidAmount();
    });
  }

  void _updateDiscount(int index, String val) {
    double discount = double.tryParse(val) ?? 0;
    if (discount < 0) discount = 0;
    
    setState(() {
      selectedProducts[index]['discount'] = discount;
      _recalculateProductTotal(index);
      _updatePaidAmount();
    });
  }

  void _updateTax(int index, String val) {
    double tax = double.tryParse(val) ?? 0;
    if (tax < 0) tax = 0;
    
    setState(() {
      selectedProducts[index]['tax'] = tax;
      _recalculateProductTotal(index);
      _updatePaidAmount();
    });
  }

  void _removeProduct(int index) {
    setState(() {
      selectedProducts.removeAt(index);
      _updatePaidAmount();
    });
  }

  double get _itemsTotal => selectedProducts.fold(0.0, (sum, item) => sum + ((item['subtotal'] ?? 0).toDouble()));
  double get _orderDiscount => double.tryParse(orderDiscountController.text) ?? 0;
  double get _orderTax => double.tryParse(orderTaxController.text) ?? 0;
  double get _shippingCost => double.tryParse(shippingCostController.text) ?? 0;
  double get _grandTotal => _itemsTotal - _orderDiscount + _orderTax + _shippingCost;

  void _updatePaidAmount() {
    // Auto-fill paid amount with grand total for completed sales
    if (saleStatus == '1') {
      setState(() {
        paidAmountController.text = _grandTotal.toStringAsFixed(2);
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    
    if (warehouseId == null) {
      showSnackBar("Please select a warehouse", context, type: "error");
      return;
    }
    if (customerId == null) {
      showSnackBar("Please select a customer", context, type: "error");
      return;
    }
    if (selectedProducts.isEmpty) {
      showSnackBar("Please add at least one product", context, type: "error");
      return;
    }

    setState(() {
      isLoading = true;
      formErrors = {};
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      String serverUrl = prefs.getString(AppKeys.saleproInstallURL) ?? "";
      String token = prefs.getString(AppKeys.loginKey) ?? "";
      String spToken = prefs.getString(AppKeys.saleproSetupToken) ?? "";

      // Prepare items array
      List<Map<String, dynamic>> items = selectedProducts.map((p) => {
        'product_id': p['id'],
        'product_code': p['code'],
        'qty': p['qty'],
        'price': p['price'],
        'discount': p['discount'],
        'tax': p['tax'],
        'tax_rate': p['tax_rate'],
        'unit': p['unit'],
      }).toList();

      // Prepare request body
      Map<String, dynamic> body = {
        'customer_id': int.parse(customerId!),
        'warehouse_id': int.parse(warehouseId!),
        'items': items,
        'payment_method': paymentMethod,
        'paid_amount': double.tryParse(paidAmountController.text) ?? 0,
        'total_amount': _grandTotal,
        'order_discount': _orderDiscount,
        'order_tax': _orderTax,
        'shipping_cost': _shippingCost,
        'sale_status': int.parse(saleStatus),
        'note': noteController.text.trim(),
      };

      // Add biller if selected
      if (billerId != null) {
        body['biller_id'] = int.parse(billerId!);
      }

      String cleanServerUrl = serverUrl;
      if (cleanServerUrl.endsWith('/')) {
         cleanServerUrl = cleanServerUrl.substring(0, cleanServerUrl.length - 1);
      }
      
      String apiBase = cleanServerUrl.endsWith('/api') ? cleanServerUrl : "$cleanServerUrl/api";
      String fullUrl = "$apiBase/sales";

      final uri = Uri.parse("$fullUrl?token=$spToken");
      final response = await http.post(
        uri,
        headers: {
          'Authorization': 'Bearer $token', 
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(body),
      );

      if (mounted) {
        setState(() => isLoading = false);
        if (response.statusCode == 200 || response.statusCode == 201) {
           final data = jsonDecode(response.body);
           String message = data['message'] ?? "Sale created successfully";
           if (data['success'] == true) {
             // Show success info
             String? referenceNo = data['data']?['reference_no'];
             if (referenceNo != null) {
               message = "$message\nRef: $referenceNo";
             }
             showSnackBar(message, context, type: "success");
             Navigator.pop(context, true); // Return true to indicate success
           } else {
             showSnackBar(data['message'] ?? "Failed to create sale", context, type: "error");
           }
        } else {
           try {
              final error = jsonDecode(response.body);
              if (error['errors'] != null) {
                setState(() {
                   formErrors = Map<String, List<dynamic>>.from(error['errors']);
                });
              }
              String msg = error['message'] ?? "Failed to create sale";
              showSnackBar(msg, context, type: "error");
           } catch (_) {
              showSnackBar("Failed with status: ${response.statusCode}", context, type: "error");
           }
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => isLoading = false);
        showSnackBar("Error: $e", context, type: "error");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isInitializing) {
      return const Center(child: CircularProgressIndicator());
    }

    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Add Sale",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: useThemeMode(context, light: AppColors.textPrimary, dark: Colors.white),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            
            const SizedBox(height: AppSpacing.kDefaultPadding),
            
            // Customer Search Autocomplete
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: useThemeMode(context, light: Colors.white, dark: AppColors.slateSwatch),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: _selectedCustomer != null
                          ? (getThemeColor(context)?.shade400 ?? Colors.blue.shade300)
                          : Colors.grey.shade300,
                      width: _selectedCustomer != null ? 1.5 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.person_outline, color: Colors.grey.shade600, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _customerSearchController,
                          textInputAction: TextInputAction.search,
                          decoration: InputDecoration(
                            hintText: _selectedCustomer == null
                                ? "Search customer (name / phone)"
                                : "Customer *",
                            hintStyle: TextStyle(color: Colors.grey.shade500),
                            border: InputBorder.none,
                            isDense: true,
                          ),
                          onChanged: (_) {
                            // listener handles it
                            if (_selectedCustomer != null) {
                              setState(() {
                                _selectedCustomer = null;
                                customerId = null;
                              });
                            }
                          },
                        ),
                      ),
                      if (_isCustomerSearchLoading)
                        const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      else if (_selectedCustomer != null)
                        IconButton(
                          icon: const Icon(Icons.close, size: 18),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          onPressed: _clearCustomer,
                        )
                      else if (_customerSearchController.text.isNotEmpty)
                        IconButton(
                          icon: const Icon(Icons.close, size: 18),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          onPressed: _clearCustomer,
                        ),
                    ],
                  ),
                ),
                if (_selectedCustomer != null) ...[
                  const SizedBox(height: 4),
                  Padding(
                    padding: const EdgeInsets.only(left: 4),
                    child: Text(
                      [
                        if ((_selectedCustomer!['phone_number'] ?? '').toString().isNotEmpty)
                          _selectedCustomer!['phone_number'].toString(),
                        if ((_selectedCustomer!['email'] ?? '').toString().isNotEmpty)
                          _selectedCustomer!['email'].toString(),
                      ].join('  •  '),
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                    ),
                  ),
                ],
                if (_showCustomerSuggestions && _customerSuggestions.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Container(
                    decoration: BoxDecoration(
                      color: useThemeMode(context, light: Colors.white, dark: AppColors.slateSwatch),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.grey.shade300),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.06),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 220),
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: _customerSuggestions.length,
                        separatorBuilder: (_, __) => Divider(height: 1, color: Colors.grey.shade200),
                        itemBuilder: (context, index) {
                          final c = _customerSuggestions[index];
                          final name = c['name']?.toString() ?? '';
                          final phone = c['phone_number']?.toString() ?? '';
                          final email = c['email']?.toString() ?? '';
                          final subtitle = [
                            if (phone.isNotEmpty) phone,
                            if (email.isNotEmpty) email,
                          ].join('  •  ');
                          return ListTile(
                            dense: true,
                            leading: CircleAvatar(
                              radius: 18,
                              backgroundColor: (getThemeColor(context)?.shade100 ?? Colors.blue.shade50),
                              child: Text(
                                name.isNotEmpty ? name[0].toUpperCase() : '?',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: getThemeColor(context)?.shade600 ?? Colors.blue,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            title: Text(
                              name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                            ),
                            subtitle: subtitle.isNotEmpty
                                ? Text(
                                    subtitle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                                  )
                                : null,
                            onTap: () => _selectCustomer(c),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ],
            ),

            const SizedBox(height: 10),

            // Warehouse Selection
            AppSelect(
              hintText: "Warehouse *",
              value: warehouseId,
              items: warehouses.map((w) => <String, dynamic>{
                'label': w['name']?.toString() ?? '',
                'value': w['id']?.toString() ?? '',
              }).toList(),
              onChange: (val) => setState(() => warehouseId = val),
              fancy: true,
            ),
            
            const SizedBox(height: 10),

            // Biller Selection (Optional)
            if (billers.isNotEmpty)
              AppSelect(
                hintText: "Biller (Optional)",
                value: billerId,
                items: [
                  {'label': '-- Select Biller --', 'value': ''},
                  ...billers.map((b) => <String, dynamic>{
                    'label': b['name']?.toString() ?? '',
                    'value': b['id']?.toString() ?? '',
                  }),
                ],
                onChange: (val) => setState(() => billerId = (val == null || val.isEmpty) ? null : val),
                fancy: true,
              ),
            
            if (billers.isNotEmpty) const SizedBox(height: 10),

            // Products Section
            const SizedBox(height: 10),
            Text(
              "Products",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: useThemeMode(context, light: AppColors.textPrimary, dark: Colors.white),
              ),
            ),

            const SizedBox(height: 10),

            // Inline product search + autocomplete suggestions
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: useThemeMode(context, light: Colors.white, dark: AppColors.slateSwatch),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Row(
                children: [
                  Icon(Icons.search, color: Colors.grey.shade600, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: productSearchController,
                      textInputAction: TextInputAction.search,
                      decoration: const InputDecoration(
                        hintText: "Search products (name / code / barcode)",
                        border: InputBorder.none,
                        isDense: true,
                      ),
                    ),
                  ),
                  if (_isProductSearchLoading)
                    const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  else if (productSearchController.text.isNotEmpty)
                    IconButton(
                      icon: const Icon(Icons.close, size: 18),
                      onPressed: () {
                        productSearchController.clear();
                        setState(() {
                          _productSuggestions = [];
                          _productSearchError = null;
                        });
                      },
                    ),
                ],
              ),
            ),

            if (_productSearchError != null) ...[
              const SizedBox(height: 8),
              Text(
                _productSearchError!,
                style: const TextStyle(color: Colors.red, fontSize: 12),
              ),
            ],

            if (_productSuggestions.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                decoration: BoxDecoration(
                  color: useThemeMode(context, light: Colors.white, dark: AppColors.slateSwatch),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 240),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: _productSuggestions.length,
                    separatorBuilder: (_, __) => Divider(height: 1, color: Colors.grey.shade200),
                    itemBuilder: (context, index) {
                      final p = _productSuggestions[index];
                      final name = (p['name'] ?? '').toString();
                      final code = (p['code'] ?? '').toString();
                      final price = double.tryParse(p['price']?.toString() ?? '') ?? 0;
                      final unit = (p['unit_name'] ?? p['unit'] ?? 'pc').toString();

                      return ListTile(
                        dense: true,
                        title: Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          [if (code.isNotEmpty) "Code: $code", "Unit: $unit"].join("  •  "),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                        ),
                        trailing: Text(
                          "J\$${price.toStringAsFixed(2)}",
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                        ),
                        onTap: () => _selectProductSuggestion(p),
                      );
                    },
                  ),
                ),
              ),
            ],

            // Product List
            if (selectedProducts.isEmpty)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Center(
                  child: Text(
                    "No products added yet.\nSearch above to add products.",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              )
            else
              ...selectedProducts.asMap().entries.map((entry) {
                int index = entry.key;
                Map<String, dynamic> product = entry.value;
                
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(8),
                    color: Colors.grey.shade50,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  product['name'] ?? '',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  'Code: ${product['code'] ?? ''}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () => _removeProduct(index),
                            icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              initialValue: product['qty'].toString(),
                              decoration: const InputDecoration(
                                hintText: "Qty",
                                border: OutlineInputBorder(),
                                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                              ),
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              onChanged: (val) => _updateQty(index, val),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextFormField(
                              initialValue: product['price'].toString(),
                              decoration: const InputDecoration(
                                hintText: "Price",
                                border: OutlineInputBorder(),
                                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                              ),
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              onChanged: (val) => _updatePrice(index, val),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              initialValue: product['discount'].toString(),
                              decoration: const InputDecoration(
                                hintText: "Discount",
                                border: OutlineInputBorder(),
                                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                              ),
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              onChanged: (val) => _updateDiscount(index, val),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextFormField(
                              initialValue: product['tax'].toString(),
                              decoration: const InputDecoration(
                                hintText: "Tax",
                                border: OutlineInputBorder(),
                                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                              ),
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              onChanged: (val) => _updateTax(index, val),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Subtotal:",
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                          Text(
                            "\$${product['subtotal'].toStringAsFixed(2)}",
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }),

            const SizedBox(height: 20),

            // Order Level Inputs
            Row(
              children: [
                Expanded(
                  child: AppInput(
                    controller: orderDiscountController,
                    hintText: "Order Discount",
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (val) => setState(() => _updatePaidAmount()),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: AppInput(
                    controller: orderTaxController,
                    hintText: "Order Tax",
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (val) => setState(() => _updatePaidAmount()),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            AppInput(
              controller: shippingCostController,
              hintText: "Shipping Cost",
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              onChanged: (val) => setState(() => _updatePaidAmount()),
            ),

            const SizedBox(height: 10),

            // Grand Total Display
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: (getThemeColor(context) ?? Colors.blue).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: getThemeColor(context) ?? Colors.blue),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Grand Total:",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    "\$${_grandTotal.toStringAsFixed(2)}",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: getThemeColor(context) ?? Colors.blue,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Payment Details
            AppSelect(
              hintText: "Payment Method *",
              value: paymentMethod,
              items: paymentMethods,
              onChange: (val) => setState(() => paymentMethod = val ?? 'cash'),
              fancy: true,
            ),

            const SizedBox(height: 10),

            AppInput(
              controller: paidAmountController,
              hintText: "Paid Amount *",
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              errorLine: formErrors['paid_amount'],
            ),

            const SizedBox(height: 10),

            AppSelect(
              hintText: "Sale Status *",
              value: saleStatus,
              items: saleStatusOptions,
              onChange: (val) {
                setState(() {
                  saleStatus = val ?? '1';
                  _updatePaidAmount();
                });
              },
              fancy: true,
            ),

            const SizedBox(height: 10),

            AppInput(
              controller: noteController,
              hintText: "Note",
              multiline: true,
              errorLine: formErrors['note'],
            ),

            const SizedBox(height: AppSpacing.kDefaultPadding),

            // Submit Button
            AppButton(
              title: isLoading ? "Creating Sale..." : "Create Sale",
              onPressed: isLoading ? null : _submit,
              bgColor: const Color(0xFF2D71F8),
              textColor: Colors.white,
            ),
            
            const SizedBox(height: AppSpacing.kDefaultPadding * 2), 
          ],
        ),
      ),
    );
  }
}
