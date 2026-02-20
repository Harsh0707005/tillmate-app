/*
  Author Name: Zarif Sadman
  Company: ZS Software Studio
  Website: https://zarifprogrammer.com/
  File Name: general_setting
*/

import 'package:tillmate/models/mappable.dart';

class GeneralSetting implements Mappable {
  final int id;
  final String? siteTitle;
  final String? siteLogo;
  final bool? isRTL;
  final bool? disableSignUp;
  final bool? disableForgotPassword;
  // Account / general settings fields
  final String? companyName;
  final String? vatRegistrationNumber;
  final String? currency;
  final String? currencyPosition;
  final int? decimal;
  final String? dateFormat;
  final String? timezone;
  final String? staffAccess;
  final String? expiryType;
  final String? expiryValue;
  final double? defaultTaxRate;
  final String? defaultDiscountType;
  final double? defaultDiscountValue;

  GeneralSetting({
    required this.id,
    this.siteTitle,
    this.siteLogo,
    this.isRTL,
    this.disableSignUp,
    this.disableForgotPassword,
    this.companyName,
    this.vatRegistrationNumber,
    this.currency,
    this.currencyPosition,
    this.decimal,
    this.dateFormat,
    this.timezone,
    this.staffAccess,
    this.expiryType,
    this.expiryValue,
    this.defaultTaxRate,
    this.defaultDiscountType,
    this.defaultDiscountValue,
  });

  factory GeneralSetting.fromJson(Map json) {
    return GeneralSetting(
      id: int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      siteTitle: json['site_title']?.toString(),
      siteLogo: json['site_logo']?.toString(),
      isRTL: json['is_rtl']?.toString() == '1' || json['is_rtl']?.toString() == 'true',
      disableSignUp: json['disable_sign_up']?.toString() == '1' || json['disable_sign_up']?.toString() == 'true',
      disableForgotPassword: json['disable_forgot_password']?.toString() == '1' || json['disable_forgot_password']?.toString() == 'true',
      companyName: json['company_name']?.toString(),
      vatRegistrationNumber: json['vat_registration_number']?.toString(),
      currency: json['currency']?.toString(),
      currencyPosition: json['currency_position']?.toString(),
      decimal: int.tryParse(json['decimal']?.toString() ?? ''),
      dateFormat: json['date_format']?.toString(),
      timezone: json['timezone']?.toString(),
      staffAccess: json['staff_access']?.toString(),
      expiryType: json['expiry_type']?.toString(),
      expiryValue: json['expiry_value']?.toString(),
      defaultTaxRate: double.tryParse(json['default_tax_rate']?.toString() ?? ''),
      defaultDiscountType: json['default_discount_type']?.toString(),
      defaultDiscountValue: double.tryParse(json['default_discount_value']?.toString() ?? ''),
    );
  }

  @override
  Mappable fromJson(Map<String, dynamic> json) => GeneralSetting.fromJson(json);

  GeneralSetting copyWith({
    int? id,
    String? siteTitle,
    String? siteLogo,
    bool? isRTL,
    bool? disableSignUp,
    bool? disableForgotPassword,
    String? companyName,
    String? vatRegistrationNumber,
    String? currency,
    String? currencyPosition,
    int? decimal,
    String? dateFormat,
    String? timezone,
    String? staffAccess,
    String? expiryType,
    String? expiryValue,
    double? defaultTaxRate,
    String? defaultDiscountType,
    double? defaultDiscountValue,
  }) {
    return GeneralSetting(
      id: id ?? this.id,
      siteTitle: siteTitle ?? this.siteTitle,
      siteLogo: siteLogo ?? this.siteLogo,
      isRTL: isRTL ?? this.isRTL,
      disableSignUp: disableSignUp ?? this.disableSignUp,
      disableForgotPassword: disableForgotPassword ?? this.disableForgotPassword,
      companyName: companyName ?? this.companyName,
      vatRegistrationNumber: vatRegistrationNumber ?? this.vatRegistrationNumber,
      currency: currency ?? this.currency,
      currencyPosition: currencyPosition ?? this.currencyPosition,
      decimal: decimal ?? this.decimal,
      dateFormat: dateFormat ?? this.dateFormat,
      timezone: timezone ?? this.timezone,
      staffAccess: staffAccess ?? this.staffAccess,
      expiryType: expiryType ?? this.expiryType,
      expiryValue: expiryValue ?? this.expiryValue,
      defaultTaxRate: defaultTaxRate ?? this.defaultTaxRate,
      defaultDiscountType: defaultDiscountType ?? this.defaultDiscountType,
      defaultDiscountValue: defaultDiscountValue ?? this.defaultDiscountValue,
    );
  }

  @override
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'site_title': siteTitle,
      'site_logo': siteLogo,
      'is_rtl': isRTL,
      'disable_sign_up': disableSignUp,
      'disable_forgot_password': disableForgotPassword,
      'company_name': companyName,
      'vat_registration_number': vatRegistrationNumber,
      'currency': currency,
      'currency_position': currencyPosition,
      'decimal': decimal,
      'date_format': dateFormat,
      'timezone': timezone,
      'staff_access': staffAccess,
      'expiry_type': expiryType,
      'expiry_value': expiryValue,
      'default_tax_rate': defaultTaxRate,
      'default_discount_type': defaultDiscountType,
      'default_discount_value': defaultDiscountValue,
    };
  }

  @override
  Map<String, dynamic> toFormData() {
    final map = toMap();
    return Map.fromEntries(
      map.entries.where((e) => e.value != null).map((e) => MapEntry(e.key, e.value.toString())),
    );
  }
}
