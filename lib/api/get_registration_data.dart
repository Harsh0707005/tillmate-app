/*
  Author Name: Zarif Sadman
  Company: ZS Software Studio
  Website: https://zarifprogrammer.com/
  File Name: get_registration_data
*/

import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:tillmate/api/client.dart';
import 'package:tillmate/constants/keys.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<Map<String, dynamic>> getRegistrationFormData() async {
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  String apiUrl = prefs.getString(AppKeys.saleproInstallURL) ?? defaultApiURL;
  final dataKey = "salepro-pos-registration-data";
  String spToken = prefs.getString(AppKeys.saleproSetupToken) ?? "";

  try {
    final response = await http.get(
      Uri.parse("$apiUrl/get-registration-form-data?token=$spToken"),
      headers: {'Accept': 'application/json'},
    );
    if (response.statusCode == 200) {
      prefs.setString(dataKey, response.body);
      final Map<String, dynamic> body = jsonDecode(response.body);
      return body;
    } else if (prefs.getString(dataKey) != null) {
      final Map<String, dynamic> body = jsonDecode(prefs.getString(dataKey)!);
      return body;
    } else {
      return {
        'roles': [],
        'customer_groups': [],
        'billers': [],
        'warehouses': [],
      };
    }
  } on SocketException catch (_) {
    if (prefs.getString(dataKey) != null) {
      final Map<String, dynamic> body = jsonDecode(prefs.getString(dataKey)!);
      return body;
    } else {
      return {
        'roles': [],
        'customer_groups': [],
        'billers': [],
        'warehouses': [],
        'general_setting': {},
      };
    }
  }
}
