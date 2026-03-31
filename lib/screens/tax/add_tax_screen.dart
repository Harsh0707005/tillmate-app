import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:tillmate/constants/colors.dart';
import 'package:tillmate/constants/keys.dart';
import 'package:tillmate/constants/spacing.dart';
import 'package:tillmate/utils/get_theme_color.dart';
import 'package:tillmate/utils/is_dark.dart';
import 'package:tillmate/l10n/app_localizations.dart';
import 'package:tillmate/utils/show_success_snack_bar.dart';
import 'package:tillmate/widgets/button.dart';
import 'package:tillmate/widgets/input.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AddTaxScreen extends StatefulWidget {
  const AddTaxScreen({super.key});

  @override
  State<AddTaxScreen> createState() => _AddTaxScreenState();
}

class _AddTaxScreenState extends State<AddTaxScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool isLoading = false;

  // Controllers
  final TextEditingController nameController = TextEditingController();
  final TextEditingController rateController = TextEditingController();

  // State
  Map<String, List<dynamic>> formErrors = {};

  @override
  void dispose() {
    nameController.dispose();
    rateController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final loc = AppLocalizations.of(context)!;
    // Manual validation since AppInput doesn't support validator parameter
    setState(() {
      formErrors = {};
    });

    bool hasError = false;

    if (nameController.text.trim().isEmpty) {
      setState(() {
        formErrors['name'] = [loc.taxPleaseEnterTaxName];
      });
      hasError = true;
    }

    if (rateController.text.trim().isEmpty) {
      setState(() {
        formErrors['rate'] = [loc.taxPleaseEnterTaxRate];
      });
      hasError = true;
    } else {
      final rate = double.tryParse(rateController.text);
      if (rate == null) {
        setState(() {
          formErrors['rate'] = [loc.taxPleaseEnterValidNumber];
        });
        hasError = true;
      } else if (rate < 0 || rate > 100) {
        setState(() {
          formErrors['rate'] = [loc.taxRateBetween0And100];
        });
        hasError = true;
      }
    }

    if (hasError) return;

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
      Map<String, dynamic> body = {
        'name': nameController.text,
        'rate': rateController.text,
      };

      String cleanServerUrl = serverUrl;
      if (cleanServerUrl.endsWith('/')) {
         cleanServerUrl = cleanServerUrl.substring(0, cleanServerUrl.length - 1);
      }
      
      String fullUrl = cleanServerUrl.endsWith('/api') ? "$cleanServerUrl/taxes" : "$cleanServerUrl/api/taxes";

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
           showSnackBar(data['message'] ?? loc.taxCreatedSuccessfullyFallback, context, type: "success");
           Navigator.pop(context);
        } else {
           try {
              final error = jsonDecode(response.body);
              if (error['errors'] != null) {
                setState(() {
                   formErrors = Map<String, List<dynamic>>.from(error['errors']);
                });
              }
              String msg = error['message'] ?? loc.taxFailedToCreateTaxFallback;
              showSnackBar(msg, context, type: "error");
           } catch (_) {
              showSnackBar(
                loc.taxFailedWithStatus(response.statusCode.toString()),
                context,
                type: "error",
              );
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
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                loc.addTax,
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
          
          AppInput(
            controller: nameController,
            hintText: '${loc.taxName} *',
            errorLine: formErrors['name'],
          ),
          
          const SizedBox(height: 10),

          AppInput(
            controller: rateController,
            hintText: '${loc.taxRate} (%) *',
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            errorLine: formErrors['rate'],
          ),
          
          const SizedBox(height: AppSpacing.kDefaultPadding),

          AppButton(
            title: isLoading ? loc.hrmSubmitting : loc.submit2,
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
