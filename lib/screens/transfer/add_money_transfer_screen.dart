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
import 'package:tillmate/widgets/select.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AddMoneyTransferScreen extends StatefulWidget {
  const AddMoneyTransferScreen({super.key});

  @override
  State<AddMoneyTransferScreen> createState() => _AddMoneyTransferScreenState();
}

class _AddMoneyTransferScreenState extends State<AddMoneyTransferScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool isLoading = false;
  bool isInitializing = true;

  // Controllers
  final TextEditingController amountController = TextEditingController();

  // State
  String? fromAccountId;
  String? toAccountId;
  
  List<Map<String, dynamic>> accounts = [];
  Map<String, List<dynamic>> formErrors = {};

  @override
  void initState() {
    super.initState();
    _fetchDependencies();
  }

  Future<void> _fetchDependencies() async {
    final loc = AppLocalizations.of(context)!;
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
      String accountUrl = cleanServerUrl.endsWith('/api') ? "$cleanServerUrl/accounts-list" : "$cleanServerUrl/api/accounts-list";
      
      final response = await http.get(
        Uri.parse("$accountUrl?token=$spToken"),
        headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'}
      );

      if (mounted) {
        setState(() {
          if (response.statusCode == 200) {
             final data = jsonDecode(response.body);
             if (data is Map && data.containsKey('data')) {
                accounts = List<Map<String, dynamic>>.from(data['data']);
             } else if (data is List) {
                accounts = List<Map<String, dynamic>>.from(data);
             }
          }
          isInitializing = false;
        });
      }
    } catch (e) {
      debugPrint("Error loading dependencies: $e");
      if (mounted) {
        setState(() => isInitializing = false);
        showSnackBar(loc.transferFailedToLoadDetails, context, type: "error");
      }
    }
  }

  Future<void> _submit() async {
    final loc = AppLocalizations.of(context)!;
    if (!_formKey.currentState!.validate()) return;
    if (fromAccountId == null) {
      showSnackBar(loc.transferPleaseSelectFromAccount, context, type: "error");
      return;
    }
    if (toAccountId == null) {
      showSnackBar(loc.transferPleaseSelectToAccount, context, type: "error");
      return;
    }
    if (fromAccountId == toAccountId) {
      showSnackBar(loc.transferFromToAccountsCannotBeSame, context, type: "error");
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
        'from_account_id': fromAccountId!,
        'to_account_id': toAccountId!,
        'amount': amountController.text,
      };

      String cleanServerUrl = serverUrl;
      if (cleanServerUrl.endsWith('/')) {
         cleanServerUrl = cleanServerUrl.substring(0, cleanServerUrl.length - 1);
      }
      
      String fullUrl = cleanServerUrl.endsWith('/api') ? "$cleanServerUrl/money-transfers" : "$cleanServerUrl/api/money-transfers";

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
           showSnackBar(data['message'] ?? loc.transferMoneyTransferredSuccessfully, context, type: "success");
           Navigator.pop(context);
        } else {
           try {
              final error = jsonDecode(response.body);
              if (error['errors'] != null) {
                setState(() {
                   formErrors = Map<String, List<dynamic>>.from(error['errors']);
                });
              }
              String msg = error['message'] ?? loc.transferFailedToTransferMoney;
              showSnackBar(msg, context, type: "error");
           } catch (_) {
              showSnackBar(
                loc.transferFailedWithStatus(response.statusCode.toString()),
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
                loc.addMoneyTransfer,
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
          
          // From Account - Full Width
          AppSelect(
            hintText: '${loc.fromAccount} *',
            value: fromAccountId,
            items: accounts.map((a) => <String, dynamic>{
              'label': "${a['name']} (${a['account_no']})",
              'value': a['id']?.toString() ?? '',
            }).toList(),
            onChange: (val) => setState(() => fromAccountId = val),
            fancy: true,
          ),
          
          const SizedBox(height: 10),

          // To Account - Full Width
          AppSelect(
            hintText: '${loc.toAccount} *',
            value: toAccountId,
            items: accounts.map((a) => <String, dynamic>{
              'label': "${a['name']} (${a['account_no']})",
              'value': a['id']?.toString() ?? '',
            }).toList(),
            onChange: (val) => setState(() => toAccountId = val),
            fancy: true,
          ),
          
          const SizedBox(height: 10),

          AppInput(
            controller: amountController,
            hintText: loc.hrmAmountRequired,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            errorLine: formErrors['amount'],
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
