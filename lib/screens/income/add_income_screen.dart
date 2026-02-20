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

class AddIncomeScreen extends StatefulWidget {
  const AddIncomeScreen({super.key});

  @override
  State<AddIncomeScreen> createState() => _AddIncomeScreenState();
}

class _AddIncomeScreenState extends State<AddIncomeScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool isLoading = false;
  bool isInitializing = true;

  // Controllers
  final TextEditingController dateController = TextEditingController();
  final TextEditingController amountController = TextEditingController();
  final TextEditingController noteController = TextEditingController();

  // State
  String? warehouseId;
  String? incomeCategoryId;
  String? accountId;
  DateTime _selectedDate = DateTime.now();
  
  List<Map<String, dynamic>> warehouses = [];
  List<Map<String, dynamic>> incomeCategories = [];
  List<Map<String, dynamic>> accounts = [];
  
  Map<String, List<dynamic>> formErrors = {};

  @override
  void initState() {
    super.initState();
    dateController.text = _formatYmd(_selectedDate);
    _fetchDependencies();
  }

  String _formatYmd(DateTime d) {
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked == null) return;
    setState(() {
      _selectedDate = picked;
      dateController.text = _formatYmd(picked);
    });
  }

  @override
  void dispose() {
    dateController.dispose();
    amountController.dispose();
    noteController.dispose();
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
      
      // URLs
      String warehouseUrl = cleanServerUrl.endsWith('/api') ? "$cleanServerUrl/warehouses" : "$cleanServerUrl/api/warehouses";
      String categoryUrl = cleanServerUrl.endsWith('/api') ? "$cleanServerUrl/income-categories" : "$cleanServerUrl/api/income-categories";
      String accountUrl = cleanServerUrl.endsWith('/api') ? "$cleanServerUrl/accounts-list" : "$cleanServerUrl/api/accounts-list";
      
      // Parallel requests
      final responses = await Future.wait([
        http.get(Uri.parse("$warehouseUrl?token=$spToken&paginate=false"), headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'}),
        http.get(Uri.parse("$categoryUrl?token=$spToken"), headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'}),
        http.get(Uri.parse("$accountUrl?token=$spToken"), headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'}),
      ]);

      if (mounted) {
        setState(() {
          // Warehouses
          if (responses[0].statusCode == 200) {
             final data = jsonDecode(responses[0].body);
             debugPrint("Warehouse Response: $data");
             if (data is List) {
               warehouses = List<Map<String, dynamic>>.from(data);
             } else if (data is Map && data.containsKey('data')) {
                if (data['data'] is List) {
                  warehouses = List<Map<String, dynamic>>.from(data['data']);
                }
             }
          } else {
             debugPrint("Warehouse Error: ${responses[0].statusCode} - ${responses[0].body}");
          }

          // Categories
          if (responses[1].statusCode == 200) {
             final data = jsonDecode(responses[1].body);
             debugPrint("Income Category Response: $data");
             if (data is Map && data.containsKey('data')) {
                incomeCategories = List<Map<String, dynamic>>.from(data['data']);
             } else if (data is List) {
                // Handle direct array if that's what's returned
                incomeCategories = List<Map<String, dynamic>>.from(data);
             }
          } else {
             debugPrint("Income Category Error: ${responses[1].statusCode} - ${responses[1].body}");
          }

          // Accounts
          if (responses[2].statusCode == 200) {
             final data = jsonDecode(responses[2].body);
             debugPrint("Account Response: $data");
             if (data is Map && data.containsKey('data')) {
                accounts = List<Map<String, dynamic>>.from(data['data']);
             } else if (data is List) {
                accounts = List<Map<String, dynamic>>.from(data);
             }
          } else {
             debugPrint("Account Error: ${responses[2].statusCode} - ${responses[2].body}");
          }
          
          debugPrint("Warehouses count: ${warehouses.length}");
          debugPrint("Categories count: ${incomeCategories.length}");
          debugPrint("Accounts count: ${accounts.length}");
          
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

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (warehouseId == null) {
      showSnackBar("Please select a warehouse", context, type: "error");
      return;
    }
    if (incomeCategoryId == null) {
      showSnackBar("Please select an income category", context, type: "error");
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
        'created_at': dateController.text.trim(),
        'warehouse_id': warehouseId!,
        'income_category_id': incomeCategoryId!,
        'amount': amountController.text,
        'note': noteController.text,
      };
      if (accountId != null && accountId!.trim().isNotEmpty) {
        body['account_id'] = accountId!;
      }

      String cleanServerUrl = serverUrl;
      if (cleanServerUrl.endsWith('/')) {
         cleanServerUrl = cleanServerUrl.substring(0, cleanServerUrl.length - 1);
      }
      
      String fullUrl = cleanServerUrl.endsWith('/api') ? "$cleanServerUrl/incomes" : "$cleanServerUrl/api/incomes";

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
           showSnackBar(data['message'] ?? "Income created successfully", context, type: "success");
           Navigator.pop(context);
        } else {
           try {
              final error = jsonDecode(response.body);
              if (error['errors'] != null) {
                setState(() {
                   formErrors = Map<String, List<dynamic>>.from(error['errors']);
                });
              }
              String msg = error['message'] ?? "Failed to create income";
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Add Income",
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

          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _pickDate,
            child: AppInput(
              controller: dateController,
              hintText: "Date",
              readOnly: true,
              fancy: true,
              errorLine: formErrors['created_at'],
            ),
          ),
          const SizedBox(height: 10),
          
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
            hintText: "Income Category *",
            value: incomeCategoryId,
            items: incomeCategories.map((c) => <String, dynamic>{
              'label': c['name']?.toString() ?? '',
              'value': c['id']?.toString() ?? '',
            }).toList(),
            onChange: (val) => setState(() => incomeCategoryId = val),
            fancy: true,
          ),
          
          const SizedBox(height: 10),

          AppSelect(
            hintText: "Account",
            value: accountId,
            items: accounts.map((a) => <String, dynamic>{
              'label': "${a['name']} (${a['account_no']})",
              'value': a['id']?.toString() ?? '',
            }).toList(),
            onChange: (val) => setState(() => accountId = val),
            fancy: true,
          ),
          
          const SizedBox(height: 10),

          AppInput(
            controller: amountController,
            hintText: "Amount *",
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            errorLine: formErrors['amount'],
          ),
          
          const SizedBox(height: 10),

          AppInput(
            controller: noteController,
            hintText: "Note",
            multiline: true,
            errorLine: formErrors['note'],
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
