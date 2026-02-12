/*
  Author Name: Harsh Master
  File Name: currency_converter
  Description: Handles USD to JMD currency conversion using exchange rate API
*/

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

class CurrencyConverter {
  static const String _exchangeRateApiUrl = 'https://open.er-api.com/v6/latest/USD';
  static const double _fallbackRate = 157.49;
  static const int _timeoutSeconds = 10;

  /// Convert USD amount to JMD using live exchange rate API
  /// Returns a map with jmd_amount, usd_amount, jmd_rate, and fallback status
  static Future<CurrencyConversionResult> convertUsdToJmd(double usdAmount) async {
    try {
      debugPrint('[CurrencyConverter] Converting USD \$${usdAmount.toStringAsFixed(2)} to JMD');

      final uri = Uri.parse(_exchangeRateApiUrl);
      final response = await http.get(uri).timeout(
        const Duration(seconds: _timeoutSeconds),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['result'] == 'success' && data['rates'] != null && data['rates']['JMD'] != null) {
          final jmdRate = (data['rates']['JMD'] as num).toDouble();
          final jmdAmount = usdAmount * jmdRate;

          debugPrint('[CurrencyConverter] Live rate: 1 USD = $jmdRate JMD');
          debugPrint('[CurrencyConverter] Converted amount: \$${jmdAmount.toStringAsFixed(2)} JMD');

          return CurrencyConversionResult(
            usdAmount: usdAmount,
            jmdAmount: jmdAmount,
            jmdRate: jmdRate,
            isFallback: false,
          );
        }
      }

      // API returned unexpected format or error, use fallback
      debugPrint('[CurrencyConverter] API returned unexpected format, using fallback rate');
      return _useFallbackRate(usdAmount);

    } catch (e) {
      debugPrint('[CurrencyConverter] Error fetching exchange rate: $e');
      debugPrint('[CurrencyConverter] Using fallback rate: $_fallbackRate');
      return _useFallbackRate(usdAmount);
    }
  }

  static CurrencyConversionResult _useFallbackRate(double usdAmount) {
    final jmdAmount = usdAmount * _fallbackRate;

    debugPrint('[CurrencyConverter] Fallback conversion: \$${usdAmount.toStringAsFixed(2)} USD = \$${jmdAmount.toStringAsFixed(2)} JMD');

    return CurrencyConversionResult(
      usdAmount: usdAmount,
      jmdAmount: jmdAmount,
      jmdRate: _fallbackRate,
      isFallback: true,
    );
  }

  /// Get the current JMD exchange rate without conversion
  static Future<double> getJmdRate() async {
    try {
      final uri = Uri.parse(_exchangeRateApiUrl);
      final response = await http.get(uri).timeout(
        const Duration(seconds: _timeoutSeconds),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['result'] == 'success' && data['rates'] != null && data['rates']['JMD'] != null) {
          return (data['rates']['JMD'] as num).toDouble();
        }
      }
    } catch (e) {
      debugPrint('[CurrencyConverter] Error fetching JMD rate: $e');
    }

    return _fallbackRate;
  }
}

class CurrencyConversionResult {
  final double usdAmount;
  final double jmdAmount;
  final double jmdRate;
  final bool isFallback;

  CurrencyConversionResult({
    required this.usdAmount,
    required this.jmdAmount,
    required this.jmdRate,
    required this.isFallback,
  });

  Map<String, dynamic> toJson() => {
    'usd_amount': usdAmount,
    'jmd_amount': jmdAmount,
    'jmd_rate': jmdRate,
    'fallback': isFallback,
  };

  @override
  String toString() {
    return 'CurrencyConversionResult(USD: \$${usdAmount.toStringAsFixed(2)}, '
           'JMD: \$${jmdAmount.toStringAsFixed(2)}, '
           'Rate: $jmdRate, '
           'Fallback: $isFallback)';
  }
}
