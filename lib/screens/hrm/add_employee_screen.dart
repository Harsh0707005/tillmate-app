import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:tillmate/l10n/app_localizations.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:tillmate/constants/colors.dart';
import 'package:tillmate/constants/keys.dart';
import 'package:tillmate/constants/spacing.dart';
import 'package:tillmate/utils/is_dark.dart';
import 'package:tillmate/utils/show_success_snack_bar.dart';
import 'package:tillmate/widgets/button.dart';
import 'package:tillmate/widgets/checkbox.dart';
import 'package:tillmate/widgets/input.dart';
import 'package:tillmate/widgets/select.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AddEmployeeScreen extends StatefulWidget {
  const AddEmployeeScreen({super.key});

  @override
  State<AddEmployeeScreen> createState() => _AddEmployeeScreenState();
}

class _AddEmployeeScreenState extends State<AddEmployeeScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool isLoading = false;
  bool isInitializing = true;

  // Controllers
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController cityController = TextEditingController();
  final TextEditingController countryController = TextEditingController();

  final TextEditingController passwordController = TextEditingController();
  final TextEditingController usernameController = TextEditingController();
  
  // State variables
  String? selectedDepartmentId;
  String? selectedRoleId;
  String? selectedWarehouseId;
  String? selectedBillerId;
  bool hasUser = false;
  bool isActive = true;
  
  // Options
  List<Map<String, dynamic>> departments = [];
  List<Map<String, dynamic>> roles = [];
  List<Map<String, dynamic>> warehouses = [];

  List<Map<String, dynamic>> billers = [];
  
  // Employee photo
  String? _employeeImagePath;
  final ImagePicker _imagePicker = ImagePicker();
  
  // Form Errors
  Map<String, List<dynamic>> formErrors = {};

  @override
  void initState() {
    super.initState();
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
          // Check if serverUrl likely already contains /api or not.
          // The error shows "api/api/...", meaning serverUrl might end in /api or we are appending it twice.
          // However, the standard seems to be base url + /api/.
          // Let's check if we are duplicating it.
          
          String cleanServerUrl = serverUrl;
          if (cleanServerUrl.endsWith('/')) {
             cleanServerUrl = cleanServerUrl.substring(0, cleanServerUrl.length - 1);
          }
          
          String fullUrl = "$cleanServerUrl/api/$endpoint";
          // If serverUrl already ends with /api, we should not add another /api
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

          if (response.statusCode == 200) {
            final data = jsonDecode(response.body);
            debugPrint("Parsed data for $endpoint: $data");
            if (data is Map && data.containsKey('data')) {
              final items = List<Map<String, dynamic>>.from(data['data']);
              debugPrint("Extracted ${items.length} items for $endpoint");
              return items;
            } else if (data is List) {
              return List<Map<String, dynamic>>.from(data);
            }
          } else {
             errors.add("$label: ${response.statusCode}");
          }
          debugPrint("Fetch $endpoint failed: ${response.statusCode} ${response.body}");
        } catch (e, stackTrace) {
          debugPrint("Fetch $endpoint error: $e");
          debugPrint("Stack trace: $stackTrace");
          errors.add("$label: $e");
        }
        return [];
      }

      final results = await Future.wait([
        fetchList('employees/departments', loc.hrmFetchLabelDepartments),
        fetchList('employees/roles', loc.hrmFetchLabelRoles),
        fetchList('employees/warehouses', loc.hrmFetchLabelWarehouses),
        fetchList('employees/billers', loc.hrmFetchLabelBillers),
      ]);

      if (mounted) {
        debugPrint("Departments loaded: ${results[0].length} items: ${results[0]}");
        debugPrint("Roles loaded: ${results[1].length} items");
        debugPrint("Warehouses loaded: ${results[2].length} items");
        debugPrint("Billers loaded: ${results[3].length} items");
        setState(() {
          departments = results[0];
          roles = results[1];
          warehouses = results[2];
          billers = results[3];
          isInitializing = false;
        });

        if (errors.isNotEmpty) {
          showSnackBar(loc.hrmSomeDataFailedToLoad(errors.join('\n')), context, type: "error");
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

    if (selectedDepartmentId == null) {
      showSnackBar(loc.hrmSelectDepartment, context, type: "error");
      return;
    }

    if (hasUser && (selectedRoleId == null || passwordController.text.isEmpty)) {
      showSnackBar(loc.hrmRolePasswordRequired, context, type: "error");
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

      final Map<String, String> body = {
        'name': nameController.text,
        'email': emailController.text,
        'phone_number': phoneController.text,
        'department_id': selectedDepartmentId!,
        'address': addressController.text,
        'city': cityController.text,
        'country': countryController.text,
        'is_active': isActive ? '1' : '0',
      };

      if (hasUser) {
        body['user'] = '1';
        body['role_id'] = selectedRoleId!;
        body['username'] = usernameController.text;
        body['password'] = passwordController.text;
        if (selectedWarehouseId != null) body['warehouse_id'] = selectedWarehouseId!;
        if (selectedBillerId != null) body['biller_id'] = selectedBillerId!;
      }

      String cleanServerUrl = serverUrl;
      if (cleanServerUrl.endsWith('/')) {
         cleanServerUrl = cleanServerUrl.substring(0, cleanServerUrl.length - 1);
      }
      
      String fullUrl = "$cleanServerUrl/api/employees";
      if (cleanServerUrl.endsWith('/api')) {
         fullUrl = "$cleanServerUrl/employees";
      }
      
      final uri = Uri.parse("$fullUrl?token=$spToken");
      debugPrint("Submitting to: $uri");

      final bool hasImage = _employeeImagePath != null && File(_employeeImagePath!).existsSync();
      final http.Response response;
      if (hasImage) {
        final request = http.MultipartRequest('POST', uri);
        request.headers['Accept'] = 'application/json';
        request.headers['Authorization'] = 'Bearer $token';
        for (final e in body.entries) {
          request.fields[e.key] = e.value;
        }
        request.files.add(
          await http.MultipartFile.fromPath('image', _employeeImagePath!),
        );
        final streamed = await request.send().timeout(const Duration(seconds: 30));
        response = await http.Response.fromStream(streamed);
      } else {
        response = await http.post(
          uri,
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
            'Content-Type': 'application/x-www-form-urlencoded',
          },
          body: body,
        );
      }
      
      debugPrint("Submit Response: ${response.statusCode}");
      debugPrint("Submit Body: ${response.body}");

      if (mounted) {
        setState(() => isLoading = false);
        
        if (response.statusCode == 200 || response.statusCode == 201) {
          final data = jsonDecode(response.body);
          showSnackBar(data['message'] ?? loc.hrmEmployeeAddedSuccess, context, type: "success");
          Navigator.pop(context); // Close modal
        } else {
          try {
            final error = jsonDecode(response.body);
            String errorMsg = error['message'] ?? loc.hrmFailedToAddEmployee;
            
            if (error['errors'] != null) {
              final Map<String, dynamic> errors = error['errors'];
              setState(() {
                formErrors = errors.map((key, value) => MapEntry(key, value is List ? value : [value]));
              });
              errorMsg = errors.values.first[0];
            }
            showSnackBar(errorMsg, context, type: "error");
          } catch (_) {
            showSnackBar(loc.hrmFailedToAddEmployeeWithStatus('${response.statusCode}'), context, type: "error");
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

  Future<void> _pickEmployeeImage() async {
    try {
      final XFile? image = await _imagePicker.pickImage(source: ImageSource.gallery);
      if (image != null && mounted) {
        setState(() => _employeeImagePath = image.path);
      }
    } catch (e) {
      if (mounted) {
        final loc = AppLocalizations.of(context)!;
        showSnackBar(loc.hrmFailedToPickImage('$e'), context, type: "error");
      }
    }
  }

  Widget _buildEmployeeImageSection() {
    final loc = AppLocalizations.of(context)!;
    final hasImage = _employeeImagePath != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          loc.hrmEmployeePhoto,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: useThemeMode(context, light: AppColors.textPrimary, dark: Colors.white70),
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: hasImage ? null : _pickEmployeeImage,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: useThemeMode(
                context,
                light: Colors.grey[200],
                dark: Colors.grey[800],
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: useThemeMode(
                  context,
                  light: Colors.grey[400]!,
                  dark: Colors.grey[600]!,
                ),
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: hasImage
                ? Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.file(
                        File(_employeeImagePath!),
                        fit: BoxFit.cover,
                      ),
                      Positioned(
                        top: 4,
                        right: 4,
                        child: Material(
                          color: Colors.black54,
                          shape: const CircleBorder(),
                          child: IconButton(
                            icon: const Icon(Icons.close, color: Colors.white, size: 20),
                            onPressed: () => setState(() => _employeeImagePath = null),
                            padding: const EdgeInsets.all(4),
                            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                          ),
                        ),
                      ),
                    ],
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.add_photo_alternate_outlined,
                        size: 40,
                        color: useThemeMode(context, light: Colors.grey[600], dark: Colors.grey[400]),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        loc.hrmAddPhoto,
                        style: TextStyle(
                          fontSize: 12,
                          color: useThemeMode(context, light: Colors.grey[600], dark: Colors.grey[400]),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          loc.hrmImageFormatsHint,
          style: TextStyle(
            fontSize: 11,
            color: useThemeMode(context, light: Colors.grey[600], dark: Colors.grey[500]),
          ),
        ),
      ],
    );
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
            loc.addEmployee,
            style: TextStyle(
              fontFamily: 'Geist',
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: useThemeMode(context, light: AppColors.textPrimary, dark: Colors.white),
            ),
          ).animate().fadeIn().slideY(begin: 0.2, end: 0),
          
          const SizedBox(height: 12),
          
          _buildEmployeeImageSection(),
          const SizedBox(height: 16),
          
          SimpleAppInput(
            controller: nameController,
            hintText: loc.hrmFullNameRequired,
            prefixIcon: Icons.person,
            errors: formErrors['name'],
            compact: true,
          ),
          
          SimpleAppInput(
            controller: emailController,
            hintText: loc.hrmEmailRequired,
            prefixIcon: Icons.email,
            keyboardType: TextInputType.emailAddress,
            errors: formErrors['email'],
            compact: true,
          ),
          
          SimpleAppInput(
            controller: phoneController,
            hintText: loc.hrmPhoneRequired,
            prefixIcon: Icons.phone,
            keyboardType: TextInputType.phone,
            errors: formErrors['phone_number'],
            compact: true,
          ),

          AppSelect(
            hintText: loc.hrmDepartmentRequired,
            value: selectedDepartmentId,
            items: departments.map((d) => <String, dynamic>{
              'label': d['name']?.toString() ?? '',
              'value': d['id']?.toString() ?? '',
            }).toList(),
            onChange: (val) => setState(() => selectedDepartmentId = val),
            fancy: true,
            fontSize: 14,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          ),
          const SizedBox(height: 12),
          
          SimpleAppInput(
            controller: addressController,
            hintText: loc.address,
            prefixIcon: Icons.location_on,
            compact: true,
          ),

          Row(
            children: [
              Expanded(
                child: SimpleAppInput(
                  controller: cityController,
                  hintText: loc.city,
                  prefixIcon: Icons.location_city,
                  compact: true,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SimpleAppInput(
                  controller: countryController,
                  hintText: loc.country,
                  prefixIcon: Icons.flag,
                  compact: true,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),
          
          Container(
            padding: const EdgeInsets.all(AppSpacing.kDefaultPadding),
            decoration: BoxDecoration(
              color: useThemeMode(
                context, 
                light: Colors.grey[100]!, 
                dark: Colors.grey[800]!
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                AppCheckBox(
                  hintText: loc.hrmAddUser,
                  value: hasUser,
                  onChanged: (val) => setState(() => hasUser = val ?? false),
                  fontSize: 14,
                ),
                
                if (hasUser) ...[
                  const SizedBox(height: AppSpacing.kDefaultPadding),
                  SimpleAppInput(
                    controller: usernameController, 
                    hintText: loc.hrmUsernameRequired,
                    prefixIcon: Icons.person_outline,
                    errors: formErrors['username'],
                    compact: true,
                  ).animate().fadeIn(),
                  
                  SimpleAppInput(
                    controller: passwordController,
                    hintText: loc.hrmPasswordRequired,
                    prefixIcon: Icons.lock,
                    obscureText: true,
                    errors: formErrors['password'],
                    compact: true,
                  ).animate().fadeIn(),
                  
                  AppSelect(
                    hintText: loc.hrmRoleRequired,
                    value: selectedRoleId,
                    items: roles.map((r) => <String, dynamic>{
                      'label': r['name']?.toString() ?? '',
                      'value': r['id']?.toString() ?? '',
                    }).toList(),
                    onChange: (val) => setState(() => selectedRoleId = val),
                    fancy: true,
                    fontSize: 14,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  ).animate().fadeIn(),
                ]
              ],
            ),
          ).animate().fadeIn(),

          const SizedBox(height: 20),

          AppButton(
            title: isLoading ? loc.hrmSubmitting : loc.submit2,
            onPressed: isLoading ? null : _submit,
            bgColor: const Color(0xFF2D71F8), // Match the Add Payroll button color
            textColor: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w600,
            height: 48,
          ).animate().scale(),
          
          const SizedBox(height: AppSpacing.kDefaultPadding * 2), // Bottom padding for scroll
        ],
      ),
    );
  }
}

// Wrapper widgets to simplify usage inside this file and match style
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

