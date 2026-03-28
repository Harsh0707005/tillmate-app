import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:tillmate/l10n/app_localizations.dart';
import 'package:http/http.dart' as http;
import 'package:tillmate/constants/colors.dart';
import 'package:tillmate/constants/keys.dart';
import 'package:tillmate/constants/spacing.dart';
import 'package:tillmate/utils/is_dark.dart';
import 'package:tillmate/utils/show_success_snack_bar.dart';
import 'package:tillmate/widgets/button.dart';
import 'package:tillmate/widgets/input.dart';
import 'package:tillmate/widgets/select.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AddPayrollScreen extends StatefulWidget {
  const AddPayrollScreen({super.key});

  @override
  State<AddPayrollScreen> createState() => _AddPayrollScreenState();
}

class _AddPayrollScreenState extends State<AddPayrollScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool isLoading = false;
  bool isInitializing = true;

  // Controllers
  final TextEditingController amountController = TextEditingController();
  final TextEditingController noteController = TextEditingController();

  // State variables
  String? selectedEmployeeId;
  String? selectedAccountId;
  String? selectedMethodId;
  String selectedDate = "";
  
  // Options
  List<Map<String, dynamic>> employees = [];
  List<Map<String, dynamic>> accounts = [];

  List<Map<String, dynamic>> _payingMethodOptions(AppLocalizations loc) => [
        {'label': loc.hrmPayMethodCash, 'value': '0'},
        {'label': loc.hrmPayMethodCheque, 'value': '1'},
        {'label': loc.hrmPayMethodCreditCard, 'value': '2'},
      ];

  @override
  void initState() {
    super.initState();
    selectedDate = DateTime.now().toString().split(' ')[0]; // YYYY-MM-DD
    _fetchDependencies();
  }

  Future<void> _fetchDependencies() async {
    List<String> errors = [];
    
    try {
      final prefs = await SharedPreferences.getInstance();
      String serverUrl = prefs.getString(AppKeys.saleproInstallURL) ?? "";
      String token = prefs.getString(AppKeys.loginKey) ?? "";
      String spToken = prefs.getString(AppKeys.saleproSetupToken) ?? "";

      if (serverUrl.isEmpty) {
        if (mounted) {
          final loc = AppLocalizations.of(context)!;
          showSnackBar(loc.hrmServerUrlMissing, context, type: "error");
          setState(() => isInitializing = false);
        }
        return;
      }

      final loc = AppLocalizations.of(context)!;

      // Helper to fetch data
      Future<List<Map<String, dynamic>>> fetchList(String endpoint, String label) async {
        try {
          String cleanServerUrl = serverUrl;
          if (cleanServerUrl.endsWith('/')) {
             cleanServerUrl = cleanServerUrl.substring(0, cleanServerUrl.length - 1);
          }
          
          String fullUrl = "$cleanServerUrl/api/$endpoint";
          if (cleanServerUrl.endsWith('/api')) {
             fullUrl = "$cleanServerUrl/$endpoint";
          }
          
          final uri = Uri.parse("$fullUrl?token=$spToken");
          debugPrint("Fetching: $uri");

          final response = await http.get(
            uri,
            headers: {
              'Authorization': 'Bearer $token',
              'Accept': 'application/json',
            },
          );

          debugPrint("Response for $endpoint: ${response.statusCode}");
          // debugPrint(response.body);

          if (response.statusCode == 200) {
            final data = jsonDecode(response.body);
            if (data is Map && data.containsKey('data')) {
              var listData = data['data'];
              // Handle paginated response structure: {data: [...], meta: ...} or {data: {data: [...]}}
              if (listData is Map && listData.containsKey('data')) {
                 listData = listData['data'];
              }
              
              if (listData is List) {
                return List<Map<String, dynamic>>.from(listData);
              }
            } else if (data is List) {
              return List<Map<String, dynamic>>.from(data);
            }
          }
        } catch (e) {
          debugPrint("Fetch $endpoint error: $e");
          errors.add("$label: $e");
        }
        return [];
      }

      // Use employee-data and account-data with large pagination to mimic 'all'
      // Note: Endpoint names must match Routes
      // For employees, we use POST 'employees/employee-data' usually, but here GET might work if supported or use POST
      // Wait, 'employees/employee-data' is POST in routes/api.php for DataTable, but also GET is defined?
      // Route::get('employees/employee-data', 'employeeData');
      // Route::post('employees/employee-data', 'employeeData');
      // So GET works.
      
      // Fetch employees
      final empResponse = await fetchList('employees/get-all', loc.hrmFetchLabelEmployees);
      final accResponse = await fetchList('accounts-list', loc.hrmFetchLabelAccounts);

      if (mounted) {
        setState(() {
          employees = empResponse;
          accounts = accResponse;
          isInitializing = false;
        });

        if (errors.isNotEmpty) {
           // showSnackBar("Some data failed to load", context, type: "error");
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => isInitializing = false);
        final loc = AppLocalizations.of(context)!;
        showSnackBar(loc.hrmFailedToLoadOptions('$e'), context, type: "error");
      }
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final loc = AppLocalizations.of(context)!;

    if (selectedEmployeeId == null) {
      showSnackBar(loc.hrmPleaseSelectEmployee, context, type: "error");
      return;
    }
    if (selectedAccountId == null) {
      showSnackBar(loc.hrmPleaseSelectAccount, context, type: "error");
      return;
    }
    if (selectedMethodId == null) {
      showSnackBar(loc.hrmPleaseSelectPayingMethod, context, type: "error");
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      String serverUrl = prefs.getString(AppKeys.saleproInstallURL) ?? "";
      String token = prefs.getString(AppKeys.loginKey) ?? "";
      String spToken = prefs.getString(AppKeys.saleproSetupToken) ?? "";

      final Map<String, String> body = {
        'employee_id': selectedEmployeeId!,
        'account_id': selectedAccountId!,
        'amount': amountController.text,
        'paying_method': selectedMethodId!,
        'note': noteController.text,
        'created_at': selectedDate,
      };

      String cleanServerUrl = serverUrl;
      if (cleanServerUrl.endsWith('/')) {
         cleanServerUrl = cleanServerUrl.substring(0, cleanServerUrl.length - 1);
      }
      
      String fullUrl = "$cleanServerUrl/api/payrolls";
      if (cleanServerUrl.endsWith('/api')) {
         fullUrl = "$cleanServerUrl/payrolls";
      }
      
      final uri = Uri.parse("$fullUrl?token=$spToken");
      debugPrint("Submitting to: $uri");
      debugPrint("Body: $body");

      final response = await http.post(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: body,
      );
      
      debugPrint("Submit Response: ${response.statusCode}");
      debugPrint("Submit Body: ${response.body}");

      if (mounted) {
        setState(() => isLoading = false);
        
        if (response.statusCode == 200 || response.statusCode == 201) {
          final data = jsonDecode(response.body);
          showSnackBar(data['message'] ?? loc.hrmPayrollAddedSuccess, context, type: "success");
          Navigator.pop(context); // Close modal
        } else {
          try {
            final error = jsonDecode(response.body);
            showSnackBar(error['message'] ?? loc.hrmFailedToAddPayroll, context, type: "error");
          } catch (_) {
            showSnackBar(loc.hrmFailedToAddPayrollWithStatus('${response.statusCode}'), context, type: "error");
          }
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => isLoading = false);
        final loc = AppLocalizations.of(context)!;
        showSnackBar(loc.hrmErrorGeneric('$e'), context, type: "error");
      }
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null) {
      setState(() {
        selectedDate = picked.toString().split(' ')[0];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    if (isInitializing) {
      return const Center(child: CircularProgressIndicator());
    }

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            loc.addPayroll,
            style: TextStyle(
              fontFamily: 'Geist',
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: useThemeMode(context, light: AppColors.textPrimary, dark: Colors.white),
            ),
          ).animate().fadeIn().slideY(begin: 0.2, end: 0),
          
          const SizedBox(height: 12),
          
          // Date Picker
          InkWell(
            onTap: () => _selectDate(context),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade400),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                   Icon(Icons.calendar_today, size: 20, color: Colors.grey.shade600),
                   const SizedBox(width: 10),
                   Text(
                     selectedDate.isNotEmpty ? selectedDate : loc.hrmChooseDate,
                     style: const TextStyle(fontSize: 14),
                   ),
                ],
              ),
            ),
          ),

          AppSelect(
            hintText: loc.hrmEmployeeRequired,
            value: selectedEmployeeId,
            items: employees.map((e) => <String, dynamic>{
              'label': e['name']?.toString() ?? '',
              'value': e['id']?.toString() ?? '',
            }).toList(),
            onChange: (val) => setState(() => selectedEmployeeId = val),
            fancy: true,
            fontSize: 14,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          ),
          const SizedBox(height: 12),
          
          AppSelect(
            hintText: loc.hrmAccountRequired,
            value: selectedAccountId,
            items: accounts.map((a) => <String, dynamic>{
              'label': "${a['name']} [${a['account_no']}]",
              'value': a['id']?.toString() ?? '',
            }).toList(),
            onChange: (val) => setState(() => selectedAccountId = val),
            fancy: true,
            fontSize: 14,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          ),
          const SizedBox(height: 12),

          SimpleAppInput(
            controller: amountController,
            hintText: loc.hrmAmountRequired,
            prefixIcon: Icons.money,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            compact: true,
          ),
          
          AppSelect(
            hintText: loc.hrmMethodRequired,
            value: selectedMethodId,
            items: _payingMethodOptions(loc),
            onChange: (val) => setState(() => selectedMethodId = val),
            fancy: true,
            fontSize: 14,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          ),
          const SizedBox(height: 12),
          
          SimpleAppInput(
            controller: noteController,
            hintText: loc.note,
            prefixIcon: Icons.note,
            compact: true,
          ),

          const SizedBox(height: 20),

          AppButton(
            title: isLoading ? loc.hrmSubmitting : loc.addPayroll,
            onPressed: isLoading ? null : _submit,
            bgColor: const Color(0xFF2D71F8), // Match the Add Payroll button color
            textColor: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w600,
            height: 48,
          ).animate().scale(),
          
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

// Reuse SimpleAppInput to avoid duplicating it if it's not exported, or just define it here.
class SimpleAppInput extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final IconData? prefixIcon;
  final TextInputType? keyboardType;
  final bool obscureText;
  final List<dynamic>? errors;
  final bool compact;

  const SimpleAppInput({
    super.key,
    required this.controller,
    required this.hintText,
    this.prefixIcon,
    this.keyboardType,
    this.obscureText = false,
    this.errors,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: compact ? 12 : AppSpacing.kDefaultPadding),
      child: AppInput(
        controller: controller,
        hintText: hintText,
        keyboardType: keyboardType ?? TextInputType.text,
        fancy: true,
        password: obscureText,
        prefix: prefixIcon != null ? Icon(prefixIcon, size: 20, color: Colors.grey) : null,
        errorLine: errors,
        fontSize: compact ? 14 : null,
        contentPadding: compact ? const EdgeInsets.symmetric(horizontal: 12, vertical: 12) : null,
        errorFontSize: compact ? 12 : null,
      ),
    );
  }
}
