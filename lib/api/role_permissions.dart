/*
  Role Permissions API
  Fetches roles with their permission names for Role Permissions screen.
*/

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:salepro/constants/keys.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'client.dart';

class RoleWithPermissions {
  final int id;
  final String name;
  final String description;
  final List<String> permissions;

  RoleWithPermissions({
    required this.id,
    required this.name,
    required this.description,
    required this.permissions,
  });

  factory RoleWithPermissions.fromJson(Map<String, dynamic> json) {
    final perms = json['permissions'] as List<dynamic>? ?? [];
    return RoleWithPermissions(
      id: int.tryParse(json['id'].toString()) ?? 0,
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      permissions: perms.map((e) => e.toString()).toList(),
    );
  }
}

class RolePermissionsResponse {
  final List<RoleWithPermissions> roles;

  RolePermissionsResponse({required this.roles});
}

/// Result of getRolePermissions: data, or accessDenied (403), or failure.
class RolePermissionsResult {
  final RolePermissionsResponse? data;
  final bool accessDenied;
  final String? errorMessage;

  RolePermissionsResult({this.data, this.accessDenied = false, this.errorMessage});
}

class RolePermissionsAPI {
  /// GET roles with their permissions.
  static Future<RolePermissionsResult> getRolePermissions() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(AppKeys.loginKey);
      if (token == null) {
        return RolePermissionsResult(errorMessage: 'Not authenticated');
      }

      String apiUrl = prefs.getString(AppKeys.saleproInstallURL) ?? defaultApiURL;
      String spToken = prefs.getString(AppKeys.saleproSetupToken) ?? '';

      final response = await http.get(
        Uri.parse('$apiUrl/role-permissions?token=$spToken'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 403) {
        return RolePermissionsResult(accessDenied: true);
      }
      if (response.statusCode != 200) {
        return RolePermissionsResult(errorMessage: 'Server error ${response.statusCode}');
      }

      final data = jsonDecode(response.body);
      if (data['success'] != true) {
        return RolePermissionsResult(errorMessage: data['message']?.toString());
      }

      final rolesList = data['roles'] as List<dynamic>? ?? [];
      final roles = rolesList
          .map((e) => RoleWithPermissions.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();

      return RolePermissionsResult(data: RolePermissionsResponse(roles: roles));
    } catch (e) {
      print('[RolePermissionsAPI] Error: $e');
      return RolePermissionsResult(errorMessage: e.toString());
    }
  }
}
