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
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class AddTransferScreen extends StatefulWidget {
  const AddTransferScreen({super.key});

  @override
  State<AddTransferScreen> createState() => _AddTransferScreenState();
}

class _AddTransferScreenState extends State<AddTransferScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool isLoading = false;
  bool isInitializing = true;

  // Controllers
  final TextEditingController shippingCostController = TextEditingController();
  final TextEditingController noteController = TextEditingController();

  // State
  String? fromWarehouseId;
  String? toWarehouseId;
  String status = '1'; // 1=Completed, 2=Pending, 3=Sent
  
  List<Map<String, dynamic>> warehouses = [];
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
      String fullUrl = "$cleanServerUrl/api/warehouses";
      if (cleanServerUrl.endsWith('/api')) {
         fullUrl = "$cleanServerUrl/warehouses";
      }

      final uri = Uri.parse("$fullUrl?token=$spToken&paginate=false");
      
      final response = await http.get(
        uri,
        headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data is Map && data.containsKey('data')) {
           final items = List<Map<String, dynamic>>.from(data['data']);
           if (mounted) {
             setState(() {
               warehouses = items;
               isInitializing = false;
             });
           }
           return;
        }
      }
    } catch (e) {
      debugPrint("Error loading warehouses: $e");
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
        selectedProducts[index]['subtotal'] = (selectedProducts[index]['qty'] * (double.tryParse(selectedProducts[index]['cost'].toString()) ?? 0));
      } else {
        double cost = double.tryParse(product['cost']?.toString() ?? '0') ?? 0;
        selectedProducts.add({
          'id': product['id'],
          'name': product['name'],
          'code': product['code'],
          'qty': 1,
          'cost': cost,
          'tax_rate': 0, // Default for now
          'tax': 0,
          'subtotal': cost,
          'purchase_unit': product['unit_name'] ?? 'pc', // Fallback
          'net_unit_cost': cost,
        });
      }
    });
  }

  void _updateQty(int index, String val) {
    double qty = double.tryParse(val) ?? 0;
    if (qty < 0) qty = 0;
    
    setState(() {
      selectedProducts[index]['qty'] = qty;
      double cost = selectedProducts[index]['cost'];
      selectedProducts[index]['subtotal'] = qty * cost;
    });
  }

  double get _totalQty => selectedProducts.fold(0.0, (sum, item) => sum + (item['qty'] ?? 0).toDouble());
  double get _grandTotal => selectedProducts.fold(0.0, (sum, item) => sum + ((item['subtotal'] ?? 0).toDouble())) + (double.tryParse(shippingCostController.text) ?? 0);


  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (fromWarehouseId == null || toWarehouseId == null) {
      showSnackBar("Please select warehouses", context, type: "error");
      return;
    }
    if (fromWarehouseId == toWarehouseId) {
      showSnackBar("From and To warehouses cannot be the same", context, type: "error");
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
      Map<String, String> body = {
        'from_warehouse_id': fromWarehouseId!,
        'to_warehouse_id': toWarehouseId!,
        'status': status,
        'shipping_cost': shippingCostController.text.isEmpty ? '0' : shippingCostController.text,
        'note': noteController.text,
        'item': selectedProducts.length.toString(),
        'total_qty': _totalQty.toString(),
        'total_tax': '0', // Simplification
        'total_cost': _grandTotal.toString(),
        'grand_total': _grandTotal.toString(),
      };

      // Add arrays
      for (int i = 0; i < selectedProducts.length; i++) {
        final item = selectedProducts[i];
        body['product_id[$i]'] = item['id'].toString();
        body['product_code[$i]'] = item['code'].toString();
        body['qty[$i]'] = item['qty'].toString();
        body['net_unit_cost[$i]'] = item['net_unit_cost'].toString();
        body['purchase_unit[$i]'] = item['purchase_unit'].toString(); // Needs correct unit name
        body['tax_rate[$i]'] = '0';
        body['tax[$i]'] = '0';
        body['subtotal[$i]'] = item['subtotal'].toString();
      }

      String cleanServerUrl = serverUrl;
      if (cleanServerUrl.endsWith('/')) {
         cleanServerUrl = cleanServerUrl.substring(0, cleanServerUrl.length - 1);
      }
      
      String fullUrl = "$cleanServerUrl/api/transfers";
      if (cleanServerUrl.endsWith('/api')) {
         fullUrl = "$cleanServerUrl/transfers";
      }

      final uri = Uri.parse("$fullUrl?token=$spToken");
      final response = await http.post(
        uri,
        headers: {
          'Authorization': 'Bearer $token', 
          'Accept': 'application/json',
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: body,
      );

      if (mounted) {
        setState(() => isLoading = false);
        if (response.statusCode == 200 || response.statusCode == 201) {
           final data = jsonDecode(response.body);
           showSnackBar(data['message'] ?? "Transfer created successfully", context, type: "success");
           Navigator.pop(context);
        } else {
           try {
              final error = jsonDecode(response.body);
              String msg = error['message'] ?? "Failed to create transfer";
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
                "Add Transfer",
                style: TextStyle(
                  fontFamily: 'Geist',
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: useThemeMode(context, light: AppColors.textPrimary, dark: Colors.white),
                ),
              ),
              IconButton(onPressed: () => Navigator.pop(context), icon: Icon(Icons.close)),
            ],
          ),
          
          const SizedBox(height: 12),
          
          Row(
            children: [
              Expanded(
                child: AppSelect(
                  hintText: "From Warehouse *",
                  value: fromWarehouseId,
                  items: warehouses.map((w) => <String, dynamic>{
                    'label': w['name']?.toString() ?? '',
                    'value': w['id']?.toString() ?? '',
                  }).toList(),
                  onChange: (val) => setState(() => fromWarehouseId = val),
                  fancy: true,
                  fontSize: 14,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                ),
              ),
              const SizedBox(width: 12),
               Expanded(
                child: AppSelect(
                  hintText: "To Warehouse *",
                  value: toWarehouseId,
                  items: warehouses.map((w) => <String, dynamic>{
                    'label': w['name']?.toString() ?? '',
                    'value': w['id']?.toString() ?? '',
                  }).toList(),
                  onChange: (val) => setState(() => toWarehouseId = val),
                  fancy: true,
                  fontSize: 14,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 12),

          AppSelect(
            hintText: "Status",
            value: status,
            items: const [
              {'label': 'Completed', 'value': '1'},
              {'label': 'Pending', 'value': '2'},
              {'label': 'Sent', 'value': '3'},
            ],
            onChange: (val) => setState(() => status = val!),
            fancy: true,
            fontSize: 14,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          ),

          const SizedBox(height: 12),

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
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: const [
                   Icon(Icons.search, size: 20, color: Colors.grey),
                   SizedBox(width: 10),
                   Text("Search Product...", style: TextStyle(fontSize: 14, color: Colors.grey)),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 12),

          // Product List
          if (selectedProducts.isNotEmpty)
            Container(
              height: 200,
              decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade200)),
              child: ListView.separated(
                itemCount: selectedProducts.length,
                separatorBuilder: (ctx, i) => const Divider(height: 1),
                itemBuilder: (ctx, i) {
                  final item = selectedProducts[i];
                  return ListTile(
                    title: Text(item['name'] ?? ''),
                    subtitle: Text("${item['code']} - Cost: ${item['cost']}"),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 80,
                          child: TextFormField(
                            initialValue: item['qty'].toString(),
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(isDense: true, border: OutlineInputBorder()),
                            onChanged: (val) => _updateQty(i, val),
                          ),
                        ),
                        IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () {
                           setState(() => selectedProducts.removeAt(i));
                        }),
                      ],
                    ),
                  );
                },
              ),
            ),

          const SizedBox(height: 12),

          AppInput(
            controller: shippingCostController,
            hintText: "Shipping Cost",
            keyboardType: TextInputType.number,
            fancy: true,
            fontSize: 14,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          ),
          
          const SizedBox(height: 12),
          
          AppInput(
            controller: noteController,
            hintText: "Note",
            multiline: true,
            fancy: true,
            fontSize: 14,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          ),
          
          const SizedBox(height: 12),
          
          Container(
            padding: const EdgeInsets.all(12),
            color: Colors.grey.shade100,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Total Qty: $_totalQty", style: const TextStyle(fontSize: 14)),
                Text("Grand Total: $_grandTotal", style: const TextStyle(fontSize: 14)),
              ],
            ),
          ),

          const SizedBox(height: 20),

          AppButton(
            title: isLoading ? "Submitting..." : "Submit",
            onPressed: isLoading ? null : _submit,
            bgColor: const Color(0xFF2D71F8),
            textColor: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w600,
            height: 48,
          ),
          
          const SizedBox(height: 20), 
        ],
      ),
    );
  }
}
