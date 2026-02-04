/*
  Mail Settings API
  Fetches SMTP/mail configuration for Mail Settings screen.
  Password is never returned by the API.
*/

import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:salepro/constants/keys.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'client.dart';

class MailSettingSummary {
  final String driver;
  final String host;
  final String port;
  final String fromAddress;
  final String fromName;
  final String username;
  final String encryption;
  final bool passwordSet;

  MailSettingSummary({
    required this.driver,
    required this.host,
    required this.port,
    required this.fromAddress,
    required this.fromName,
    required this.username,
    required this.encryption,
    required this.passwordSet,
  });

  factory MailSettingSummary.fromJson(Map<String, dynamic> json) {
    return MailSettingSummary(
      driver: json['driver']?.toString() ?? '',
      host: json['host']?.toString() ?? '',
      port: json['port']?.toString() ?? '',
      fromAddress: json['from_address']?.toString() ?? '',
      fromName: json['from_name']?.toString() ?? '',
      username: json['username']?.toString() ?? '',
      encryption: json['encryption']?.toString() ?? '',
      passwordSet: json['password_set'] == true,
    );
  }
}

class MailSettingsAPI {
  /// GET mail settings (password never included)
  static Future<MailSettingSummary?> getMailSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(AppKeys.loginKey);
      if (token == null) return null;

      String apiUrl = prefs.getString(AppKeys.saleproInstallURL) ?? defaultApiURL;
      String spToken = prefs.getString(AppKeys.saleproSetupToken) ?? '';

      final response = await http.get(
        Uri.parse('$apiUrl/mail-settings?token=$spToken'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] != true) return null;
        final mail = data['mail_setting'] as Map<String, dynamic>?;
        if (mail == null) return null;
        return MailSettingSummary.fromJson(mail);
      }
      return null;
    } catch (e) {
      print('[MailSettingsAPI] Error: $e');
      return null;
    }
  }
}
