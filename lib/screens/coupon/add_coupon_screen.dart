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
import 'package:intl/intl.dart';

class AddCouponScreen extends StatefulWidget {
  const AddCouponScreen({super.key});

  @override
  State<AddCouponScreen> createState() => _AddCouponScreenState();
}

class _AddCouponScreenState extends State<AddCouponScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool isLoading = false;

  // Controllers
  final TextEditingController codeController = TextEditingController();
  final TextEditingController amountController = TextEditingController();
  final TextEditingController minimumAmountController = TextEditingController();
  final TextEditingController quantityController = TextEditingController();
  final TextEditingController expiredDateController = TextEditingController();

  // State
  String type = 'percentage';
  DateTime? selectedDate;
  
  Map<String, List<dynamic>> formErrors = {};

  @override
  void initState() {
    super.initState();
    // Set default expiry date to 30 days from now
    selectedDate = DateTime.now().add(const Duration(days: 30));
    expiredDateController.text = DateFormat('yyyy-MM-dd').format(selectedDate!);
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );
    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
        expiredDateController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  Future<void> _generateCode() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      String serverUrl = prefs.getString(AppKeys.saleproInstallURL) ?? "";
      String token = prefs.getString(AppKeys.loginKey) ?? "";
      String spToken = prefs.getString(AppKeys.saleproSetupToken) ?? "";

      String cleanServerUrl = serverUrl;
      if (cleanServerUrl.endsWith('/')) {
         cleanServerUrl = cleanServerUrl.substring(0, cleanServerUrl.length - 1);
      }
      
      String fullUrl = "$cleanServerUrl/api/coupons/generate-code";
      if (cleanServerUrl.endsWith('/api')) {
         fullUrl = "$cleanServerUrl/coupons/generate-code";
      }

      final uri = Uri.parse("$fullUrl?token=$spToken");
      final response = await http.get(
        uri,
        headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true && data.containsKey('code')) {
          setState(() {
            codeController.text = data['code'];
          });
        }
      }
    } catch (e) {
      debugPrint("Error generating code: $e");
      if (mounted) {
        showSnackBar("Failed to generate code", context, type: "error");
      }
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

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
        'code': codeController.text,
        'type': type,
        'amount': amountController.text,
        'minimum_amount': type == 'percentage' ? '0' : minimumAmountController.text,
        'quantity': quantityController.text,
        'expired_date': expiredDateController.text,
      };

      String cleanServerUrl = serverUrl;
      if (cleanServerUrl.endsWith('/')) {
         cleanServerUrl = cleanServerUrl.substring(0, cleanServerUrl.length - 1);
      }
      
      String fullUrl = "$cleanServerUrl/api/coupons";
      if (cleanServerUrl.endsWith('/api')) {
         fullUrl = "$cleanServerUrl/coupons";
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
           showSnackBar(data['message'] ?? "Coupon created successfully", context, type: "success");
           Navigator.pop(context);
        } else {
           try {
              final error = jsonDecode(response.body);
              String msg = error['message'] ?? "Failed to create coupon";
              
              if (error.containsKey('errors')) {
                Map<String, dynamic> errors = error['errors'];
                setState(() {
                  formErrors = errors.map((key, value) => MapEntry(key, List<dynamic>.from(value)));
                });
              }
              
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
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Add Coupon",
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
          
          Row(
            children: [
              Expanded(
                child: AppInput(
                  controller: codeController,
                  hintText: "Coupon Code *",
                  errorLine: formErrors['code'],
                ),
              ),
              const SizedBox(width: 10),
              ElevatedButton(
                onPressed: _generateCode,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2D71F8),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                ),
                child: const Text("Generate", style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
          
          const SizedBox(height: 10),

          AppSelect(
            hintText: "Type *",
            value: type,
            items: const [
              {'label': 'Percentage', 'value': 'percentage'},
              {'label': 'Fixed', 'value': 'fixed'},
            ],
            onChange: (val) => setState(() => type = val!),
            fancy: true,
          ),
          
          const SizedBox(height: 10),

          AppInput(
            controller: amountController,
            hintText: type == 'percentage' ? "Amount (%) *" : "Amount *",
            keyboardType: TextInputType.number,
            errorLine: formErrors['amount'],
          ),
          
          const SizedBox(height: 10),

          if (type == 'fixed')
            AppInput(
              controller: minimumAmountController,
              hintText: "Minimum Amount",
              keyboardType: TextInputType.number,
              errorLine: formErrors['minimum_amount'],
            ),
          
          if (type == 'fixed')
            const SizedBox(height: 10),

          AppInput(
            controller: quantityController,
            hintText: "Quantity *",
            keyboardType: TextInputType.number,
            errorLine: formErrors['quantity'],
          ),
          
          const SizedBox(height: 10),

          GestureDetector(
            onTap: () => _selectDate(context),
            child: AbsorbPointer(
              child: AppInput(
                controller: expiredDateController,
                hintText: "Expiry Date *",
                errorLine: formErrors['expired_date'],
              ),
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
