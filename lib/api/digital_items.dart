/*
  Author Name: Harsh Master
  File Name: digital_items
*/

import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:tillmate/api/client.dart';
import 'package:tillmate/constants/keys.dart';
import 'package:tillmate/models/digital_item.dart';
import 'package:tillmate/models/message.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DigitalItemsAPI {
  SharedPreferences? prefs;

  Future<Uri> _buildUri(String endpoint,
      {Map<String, dynamic>? queryParams}) async {
    prefs ??= await SharedPreferences.getInstance();
    String apiUrl =
        prefs?.getString(AppKeys.saleproInstallURL) ?? defaultApiURL;
    String spToken = prefs?.getString(AppKeys.saleproSetupToken) ?? "";

    String url = "$apiUrl/$endpoint";

    Map<String, dynamic> params = {'token': spToken};
    if (queryParams != null) {
      params.addAll(queryParams);
    }

    String queryString = params.entries
        .where((entry) => entry.value != null && entry.value.toString().isNotEmpty)
        .map((entry) =>
            '${Uri.encodeComponent(entry.key)}=${Uri.encodeComponent(entry.value.toString())}')
        .join('&');
    url = '$url?$queryString';

    return Uri.parse(url);
  }

  Map<String, String> _buildHeaders(String? token) {
    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  /// Fetch gift cards with optional filtering
  Future<List<GiftCard>> getGiftCards({
    String? token,
    int page = 1,
    String? search,
    String? countryCode,
  }) async {
    try {
      final uri = await _buildUri('digital-items/gift-cards', queryParams: {
        'page': page.toString(),
        if (search != null && search.isNotEmpty) 'search': search,
        if (countryCode != null && countryCode.isNotEmpty)
          'countryCode': countryCode,
      });

      print('[DigitalItemsAPI] getGiftCards - URL: $uri');
      print('[DigitalItemsAPI] getGiftCards - Page: $page, Search: $search, Country: $countryCode');
      print('[DigitalItemsAPI] getGiftCards - Has token: ${token != null && token.isNotEmpty}');

      final response = await http.get(
        uri,
        headers: _buildHeaders(token),
      );

      print('[DigitalItemsAPI] getGiftCards - Status: ${response.statusCode}');
      print('[DigitalItemsAPI] getGiftCards - Response body: ${response.body.substring(0, response.body.length > 500 ? 500 : response.body.length)}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        // Handle different response structures
        List<dynamic> giftCardsJson;
        if (data is Map && data['giftCards'] != null) {
          giftCardsJson = data['giftCards'] as List;
          print('[DigitalItemsAPI] getGiftCards - Found giftCards key, count: ${giftCardsJson.length}');
        } else if (data is Map && data['data'] != null) {
          giftCardsJson = data['data'] as List;
          print('[DigitalItemsAPI] getGiftCards - Found data key, count: ${giftCardsJson.length}');
        } else if (data is List) {
          giftCardsJson = data;
          print('[DigitalItemsAPI] getGiftCards - Response is list, count: ${giftCardsJson.length}');
        } else {
          giftCardsJson = [];
          print('[DigitalItemsAPI] getGiftCards - No valid data structure found');
          print('[DigitalItemsAPI] getGiftCards - Data type: ${data.runtimeType}');
          if (data is Map) {
            print('[DigitalItemsAPI] getGiftCards - Data keys: ${data.keys.toList()}');
          }
        }

        final giftCards = giftCardsJson.map((json) => GiftCard.fromJson(json)).toList();
        print('[DigitalItemsAPI] getGiftCards - Parsed ${giftCards.length} gift cards');
        return giftCards;
      } else {
        print('[DigitalItemsAPI] getGiftCards - Error status: ${response.statusCode}');
        print('[DigitalItemsAPI] getGiftCards - Error body: ${response.body}');
      }
      return [];
    } on SocketException catch (e) {
      print('[DigitalItemsAPI] getGiftCards - SocketException: $e');
      return [];
    } catch (e, stackTrace) {
      print('[DigitalItemsAPI] getGiftCards - Error: $e');
      print('[DigitalItemsAPI] getGiftCards - StackTrace: $stackTrace');
      return [];
    }
  }

  /// Fetch countries list
  Future<List<Country>> getCountries({String? token}) async {
    try {
      final uri = await _buildUri('digital-items/countries');

      print('[DigitalItemsAPI] getCountries - URL: $uri');
      print('[DigitalItemsAPI] getCountries - Has token: ${token != null && token.isNotEmpty}');

      final response = await http.get(
        uri,
        headers: _buildHeaders(token),
      );

      print('[DigitalItemsAPI] getCountries - Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        List<dynamic> countriesJson;
        if (data is Map && data['countries'] != null) {
          countriesJson = data['countries'] as List;
          print('[DigitalItemsAPI] getCountries - Found countries key, count: ${countriesJson.length}');
        } else if (data is Map && data['data'] != null) {
          countriesJson = data['data'] as List;
          print('[DigitalItemsAPI] getCountries - Found data key, count: ${countriesJson.length}');
        } else if (data is List) {
          countriesJson = data;
          print('[DigitalItemsAPI] getCountries - Response is list, count: ${countriesJson.length}');
        } else {
          countriesJson = [];
          print('[DigitalItemsAPI] getCountries - No valid data structure found');
        }

        final countries = countriesJson.map((json) => Country.fromJson(json)).toList();
        print('[DigitalItemsAPI] getCountries - Parsed ${countries.length} countries');
        return countries;
      } else {
        print('[DigitalItemsAPI] getCountries - Error status: ${response.statusCode}');
        print('[DigitalItemsAPI] getCountries - Error body: ${response.body}');
      }
      return [];
    } on SocketException catch (e) {
      print('[DigitalItemsAPI] getCountries - SocketException: $e');
      return [];
    } catch (e, stackTrace) {
      print('[DigitalItemsAPI] getCountries - Error: $e');
      print('[DigitalItemsAPI] getCountries - StackTrace: $stackTrace');
      return [];
    }
  }

  /// Fetch wallet balance
  Future<WalletBalance?> getWalletBalance({String? token}) async {
    try {
      final uri = await _buildUri('digital-items/wallet-balance');

      print('[DigitalItemsAPI] getWalletBalance - URL: $uri');
      print('[DigitalItemsAPI] getWalletBalance - Has token: ${token != null && token.isNotEmpty}');

      final response = await http.get(
        uri,
        headers: _buildHeaders(token),
      );

      print('[DigitalItemsAPI] getWalletBalance - Status: ${response.statusCode}');
      print('[DigitalItemsAPI] getWalletBalance - Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data is Map) {
          if (data['balance'] != null) {
            print('[DigitalItemsAPI] getWalletBalance - Found balance key');
            return WalletBalance.fromJson(data.cast<String, dynamic>());
          } else if (data['data'] != null && data['data'] is Map) {
            print('[DigitalItemsAPI] getWalletBalance - Found data.balance key');
            return WalletBalance.fromJson((data['data'] as Map).cast<String, dynamic>());
          } else {
            print('[DigitalItemsAPI] getWalletBalance - No balance found in response');
            print('[DigitalItemsAPI] getWalletBalance - Data keys: ${data.keys.toList()}');
          }
        }
      } else {
        print('[DigitalItemsAPI] getWalletBalance - Error status: ${response.statusCode}');
        print('[DigitalItemsAPI] getWalletBalance - Error body: ${response.body}');
      }
      return null;
    } on SocketException catch (e) {
      print('[DigitalItemsAPI] getWalletBalance - SocketException: $e');
      return null;
    } catch (e, stackTrace) {
      print('[DigitalItemsAPI] getWalletBalance - Error: $e');
      print('[DigitalItemsAPI] getWalletBalance - StackTrace: $stackTrace');
      return null;
    }
  }

  /// Purchase a gift card
  Future<Message> purchaseGiftCard({
    required String? token,
    required int skuId,
    required String skuName,
    required double amount,
    required String recipientName,
    required String recipientEmail,
    required double minValue,
    required double maxValue,
    required bool allowDecimal,
    String? currency,
    int? customerId,
  }) async {
    try {
      final uri = await _buildUri('digital-items/purchase-gift-card');

      final body = {
        'skuId': skuId,
        'skuName': skuName,
        'amount': amount,
        'recipientName': recipientName,
        'recipientEmail': recipientEmail,
        'minValue': minValue,
        'maxValue': maxValue,
        'allowDecimal': allowDecimal,
        'currency': currency ?? 'USD',
      };

      // Add customer_id if a customer is selected
      if (customerId != null) {
        body['customer_id'] = customerId;
      }

      print('[DigitalItemsAPI] purchaseGiftCard - URL: $uri');
      print('[DigitalItemsAPI] purchaseGiftCard - Body: $body');

      final response = await http.post(
        uri,
        headers: _buildHeaders(token),
        body: jsonEncode(body),
      );

      print('[DigitalItemsAPI] purchaseGiftCard - Status: ${response.statusCode}');
      print(
        '[DigitalItemsAPI] purchaseGiftCard - Response body: ${response.body.substring(0, response.body.length > 500 ? 500 : response.body.length)}',
      );

      final data = jsonDecode(response.body);
      return Message.fromJson(data);
    } on SocketException {
      return Message(
        success: false,
        message: 'No internet connection',
        invalidToken: false,
      );
    } catch (e) {
      return Message(
        success: false,
        message: 'Error purchasing gift card: $e',
        invalidToken: false,
      );
    }
  }

  /// Fetch topup products (paginated, search hits API)
  Future<List<TopupProduct>> getTopupProducts({
    String? token,
    String? search,
    String? countryCode,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final uri = await _buildUri('digital-items/topups', queryParams: {
        if (search != null && search.isNotEmpty) 'search': search,
        if (countryCode != null && countryCode.isNotEmpty)
          'countryCode': countryCode,
        'page': page.toString(),
        'limit': limit.toString(),
      });

      print('[DigitalItemsAPI] getTopupProducts - URL: $uri');
      print('[DigitalItemsAPI] getTopupProducts - Search: $search, Country: $countryCode');
      print('[DigitalItemsAPI] getTopupProducts - Has token: ${token != null && token.isNotEmpty}');

      final response = await http.get(
        uri,
        headers: _buildHeaders(token),
      );

      print('[DigitalItemsAPI] getTopupProducts - Status: ${response.statusCode}');
      print('[DigitalItemsAPI] getTopupProducts - Response body: ${response.body.substring(0, response.body.length > 500 ? 500 : response.body.length)}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        List<dynamic> topupsJson;
        if (data is Map && data['topupProducts'] != null) {
          topupsJson = data['topupProducts'] as List;
          print('[DigitalItemsAPI] getTopupProducts - Found topupProducts key, count: ${topupsJson.length}');
        } else if (data is Map && data['products'] != null) {
          topupsJson = data['products'] as List;
          print('[DigitalItemsAPI] getTopupProducts - Found products key, count: ${topupsJson.length}');
        } else if (data is Map && data['data'] != null) {
          final d = data['data'];
          topupsJson = d is List ? d : [];
          print('[DigitalItemsAPI] getTopupProducts - Found data key, count: ${topupsJson.length}');
        } else if (data is List) {
          topupsJson = data;
          print('[DigitalItemsAPI] getTopupProducts - Response is list, count: ${topupsJson.length}');
        } else {
          topupsJson = [];
          print('[DigitalItemsAPI] getTopupProducts - No valid data structure found');
          print('[DigitalItemsAPI] getTopupProducts - Data type: ${data.runtimeType}');
          if (data is Map) {
            print('[DigitalItemsAPI] getTopupProducts - Data keys: ${data.keys.toList()}');
          }
        }

        final topups = topupsJson.map((json) => TopupProduct.fromJson(json)).toList();
        print('[DigitalItemsAPI] getTopupProducts - Parsed ${topups.length} topup products');
        return topups;
      } else {
        print('[DigitalItemsAPI] getTopupProducts - Error status: ${response.statusCode}');
        print('[DigitalItemsAPI] getTopupProducts - Error body: ${response.body}');
      }
      return [];
    } on SocketException catch (e) {
      print('[DigitalItemsAPI] getTopupProducts - SocketException: $e');
      return [];
    } catch (e, stackTrace) {
      print('[DigitalItemsAPI] getTopupProducts - Error: $e');
      print('[DigitalItemsAPI] getTopupProducts - StackTrace: $stackTrace');
      return [];
    }
  }

  /// Get topup SKUs for a product
  Future<List<TopupSku>> getTopupSkus({
    String? token,
    required int productId,
  }) async {
    try {
      final uri = await _buildUri('digital-items/topups/skus', queryParams: {
        'productId': productId.toString(),
      });

      final response = await http.get(
        uri,
        headers: _buildHeaders(token),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        List<dynamic> skusJson;
        if (data is Map && data['skus'] != null) {
          skusJson = data['skus'] as List;
        } else if (data is Map && data['data'] != null) {
          skusJson = data['data'] as List;
        } else if (data is List) {
          skusJson = data;
        } else {
          skusJson = [];
        }

        return skusJson.map((json) => TopupSku.fromJson(json)).toList();
      }
      return [];
    } on SocketException {
      return [];
    } catch (e) {
      print('Error fetching topup SKUs: $e');
      return [];
    }
  }

  /// Send mobile topup
  Future<Message> sendTopup({
    required String? token,
    required int skuId,
    required int productId,
    required String productName,
    required String mobileNumber,
    required String email,
    required double amount,
    String? countryCode,
    double? minValue,
    double? maxValue,
    String? currency,
  }) async {
    try {
      final uri = await _buildUri('digital-items/topups/send');

      final response = await http.post(
        uri,
        headers: _buildHeaders(token),
        body: jsonEncode({
          'skuId': skuId,
          'productId': productId,
          'productName': productName,
          'mobile': mobileNumber,
          'email': email,
          'amount': amount,
          if (countryCode != null) 'countryCode': countryCode,
          if (minValue != null) 'minValue': minValue,
          if (maxValue != null) 'maxValue': maxValue,
          'currency': currency ?? 'USD',
        }),
      );

      final data = jsonDecode(response.body);
      return Message.fromJson(data);
    } on SocketException {
      return Message(
        success: false,
        message: 'No internet connection',
        invalidToken: false,
      );
    } catch (e) {
      return Message(
        success: false,
        message: 'Error sending topup: $e',
        invalidToken: false,
      );
    }
  }

  /// Search customers by name or phone number
  Future<List<Customer>> searchCustomers({
    String? token,
    required String query,
  }) async {
    try {
      final uri = await _buildUri('digital-items/customers/search', queryParams: {
        'search': query,
      });

      print('[DigitalItemsAPI] searchCustomers - URL: $uri');
      print('[DigitalItemsAPI] searchCustomers - Query: $query');

      final response = await http.get(
        uri,
        headers: _buildHeaders(token),
      );

      print('[DigitalItemsAPI] searchCustomers - Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        List<dynamic> customersJson;
        if (data is Map && data['customers'] != null) {
          customersJson = data['customers'] as List;
        } else if (data is Map && data['data'] != null) {
          customersJson = data['data'] as List;
        } else if (data is List) {
          customersJson = data;
        } else {
          customersJson = [];
        }

        print('[DigitalItemsAPI] searchCustomers - Found ${customersJson.length} customers');
        return customersJson.map((json) => Customer.fromJson(json as Map<String, dynamic>)).toList();
      }
      return [];
    } on SocketException catch (e) {
      print('[DigitalItemsAPI] searchCustomers - SocketException: $e');
      return [];
    } catch (e) {
      print('[DigitalItemsAPI] searchCustomers - Error: $e');
      return [];
    }
  }

  /// Get customer groups
  Future<List<CustomerGroup>> getCustomerGroups({String? token}) async {
    try {
      final uri = await _buildUri('digital-items/customer-groups');

      print('[DigitalItemsAPI] getCustomerGroups - URL: $uri');

      final response = await http.get(
        uri,
        headers: _buildHeaders(token),
      );

      print('[DigitalItemsAPI] getCustomerGroups - Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        List<dynamic> groupsJson;
        if (data is Map && data['customerGroups'] != null) {
          groupsJson = data['customerGroups'] as List;
        } else if (data is Map && data['data'] != null) {
          groupsJson = data['data'] as List;
        } else if (data is List) {
          groupsJson = data;
        } else {
          groupsJson = [];
        }

        return groupsJson.map((json) => CustomerGroup.fromJson(json as Map<String, dynamic>)).toList();
      }
      return [];
    } on SocketException catch (e) {
      print('[DigitalItemsAPI] getCustomerGroups - SocketException: $e');
      return [];
    } catch (e) {
      print('[DigitalItemsAPI] getCustomerGroups - Error: $e');
      return [];
    }
  }

  /// Create a new customer
  Future<Map<String, dynamic>> createCustomer({
    String? token,
    required String name,
    required String phoneNumber,
    required int customerGroupId,
    String? email,
    String? address,
    String? city,
  }) async {
    try {
      final uri = await _buildUri('digital-items/customers/create');

      print('[DigitalItemsAPI] createCustomer - URL: $uri');
      print('[DigitalItemsAPI] createCustomer - Name: $name, Phone: $phoneNumber');

      final response = await http.post(
        uri,
        headers: _buildHeaders(token),
        body: jsonEncode({
          'customer_name': name,
          'phone_number': phoneNumber,
          'customer_group_id': customerGroupId,
          if (email != null && email.isNotEmpty) 'email': email,
          if (address != null && address.isNotEmpty) 'address': address,
          if (city != null && city.isNotEmpty) 'city': city,
          'pos': 1, // Indicates this is from POS/mobile
        }),
      );

      print('[DigitalItemsAPI] createCustomer - Status: ${response.statusCode}');
      print('[DigitalItemsAPI] createCustomer - Response: ${response.body}');

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        // Check if we have a customer ID in the response
        if (data is Map && (data['id'] != null || data['customer_id'] != null)) {
          return {
            'success': true,
            'customer': Customer.fromJson(data as Map<String, dynamic>),
          };
        } else if (data is Map && data['customer'] != null) {
          return {
            'success': true,
            'customer': Customer.fromJson(data['customer'] as Map<String, dynamic>),
          };
        }
      }

      return {
        'success': false,
        'message': data['message'] ?? 'Failed to create customer',
        'errors': data['errors'],
      };
    } on SocketException {
      return {
        'success': false,
        'message': 'No internet connection',
      };
    } catch (e) {
      print('[DigitalItemsAPI] createCustomer - Error: $e');
      return {
        'success': false,
        'message': 'Error creating customer: $e',
      };
    }
  }
}
