/*
  Tenant signup API - create new store (mirrors web onboarding flow).
  Calls landlord/central domain, not tenant subdomain.
*/

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:tillmate/api/client.dart';

/// Check if username is available (Step 1)
Future<Map<String, dynamic>> checkUsernameAvailability(
  String landlordBaseUrl,
  String username,
) async {
  final base = landlordBaseUrl.endsWith('/') ? landlordBaseUrl : '$landlordBaseUrl/';
  final url = Uri.parse('${base}api/tenant-signup/check-username');

  final response = await http.post(
    url,
    headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
    body: jsonEncode({'username': username}),
  );

  final data = jsonDecode(response.body) as Map<String, dynamic>;
  return data;
}

/// Create tenant / register new store (Steps 2+3)
Future<Map<String, dynamic>> createTenant(
  String landlordBaseUrl, {
  required String tenant,
  required String name,
  required String email,
  required String password,
  String? companyName,
  int packageId = 1,
}) async {
  final base = landlordBaseUrl.endsWith('/') ? landlordBaseUrl : '$landlordBaseUrl/';
  final url = Uri.parse('${base}api/tenant-signup/register');

  final response = await http.post(
    url,
    headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
    body: jsonEncode({
      'tenant': tenant,
      'name': name,
      'email': email,
      'password': password,
      'password_confirmation': password,
      'company_name': companyName ?? tenant,
      'package_id': packageId,
    }),
  );

  final data = jsonDecode(response.body) as Map<String, dynamic>;
  if (response.statusCode >= 400) {
    data['_statusCode'] = response.statusCode;
  }
  return data;
}
