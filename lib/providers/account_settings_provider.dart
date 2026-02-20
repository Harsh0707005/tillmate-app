/*
  Account Settings Provider
  Manages state for account settings screen
*/

import 'package:flutter/foundation.dart';
import 'package:tillmate/api/account_settings.dart';
import 'package:tillmate/models/general_setting.dart';
import 'package:tillmate/models/message.dart';

class AccountSettingsProvider with ChangeNotifier, DiagnosticableTreeMixin {
  GeneralSetting? _settings;
  bool _isLoading = false;
  bool _isSaving = false;
  String? _errorMessage;
  String? _logoPath;

  GeneralSetting? get settings => _settings;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;
  String? get logoPath => _logoPath;

  /// Load account settings from API
  Future<void> loadSettings() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final settings = await AccountSettingsAPI.getAccountSettings();
      if (settings != null) {
        _settings = settings;
        _errorMessage = null;
      } else {
        _errorMessage = 'Failed to load settings';
      }
    } catch (e) {
      _errorMessage = 'Error loading settings: $e';
      print('[AccountSettingsProvider] Error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Update settings locally (without saving to backend)
  void updateSettings(GeneralSetting newSettings) {
    _settings = newSettings;
    notifyListeners();
  }

  /// Set logo path for upload
  void setLogoPath(String? path) {
    _logoPath = path;
    notifyListeners();
  }

  /// Save settings to backend
  Future<Message> saveSettings() async {
    if (_settings == null) {
      return Message(
        success: false,
        message: 'No settings to save',
        invalidToken: false,
      );
    }

    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await AccountSettingsAPI.saveAccountSettings(
        settings: _settings!,
        logoPath: _logoPath,
      );

      if (result.success) {
        _errorMessage = null;
        _logoPath = null; // Clear logo path after successful upload
      } else {
        _errorMessage = result.message;
      }

      return result;
    } catch (e) {
      _errorMessage = 'Error saving settings: $e';
      print('[AccountSettingsProvider] Error: $e');
      return Message(
        success: false,
        message: _errorMessage!,
        invalidToken: false,
      );
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  /// Update a specific field in settings
  void updateField<T>(String field, T value) {
    if (_settings == null) return;

    switch (field) {
      case 'siteTitle':
        _settings = _settings!.copyWith(siteTitle: value as String?);
        break;
      case 'companyName':
        _settings = _settings!.copyWith(companyName: value as String?);
        break;
      case 'vatRegistrationNumber':
        _settings = _settings!.copyWith(vatRegistrationNumber: value as String?);
        break;
      case 'currency':
        _settings = _settings!.copyWith(currency: value as String?);
        break;
      case 'currencyPosition':
        _settings = _settings!.copyWith(currencyPosition: value as String?);
        break;
      case 'decimal':
        _settings = _settings!.copyWith(decimal: value as int?);
        break;
      case 'dateFormat':
        _settings = _settings!.copyWith(dateFormat: value as String?);
        break;
      case 'timezone':
        _settings = _settings!.copyWith(timezone: value as String?);
        break;
      case 'staffAccess':
        _settings = _settings!.copyWith(staffAccess: value as String?);
        break;
      case 'expiryType':
        _settings = _settings!.copyWith(expiryType: value as String?);
        break;
      case 'expiryValue':
        _settings = _settings!.copyWith(expiryValue: value as String?);
        break;
      case 'defaultTaxRate':
        _settings = _settings!.copyWith(defaultTaxRate: value as double?);
        break;
      case 'defaultDiscountType':
        _settings = _settings!.copyWith(defaultDiscountType: value as String?);
        break;
      case 'defaultDiscountValue':
        _settings = _settings!.copyWith(defaultDiscountValue: value as double?);
        break;
    }
    notifyListeners();
  }

  /// Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<GeneralSetting?>('settings', _settings));
    properties.add(FlagProperty('isLoading', value: _isLoading, ifTrue: 'loading'));
    properties.add(FlagProperty('isSaving', value: _isSaving, ifTrue: 'saving'));
    properties.add(StringProperty('errorMessage', _errorMessage));
  }
}
