/*
  Help Center API - articles, search, support tickets
*/

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:tillmate/constants/keys.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'client.dart';

class HelpCenterAPI {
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

  static Future<String> _baseUrl() async {
    final base = await _apiBase();
    final prefs = await SharedPreferences.getInstance();
    final spToken = prefs.getString(AppKeys.saleproSetupToken) ?? '';
    return '$base/help-center?token=$spToken';
  }

  /// GET index - sections by category with articles
  static Future<HelpCenterIndexResponse?> getIndex() async {
    try {
      final url = await _baseUrl();
      final response = await http.get(Uri.parse(url), headers: await _headers());
      if (response.statusCode != 200) return null;
      final data = jsonDecode(response.body) as Map<String, dynamic>?;
      if (data == null) return null;
      if (data['success'] != true) return null;
      return HelpCenterIndexResponse.fromJson(data);
    } catch (e) {
      print('[HelpCenterAPI] getIndex: $e');
      return null;
    }
  }

  /// GET search?q=
  static Future<HelpCenterSearchResponse?> searchQuery(String query) async {
    try {
      final base = await _apiBase();
      final prefs = await SharedPreferences.getInstance();
      final spToken = prefs.getString(AppKeys.saleproSetupToken) ?? '';
      final path = '$base/help-center/search?q=${Uri.encodeComponent(query)}&token=$spToken';
      final response = await http.get(Uri.parse(path), headers: await _headers());
      if (response.statusCode != 200) return null;
      final data = jsonDecode(response.body);
      if (data['success'] != true) return null;
      return HelpCenterSearchResponse.fromJson(data);
    } catch (e) {
      print('[HelpCenterAPI] searchQuery: $e');
      return null;
    }
  }

  /// GET article/{id}
  static Future<Map<String, dynamic>?> getArticle(int articleId) async {
    try {
      final base = await _apiBase();
      final prefs = await SharedPreferences.getInstance();
      final spToken = prefs.getString(AppKeys.saleproSetupToken) ?? '';
      final path = '$base/help-center/article/$articleId?token=$spToken';
      final response = await http.get(Uri.parse(path), headers: await _headers());
      if (response.statusCode != 200) return null;
      final data = jsonDecode(response.body);
      if (data['success'] != true) return null;
      return data['article'] as Map<String, dynamic>?;
    } catch (e) {
      print('[HelpCenterAPI] getArticle: $e');
      return null;
    }
  }

  /// GET tickets
  static Future<List<Map<String, dynamic>>> getTickets() async {
    try {
      final base = await _apiBase();
      final prefs = await SharedPreferences.getInstance();
      final spToken = prefs.getString(AppKeys.saleproSetupToken) ?? '';
      final path = '$base/help-center/tickets?token=$spToken';
      final response = await http.get(Uri.parse(path), headers: await _headers());
      if (response.statusCode != 200) return [];
      final data = jsonDecode(response.body);
      if (data['success'] != true) return [];
      final list = data['tickets'] as List<dynamic>? ?? [];
      return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    } catch (e) {
      print('[HelpCenterAPI] getTickets: $e');
      return [];
    }
  }

  /// GET ticket/{id} with comments
  static Future<Map<String, dynamic>?> getTicketWithComments(int ticketId) async {
    try {
      final base = await _apiBase();
      final prefs = await SharedPreferences.getInstance();
      final spToken = prefs.getString(AppKeys.saleproSetupToken) ?? '';
      final path = '$base/help-center/ticket/$ticketId?token=$spToken';
      final response = await http.get(Uri.parse(path), headers: await _headers());
      if (response.statusCode != 200) return null;
      final data = jsonDecode(response.body);
      if (data['success'] != true) return null;
      return data;
    } catch (e) {
      print('[HelpCenterAPI] getTicketWithComments: $e');
      return null;
    }
  }

  /// POST create ticket
  static Future<Map<String, dynamic>> createTicket({
    required String subject,
    required String description,
    required String email,
    required String name,
    String type = 'question',
    String priority = 'normal',
  }) async {
    try {
      final base = await _apiBase();
      final prefs = await SharedPreferences.getInstance();
      final spToken = prefs.getString(AppKeys.saleproSetupToken) ?? '';
      final path = '$base/help-center/ticket?token=$spToken';
      final response = await http.post(
        Uri.parse(path),
        headers: await _headers(),
        body: jsonEncode({
          'subject': subject,
          'description': description,
          'email': email,
          'name': name,
          'type': type,
          'priority': priority,
        }),
      );
      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return {'success': true, 'message': data['message'], 'ticket_id': data['ticket_id']};
      }
      return {'success': false, 'message': data['message'] ?? 'Failed to create ticket'};
    } catch (e) {
      print('[HelpCenterAPI] createTicket: $e');
      return {'success': false, 'message': e.toString()};
    }
  }

  /// POST ticket/{id}/reply
  static Future<Map<String, dynamic>> replyToTicket(int ticketId, String comment) async {
    try {
      final base = await _apiBase();
      final prefs = await SharedPreferences.getInstance();
      final spToken = prefs.getString(AppKeys.saleproSetupToken) ?? '';
      final path = '$base/help-center/ticket/$ticketId/reply?token=$spToken';
      final response = await http.post(
        Uri.parse(path),
        headers: await _headers(),
        body: jsonEncode({'comment': comment}),
      );
      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return {'success': true, 'message': data['message']};
      }
      return {'success': false, 'message': data['message'] ?? 'Failed to add reply'};
    } catch (e) {
      print('[HelpCenterAPI] replyToTicket: $e');
      return {'success': false, 'message': e.toString()};
    }
  }
}

class HelpCenterIndexResponse {
  final List<CategorySection> sectionsByCategory;

  HelpCenterIndexResponse({required this.sectionsByCategory});

  factory HelpCenterIndexResponse.fromJson(Map<String, dynamic> json) {
    final list = json['sections_by_category'] as List<dynamic>? ?? [];
    return HelpCenterIndexResponse(
      sectionsByCategory: list.map((e) => CategorySection.fromJson(Map<String, dynamic>.from(e as Map))).toList(),
    );
  }
}

class CategorySection {
  final Map<String, dynamic> category;
  final List<Map<String, dynamic>> sections;

  CategorySection({required this.category, required this.sections});

  factory CategorySection.fromJson(Map<String, dynamic> json) {
    final secs = json['sections'] as List<dynamic>? ?? [];
    return CategorySection(
      category: Map<String, dynamic>.from(json['category'] as Map),
      sections: secs.map((e) => Map<String, dynamic>.from(e as Map)).toList(),
    );
  }
}

class HelpCenterSearchResponse {
  final String query;
  final List<Map<String, dynamic>> searchResults;

  HelpCenterSearchResponse({required this.query, required this.searchResults});

  factory HelpCenterSearchResponse.fromJson(Map<String, dynamic> json) {
    final list = json['search_results'] as List<dynamic>? ?? [];
    return HelpCenterSearchResponse(
      query: json['query']?.toString() ?? '',
      searchResults: list.map((e) => Map<String, dynamic>.from(e as Map)).toList(),
    );
  }
}
