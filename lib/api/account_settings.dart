/*
  Account Settings API
  Handles fetching and updating account settings
*/

import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:tillmate/api/client.dart';
import 'package:tillmate/constants/keys.dart';
import 'package:tillmate/models/general_setting.dart';
import 'package:tillmate/models/message.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AccountSettingsAPI {
  /// Fetch general/account settings from get-user endpoint (authenticated).
  /// Backend returns full general_settings in the get-user response.
  static Future<GeneralSetting?> getAccountSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(AppKeys.loginKey);

      if (token == null) {
        return null;
      }

      String apiUrl = prefs.getString(AppKeys.saleproInstallURL) ?? defaultApiURL;
      String spToken = prefs.getString(AppKeys.saleproSetupToken) ?? "";

      final response = await http.get(
        Uri.parse('$apiUrl/get-user?token=$spToken'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['general_settings'] != null) {
          return GeneralSetting.fromJson(data['general_settings'] as Map);
        }
      }

      return null;
    } catch (e) {
      print('[AccountSettingsAPI] Error fetching settings: $e');
      return null;
    }
  }

  /// Save account settings to the backend
  static Future<Message> saveAccountSettings({
    required GeneralSetting settings,
    String? logoPath,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(AppKeys.loginKey);

      if (token == null) {
        return Message(
          success: false,
          message: 'Not authenticated',
          invalidToken: true,
        );
      }

      String apiUrl = prefs.getString(AppKeys.saleproInstallURL) ?? defaultApiURL;
      String spToken = prefs.getString(AppKeys.saleproSetupToken) ?? "";

      http.Response response;

      // If logo is being uploaded, use multipart request
      if (logoPath != null && logoPath.isNotEmpty) {
        response = await _uploadWithLogo(
          apiUrl: apiUrl,
          token: token,
          spToken: spToken,
          settings: settings,
          logoPath: logoPath,
        );
      } else {
        // Regular POST request
        final uri = Uri.parse('$apiUrl/general-setting?token=$spToken');
        response = await http.post(
          uri,
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
          body: jsonEncode(settings.toFormData()),
        );
      }

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return Message.fromJson(data);
      } else {
        return Message(
          success: false,
          message: 'Failed to save settings: ${response.statusCode}',
          invalidToken: false,
        );
      }
    } catch (e) {
      print('[AccountSettingsAPI] Error saving settings: $e');
      return Message(
        success: false,
        message: 'Error: $e',
        invalidToken: false,
      );
    }
  }

  /// Upload settings with logo file
  static Future<http.Response> _uploadWithLogo({
    required String apiUrl,
    required String token,
    required String spToken,
    required GeneralSetting settings,
    required String logoPath,
  }) async {
    try {
      var imageFile = File(logoPath);
      var stream = http.ByteStream(imageFile.openRead());
      var length = await imageFile.length();

      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$apiUrl/general-setting?token=$spToken'),
      );

      request.headers['Authorization'] = 'Bearer $token';
      request.headers['Accept'] = 'application/json';

      // Add logo file
      var multipartFile = http.MultipartFile(
        'site_logo',
        stream,
        length,
        filename: logoPath.split('/').last,
      );
      request.files.add(multipartFile);

      // Add form fields
      final formData = settings.toFormData();
      formData.forEach((key, value) {
        if (value != null) {
          request.fields[key] = value.toString();
        }
      });

      var streamedResponse = await request.send();
      var responseBody = await streamedResponse.stream.bytesToString();
      return http.Response(responseBody, streamedResponse.statusCode);
    } catch (e) {
      print('[AccountSettingsAPI] Error uploading with logo: $e');
      rethrow;
    }
  }

  /// Get list of timezones
  static List<Map<String, String>> getTimezones() {
    return [
      {'value': 'UTC', 'label': 'UTC/GMT +0:00 - UTC'},
      {'value': 'Africa/Abidjan', 'label': 'UTC/GMT +0:00 - Africa/Abidjan'},
      {'value': 'Africa/Cairo', 'label': 'UTC/GMT +2:00 - Africa/Cairo'},
      {'value': 'Africa/Johannesburg', 'label': 'UTC/GMT +2:00 - Africa/Johannesburg'},
      {'value': 'Africa/Lagos', 'label': 'UTC/GMT +1:00 - Africa/Lagos'},
      {'value': 'Africa/Nairobi', 'label': 'UTC/GMT +3:00 - Africa/Nairobi'},
      {'value': 'America/Argentina/Buenos_Aires', 'label': 'UTC/GMT -3:00 - America/Argentina/Buenos_Aires'},
      {'value': 'America/Chicago', 'label': 'UTC/GMT -6:00 - America/Chicago'},
      {'value': 'America/Denver', 'label': 'UTC/GMT -7:00 - America/Denver'},
      {'value': 'America/Los_Angeles', 'label': 'UTC/GMT -8:00 - America/Los_Angeles'},
      {'value': 'America/Mexico_City', 'label': 'UTC/GMT -6:00 - America/Mexico_City'},
      {'value': 'America/New_York', 'label': 'UTC/GMT -5:00 - America/New_York'},
      {'value': 'America/Sao_Paulo', 'label': 'UTC/GMT -3:00 - America/Sao_Paulo'},
      {'value': 'America/Toronto', 'label': 'UTC/GMT -5:00 - America/Toronto'},
      {'value': 'Asia/Bangkok', 'label': 'UTC/GMT +7:00 - Asia/Bangkok'},
      {'value': 'Asia/Dubai', 'label': 'UTC/GMT +4:00 - Asia/Dubai'},
      {'value': 'Asia/Hong_Kong', 'label': 'UTC/GMT +8:00 - Asia/Hong_Kong'},
      {'value': 'Asia/Jakarta', 'label': 'UTC/GMT +7:00 - Asia/Jakarta'},
      {'value': 'Asia/Karachi', 'label': 'UTC/GMT +5:00 - Asia/Karachi'},
      {'value': 'Asia/Kolkata', 'label': 'UTC/GMT +5:30 - Asia/Kolkata'},
      {'value': 'Asia/Manila', 'label': 'UTC/GMT +8:00 - Asia/Manila'},
      {'value': 'Asia/Riyadh', 'label': 'UTC/GMT +3:00 - Asia/Riyadh'},
      {'value': 'Asia/Seoul', 'label': 'UTC/GMT +9:00 - Asia/Seoul'},
      {'value': 'Asia/Shanghai', 'label': 'UTC/GMT +8:00 - Asia/Shanghai'},
      {'value': 'Asia/Singapore', 'label': 'UTC/GMT +8:00 - Asia/Singapore'},
      {'value': 'Asia/Tokyo', 'label': 'UTC/GMT +9:00 - Asia/Tokyo'},
      {'value': 'Australia/Melbourne', 'label': 'UTC/GMT +11:00 - Australia/Melbourne'},
      {'value': 'Australia/Sydney', 'label': 'UTC/GMT +11:00 - Australia/Sydney'},
      {'value': 'Europe/Berlin', 'label': 'UTC/GMT +1:00 - Europe/Berlin'},
      {'value': 'Europe/Istanbul', 'label': 'UTC/GMT +3:00 - Europe/Istanbul'},
      {'value': 'Europe/London', 'label': 'UTC/GMT +0:00 - Europe/London'},
      {'value': 'Europe/Madrid', 'label': 'UTC/GMT +1:00 - Europe/Madrid'},
      {'value': 'Europe/Moscow', 'label': 'UTC/GMT +3:00 - Europe/Moscow'},
      {'value': 'Europe/Paris', 'label': 'UTC/GMT +1:00 - Europe/Paris'},
      {'value': 'Europe/Rome', 'label': 'UTC/GMT +1:00 - Europe/Rome'},
      {'value': 'Pacific/Auckland', 'label': 'UTC/GMT +13:00 - Pacific/Auckland'},
    ];
  }

  /// Get list of date formats
  static List<String> getDateFormats() {
    return [
      'dd-mm-yyyy',
      'dd/mm/yyyy',
      'dd.mm.yyyy',
      'mm-dd-yyyy',
      'mm/dd/yyyy',
      'mm.dd.yyyy',
      'yyyy-mm-dd',
      'yyyy/mm/dd',
      'yyyy.mm.dd',
    ];
  }

  /// Get list of currencies (subset)
  static List<Map<String, String>> getCurrencies() {
    return [
      {'code': 'USD', 'name': 'US Dollar', 'symbol': '\$'},
      {'code': 'EUR', 'name': 'Euro', 'symbol': '€'},
      {'code': 'GBP', 'name': 'British Pound', 'symbol': '£'},
      {'code': 'INR', 'name': 'Indian Rupee', 'symbol': '₹'},
      {'code': 'JPY', 'name': 'Japanese Yen', 'symbol': '¥'},
      {'code': 'AUD', 'name': 'Australian Dollar', 'symbol': 'A\$'},
      {'code': 'CAD', 'name': 'Canadian Dollar', 'symbol': 'C\$'},
      {'code': 'CNY', 'name': 'Chinese Yuan', 'symbol': '¥'},
      {'code': 'AED', 'name': 'UAE Dirham', 'symbol': 'د.إ'},
      {'code': 'SAR', 'name': 'Saudi Riyal', 'symbol': 'ر.س'},
    ];
  }
}
