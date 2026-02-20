/*
  Author Name: Zarif Sadman
  Company: ZS Software Studio
  Website: https://zarifprogrammer.com/
  File Name: auth
*/

import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:tillmate/api/client.dart';
import 'package:tillmate/constants/keys.dart';
import 'package:tillmate/models/message.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<Message> setup(Map<String, dynamic> config) async {
  print('[MOBILE APP] setup: Starting setup request');
  print('[MOBILE APP] setup: install_url = ${config['install_url']}');
  print('[MOBILE APP] setup: app_key = ${config['app_key']}');
  
  final url = Uri.parse("${config['install_url']}/api/check");
  print('[MOBILE APP] setup: Request URL = $url');

  http.Response response;
  try {
    response = await http.post(
      url,
      body: config,
      headers: {'Accept': 'application/json'},
    );
  } on HandshakeException catch (e) {
    print('[MOBILE APP] setup: HandshakeException (SSL/certificate error) - $e');
    return Message.fromJson(
      {
        'success': false,
        'message':
            'Cannot connect securely: the server\'s SSL certificate has expired. Please ask the server administrator to renew the certificate for ${config['install_url']}.',
      },
    );
  } on SocketException catch (e) {
    print('[MOBILE APP] setup: SocketException (network error) - $e');
    return Message.fromJson(
      {
        'success': false,
        'message': 'Cannot reach server. Check the installation URL and your internet connection.',
      },
    );
  } catch (e, st) {
    print('[MOBILE APP] setup: Request failed - $e');
    print('[MOBILE APP] setup: Stack trace - $st');
    return Message.fromJson(
      {
        'success': false,
        'message': 'Connection failed: ${e.toString().split('\n').first}',
      },
    );
  }

  print('[MOBILE APP] setup: Response status = ${response.statusCode}');
  print('[MOBILE APP] setup: Response body = ${response.body}');

  if (response.statusCode == 200) {
    try {
      final body = jsonDecode(response.body);
      Message message = Message.fromJson(body);
      print('[MOBILE APP] setup: Message success = ${message.success}');
      print('[MOBILE APP] setup: Message data = ${message.data}');

      if (message.data != null && message.data!['token'] != null) {
        final SharedPreferences prefs = await SharedPreferences.getInstance();
        prefs.setString(
            AppKeys.saleproInstallURL, "${config['install_url']}/api");
        prefs.setString(AppKeys.saleproSetupToken, message.data!['token']);
        print('[MOBILE APP] setup: Token saved to SharedPreferences');
        print('[MOBILE APP] setup: Install URL = ${prefs.getString(AppKeys.saleproInstallURL)}');
        print('[MOBILE APP] setup: Setup Token preview = ${message.data!['token'].toString().substring(0, 10)}...');
        return message;
      } else {
        print('[MOBILE APP] setup: WARNING - Token not found in response data');
        return message;
      }
    } catch (e) {
      print('[MOBILE APP] setup: ERROR parsing response - $e');
      return Message.fromJson(
        {
          'success': false,
          'message': "Invalid Installation URL...",
        },
      );
    }
  } else {
    try {
      final body = jsonDecode(response.body);
      print('[MOBILE APP] setup: Error response body = $body');
      return Message.fromJson(body);
    } catch (e) {
      print('[MOBILE APP] setup: ERROR parsing error response - $e');
      return Message.fromJson(
        {
          'success': false,
          'message': "Invalid Installation URL...",
        },
      );
    }
  }
}

Future<Message> register(Map<String, dynamic> userData) async {
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  String apiUrl = prefs.getString(AppKeys.saleproInstallURL) ?? defaultApiURL;
  String spToken = prefs.getString(AppKeys.saleproSetupToken) ?? "";

  final response = await http.post(
    Uri.parse("$apiUrl/register?token=$spToken"),
    body: userData,
    headers: {'Accept': 'application/json'},
  );
  if (response.statusCode == 200) {
    final body = jsonDecode(response.body);
    Message message = Message.fromJson(body);

    if (message.data != null && message.data!['token'] != null) {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      prefs.setString(AppKeys.loginKey, message.data!['token']);
      return message;
    } else {
      return message;
    }
  } else {
    final body = jsonDecode(response.body);
    if (body['invalid_token'] != null && body['invalid_token']) {
      prefs.clear();
    }
    return Message.fromJson(body);
  }
}

Future<Message> forgotPassword(String email) async {
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  String apiUrl = prefs.getString(AppKeys.saleproInstallURL) ?? defaultApiURL;
  String spToken = prefs.getString(AppKeys.saleproSetupToken) ?? "";

  final response = await http.post(
    Uri.parse("$apiUrl/forgot-password?token=$spToken"),
    body: {'email': email},
    headers: {'Accept': 'application/json'},
  );

  final body = jsonDecode(response.body);
  return Message.fromJson(body);
}

Future<Message> login(Map<String, dynamic> userData) async {
  print('[MOBILE APP] login: Starting login request');
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  String apiUrl = prefs.getString(AppKeys.saleproInstallURL) ?? defaultApiURL;
  String spToken = prefs.getString(AppKeys.saleproSetupToken) ?? "";
  
  print('[MOBILE APP] login: API URL = $apiUrl');
  print('[MOBILE APP] login: Setup token present = ${spToken.isNotEmpty ? "yes (${spToken.substring(0, 10)}...)" : "no"}');
  print('[MOBILE APP] login: Username = ${userData['name']}');
  print('[MOBILE APP] login: Password present = ${userData['password'] != null ? "yes" : "no"}');
  
  final url = Uri.parse("$apiUrl/login?token=$spToken");
  print('[MOBILE APP] login: Request URL = $url');

  final response = await http.post(
    url,
    body: userData,
    headers: {'Accept': 'application/json'},
  );

  print('[MOBILE APP] login: Response status = ${response.statusCode}');
  print('[MOBILE APP] login: Response body = ${response.body}');

  if (response.statusCode == 200) {
    final body = jsonDecode(response.body);
    Message message = Message.fromJson(body);
    print('[MOBILE APP] login: Message success = ${message.success}');
    print('[MOBILE APP] login: Message data = ${message.data}');

    if (message.data != null && message.data!['token'] != null) {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final loginToken = message.data!['token'];
      prefs.setString(AppKeys.loginKey, loginToken);
      print('[MOBILE APP] login: Login token saved to SharedPreferences');
      print('[MOBILE APP] login: Login token preview = ${loginToken.toString().substring(0, 20)}...');
      if (message.data!['user'] != null) {
        print('[MOBILE APP] login: User data = ${message.data!['user']}');
      }
      return message;
    } else {
      print('[MOBILE APP] login: WARNING - Token not found in response data');
      return message;
    }
  } else {
    final body = jsonDecode(response.body);
    print('[MOBILE APP] login: Error response body = $body');
    if (body['invalid_token'] != null && body['invalid_token']) {
      print('[MOBILE APP] login: Invalid token detected - clearing SharedPreferences');
      prefs.clear();
    }
    return Message.fromJson(body);
  }
}

Future<Map<String, dynamic>> verifyToken(String token) async {
  print('[MOBILE APP] verifyToken: Starting token verification');
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  String apiUrl = prefs.getString(AppKeys.saleproInstallURL) ?? defaultApiURL;
  String spToken = prefs.getString(AppKeys.saleproSetupToken) ?? "";
  final dataKey = "salepro-pos-common-data";
  
  print('[MOBILE APP] verifyToken: API URL = $apiUrl');
  print('[MOBILE APP] verifyToken: Setup token present = ${spToken.isNotEmpty ? "yes (${spToken.substring(0, 10)}...)" : "no"}');
  print('[MOBILE APP] verifyToken: Bearer token present = ${token.isNotEmpty ? "yes (${token.substring(0, 20)}...)" : "no"}');
  
  final url = Uri.parse("$apiUrl/get-user?token=$spToken");
  print('[MOBILE APP] verifyToken: Request URL = $url');
  print('[MOBILE APP] verifyToken: Authorization header = Bearer ${token.substring(0, 20)}...');

  try {
    final response = await http.get(
      url,
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );

    print('[MOBILE APP] verifyToken: Response status = ${response.statusCode}');
    print('[MOBILE APP] verifyToken: Response headers = ${response.headers}');
    print('[MOBILE APP] verifyToken: Response body = ${response.body}');

    if (response.statusCode == 200) {
      prefs.setString(dataKey, response.body);
      final data = jsonDecode(response.body);
      print('[MOBILE APP] verifyToken: Success - Data parsed');
      print('[MOBILE APP] verifyToken: Data keys = ${data.keys.toList()}');
      if (data['user'] != null) {
        print('[MOBILE APP] verifyToken: User data present = yes');
        print('[MOBILE APP] verifyToken: User ID = ${data['user']['id']}');
        print('[MOBILE APP] verifyToken: User name = ${data['user']['name']}');
      } else {
        print('[MOBILE APP] verifyToken: WARNING - User data not found in response');
      }
      if (data['drawer'] != null) {
        print('[MOBILE APP] verifyToken: Drawer data present = yes');
        print('[MOBILE APP] verifyToken: Drawer items count = ${(data['drawer'] as List).length}');
      } else {
        print('[MOBILE APP] verifyToken: WARNING - Drawer data not found in response');
      }
      return {...data, 'success': true};
    } else if (prefs.getString(dataKey) != null) {
      print('[MOBILE APP] verifyToken: Using cached data (status code ${response.statusCode})');
      final data = jsonDecode(prefs.getString(dataKey)!);
      return {...data, 'success': true};
    } else {
      final data = jsonDecode(response.body);
      print('[MOBILE APP] verifyToken: Error response parsed');
      print('[MOBILE APP] verifyToken: Error data = $data');
      if (data['invalid_token'] != null && data['invalid_token']) {
        print('[MOBILE APP] verifyToken: Invalid token detected - clearing SharedPreferences');
        prefs.clear();
      }
      return {...data, 'success': false};
    }
  } on SocketException catch (e) {
    print('[MOBILE APP] verifyToken: SocketException - $e');
    if (prefs.getString(dataKey) != null) {
      print('[MOBILE APP] verifyToken: Using cached data (offline)');
      final data = jsonDecode(prefs.getString(dataKey)!);
      return {...data, 'success': true};
    } else {
      print('[MOBILE APP] verifyToken: No cached data available');
      return {'success': false};
    }
  } catch (e) {
    print('[MOBILE APP] verifyToken: Exception - $e');
    return {'success': false, 'error': e.toString()};
  }
}
