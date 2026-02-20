import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:tillmate/constants/colors.dart';
import 'package:tillmate/constants/keys.dart';
import 'package:tillmate/constants/spacing.dart';
import 'package:tillmate/screens/pos/widgets/product_search_delegate.dart';
import 'package:tillmate/utils/get_theme_color.dart';
import 'package:tillmate/utils/is_dark.dart';
import 'package:tillmate/utils/show_success_snack_bar.dart';
import 'package:tillmate/widgets/button.dart';
import 'package:tillmate/widgets/input.dart';
import 'package:tillmate/widgets/select.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AddReturnPurchaseScreen extends StatefulWidget {
  const AddReturnPurchaseScreen({super.key});

  @override
  State<AddReturnPurchaseScreen> createState() => _AddReturnPurchaseScreenState();
}

class _AddReturnPurchaseScreenState extends State<AddReturnPurchaseScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool isLoading = false;
  bool isInitializing = true;

  // Controllers
  final TextEditingController noteController = TextEditingController();

  // State
  String? warehouseId;
  String? supplierId;
  
  List<Map<String, dynamic>> warehouses = [];
  List<Map<String, dynamic>> suppliers = [];
  List<Map<String, dynamic>> selectedProducts = [];
  
  Map<String, List<dynamic>> formErrors = {};

  @override
  void initState() {
    super.initState();
    _fetchDependencies();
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
      
      // Fetch warehouses
      String warehouseUrl = "$cleanServerUrl/api/warehouses";
      if (cleanServerUrl.endsWith('/api')) {
         warehouseUrl = "$cleanServerUrl/warehouses";
      }

      final warehouseUri = Uri.parse("$warehouseUrl?token=$spToken&paginate=false");
      
      final warehouseResponse = await http.get(
        warehouseUri,
        headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
      );

      // Fetch suppliers
      String supplierUrl = "$cleanServerUrl/api/suppliers";
      if (cleanServerUrl.endsWith('/api')) {
         supplierUrl = "$cleanServerUrl/suppliers";
      }

      final supplierUri = Uri.parse("$supplierUrl?token=$spToken&paginate=false");
      
      final supplierResponse = await http.get(
        supplierUri,
        headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
      );

      if (warehouseResponse.statusCode == 200 && supplierResponse.statusCode == 200) {
        final warehouseData = jsonDecode(warehouseResponse.body);
        final supplierData = jsonDecode(supplierResponse.body);
        
        debugPrint("Warehouse response: $warehouseData");
        debugPrint("Supplier response: $supplierData");
        
        if (mounted) {
          setState(() {
            // Handle warehouses - could be array or object with 'data' key
            if (warehouseData is List) {
              warehouses = List<Map<String, dynamic>>.from(warehouseData);
            } else if (warehouseData is Map && warehouseData.containsKey('data')) {
              if (warehouseData['data'] is List) {
                warehouses = List<Map<String, dynamic>>.from(warehouseData['data']);
              }
            }
            
            // Handle suppliers - could be array or object with 'data' key
            if (supplierData is List) {
              suppliers = List<Map<String, dynamic>>.from(supplierData);
            } else if (supplierData is Map && supplierData.containsKey('data')) {
              if (supplierData['data'] is List) {
                suppliers = List<Map<String, dynamic>>.from(supplierData['data']);
              }
            }
            
            debugPrint("Warehouses count: ${warehouses.length}");
            debugPrint("Suppliers count: ${suppliers.length}");
            
            isInitializing = false;
          });
        }
        return;
      }
    } catch (e) {
      debugPrint("Error loading dependencies: $e");
    }
    
    if (mounted) {
      setState(() => isInitializing = false);
    }
  }

  void _addProduct(Map<String, dynamic> product) {
    setState(() {
      // Check if already exists
      int index = selectedProducts.indexWhere((p) => p['id'] == product['id']);
      if (index >= 0) {
        selectedProducts[index]['qty'] = (selectedProducts[index]['qty'] ?? 1) + 1;
        _updateSubtotal(index);
      } else {
        double cost = double.tryParse(product['cost']?.toString() ?? '0') ?? 0;
        selectedProducts.add({
          'id': product['id'],
          'name': product['name'],
          'code': product['code'],
          'qty': 1,
          'unit_cost': cost,
          'subtotal': cost,
        });
      }
    });
  }

  void _updateQty(int index, String val) {
    double qty = double.tryParse(val) ?? 0;
    if (qty < 0) qty = 0;
    
    setState(() {
      selectedProducts[index]['qty'] = qty;
      _updateSubtotal(index);
    });
  }

  void _updateSubtotal(int index) {
    double qty = selectedProducts[index]['qty'] ?? 0;
    double unitCost = selectedProducts[index]['unit_cost'] ?? 0;
    setState(() {
      selectedProducts[index]['subtotal'] = qty * unitCost;
    });
  }

  double get _totalQty => selectedProducts.fold(0.0, (sum, item) => sum + (item['qty'] ?? 0).toDouble());
  double get _grandTotal => selectedProducts.fold(0.0, (sum, item) => sum + ((item['subtotal'] ?? 0).toDouble()));

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (warehouseId == null) {
      showSnackBar("Please select a warehouse", context, type: "error");
      return;
    }
    if (supplierId == null) {
      showSnackBar("Please select a supplier", context, type: "error");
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

      // Prepare data
      Map<String, dynamic> body = {
        'warehouse_id': warehouseId!,
        'supplier_id': supplierId!,
        'return_note': noteController.text,
        'products': selectedProducts.map((item) => {
          'product_id': item['id'],
          'qty': item['qty'],
          'unit_cost': item['unit_cost'],
          'tax': 0,
          'tax_rate': 0,
          'discount': 0,
        }).toList(),
      };

      String cleanServerUrl = serverUrl;
      if (cleanServerUrl.endsWith('/')) {
         cleanServerUrl = cleanServerUrl.substring(0, cleanServerUrl.length - 1);
      }
      
      String fullUrl = "$cleanServerUrl/api/return-purchases";
      if (cleanServerUrl.endsWith('/api')) {
         fullUrl = "$cleanServerUrl/return-purchases";
      }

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
           showSnackBar(data['message'] ?? "Purchase return created successfully", context, type: "success");
           Navigator.pop(context);
        } else {
           try {
              final error = jsonDecode(response.body);
              String msg = error['message'] ?? "Failed to create purchase return";
              showSnackBar(msg, context, type: "error");
              debugPrint("Error body: ${response.body}");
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Add Purchase Return",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: useThemeMode(context, light: AppColors.textPrimary, dark: Colors.white),
                ),
              ),
              IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
            ],
          ),
          
          const SizedBox(height: AppSpacing.kDefaultPadding),
          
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

          AppSelect(
            hintText: "Supplier *",
            value: supplierId,
            items: suppliers.map((s) => <String, dynamic>{
              'label': s['name']?.toString() ?? '',
              'value': s['id']?.toString() ?? '',
            }).toList(),
            onChange: (val) => setState(() => supplierId = val),
            fancy: true,
          ),
          
          const SizedBox(height: 10),

          // Product Search
          GestureDetector(
            onTap: () async {
              final prefs = await SharedPreferences.getInstance();
              String serverUrl = prefs.getString(AppKeys.saleproInstallURL) ?? "";
              String token = prefs.getString(AppKeys.loginKey) ?? "";
              String spToken = prefs.getString(AppKeys.saleproSetupToken) ?? "";
              
               await showSearch(
                  context: context,
                  delegate: ProductSearchDelegate(
                    serverUrl: serverUrl,
                    token: token,
                    setupToken: spToken,
                    onProductSelected: _addProduct,
                  ),
                );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: const [
                   Icon(Icons.search, color: Colors.grey),
                   SizedBox(width: 10),
                   Text("Search Product...", style: TextStyle(color: Colors.grey)),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 10),

          // Product List
          if (selectedProducts.isNotEmpty)
            Container(
              height: 250,
              decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade200)),
              child: ListView.separated(
                itemCount: selectedProducts.length,
                separatorBuilder: (ctx, i) => const Divider(height: 1),
                itemBuilder: (ctx, i) {
                  final item = selectedProducts[i];
                  return ListTile(
                    title: Text(item['name'] ?? ''),
                    subtitle: Text("${item['code']} - Cost: ${item['unit_cost']}"),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 80,
                          child: TextFormField(
                            initialValue: item['qty'].toString(),
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              isDense: true, 
                              border: OutlineInputBorder(),
                              labelText: 'Qty',
                            ),
                            onChanged: (val) => _updateQty(i, val),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text("\$${item['subtotal']?.toStringAsFixed(2) ?? '0.00'}"),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red), 
                          onPressed: () {
                            setState(() => selectedProducts.removeAt(i));
                          }
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

          const SizedBox(height: 10),

          AppInput(
            controller: noteController,
            hintText: "Return Note",
            multiline: true,
          ),
          
          const SizedBox(height: 10),
          
          Container(
            padding: const EdgeInsets.all(10),
            color: Colors.grey.shade100,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Total Items: ${selectedProducts.length}"),
                Text("Total Qty: $_totalQty"),
                Text("Grand Total: \$${_grandTotal.toStringAsFixed(2)}"),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.kDefaultPadding),

          AppButton(
            title: isLoading ? "Submitting..." : "Submit",
            onPressed: isLoading ? null : _submit,
            bgColor: const Color(0xFF2D71F8),
            textColor: Colors.white,
          ),
          
          const SizedBox(height: AppSpacing.kDefaultPadding * 2), 
        ],
      ),
    );
  }
}
