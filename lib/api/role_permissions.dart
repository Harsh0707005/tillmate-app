/*
  Role Permissions API
  Fetches roles with their permission names for Role Permissions screen.
*/

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:tillmate/constants/keys.dart';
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

/// Permission item in a group (for edit form).
class PermissionItem {
  final String key;
  final String label;
  final bool checked;

  PermissionItem({required this.key, required this.label, required this.checked});
}

/// Group of permissions (e.g. Settings, Product).
class PermissionGroup {
  final String name;
  final List<PermissionItem> permissions;

  PermissionGroup({required this.name, required this.permissions});
}

/// Role permission form response (for editing a role's permissions).
class RolePermissionFormResponse {
  final int roleId;
  final String roleName;
  final String roleDescription;
  final List<PermissionGroup> groups;

  RolePermissionFormResponse({
    required this.roleId,
    required this.roleName,
    required this.roleDescription,
    required this.groups,
  });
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

  /// Create a new role. Returns the created role on success.
  static Future<RoleCreateResult> createRole({required String name, String description = ''}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(AppKeys.loginKey);
      if (token == null) {
        return RoleCreateResult(success: false, errorMessage: 'Not authenticated');
      }

      String apiUrl = prefs.getString(AppKeys.saleproInstallURL) ?? defaultApiURL;
      String spToken = prefs.getString(AppKeys.saleproSetupToken) ?? '';

      final response = await http.post(
        Uri.parse('$apiUrl/role-permissions?token=$spToken'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'name': name.trim(),
          'description': description.trim(),
        }),
      );

      if (response.statusCode == 403) {
        return RoleCreateResult(success: false, accessDenied: true);
      }
      if (response.statusCode == 422) {
        final data = jsonDecode(response.body);
        final msg = data['message']?.toString() ?? 'Validation failed';
        return RoleCreateResult(success: false, errorMessage: msg);
      }
      if (response.statusCode != 200) {
        final data = jsonDecode(response.body);
        final msg = data['message']?.toString() ?? 'Server error ${response.statusCode}';
        return RoleCreateResult(success: false, errorMessage: msg);
      }

      final data = jsonDecode(response.body);
      if (data['success'] != true) {
        return RoleCreateResult(success: false, errorMessage: data['message']?.toString());
      }

      final roleJson = data['role'] as Map<String, dynamic>?;
      if (roleJson != null) {
        final role = RoleWithPermissions.fromJson(roleJson);
        return RoleCreateResult(success: true, role: role);
      }
      return RoleCreateResult(success: true);
    } catch (e) {
      print('[RolePermissionsAPI] createRole Error: $e');
      return RoleCreateResult(success: false, errorMessage: e.toString());
    }
  }

  /// GET permission form for a role (groups with keys, labels, checked).
  static Future<RolePermissionFormResponse?> getRolePermissionForm(int roleId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(AppKeys.loginKey);
      if (token == null) return null;
      String apiUrl = prefs.getString(AppKeys.saleproInstallURL) ?? defaultApiURL;
      String spToken = prefs.getString(AppKeys.saleproSetupToken) ?? '';
      final response = await http.get(
        Uri.parse('$apiUrl/role-permissions/$roleId/form?token=$spToken'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      );
      if (response.statusCode != 200) return null;
      final data = jsonDecode(response.body);
      if (data['success'] != true) return null;
      final role = data['role'] as Map<String, dynamic>? ?? {};
      final groupsList = data['groups'] as List<dynamic>? ?? [];
      final groups = groupsList.map((g) {
        final name = g['name']?.toString() ?? '';
        final perms = g['permissions'] as List<dynamic>? ?? [];
        return PermissionGroup(
          name: name,
          permissions: perms.map((p) {
            final m = Map<String, dynamic>.from(p as Map);
            return PermissionItem(
              key: m['key']?.toString() ?? '',
              label: m['label']?.toString() ?? '',
              checked: m['checked'] == true,
            );
          }).toList(),
        );
      }).toList();
      return RolePermissionFormResponse(
        roleId: int.tryParse(role['id'].toString()) ?? 0,
        roleName: role['name']?.toString() ?? '',
        roleDescription: role['description']?.toString() ?? '',
        groups: groups,
      );
    } catch (e) {
      print('[RolePermissionsAPI] getRolePermissionForm Error: $e');
      return null;
    }
  }

  /// POST set permissions for a role. Returns null on success, error message on failure.
  static Future<String?> setRolePermissions(int roleId, List<String> permissions) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(AppKeys.loginKey);
      if (token == null) return 'Not authenticated';
      String apiUrl = prefs.getString(AppKeys.saleproInstallURL) ?? defaultApiURL;
      String spToken = prefs.getString(AppKeys.saleproSetupToken) ?? '';
      final response = await http.post(
        Uri.parse('$apiUrl/role-permissions/set?token=$spToken'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'role_id': roleId, 'permissions': permissions}),
      );
      if (response.statusCode == 403) return 'Access denied';
      if (response.statusCode != 200) return 'Server error ${response.statusCode}';
      final data = jsonDecode(response.body);
      if (data['success'] != true) return data['message']?.toString() ?? 'Failed';
      return null;
    } catch (e) {
      print('[RolePermissionsAPI] setRolePermissions Error: $e');
      return e.toString();
    }
  }

  /// Update role name and description.
  static Future<RoleCreateResult> updateRole({required int id, required String name, String description = ''}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(AppKeys.loginKey);
      if (token == null) return RoleCreateResult(success: false, errorMessage: 'Not authenticated');
      final apiUrl = prefs.getString(AppKeys.saleproInstallURL) ?? defaultApiURL;
      final spToken = prefs.getString(AppKeys.saleproSetupToken) ?? '';
      final response = await http.put(
        Uri.parse('$apiUrl/role-permissions/$id?token=$spToken'),
        headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json', 'Content-Type': 'application/json'},
        body: jsonEncode({'name': name.trim(), 'description': description.trim()}),
      );
      if (response.statusCode == 403) return RoleCreateResult(success: false, accessDenied: true);
      if (response.statusCode == 422) {
        final data = jsonDecode(response.body);
        return RoleCreateResult(success: false, errorMessage: data['message']?.toString() ?? 'Validation failed');
      }
      if (response.statusCode != 200) {
        final data = jsonDecode(response.body);
        return RoleCreateResult(success: false, errorMessage: data['message']?.toString() ?? 'Server error');
      }
      final data = jsonDecode(response.body);
      if (data['success'] != true) return RoleCreateResult(success: false, errorMessage: data['message']?.toString());
      final roleJson = data['role'] as Map<String, dynamic>?;
      if (roleJson != null) return RoleCreateResult(success: true, role: RoleWithPermissions.fromJson(roleJson));
      return RoleCreateResult(success: true);
    } catch (e) {
      return RoleCreateResult(success: false, errorMessage: e.toString());
    }
  }

  /// Soft-delete a role. Returns null on success, error message on failure.
  static Future<String?> deleteRole(int id) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(AppKeys.loginKey);
      if (token == null) return 'Not authenticated';
      final apiUrl = prefs.getString(AppKeys.saleproInstallURL) ?? defaultApiURL;
      final spToken = prefs.getString(AppKeys.saleproSetupToken) ?? '';
      final response = await http.delete(
        Uri.parse('$apiUrl/role-permissions/$id?token=$spToken'),
        headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json', 'Content-Type': 'application/json'},
      );
      if (response.statusCode == 403) return 'Access denied';
      if (response.statusCode != 200) return 'Server error ${response.statusCode}';
      final data = jsonDecode(response.body);
      if (data['success'] != true) return data['message']?.toString() ?? 'Failed';
      return null;
    } catch (e) {
      return e.toString();
    }
  }
}

class RoleCreateResult {
  final bool success;
  final bool accessDenied;
  final String? errorMessage;
  final RoleWithPermissions? role;

  RoleCreateResult({
    required this.success,
    this.accessDenied = false,
    this.errorMessage,
    this.role,
  });
}
