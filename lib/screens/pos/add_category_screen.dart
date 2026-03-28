import 'dart:convert';
import 'dart:io';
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

class AddCategoryScreen extends StatefulWidget {
  const AddCategoryScreen({super.key});

  @override
  State<AddCategoryScreen> createState() => _AddCategoryScreenState();
}

class _AddCategoryScreenState extends State<AddCategoryScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool isLoading = false;
  bool isInitializing = true;

  // Controllers
  final TextEditingController nameController = TextEditingController();
  
  // State
  String? selectedParentId;
  List<Map<String, dynamic>> parentCategories = [];

  // Errors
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
      
      // Use paginate=false to get all categories for dropdown
      String fullUrl = "$cleanServerUrl/api/categories";
      if (cleanServerUrl.endsWith('/api')) {
         fullUrl = "$cleanServerUrl/categories";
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
               parentCategories = items;
               isInitializing = false;
             });
           }
           return;
        }
      }
      debugPrint("Failed to load categories: ${response.body}");
    } catch (e) {
      debugPrint("Error loading categories: $e");
    }
    
    if (mounted) {
      setState(() => isInitializing = false);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final loc = AppLocalizations.of(context)!;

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
      };
      
      if (selectedParentId != null) {
        body['parent_id'] = selectedParentId!;
      }

      String cleanServerUrl = serverUrl;
      if (cleanServerUrl.endsWith('/')) {
         cleanServerUrl = cleanServerUrl.substring(0, cleanServerUrl.length - 1);
      }
      
      String fullUrl = "$cleanServerUrl/api/categories";
      if (cleanServerUrl.endsWith('/api')) {
         fullUrl = "$cleanServerUrl/categories";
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
           showSnackBar(data['message'] ?? loc.catalogCategoryAddedSuccess, context, type: "success");
           Navigator.pop(context);
        } else {
           try {
              final error = jsonDecode(response.body);
              String msg = error['message'] ?? loc.catalogFailedAddCategory;
              if (error['errors'] != null && error['errors'] is Map) {
                 final Map<String, dynamic> errs = error['errors'];
                 setState(() {
                    formErrors = errs.map((key, value) => MapEntry(key, value is List ? value : [value]));
                 });
                 if (errs.values.isNotEmpty) msg = errs.values.first[0];
              }
              showSnackBar(msg, context, type: "error");
           } catch (_) {
              showSnackBar(loc.catalogRequestFailedWithStatus('${response.statusCode}'), context, type: "error");
           }
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => isLoading = false);
        showSnackBar(loc.hrmErrorGeneric('$e'), context, type: "error");
      }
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
            loc.addCategory,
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
            hintText: loc.catalogCategoryNameRequired,
            prefixIcon: Icons.category,
            errors: formErrors['name'],
            compact: true,
          ),

          AppSelect(
            hintText: loc.catalogParentCategoryHint,
            value: selectedParentId,
            items: parentCategories.map((c) => <String, dynamic>{
              'label': c['name']?.toString() ?? '',
              'value': c['id']?.toString() ?? '',
            }).toList(),
            onChange: (val) => setState(() => selectedParentId = val),
            fancy: true,
            fontSize: 14,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          ),
          
          const SizedBox(height: 20),

          AppButton(
            title: isLoading ? loc.hrmSubmitting : loc.addCategory,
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
