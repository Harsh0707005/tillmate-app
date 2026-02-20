/*
  Author Name: Zarif Sadman
  Company: ZS Software Studio
  Website: https://zarifprogrammer.com/
  File Name: common_data_provider
*/

import 'package:flutter/foundation.dart';
import 'package:tillmate/api/auth.dart';
import 'package:tillmate/api/client.dart';
import 'package:tillmate/models/biller.dart';
import 'package:tillmate/models/customer_group.dart';
import 'package:tillmate/models/general_setting.dart';
import 'package:tillmate/models/warehouse.dart';
import 'package:tillmate/api/get_registration_data.dart';
import 'package:tillmate/constants/keys.dart';
import 'package:tillmate/models/role.dart';
import 'package:tillmate/models/user.dart';
import 'package:tillmate/utils/create_model_from_map.dart';
import 'package:tillmate/utils/create_select_input_data.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CommonDataProvider with ChangeNotifier, DiagnosticableTreeMixin {
  List _drawer = [];
  bool _noInternet = false;
  bool _isLoading = false;
  bool _isCaching = false;
  bool _isInfiniteLoading = false;
  bool _usingDemo = false;
  String? _token;
  User? _user;
  List<Role> _roles = [];
  List<CustomerGroup> _customerGroups = [];
  List<Biller> _billers = [];
  List<Warehouse> _wareHouses = [];
  GeneralSetting? _generalSetting;

  List get drawer => _drawer;
  bool get noInternet => _noInternet;
  bool get isLoading => _isLoading;
  bool get isInfiniteLoading => _isInfiniteLoading;
  bool get usingDemo => _usingDemo;
  bool get isCaching => _isCaching;
  String? get token => _token;
  User? get user => _user;
  List<Role> get roles => _roles;
  List<CustomerGroup> get customerGroups => _customerGroups;
  List<Biller> get billers => _billers;
  List<Warehouse> get wareHouses => _wareHouses;
  GeneralSetting? get generalSetting => _generalSetting;

  List<Map<String, dynamic>> get selectRolesData => selectData<Role>(
        _roles,
      );
  List<Map<String, dynamic>> get selectBillersData => selectData<Biller>(
        _billers,
      );
  List<Map<String, dynamic>> get selectWarehousesData =>
      selectData<Warehouse>(_wareHouses);
  List<Map<String, dynamic>> get selectCustomersGroupData =>
      selectData<CustomerGroup>(_customerGroups);

  Future<void> setLoading(bool value) async {
    _isLoading = value;
    SharedPreferences prefs = await SharedPreferences.getInstance();
    if (prefs.getString(AppKeys.noInternetKey) != null) {
      if (prefs.getString(AppKeys.noInternetKey) == "true") {
        _noInternet = true;
      } else {
        _noInternet = false;
      }
    }
    notifyListeners();
  }

  Future<void> setInfiniteLoading(bool value) async {
    _isInfiniteLoading = value;
    SharedPreferences prefs = await SharedPreferences.getInstance();
    if (prefs.getString(AppKeys.noInternetKey) != null) {
      if (prefs.getString(AppKeys.noInternetKey) == "true") {
        _noInternet = true;
      } else {
        _noInternet = false;
      }
    }
    notifyListeners();
  }

  Future<void> checkInternet() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    if (prefs.getString(AppKeys.noInternetKey) != null) {
      if (prefs.getString(AppKeys.noInternetKey) == "true") {
        _noInternet = true;
      } else {
        _noInternet = false;
      }

      notifyListeners();
    }
  }

  Future<void> getData({bool isCaching = false}) async {
    try {
      if (isCaching) {
        _isLoading = false;
        _isCaching = true;
        notifyListeners();
      }

      final Map<String, dynamic> data = await getRegistrationFormData();
      _roles = createModelFromMap(
        data['roles'],
        Role.fromJson,
      );
      _customerGroups = createModelFromMap(
        data['customer_groups'],
        CustomerGroup.fromJson,
      );
      _billers = createModelFromMap(
        data['billers'],
        Biller.fromJson,
      );
      _wareHouses = createModelFromMap(
        data['warehouses'],
        Warehouse.fromJson,
      );
      _generalSetting = GeneralSetting.fromJson(data['general_settings'] ?? {});

      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString(AppKeys.loginKey);
      String apiUrl =
          prefs.getString(AppKeys.saleproInstallURL) ?? defaultApiURL;

      if (apiUrl != defaultApiURL) {
        _usingDemo = false;
      }

      if (token != null) {
        _token = token;
        print('[MOBILE APP] getData: Login token found, calling verifyToken');
        print('[MOBILE APP] getData: Token preview = ${token.substring(0, 20)}...');
        final Map<String, dynamic> data = await verifyToken(token);
        print('[MOBILE APP] getData: verifyToken response success = ${data['success']}');
        if (data['success']) {
          print('[MOBILE APP] getData: Processing successful response');
          if (data['drawer'] != null) {
            _drawer = data['drawer'];
            print('[MOBILE APP] getData: Drawer data loaded, items count = ${_drawer.length}');
          } else {
            print('[MOBILE APP] getData: ERROR - drawer data is null');
          }
          if (data['user'] != null) {
            _user = User.fromJson(data['user']);
            print('[MOBILE APP] getData: User data loaded, user ID = ${_user!.id}, name = ${_user!.name}');
          } else {
            print('[MOBILE APP] getData: ERROR - user data is null');
          }
        } else {
          print('[MOBILE APP] getData: ERROR - verifyToken returned success=false');
          print('[MOBILE APP] getData: Error data = $data');
        }
      } else {
        _token = null;
        print('[MOBILE APP] getData: No login token found in SharedPreferences');
      }
    } finally {
      notifyListeners();
    }
  }
}
