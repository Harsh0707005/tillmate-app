/*
  Step-based Add Product modal matching web flow:
  1. About the Product
  2. Product Groupings
  3. Price And Tax
*/

import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:tillmate/api/client.dart';
import 'package:tillmate/constants/keys.dart';
import 'package:tillmate/constants/spacing.dart';
import 'package:tillmate/models/message.dart';
import 'package:tillmate/providers/common_data_provider.dart';
import 'package:tillmate/utils/create_select_input_data.dart';
import 'package:tillmate/widgets/checkbox.dart';
import 'package:tillmate/widgets/input.dart';
import 'package:tillmate/widgets/toast_overlay.dart';
import 'package:tillmate/widgets/select.dart';
import 'package:shared_preferences/shared_preferences.dart';

void _showModalLoading(BuildContext context) {
  showDialog(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.black26,
    builder: (_) => PopScope(
      canPop: false,
      child: Center(
        child: Material(
          borderRadius: BorderRadius.circular(12),
          elevation: 4,
          color: Theme.of(context).colorScheme.surface,
          child: const Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 32,
                  height: 32,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                SizedBox(height: 12),
                Text('Please wait...', style: TextStyle(fontSize: 12)),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

void _hideModalLoading(BuildContext context) {
  if (context.mounted && Navigator.canPop(context)) {
    Navigator.of(context, rootNavigator: false).pop();
  }
}

/// Pops the Add Product dialog using root navigator so it closes reliably.
void _closeModal(BuildContext context) {
  if (!context.mounted) return;
  Navigator.of(context, rootNavigator: true).pop();
}

/// Step titles matching web Add Product modal (4 steps).
const List<String> _stepTitles = [
  'About the Product',
  'Product Groupings',
  'Price And Tax',
  'Advanced Options',
];

/// Field names per step (order preserved) - exactly as web.
const List<List<String>> _stepFieldNames = [
  ['type', 'name', 'code', 'barcode_symbology', 'product_details'],
  ['category_id', 'brand_id', 'unit_id'],
  ['cost', 'price', 'wholesale_price', 'daily_sale_objective', 'qty', 'alert_quantity', 'tax_id', 'tax_method'],
  ['warranty', 'warranty_type', 'featured', 'is_embeded', 'is_imei'],
];

class AddProductStepModal extends StatefulWidget {
  final VoidCallback? onSuccess;
  /// When set, modal opens in edit mode: fetches product and submits PUT.
  final dynamic productId;

  const AddProductStepModal({super.key, this.onSuccess, this.productId});

  @override
  State<AddProductStepModal> createState() => _AddProductStepModalState();
}

class _AddProductStepModalState extends State<AddProductStepModal> {
  Map<String, dynamic>? _schema;
  final Map<String, dynamic> _formData = {};
  final Map<String, TextEditingController> _controllers = {};
  int _currentStep = 0;
  String? _loadError;
  String? _productImagePath;
  final ImagePicker _imagePicker = ImagePicker();

  static const String _createFormUrl = 'products/create-form';
  static const String _submitUrl = 'products';
  static const String _gencodeUrl = 'products/gencode';

  bool get _isEditMode => widget.productId != null;
  String get _editProductId => widget.productId.toString();

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  List<Map<String, dynamic>> _getFieldsForStep(int stepIndex) {
    if (_schema == null || _schema!['fields'] == null) return [];
    final all = List<Map<String, dynamic>>.from(
      (_schema!['fields'] as List).map((e) => Map<String, dynamic>.from(e as Map)),
    );
    final names = _stepFieldNames[stepIndex];
    return all.where((f) => names.contains(f['name']?.toString())).toList();
  }

  void _initFieldData(Map<String, dynamic> field) {
    final name = field['name']?.toString();
    if (name == null) return;
    if (_formData.containsKey(name)) return;
    final type = field['type']?.toString();
    final v = field['value'];
    if (type == 'checkbox') {
      _formData[name] = v == true || v == 1 || v == '1' ? 1 : 0;
      return;
    }
    if (v == null) {
      _formData[name] = null;
      return;
    }
    _formData[name] = v is String ? v : v.toString();
  }

  Future<void> _fetchSchema() async {
    final prefs = await SharedPreferences.getInstance();
    final serverUrl = prefs.getString(AppKeys.saleproInstallURL) ?? defaultApiURL;
    final spToken = prefs.getString(AppKeys.saleproSetupToken) ?? '';
    final path = _isEditMode ? 'products/${_editProductId}' : _createFormUrl;
    String pathNorm = path.startsWith('/api/') ? path.substring(4) : path;
    if (pathNorm.startsWith('api/')) pathNorm = pathNorm.substring(3);
    final base = serverUrl.endsWith('/') ? serverUrl : '$serverUrl/';
    final uri = Uri.parse('$base$pathNorm?token=$spToken');
    final token = prefs.getString(AppKeys.loginKey) ?? '';

    try {
      final response = await http.get(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );
      if (!mounted) return;
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        final fields = json['fields'] as List<dynamic>? ?? [];
        for (final f in fields) {
          if (f is Map<String, dynamic>) _initFieldData(f);
        }
        setState(() {
          _schema = json;
          _loadError = null;
        });
      } else {
        setState(() {
          _loadError = _isEditMode ? 'Product not found' : 'Failed to load form';
        });
      }
    } on SocketException catch (_) {
      if (!mounted) return;
      setState(() {
        _loadError = 'You are currently offline';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loadError = 'Something went wrong';
      });
    }
  }

  TextInputType _keyboardType(String? type) {
    switch (type) {
      case 'number':
        return TextInputType.number;
      default:
        return TextInputType.text;
    }
  }

  Future<void> _generateCode() async {
    final prefs = await SharedPreferences.getInstance();
    final serverUrl = prefs.getString(AppKeys.saleproInstallURL) ?? defaultApiURL;
    final spToken = prefs.getString(AppKeys.saleproSetupToken) ?? '';
    String path = _gencodeUrl;
    if (path.startsWith('/api/')) path = path.substring(4);
    if (path.startsWith('api/')) path = path.substring(3);
    final base = serverUrl.endsWith('/') ? serverUrl : '$serverUrl/';
    final uri = Uri.parse('$base$path?token=$spToken');
    final token = prefs.getString(AppKeys.loginKey) ?? '';

    try {
      final response = await http.get(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );
      if (!mounted) return;
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>?;
        final code = json?['code']?.toString();
        if (code != null && code.isNotEmpty) {
          _controllers['code']?.text = code;
          _formData['code'] = code;
          setState(() {});
        }
      }
    } catch (_) {}
  }

  Widget _buildField(Map<String, dynamic> field) {
    final name = field['name']?.toString() ?? '';
    final type = field['type']?.toString() ?? 'text';
    final label = field['label']?.toString() ?? name;

    // Product Code with Generate button (match web)
    if (name == 'code') {
      final controller = _controllers.putIfAbsent(
        name,
        () {
          final c = TextEditingController(
            text: field['value']?.toString() ?? '',
          );
          c.addListener(() {
            if (_formData[name] != c.text) {
              _formData[name] = c.text;
              if (mounted) setState(() {});
            }
          });
          return c;
        },
      );
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: AppInput(
              hintText: label,
              controller: controller,
              keyboardType: TextInputType.text,
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            onPressed: _generateCode,
            icon: const Icon(Icons.refresh),
            tooltip: 'Generate code',
            style: IconButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
            ),
          ),
        ],
      );
    }

    if (type == 'checkbox') {
      final value = _formData[name] == true ||
          _formData[name] == 1 ||
          _formData[name] == '1';
      final description = field['description']?.toString();
      return AppCheckBox(
        hintText: label,
        value: value,
        info: description,
        showInfoIcon: false,
        onChanged: (v) {
          setState(() {
            _formData[name] = (v == true) ? 1 : 0;
          });
        },
      );
    }

    if (type == 'select') {
      if (_formData[name] == null && field['value'] != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            setState(() {
              _formData[name] = field['value'].toString();
            });
          }
        });
      }
      return AppSelect(
        hintText: label,
        value: _formData[name]?.toString(),
        items: selectDataFromBody(
          (field['options'] as List?) ?? [],
          logicField: 'logics',
        ),
        onChange: (value) {
          setState(() {
            _formData[name] = value;
          });
        },
        errorLine: null,
      );
    }

    final controller = _controllers.putIfAbsent(
      name,
      () {
        final c = TextEditingController(
          text: field['value']?.toString() ?? '',
        );
        c.addListener(() {
          if (_formData[name] != c.text) {
            _formData[name] = c.text;
            if (mounted) setState(() {});
          }
        });
        return c;
      },
    );
    final isMultiline = field['multiline'] == true;
    return AppInput(
      hintText: label,
      controller: controller,
      keyboardType: _keyboardType(field['keyboard_type']?.toString()),
      multiline: isMultiline,
    );
  }

  Future<void> _pickProductImage() async {
    try {
      final XFile? image = await _imagePicker.pickImage(source: ImageSource.gallery);
      if (image != null && mounted) {
        setState(() => _productImagePath = image.path);
      }
    } catch (e) {
      if (mounted) showErrorToast(context, 'Failed to pick image: $e');
    }
  }

  Widget _buildProductImageSection() {
    final hasImage = _productImagePath != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Product image',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: hasImage ? null : _pickProductImage,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Theme.of(context).colorScheme.outlineVariant,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: hasImage
                ? Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.file(
                        File(_productImagePath!),
                        fit: BoxFit.cover,
                      ),
                      Positioned(
                        top: 4,
                        right: 4,
                        child: Material(
                          color: Colors.black54,
                          shape: const CircleBorder(),
                          child: IconButton(
                            icon: const Icon(Icons.close, color: Colors.white, size: 20),
                            onPressed: () => setState(() => _productImagePath = null),
                            padding: const EdgeInsets.all(4),
                            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                          ),
                        ),
                      ),
                    ],
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.add_photo_alternate_outlined,
                        size: 40,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Add photo',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                      ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }

  /// Required field keys per step (for Continue button validation).
  static const List<List<String>> _requiredByStep = [
    ['name', 'code', 'barcode_symbology'],
    ['category_id', 'brand_id', 'unit_id'],
    ['cost', 'price', 'qty'],
    [], // step 4: no required
  ];

  /// Validates current step only. Returns error message if invalid, null if valid.
  String? _validateCurrentStep() {
    if (_currentStep >= _requiredByStep.length) return null;
    final required = _requiredByStep[_currentStep];
    for (final key in required) {
      final v = _formData[key]?.toString().trim();
      if (v == null || v.isEmpty) return _requiredFieldMessage(key);
    }
    return null;
  }

  /// Returns first step index that has a missing required field; null if all valid.
  int? _validateRequiredFields() {
    final required = {
      'name': 0,
      'code': 0,
      'barcode_symbology': 0,
      'category_id': 1,
      'brand_id': 1,
      'unit_id': 1,
      'cost': 2,
      'price': 2,
      'qty': 2,
    };
    for (final e in required.entries) {
      final v = _formData[e.key]?.toString().trim();
      if (v == null || v.isEmpty) return e.value;
    }
    return null;
  }

  String _requiredFieldMessage(String key) {
    const messages = {
      'name': 'Product name is required',
      'code': 'Product code is required',
      'barcode_symbology': 'Barcode symbology is required',
      'category_id': 'Category is required',
      'brand_id': 'Brand is required',
      'unit_id': 'Product unit is required',
      'cost': 'Product cost is required',
      'price': 'Product price is required',
      'qty': 'Quantity is required',
    };
    return messages[key] ?? 'This field is required';
  }

  Future<void> _submit() async {
    // Sync controllers to formData before validation
    for (final e in _controllers.entries) {
      _formData[e.key] = e.value.text;
    }

    final invalidStep = _validateRequiredFields();
    if (invalidStep != null) {
      final key = _stepFieldNames[invalidStep].firstWhere(
        (k) {
          final v = _formData[k]?.toString().trim();
          return v == null || v.isEmpty;
        },
        orElse: () => 'name',
      );
      showErrorToast(context, _requiredFieldMessage(key));
      setState(() => _currentStep = invalidStep);
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    final serverUrl = prefs.getString(AppKeys.saleproInstallURL) ?? defaultApiURL;
    final spToken = prefs.getString(AppKeys.saleproSetupToken) ?? '';
    String path = _isEditMode ? 'products/$_editProductId' : _submitUrl;
    if (path.startsWith('/api/')) path = path.substring(4);
    if (path.startsWith('api/')) path = path.substring(3);
    final base = serverUrl.endsWith('/') ? serverUrl : '$serverUrl/';
    final url = Uri.parse('$base$path?token=$spToken');
    final token = context.read<CommonDataProvider>().token ?? prefs.getString(AppKeys.loginKey) ?? '';

    // Sync all controllers to formData
    for (final e in _controllers.entries) {
      _formData[e.key] = e.value.text;
    }

    // Prepare data payload
    const allowedKeys = [
      'name', 'code', 'type', 'barcode_symbology', 'brand_id', 'category_id', 'unit_id',
      'cost', 'price', 'wholesale_price', 'daily_sale_objective', 'qty', 'alert_quantity',
      'tax_id', 'tax_method', 'product_details', 'warranty', 'warranty_type',
      'featured', 'is_embeded', 'is_imei',
    ];
    const checkboxKeys = ['featured', 'is_embeded', 'is_imei'];
    final data = <String, dynamic>{};
    for (final key in allowedKeys) {
      if (!_formData.containsKey(key)) continue;
      var v = _formData[key];
      if (checkboxKeys.contains(key)) {
        data[key] = (v == true || v == 1 || v == '1') ? 1 : 0;
        continue;
      }
      if (v == null || v == '') {
        if (key == 'name' || key == 'code' || key == 'barcode_symbology') {
          data[key] = v?.toString() ?? '';
        } else {
          data[key] = null;
        }
      } else if (v is num) {
        data[key] = v;
      } else {
        data[key] = v.toString();
      }
    }

    _showModalLoading(context);
    try {
      final http.Response response;
      final hasImage = _productImagePath != null && File(_productImagePath!).existsSync();
      if (hasImage) {
        final method = _isEditMode ? 'PUT' : 'POST';
        final request = http.MultipartRequest(method, url);
        request.headers['Accept'] = 'application/json';
        request.headers['Authorization'] = 'Bearer $token';
        for (final e in data.entries) {
          request.fields[e.key] = e.value?.toString() ?? '';
        }
        request.files.add(
          await http.MultipartFile.fromPath('image', _productImagePath!),
        );
        final streamed = await request.send().timeout(const Duration(seconds: 30));
        response = await http.Response.fromStream(streamed);
      } else {
        if (_isEditMode) {
          response = await http
              .put(
                url,
                headers: {
                  'Content-Type': 'application/json',
                  'Accept': 'application/json',
                  'Authorization': 'Bearer $token',
                },
                body: jsonEncode(data),
              )
              .timeout(const Duration(seconds: 30));
        } else {
          response = await http
              .post(
                url,
                headers: {
                  'Content-Type': 'application/json',
                  'Accept': 'application/json',
                  'Authorization': 'Bearer $token',
                },
                body: jsonEncode(data),
              )
              .timeout(const Duration(seconds: 30));
        }
      }

      if (!mounted) return;

      final message = Message.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
      if (message.success) {
        await context.read<CommonDataProvider>().getData();
        if (!mounted) return;
      }

      _hideModalLoading(context);
      if (!mounted) return;

      if (message.success) {
        showSuccessToast(context, message.message);
        await Future.delayed(const Duration(milliseconds: 400));
        if (!mounted) return;
        _closeModal(context);
        widget.onSuccess?.call();
      } else {
        showErrorToast(context, message.message);
      }
    } on SocketException catch (_) {
      if (!mounted) return;
      _hideModalLoading(context);
      showErrorToast(context, 'You are currently offline');
    } catch (e) {
      if (!mounted) return;
      _hideModalLoading(context);
      showErrorToast(context, 'Request failed: ${e.toString()}');
    }
  }

  @override
  void initState() {
    super.initState();
    _fetchSchema();
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final isSmallScreen = screenSize.width < 600;

    if (_loadError != null) {
      return PopScope(
        canPop: true,
        onPopInvokedWithResult: (didPop, result) {
          if (!didPop) _closeModal(context);
        },
        child: Dialog(
          backgroundColor: Colors.transparent,
          child: Center(
            child: Container(
              constraints: BoxConstraints(
                maxWidth: isSmallScreen ? screenSize.width * 0.9 : 400,
              ),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(16),
              ),
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.error_outline, color: Colors.red, size: 48),
                  const SizedBox(height: 16),
                  Text(
                    _loadError!,
                    style: const TextStyle(color: Colors.red, fontSize: 16),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      TextButton(
                        onPressed: () => _closeModal(context),
                        child: const Text('Close'),
                      ),
                      const SizedBox(width: 16),
                      FilledButton(
                        onPressed: () {
                          setState(() => _loadError = null);
                          _fetchSchema();
                        },
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    if (_schema == null) {
      return PopScope(
        canPop: false,
        child: Dialog(
          backgroundColor: Colors.transparent,
          child: Center(
            child: Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(
                    'Loading form...',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final stepFields = _getFieldsForStep(_currentStep);
    final isFirst = _currentStep == 0;
    final isLast = _currentStep == (_stepTitles.length - 1);

    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _closeModal(context);
      },
      child: Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.symmetric(
          horizontal: isSmallScreen ? 16 : 40,
          vertical: 24,
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Tap outside to close
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: () => _closeModal(context),
                child: const SizedBox.expand(),
              ),
            ),
            // Dialog content (tap does not close)
            GestureDetector(
              onTap: () {}, // absorb tap so it doesn't reach the barrier layer
              child: Material(
                color: Colors.transparent,
                child: Container(
                  constraints: BoxConstraints(
                    maxWidth: isSmallScreen ? screenSize.width : 500,
                    maxHeight: screenSize.height * 0.9,
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Header
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surfaceContainerHighest,
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(16),
                            topRight: Radius.circular(16),
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                (_isEditMode ? 'Edit Product' : 'Add New Product'),
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close),
                              onPressed: () => _closeModal(context),
                              tooltip: 'Close',
                            ),
                          ],
                        ),
                      ),
                      // Step Indicator
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                        child: _buildStepIndicator(),
                      ),
                      const Divider(height: 1),
                      // Form Fields
                      Flexible(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (_currentStep == 0) ...[
                                _buildProductImageSection(),
                                const SizedBox(height: 16),
                              ],
                              ...stepFields
                                  .map((f) => Padding(
                                        padding: const EdgeInsets.only(bottom: 16),
                                        child: _buildField(f),
                                      )),
                            ],
                          ),
                        ),
                      ),
                      // Footer
                      const Divider(height: 1),
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            if (!isFirst)
                              OutlinedButton.icon(
                                onPressed: () {
                                  setState(() {
                                    _currentStep--;
                                  });
                                },
                                icon: const Icon(Icons.arrow_back, size: 18),
                                label: const Text('Back'),
                              )
                            else
                              const SizedBox.shrink(),
                            if (isLast)
                              FilledButton.icon(
                                onPressed: _submit,
                                icon: const Icon(Icons.check, size: 18),
                                label: const Text('Submit'),
                              )
                            else
                              FilledButton.icon(
                                onPressed: () {
                                  for (final e in _controllers.entries) {
                                    _formData[e.key] = e.value.text;
                                  }
                                  final err = _validateCurrentStep();
                                  if (err != null) {
                                    showErrorToast(context, err);
                                    return;
                                  }
                                  setState(() {
                                    _currentStep++;
                                  });
                                },
                                label: const Text('Continue'),
                                icon: const Icon(Icons.arrow_forward, size: 18),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepIndicator() {
    final totalSteps = _stepTitles.length;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Progress bar with step numbers
        Row(
          children: List.generate(totalSteps, (i) {
            final active = i == _currentStep;
            final done = i < _currentStep;
            final isLast = i == (totalSteps - 1);
            return Expanded(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Connector line before (except for first step)
                  if (i > 0)
                    Expanded(
                      child: Container(
                        height: 2,
                        decoration: BoxDecoration(
                          color: done
                              ? Theme.of(context).colorScheme.primary
                              : Theme.of(context).colorScheme.outlineVariant,
                          borderRadius: BorderRadius.circular(1),
                        ),
                      ),
                    ),
                  // Step circle
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: done || active
                          ? Theme.of(context).colorScheme.primary
                          : Theme.of(context).colorScheme.surfaceContainerHighest,
                      border: Border.all(
                        color: done || active
                            ? Theme.of(context).colorScheme.primary
                            : Theme.of(context).colorScheme.outlineVariant,
                        width: 2,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: done
                        ? Icon(
                            Icons.check,
                            size: 18,
                            color: Theme.of(context).colorScheme.onPrimary,
                          )
                        : Text(
                            '${i + 1}',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: active
                                  ? Theme.of(context).colorScheme.onPrimary
                                  : Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                          ),
                  ),
                  // Connector line after (except for last step)
                  if (!isLast)
                    Expanded(
                      child: Container(
                        height: 2,
                        decoration: BoxDecoration(
                          color: done
                              ? Theme.of(context).colorScheme.primary
                              : Theme.of(context).colorScheme.outlineVariant,
                          borderRadius: BorderRadius.circular(1),
                        ),
                      ),
                    ),
                ],
              ),
            );
          }),
        ),
        const SizedBox(height: 12),
        // Current step title
        Text(
          _stepTitles[_currentStep],
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
