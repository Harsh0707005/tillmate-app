/*
  Departments API - list, create, update, delete
*/

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:tillmate/constants/keys.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'client.dart';

class DepartmentsAPI {
  static Future<Map<String, String>> _headers() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(AppKeys.loginKey);
    return {
      'Authorization': 'Bearer $token',
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };
  }

  static Future<String> _apiBase() async {
    final prefs = await SharedPreferences.getInstance();
    String base = prefs.getString(AppKeys.saleproInstallURL) ?? defaultApiURL;
    base = base.replaceFirst(RegExp(r'/$'), '');
    return base;
  }

  static Future<String> _url(String path) async {
    final base = await _apiBase();
    final prefs = await SharedPreferences.getInstance();
    final spToken = prefs.getString(AppKeys.saleproSetupToken) ?? '';
    return '$base/departments$path?token=$spToken';
  }

  /// GET list of departments
  static Future<List<Map<String, dynamic>>> getList() async {
    try {
      final url = await _url('');
      final response = await http.get(Uri.parse(url), headers: await _headers());
      if (response.statusCode != 200) return [];
      final data = jsonDecode(response.body) as Map<String, dynamic>?;
      if (data == null || data['success'] != true) return [];
      final list = data['data'] as List<dynamic>? ?? [];
      return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    } catch (e) {
      print('[DepartmentsAPI] getList: $e');
      return [];
    }
  }

  /// POST create department
  static Future<Map<String, dynamic>> create(String name) async {
    try {
      final url = await _url('');
      final response = await http.post(
        Uri.parse(url),
        headers: await _headers(),
        body: jsonEncode({'name': name}),
      );
      final data = jsonDecode(response.body) as Map<String, dynamic>? ?? {};
      if (response.statusCode == 201 && data['success'] == true) {
        return {'success': true, 'message': data['message'], 'data': data['data']};
      }
      return {'success': false, 'message': data['message'] ?? 'Failed to create department'};
    } catch (e) {
      print('[DepartmentsAPI] create: $e');
      return {'success': false, 'message': e.toString()};
    }
  }

  /// PUT update department
  static Future<Map<String, dynamic>> update(int id, String name) async {
    try {
      final url = await _url('/$id');
      final response = await http.put(
        Uri.parse(url),
        headers: await _headers(),
        body: jsonEncode({'name': name}),
      );
      final data = jsonDecode(response.body) as Map<String, dynamic>? ?? {};
      if (response.statusCode == 200 && data['success'] == true) {
        return {'success': true, 'message': data['message'], 'data': data['data']};
      }
      return {'success': false, 'message': data['message'] ?? 'Failed to update department'};
    } catch (e) {
      print('[DepartmentsAPI] update: $e');
      return {'success': false, 'message': e.toString()};
    }
  }

  /// DELETE department (soft delete)
  static Future<Map<String, dynamic>> delete(int id) async {
    try {
      final url = await _url('/$id');
      final response = await http.delete(Uri.parse(url), headers: await _headers());
      final data = jsonDecode(response.body) as Map<String, dynamic>? ?? {};
      if (response.statusCode == 200 && data['success'] == true) {
        return {'success': true, 'message': data['message']};
      }
      return {'success': false, 'message': data['message'] ?? 'Failed to delete department'};
    } catch (e) {
      print('[DepartmentsAPI] delete: $e');
      return {'success': false, 'message': e.toString()};
    }
  }
}
