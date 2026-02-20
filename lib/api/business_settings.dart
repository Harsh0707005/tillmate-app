/*
  Business Settings API
  Fetches warehouses (store locations), currencies, and taxes for Business Settings screen.
*/

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:tillmate/constants/keys.dart';
import 'package:tillmate/models/warehouse.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'client.dart';

class BusinessSettingsResponse {
  final List<Warehouse> warehouses;
  final List<BusinessCurrency> currencies;
  final List<BusinessTax> taxes;
  final int? defaultCurrencyId;

  BusinessSettingsResponse({
    required this.warehouses,
    required this.currencies,
    required this.taxes,
    this.defaultCurrencyId,
  });
}

class BusinessCurrency {
  final int id;
  final String name;
  final String code;
  final double exchangeRate;

  BusinessCurrency({
    required this.id,
    required this.name,
    required this.code,
    required this.exchangeRate,
  });

  factory BusinessCurrency.fromJson(Map<String, dynamic> json) {
    return BusinessCurrency(
      id: int.tryParse(json['id'].toString()) ?? 0,
      name: json['name']?.toString() ?? '',
      code: json['code']?.toString() ?? '',
      exchangeRate: (json['exchange_rate'] is num) ? (json['exchange_rate'] as num).toDouble() : 0,
    );
  }
}

class BusinessTax {
  final int id;
  final String name;
  final double rate;

  BusinessTax({
    required this.id,
    required this.name,
    required this.rate,
  });

  factory BusinessTax.fromJson(Map<String, dynamic> json) {
    return BusinessTax(
      id: int.tryParse(json['id'].toString()) ?? 0,
      name: json['name']?.toString() ?? '',
      rate: (json['rate'] is num) ? (json['rate'] as num).toDouble() : 0,
    );
  }
}

class BusinessSettingsAPI {
  /// Fetch business settings (warehouses, currencies, taxes) from API
  static Future<BusinessSettingsResponse?> getBusinessSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(AppKeys.loginKey);
      if (token == null) return null;

      String apiUrl = prefs.getString(AppKeys.saleproInstallURL) ?? defaultApiURL;
      String spToken = prefs.getString(AppKeys.saleproSetupToken) ?? '';

      final response = await http.get(
        Uri.parse('$apiUrl/business-settings?token=$spToken'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] != true) return null;

        final warehousesList = data['warehouses'] as List<dynamic>? ?? [];
        final warehouses = warehousesList
            .map((e) => Warehouse.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();

        final currenciesList = data['currencies'] as List<dynamic>? ?? [];
        final currencies = currenciesList
            .map((e) => BusinessCurrency.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();

        final taxesList = data['taxes'] as List<dynamic>? ?? [];
        final taxes = taxesList
            .map((e) => BusinessTax.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();

        final defaultCurrencyId = data['default_currency_id'] != null
            ? int.tryParse(data['default_currency_id'].toString())
            : null;

        return BusinessSettingsResponse(
          warehouses: warehouses,
          currencies: currencies,
          taxes: taxes,
          defaultCurrencyId: defaultCurrencyId,
        );
      }
      return null;
    } catch (e) {
      print('[BusinessSettingsAPI] Error: $e');
      return null;
    }
  }
}
