import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:http/http.dart' as http;
import 'package:salepro/constants/colors.dart';
import 'package:salepro/constants/keys.dart';
import 'package:salepro/constants/spacing.dart';
import 'package:salepro/utils/get_theme_color.dart';
import 'package:salepro/utils/is_dark.dart';
import 'package:salepro/utils/show_success_snack_bar.dart';
import 'package:salepro/widgets/button.dart';
import 'package:salepro/widgets/input.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AddSupplierScreen extends StatefulWidget {
  const AddSupplierScreen({super.key});

  @override
  State<AddSupplierScreen> createState() => _AddSupplierScreenState();
}

class _AddSupplierScreenState extends State<AddSupplierScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool isLoading = false;

  // Controllers
  final TextEditingController nameController = TextEditingController();
  final TextEditingController companyController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController taxController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController cityController = TextEditingController();
  final TextEditingController stateController = TextEditingController();
  final TextEditingController zipController = TextEditingController();
  final TextEditingController countryController = TextEditingController();

  // Errors
  Map<String, List<dynamic>> formErrors = {};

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

      final Map<String, String> body = {
        'name': nameController.text,
        'company_name': companyController.text,
        'email': emailController.text,
        'phone_number': phoneController.text,
        'vat_number': taxController.text,
        'address': addressController.text,
        'city': cityController.text,
        'state': stateController.text,
        'postal_code': zipController.text,
        'country': countryController.text,
      };

      String cleanServerUrl = serverUrl;
      if (cleanServerUrl.endsWith('/')) {
         cleanServerUrl = cleanServerUrl.substring(0, cleanServerUrl.length - 1);
      }
      
      String fullUrl = "$cleanServerUrl/api/suppliers";
      if (cleanServerUrl.endsWith('/api')) {
         fullUrl = "$cleanServerUrl/suppliers";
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
           showSnackBar(data['message'] ?? "Supplier added successfully", context, type: "success");
           Navigator.pop(context);
        } else {
           try {
              final error = jsonDecode(response.body);
              String msg = error['message'] ?? "Failed to add supplier";
              if (error['errors'] != null && error['errors'] is Map) {
                 final Map<String, dynamic> errs = error['errors'];
                 setState(() {
                    formErrors = errs.map((key, value) => MapEntry(key, value is List ? value : [value]));
                 });
                 if (errs.values.isNotEmpty) msg = errs.values.first[0];
              }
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
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            "Add Supplier",
            style: TextStyle(
              fontFamily: 'Geist',
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: useThemeMode(context, light: AppColors.textPrimary, dark: Colors.white),
            ),
          ).animate().fadeIn().slideY(begin: 0.2, end: 0),
          
          const SizedBox(height: 12),
          
          SimpleAppInput(
            controller: nameController,
            hintText: "Name *",
            prefixIcon: Icons.person,
            errors: formErrors['name'],
            compact: true,
          ),

          SimpleAppInput(
             controller: companyController,
             hintText: "Company Name *",
             prefixIcon: Icons.business,
             errors: formErrors['company_name'],
             compact: true,
          ),
          
          SimpleAppInput(
            controller: emailController,
            hintText: "Email *",
            prefixIcon: Icons.email,
            keyboardType: TextInputType.emailAddress,
            errors: formErrors['email'],
            compact: true,
          ),
          
          SimpleAppInput(
            controller: phoneController,
            hintText: "Phone Number *",
            prefixIcon: Icons.phone,
            keyboardType: TextInputType.phone,
            errors: formErrors['phone_number'],
            compact: true,
          ),
          
          SimpleAppInput(
            controller: taxController,
            hintText: "VAT Number",
            prefixIcon: Icons.receipt,
            compact: true,
          ),
          
          SimpleAppInput(
            controller: addressController,
            hintText: "Address *",
            prefixIcon: Icons.location_on,
            errors: formErrors['address'],
            compact: true,
          ),

          SimpleAppInput(
            controller: cityController,
            hintText: "City *",
            prefixIcon: Icons.location_city,
            errors: formErrors['city'],
            compact: true,
          ),

          SimpleAppInput(
            controller: stateController,
            hintText: "State",
            prefixIcon: Icons.map,
            compact: true,
          ),
          
          SimpleAppInput(
            controller: zipController,
            hintText: "Postal Code",
            prefixIcon: Icons.markunread_mailbox,
            compact: true,
          ),

          SimpleAppInput(
            controller: countryController,
            hintText: "Country",
            prefixIcon: Icons.flag,
            compact: true,
          ),

          const SizedBox(height: 20),

          AppButton(
            title: isLoading ? "Submitting..." : "Add Supplier",
            onPressed: isLoading ? null : _submit,
            bgColor: const Color(0xFF2D71F8),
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
