/*
  Author Name: Harsh Master
  File Name: digital_item
*/

import 'package:tillmate/models/mappable.dart';

/// Model for Gift Card data
class GiftCard implements Mappable {
  final String? productName;
  final String? imageUrl;
  final String? countryCode;
  final String? subCategory;
  final List<GiftCardVariant> variants;

  GiftCard({
    this.productName,
    this.imageUrl,
    this.countryCode,
    this.subCategory,
    this.variants = const [],
  });

  factory GiftCard.fromJson(Map<String, dynamic> json) {
    return GiftCard(
      productName: json['productName'] ?? json['product_name'],
      imageUrl: json['imageUrl'] ?? json['image_url'],
      countryCode: json['countryCode'] ?? json['country_code'],
      subCategory: json['subCategory'] ?? json['sub_category'],
      variants: (json['variants'] as List?)
              ?.map((v) => GiftCardVariant.fromJson(v))
              .toList() ??
          [],
    );
  }

  @override
  Map<String, dynamic> toMap() {
    return {
      'productName': productName,
      'imageUrl': imageUrl,
      'countryCode': countryCode,
      'subCategory': subCategory,
      'variants': variants.map((v) => v.toMap()).toList(),
    };
  }

  @override
  Map<String, dynamic> toFormData() => toMap();

  @override
  Mappable fromJson(Map<String, dynamic> json) => GiftCard.fromJson(json);
}

/// Model for Gift Card variant (denomination)
class GiftCardVariant {
  final int? skuId;
  final String? productName;
  final double? minFaceValue;
  final double? maxFaceValue;
  final double? faceValue;
  final String? currencyCode;
  final String? countryCode;
  final String? imageUrl;
  final bool? isFixedDenomination;
  // Additional fields for displaying pricing details
  final double? salesTax;
  final double? minDeliveredAmount;
  final double? maxDeliveredAmount;
  final String? deliveryCurrencyCode;
  final double? minFaceValueInWalletCurrency;
  final double? maxFaceValueInWalletCurrency;

  GiftCardVariant({
    this.skuId,
    this.productName,
    this.minFaceValue,
    this.maxFaceValue,
    this.faceValue,
    this.currencyCode,
    this.countryCode,
    this.imageUrl,
    this.isFixedDenomination,
    this.salesTax,
    this.minDeliveredAmount,
    this.maxDeliveredAmount,
    this.deliveryCurrencyCode,
    this.minFaceValueInWalletCurrency,
    this.maxFaceValueInWalletCurrency,
  });

  factory GiftCardVariant.fromJson(Map<String, dynamic> json) {
    // Parse min/max objects for additional pricing details
    final minObj = json['min'] as Map<String, dynamic>?;
    final maxObj = json['max'] as Map<String, dynamic>?;

    return GiftCardVariant(
      skuId: json['skuId'] ?? json['sku_id'],
      productName: json['productName'] ?? json['product_name'],
      minFaceValue: _parseDouble(json['minFaceValue'] ?? json['min_face_value']),
      maxFaceValue: _parseDouble(json['maxFaceValue'] ?? json['max_face_value']),
      faceValue: _parseDouble(json['faceValue'] ?? json['face_value']),
      currencyCode: json['currencyCode'] ?? json['currency_code'],
      countryCode: json['countryCode'] ?? json['country_code'],
      imageUrl: json['imageUrl'] ?? json['image_url'],
      isFixedDenomination: json['isFixedDenomination'] ?? json['is_fixed_denomination'],
      // Parse additional fields from min/max objects
      salesTax: _parseDouble(minObj?['salesTax'] ?? maxObj?['salesTax'] ?? json['salesTax']),
      minDeliveredAmount: _parseDouble(minObj?['deliveredAmount']),
      maxDeliveredAmount: _parseDouble(maxObj?['deliveredAmount']),
      deliveryCurrencyCode: minObj?['deliveryCurrencyCode'] ?? maxObj?['deliveryCurrencyCode'] ?? json['deliveryCurrencyCode'],
      minFaceValueInWalletCurrency: _parseDouble(minObj?['faceValueInWalletCurrency']),
      maxFaceValueInWalletCurrency: _parseDouble(maxObj?['faceValueInWalletCurrency']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'skuId': skuId,
      'productName': productName,
      'minFaceValue': minFaceValue,
      'maxFaceValue': maxFaceValue,
      'faceValue': faceValue,
      'currencyCode': currencyCode,
      'countryCode': countryCode,
      'imageUrl': imageUrl,
      'isFixedDenomination': isFixedDenomination,
      'salesTax': salesTax,
      'minDeliveredAmount': minDeliveredAmount,
      'maxDeliveredAmount': maxDeliveredAmount,
      'deliveryCurrencyCode': deliveryCurrencyCode,
      'minFaceValueInWalletCurrency': minFaceValueInWalletCurrency,
      'maxFaceValueInWalletCurrency': maxFaceValueInWalletCurrency,
    };
  }

  /// Get the charge amount (what user pays from wallet)
  double? get chargeAmount => minFaceValueInWalletCurrency ?? faceValue ?? minFaceValue;

  /// Format delivered amount as string
  String? get formattedDeliveredAmount {
    if (minDeliveredAmount == null) return null;
    final currency = deliveryCurrencyCode ?? '';
    if (maxDeliveredAmount != null && minDeliveredAmount != maxDeliveredAmount) {
      return '${minDeliveredAmount!.toStringAsFixed(2)} - ${maxDeliveredAmount!.toStringAsFixed(2)} $currency';
    }
    return '${minDeliveredAmount!.toStringAsFixed(2)} $currency';
  }

  static double? _parseDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }
}

/// Model for Mobile Topup Product
class TopupProduct implements Mappable {
  final int? productId;
  final String? productName;
  final String? countryCode;
  final String? countryName;
  final double? minPrice;
  final double? maxPrice;
  final String? currencyCode;
  final String? operatorName;

  TopupProduct({
    this.productId,
    this.productName,
    this.countryCode,
    this.countryName,
    this.minPrice,
    this.maxPrice,
    this.currencyCode,
    this.operatorName,
  });

  factory TopupProduct.fromJson(Map<String, dynamic> json) {
    return TopupProduct(
      productId: json['productId'] ?? json['product_id'],
      productName: json['productName'] ?? json['product_name'],
      countryCode: json['countryCode'] ?? json['country_code'],
      countryName: json['countryName'] ?? json['country_name'],
      minPrice: _parseDouble(json['minPrice'] ?? json['min_price'] ?? json['minAmount'] ?? json['min_amount']),
      maxPrice: _parseDouble(json['maxPrice'] ?? json['max_price'] ?? json['maxAmount'] ?? json['max_amount']),
      currencyCode: json['currencyCode'] ?? json['currency_code'],
      operatorName: json['operatorName'] ?? json['operator_name'],
    );
  }

  @override
  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'productName': productName,
      'countryCode': countryCode,
      'countryName': countryName,
      'minPrice': minPrice,
      'maxPrice': maxPrice,
      'currencyCode': currencyCode,
      'operatorName': operatorName,
    };
  }

  @override
  Map<String, dynamic> toFormData() => toMap();

  @override
  Mappable fromJson(Map<String, dynamic> json) => TopupProduct.fromJson(json);

  static double? _parseDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  String get priceRange {
    if (minPrice != null && maxPrice != null) {
      if (minPrice == maxPrice) {
        return '\$${minPrice!.toStringAsFixed(2)}';
      }
      return '\$${minPrice!.toStringAsFixed(2)} - \$${maxPrice!.toStringAsFixed(2)}';
    }
    return '';
  }
}

/// Model for Topup SKU option
class TopupSku {
  final int? skuId;
  final double? minAmount;
  final double? maxAmount;
  final double? faceValue;
  final String? currencyCode;
  final bool? isFixedDenomination;
  // Additional pricing details (mirrors web PPN implementation)
  final double? salesTax;
  final double? minDeliveredAmount;
  final double? maxDeliveredAmount;
  final String? deliveryCurrencyCode;

  TopupSku({
    this.skuId,
    this.minAmount,
    this.maxAmount,
    this.faceValue,
    this.currencyCode,
    this.isFixedDenomination,
    this.salesTax,
    this.minDeliveredAmount,
    this.maxDeliveredAmount,
    this.deliveryCurrencyCode,
  });

  factory TopupSku.fromJson(Map<String, dynamic> json) {
    // PPN SKUs usually have nested min/max objects, similar to gift cards:
    // { min: { faceValueInWalletCurrency, deliveredAmount, deliveryCurrencyCode, ... },
    //   max: { ... },
    //   salesTax: number, ... }
    final Map<String, dynamic>? minObj =
        json['min'] is Map<String, dynamic> ? json['min'] as Map<String, dynamic> : null;
    final Map<String, dynamic>? maxObj =
        json['max'] is Map<String, dynamic> ? json['max'] as Map<String, dynamic> : null;

    double? _parseDouble(dynamic value) {
      if (value == null) return null;
      if (value is double) return value;
      if (value is int) return value.toDouble();
      if (value is String) return double.tryParse(value);
      return null;
    }

    // Prefer explicit minAmount/maxAmount fields if backend provides them,
    // otherwise fall back to nested min/max.faceValueInWalletCurrency / faceValue.
    final double? resolvedMinAmount =
        _parseDouble(json['minAmount'] ?? json['min_amount']) ??
            _parseDouble(minObj?['faceValueInWalletCurrency']) ??
            _parseDouble(minObj?['faceValue']);

    final double? resolvedMaxAmount =
        _parseDouble(json['maxAmount'] ?? json['max_amount']) ??
            _parseDouble(maxObj?['faceValueInWalletCurrency']) ??
            _parseDouble(maxObj?['faceValue']);

    // Fixed face value when min == max
    final double? resolvedFaceValue =
        _parseDouble(json['faceValue'] ?? json['face_value']) ??
            ((resolvedMinAmount != null &&
                    resolvedMaxAmount != null &&
                    resolvedMinAmount == resolvedMaxAmount)
                ? resolvedMinAmount
                : null);

    final String? resolvedCurrencyCode =
        json['currencyCode'] ??
        json['currency_code'] ??
        minObj?['faceValueCurrency'] ??
        maxObj?['faceValueCurrency'];

    final bool resolvedIsFixedDenomination =
        (json['isFixedDenomination'] ?? json['is_fixed_denomination']) ==
                true ||
            (resolvedMinAmount != null &&
                resolvedMaxAmount != null &&
                resolvedMinAmount == resolvedMaxAmount);

    final double? resolvedSalesTax = _parseDouble(
      minObj?['salesTax'] ?? maxObj?['salesTax'] ?? json['salesTax'],
    );

    final double? resolvedMinDeliveredAmount =
        _parseDouble(minObj?['deliveredAmount']);
    final double? resolvedMaxDeliveredAmount =
        _parseDouble(maxObj?['deliveredAmount']);

    final String? resolvedDeliveryCurrencyCode =
        minObj?['deliveryCurrencyCode'] ??
        maxObj?['deliveryCurrencyCode'] ??
        json['deliveryCurrencyCode'];

    return TopupSku(
      skuId: json['skuId'] ?? json['sku_id'],
      minAmount: resolvedMinAmount,
      maxAmount: resolvedMaxAmount,
      faceValue: resolvedFaceValue,
      currencyCode: resolvedCurrencyCode,
      isFixedDenomination: resolvedIsFixedDenomination,
      salesTax: resolvedSalesTax,
      minDeliveredAmount: resolvedMinDeliveredAmount,
      maxDeliveredAmount: resolvedMaxDeliveredAmount,
      deliveryCurrencyCode: resolvedDeliveryCurrencyCode,
    );
  }
}

/// Model for Country
class Country {
  final String code;
  final String name;

  Country({
    required this.code,
    required this.name,
  });

  factory Country.fromJson(Map<String, dynamic> json) {
    return Country(
      code: json['code'] ?? json['countryCode'] ?? '',
      name: json['name'] ?? json['countryName'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'code': code,
      'name': name,
    };
  }
}

/// Model for Wallet Balance
class WalletBalance {
  final double balance;
  final String currency;

  WalletBalance({
    required this.balance,
    required this.currency,
  });

  factory WalletBalance.fromJson(Map<String, dynamic> json) {
    return WalletBalance(
      balance: _parseDouble(json['balance']) ?? 0.0,
      currency: json['currency'] ?? 'USD',
    );
  }

  static double? _parseDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  String get formattedBalance {
    return '\$${balance.toStringAsFixed(2)}';
  }
}

/// Model for Customer data (used in digital items for linking purchases)
class Customer {
  final int id;
  final String name;
  final String? email;
  final String? phoneNumber;
  final int? customerGroupId;

  Customer({
    required this.id,
    required this.name,
    this.email,
    this.phoneNumber,
    this.customerGroupId,
  });

  factory Customer.fromJson(Map<String, dynamic> json) {
    return Customer(
      id: json['id'] ?? json['customer_id'] ?? 0,
      name: json['name'] ?? json['customer_name'] ?? '',
      email: json['email'],
      phoneNumber: json['phone_number'] ?? json['phoneNumber'],
      customerGroupId: json['customer_group_id'] ?? json['customerGroupId'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone_number': phoneNumber,
      'customer_group_id': customerGroupId,
    };
  }
}

/// Model for Customer Group
class CustomerGroup {
  final int id;
  final String name;

  CustomerGroup({
    required this.id,
    required this.name,
  });

  factory CustomerGroup.fromJson(Map<String, dynamic> json) {
    return CustomerGroup(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
    );
  }
}
