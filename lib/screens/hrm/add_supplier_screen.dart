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
import 'package:tillmate/widgets/input.dart';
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

  // Supplier image
  String? _supplierImagePath;
  final ImagePicker _imagePicker = ImagePicker();

  // Errors
  Map<String, List<dynamic>> formErrors = {};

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
      final bool hasImage = _supplierImagePath != null && File(_supplierImagePath!).existsSync();
      final http.Response response;
      if (hasImage) {
        final request = http.MultipartRequest('POST', uri);
        request.headers['Accept'] = 'application/json';
        request.headers['Authorization'] = 'Bearer $token';
        for (final e in body.entries) {
          request.fields[e.key] = e.value;
        }
        request.files.add(
          await http.MultipartFile.fromPath('image', _supplierImagePath!),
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

      if (mounted) {
        setState(() => isLoading = false);
        if (response.statusCode == 200 || response.statusCode == 201) {
           final data = jsonDecode(response.body);
           showSnackBar(data['message'] ?? loc.catalogSupplierAddedSuccess, context, type: "success");
           Navigator.pop(context);
        } else {
           try {
              final error = jsonDecode(response.body);
              String msg = error['message'] ?? loc.catalogFailedAddSupplier;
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
        showSnackBar(loc.hrmErrorGeneric('$e'), context, type: "error");
      }
    }
  }

  Future<void> _pickSupplierImage() async {
    try {
      final XFile? image = await _imagePicker.pickImage(source: ImageSource.gallery);
      if (image != null && mounted) {
        setState(() => _supplierImagePath = image.path);
      }
    } catch (e) {
      if (mounted) {
        final loc = AppLocalizations.of(context)!;
        showSnackBar(loc.hrmFailedToPickImage('$e'), context, type: "error");
      }
    }
  }

  Widget _buildSupplierImageSection() {
    final loc = AppLocalizations.of(context)!;
    final hasImage = _supplierImagePath != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          loc.catalogSupplierPhotoTitle,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: useThemeMode(context, light: AppColors.textPrimary, dark: Colors.white70),
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: hasImage ? null : _pickSupplierImage,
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
                        File(_supplierImagePath!),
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
                            onPressed: () => setState(() => _supplierImagePath = null),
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
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            loc.addSupplier,
            style: TextStyle(
              fontFamily: 'Geist',
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: useThemeMode(context, light: AppColors.textPrimary, dark: Colors.white),
            ),
          ).animate().fadeIn().slideY(begin: 0.2, end: 0),
          
          const SizedBox(height: 12),
          
          _buildSupplierImageSection(),
          const SizedBox(height: 16),
          
          SimpleAppInput(
            controller: nameController,
            hintText: loc.catalogNameRequired,
            prefixIcon: Icons.person,
            errors: formErrors['name'],
            compact: true,
          ),

          SimpleAppInput(
             controller: companyController,
             hintText: loc.catalogCompanyNameRequired,
             prefixIcon: Icons.business,
             errors: formErrors['company_name'],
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
          
          SimpleAppInput(
            controller: taxController,
            hintText: loc.catalogVatNumber,
            prefixIcon: Icons.receipt,
            compact: true,
          ),
          
          SimpleAppInput(
            controller: addressController,
            hintText: loc.catalogAddressRequired,
            prefixIcon: Icons.location_on,
            errors: formErrors['address'],
            compact: true,
          ),

          SimpleAppInput(
            controller: cityController,
            hintText: loc.catalogCityRequired,
            prefixIcon: Icons.location_city,
            errors: formErrors['city'],
            compact: true,
          ),

          SimpleAppInput(
            controller: stateController,
            hintText: loc.state,
            prefixIcon: Icons.map,
            compact: true,
          ),
          
          SimpleAppInput(
            controller: zipController,
            hintText: loc.postalCode,
            prefixIcon: Icons.markunread_mailbox,
            compact: true,
          ),

          SimpleAppInput(
            controller: countryController,
            hintText: loc.country,
            prefixIcon: Icons.flag,
            compact: true,
          ),

          const SizedBox(height: 20),

          AppButton(
            title: isLoading ? loc.hrmSubmitting : loc.addSupplier,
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
