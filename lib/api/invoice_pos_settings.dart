/*
  Invoice & POS Settings API
  Fetches invoice templates and POS defaults for Invoice & POS Settings screen.
*/

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:tillmate/constants/keys.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'client.dart';

class InvoiceTemplateSummary {
  final int id;
  final String templateName;
  final String invoiceName;
  final String size;
  final int status;
  final int isDefault;
  final String prefix;
  final String numberingType;

  InvoiceTemplateSummary({
    required this.id,
    required this.templateName,
    required this.invoiceName,
    required this.size,
    required this.status,
    required this.isDefault,
    required this.prefix,
    required this.numberingType,
  });

  factory InvoiceTemplateSummary.fromJson(Map<String, dynamic> json) {
    return InvoiceTemplateSummary(
      id: int.tryParse(json['id'].toString()) ?? 0,
      templateName: json['template_name']?.toString() ?? '',
      invoiceName: json['invoice_name']?.toString() ?? '',
      size: json['size']?.toString() ?? 'a4',
      status: int.tryParse(json['status'].toString()) ?? 0,
      isDefault: int.tryParse(json['is_default'].toString()) ?? 0,
      prefix: json['prefix']?.toString() ?? '',
      numberingType: json['numbering_type']?.toString() ?? 'sequential',
    );
  }
}

class PosSettingSummary {
  final int? customerId;
  final int? warehouseId;
  final int? billerId;
  final String? defaultCustomerName;
  final String? defaultWarehouseName;
  final String? defaultBillerName;
  final int productNumber;
  final List<String> paymentOptions;
  final String invoiceOption;
  final String? thermalInvoiceSize;
  final bool keybordActive;
  final bool isTable;

  PosSettingSummary({
    this.customerId,
    this.warehouseId,
    this.billerId,
    this.defaultCustomerName,
    this.defaultWarehouseName,
    this.defaultBillerName,
    required this.productNumber,
    required this.paymentOptions,
    required this.invoiceOption,
    this.thermalInvoiceSize,
    required this.keybordActive,
    required this.isTable,
  });

  factory PosSettingSummary.fromJson(Map<String, dynamic> json) {
    final opts = json['payment_options'] as List<dynamic>? ?? [];
    return PosSettingSummary(
      customerId: json['customer_id'] != null ? int.tryParse(json['customer_id'].toString()) : null,
      warehouseId: json['warehouse_id'] != null ? int.tryParse(json['warehouse_id'].toString()) : null,
      billerId: json['biller_id'] != null ? int.tryParse(json['biller_id'].toString()) : null,
      defaultCustomerName: json['default_customer_name']?.toString(),
      defaultWarehouseName: json['default_warehouse_name']?.toString(),
      defaultBillerName: json['default_biller_name']?.toString(),
      productNumber: int.tryParse(json['product_number'].toString()) ?? 0,
      paymentOptions: opts.map((e) => e.toString()).toList(),
      invoiceOption: json['invoice_option']?.toString() ?? 'A4',
      thermalInvoiceSize: json['thermal_invoice_size']?.toString(),
      keybordActive: json['keybord_active'] == true,
      isTable: json['is_table'] == true,
    );
  }
}

class InvoicePosSettingsResponse {
  final List<InvoiceTemplateSummary> invoiceSettings;
  final PosSettingSummary posSetting;

  InvoicePosSettingsResponse({
    required this.invoiceSettings,
    required this.posSetting,
  });
}

class InvoicePosSettingsAPI {
  static Future<InvoicePosSettingsResponse?> getInvoicePosSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(AppKeys.loginKey);
      if (token == null) return null;

      String apiUrl = prefs.getString(AppKeys.saleproInstallURL) ?? defaultApiURL;
      String spToken = prefs.getString(AppKeys.saleproSetupToken) ?? '';

      final response = await http.get(
        Uri.parse('$apiUrl/invoice-pos-settings?token=$spToken'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] != true) return null;

        final invList = data['invoice_settings'] as List<dynamic>? ?? [];
        final invoiceSettings = invList
            .map((e) => InvoiceTemplateSummary.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();

        final posMap = data['pos_setting'] as Map<String, dynamic>?;
        final posSetting = posMap != null
            ? PosSettingSummary.fromJson(posMap)
            : PosSettingSummary(
                productNumber: 0,
                paymentOptions: [],
                invoiceOption: 'A4',
                keybordActive: false,
                isTable: false,
              );

        return InvoicePosSettingsResponse(
          invoiceSettings: invoiceSettings,
          posSetting: posSetting,
        );
      }
      return null;
    } catch (e) {
      print('[InvoicePosSettingsAPI] Error: $e');
      return null;
    }
  }
}
