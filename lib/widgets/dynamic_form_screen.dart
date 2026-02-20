/*
  Author Name: Zarif Sadman
  Company: ZS Software Studio
  Website: https://zarifprogrammer.com/
  File Name: dynamic_form_screen.dart
*/

import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:heroicons/heroicons.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:quill_html_editor_v2/quill_html_editor_v2.dart';
import 'package:tillmate/api/client.dart';
import 'package:tillmate/constants/colors.dart';
import 'package:tillmate/constants/keys.dart';
import 'package:tillmate/constants/nav_links.dart';
import 'package:tillmate/constants/spacing.dart';
import 'package:tillmate/models/message.dart';
import 'package:tillmate/models/nav_link.dart';
import 'package:tillmate/providers/common_data_provider.dart';
import 'package:tillmate/providers/debug_provider.dart';
import 'package:tillmate/providers/theme_provider.dart';
import 'package:tillmate/utils/control_loading.dart';
import 'package:tillmate/utils/create_select_input_data.dart';
import 'package:tillmate/utils/formula_evaluator.dart';
import 'package:tillmate/utils/get_nav_link.dart';
import 'package:tillmate/utils/get_screensize.dart';
import 'package:tillmate/utils/get_theme_color.dart';
import 'package:tillmate/utils/is_dark.dart';
import 'package:tillmate/utils/show_success_snack_bar.dart';
import 'package:tillmate/widgets/button.dart';
import 'package:tillmate/widgets/checkbox.dart';
import 'package:tillmate/widgets/date_picker.dart';
import 'package:tillmate/widgets/date_range_picker.dart';
import 'package:tillmate/widgets/editor.dart';
import 'package:tillmate/widgets/file_picker.dart';
import 'package:tillmate/widgets/form.dart';
import 'package:tillmate/widgets/form_screen.dart';
import 'package:tillmate/widgets/import_data.dart';
import 'package:tillmate/widgets/input.dart';
import 'package:tillmate/widgets/input.dart' as input;
import 'package:tillmate/widgets/select.dart';
import 'package:tillmate/widgets/table_generator.dart';
import 'package:tillmate/widgets/tags_input.dart';
import 'package:tillmate/widgets/time_picker.dart';
import 'package:tillmate/widgets/variant_generator.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Shows a small popup modal with a loading indicator (no full-screen overlay).
void _showModalLoading(BuildContext context) {
  showDialog(
    context: context,
    useRootNavigator: true,
    barrierDismissible: false,
    barrierColor: Colors.black26,
    builder: (_) => Center(
      child: Material(
        borderRadius: BorderRadius.circular(12),
        elevation: 4,
        color: Theme.of(context).colorScheme.surface,
        child: const Padding(
          padding: EdgeInsets.all(24),
          child: SizedBox(
            width: 32,
            height: 32,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      ),
    ),
  );
}

void _hideModalLoading(BuildContext context) {
  if (!context.mounted) return;
  final nav = Navigator.of(context, rootNavigator: true);
  if (nav.canPop()) {
    nav.pop();
  }
}

class DynamicFormScreen extends StatefulWidget {
  final String? title;
  final String? jsonString;
  final String? apiUrl;
  final Widget? redirectScreen;
  final bool isModal;

  const DynamicFormScreen({
    super.key,
    this.jsonString,
    this.redirectScreen,
    this.apiUrl,
    this.title,
    this.isModal = false,
  });

  @override
  State<DynamicFormScreen> createState() => _DynamicFormScreenState();
}

class _DynamicFormScreenState extends State<DynamicFormScreen> {
  Map<String, dynamic>? formSchema;
  Map<String, dynamic> formData = {};
  final Map<String, TextEditingController> controllers = {};
  final Map<String, List<String>> images = {};
  final Map<String, QuillEditorController> editorControllers = {};
  final Map<String, DateTime?> selectedDates =
      {}; // Track actual selected dates
  final Map<String, String?> selectedTimes = {}; // Track actual selected times
  final Map<String, Map<String, DateTime>?> selectedDateRanges =
      {}; // Track selected date ranges
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  List<int> groupIndexes = [];
  Message? message;
  bool _isFetchingForm = false;
  int _activeStep = 0;

  @override
  void dispose() {
    // Dispose all TextEditingControllers
    for (final controller in controllers.values) {
      controller.dispose();
    }

    // Dispose all QuillEditorControllers
    for (final editorController in editorControllers.values) {
      editorController.dispose();
    }

    super.dispose();
  }

  Future<void> fetchForm({bool repeat = false}) async {
    if (widget.apiUrl != null) {
      if (mounted) {
        setState(() {
          _isFetchingForm = true;
        });
      }
      context.read<CommonDataProvider>().getData();
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      String serverUrl =
          prefs.getString(AppKeys.saleproInstallURL) ?? defaultApiURL;
      String spToken = prefs.getString(AppKeys.saleproSetupToken) ?? "";
      String token = prefs.getString(AppKeys.loginKey) ?? "";

      try {
        // CACHE DISABLED - Always fetch fresh data
        // if (!repeat) {
        //   if (prefs.getString(widget.apiUrl!) != null &&
        //       prefs.getString(widget.apiUrl!)!.isNotEmpty) {
        //     Loading.stop(context);
        //     formSchema = jsonDecode(prefs.getString(widget.apiUrl!)!);
        //     setState(() {});
        //   }
        // }

        String cleanApiUrl = widget.apiUrl.toString().split('?')[0];
        if (cleanApiUrl.startsWith('/api/')) {
          cleanApiUrl = cleanApiUrl.substring(4);
        } else if (cleanApiUrl.startsWith('api/')) {
          cleanApiUrl = cleanApiUrl.substring(3);
        }
        // Prevent double slashes like ".../api//purchase/create-form"
        if (cleanApiUrl.startsWith('/')) {
          cleanApiUrl = cleanApiUrl.substring(1);
        }
        // Ensure slash between base URL and path (e.g. https://x.com/api + / + products/123)
        final baseUrl = serverUrl.endsWith('/') ? serverUrl : '$serverUrl/';
        final uri = Uri.parse(
            "$baseUrl$cleanApiUrl?token=$spToken${widget.apiUrl.toString().split('?').length > 1 ? "&${widget.apiUrl.toString().split('?')[1]}" : ""}");

        // Start timing for debug logging
        final startTime = DateTime.now();

        // Log the request
        String? requestId;
        if (mounted) {
          requestId = context.read<DebugProvider>().logRequest(
            method: 'GET',
            url: uri.toString(),
            headers: {
              'Authorization': 'Bearer $token',
              'Accept': 'application/json',
            },
          );
        }

        final response = await http.get(
          uri,
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json'
          },
        ).timeout(
          const Duration(seconds: 30),
          onTimeout: () {
            throw Exception('Request timed out. Please check your connection.');
          },
        );

        // Calculate duration
        final duration = DateTime.now().difference(startTime);

        // Log the response
        if (mounted && requestId != null) {
          context.read<DebugProvider>().logResponse(
                id: requestId,
                statusCode: response.statusCode,
                responseBody: response.body,
                duration: duration,
              );
        }

        prefs.setString(AppKeys.noInternetKey, "false");
        await context.read<CommonDataProvider>().checkInternet();

        if (response.statusCode == 200) {
          try {
            final decoded = jsonDecode(response.body);
            if (decoded is Map<String, dynamic> && decoded['fields'] != null) {
              setState(() {
                formSchema = decoded;
                _initializeFormData();
              });
            } else {
              showSnackBar(
                'Invalid form data from server',
                context,
                type: 'error',
              );
            }
          } catch (_) {
            showSnackBar(
              'Could not load form. Invalid response.',
              context,
              type: 'error',
            );
          }
        } else {
          try {
            message = Message.fromJson(jsonDecode(response.body));
            showSnackBar(message?.message, context, type: "error");
            context
                .read<ThemeProvider>()
                .changeDebugBar(message?.debugBar ?? false);
          } catch (_) {
            showSnackBar(
              'Server error: ${response.statusCode}',
              context,
              type: 'error',
            );
          }
        }
      } on SocketException catch (_) {
        if (prefs.getString(widget.apiUrl!) != null &&
            prefs.getString(widget.apiUrl!)!.isNotEmpty) {
          setState(() {
            formSchema = jsonDecode(prefs.getString(widget.apiUrl!)!);
          });
          prefs.setString(AppKeys.noInternetKey, "true");
          await context.read<CommonDataProvider>().checkInternet();
        } else {
          prefs.setString(AppKeys.noInternetKey, "true");
          await context.read<CommonDataProvider>().checkInternet();
          showSnackBar(
              "You are currently in offline mode and this page is not available in offline mode...",
              context,
              type: "error");
        }
      } catch (e) {
        showSnackBar("Something went wrong: $e", context, type: "error");
      } finally {
        if (mounted) {
          setState(() {
            _isFetchingForm = false;
          });
        }
      }
    }
  }

  @override
  void initState() {
    super.initState();
    if (widget.jsonString != null) {
      formSchema = jsonDecode(widget.jsonString!);
      _initializeFormData();
    } else {
      fetchForm();
    }
  }

  void _initializeFormData() {
    if (formSchema == null || formSchema!['fields'] == null) return;

    // Pre-initialize all form data to avoid setState during build
    for (var field in formSchema!['fields']) {
      _initializeFieldData(field);
    }
    
    // Evaluate formulas for initial state
    _evaluateFormulas();
  }

  void _evaluateFormulas() {
    if (formSchema == null || formSchema!['fields'] == null) return;

    bool changed = false;
    for (var field in formSchema!['fields']) {
      if (field['formula'] != null && field['name'] != null) {
        final formula = field['formula'].toString();
        final name = field['name'].toString();
        
        // Don't evaluate aggregate formulas here, they are handled by table_generator
        if (!FormulaEvaluator.hasAggregateFunction(formula)) {
          final result = FormulaEvaluator.evaluateFormula(formula, formData);
          if (formData[name] != result.toString()) {
            formData[name] = result.toString();
            if (controllers.containsKey(name)) {
              controllers[name]!.text = result.toString();
            }
            changed = true;
          }
        }
      }
    }
    
    if (changed) {
      setState(() {});
    }
  }

  void _initializeFieldData(Map<String, dynamic> field) {
    if (field['name'] == null) return;

    final fieldName = field['name'];

    // Handle different field types
    switch (field['type']) {
      case 'checkbox':
        // Always ensure checkbox has a boolean value
        if (formData[fieldName] == null) {
          var value = field['value'];
          // Convert various truthy values to boolean
          if (value == true || value == 1 || value == '1' || value == 'true') {
            formData[fieldName] = true;
          } else if (value == false ||
              value == 0 ||
              value == '0' ||
              value == 'false') {
            formData[fieldName] = false;
          } else {
            formData[fieldName] = false; // Default to false
          }
        }
        break;

      case 'tags':
        if (formData[fieldName] == null) {
          formData[fieldName] = field['value'] is List
              ? List<String>.from(field['value'])
              : <String>[];
        }
        break;

      case 'file':
        if (images[fieldName] == null) {
          images[fieldName] = [];
        }
        break;

      case 'hidden':
        formData[fieldName] = field['value'];
        break;

      case 'group':
        // Recursively initialize group items
        if (field['items'] != null) {
          for (var item in field['items']) {
            _initializeFieldData(item);
          }
        }
        break;
    }
  }

  bool logicBuilder(dynamic field, dynamic Function(dynamic logic) item) {
    bool isFirst = true;

    if (field['logics'] == null || field['logics'].isEmpty) {
      return true;
    }
    for (var logic in field['logics']) {
      if (logic['field'] == null || logic['values'] == null) continue;

      // Get the value from formData, handle null case
      var fieldValue = item(logic);

      // Check if the field value matches any of the expected values
      // Handle null values properly
      if (logic['values'].contains(fieldValue)) {
        isFirst = true;
      } else {
        isFirst = false;
        break;
      }
    }

    return isFirst;
  }

  CrossFadeState generateCrossFadeState(dynamic field) {
    bool isFirst = logicBuilder(
      field,
      (logic) => formData[logic['field']],
    );
    return isFirst ? CrossFadeState.showFirst : CrossFadeState.showSecond;
  }

  TextInputType parseKeyboardType(String? type) {
    switch (type) {
      case "number":
        return TextInputType.number;
      case "email":
        return TextInputType.emailAddress;
      case "phone":
        return TextInputType.phone;
      case "multiline":
        return TextInputType.multiline;
      case "datetime":
        return TextInputType.datetime;
      case "url":
        return TextInputType.url;
      default:
        return TextInputType.text;
    }
  }

  /// Build dynamic field with your custom widgets
  Widget generateField(Map<String, dynamic> field) {
    switch (field['type']) {
      case 'text':
        final controller = controllers.putIfAbsent(
            field['name'],
            () {
              final c = TextEditingController(text: field['value']?.toString() ?? "");
              c.addListener(() {
                if (formData[field['name']] != c.text) {
                  formData[field['name']] = c.text;
                  _evaluateFormulas();
                }
              });
              return c;
            });
        return AppInput(
          hintText: field['label'],
          placeholder: field['placeholder'],
          controller: controller,
          errorLine: message?.errors?[field['name']],
          keyboardType: parseKeyboardType(field['keyboard_type']),
          info: field['info'],
          showInfoIcon: field['show_info_icon'] ?? false,
          fancy: field['fancy'] ?? false,
          multiline: field['multiline'] ?? false,
          readOnly: field['readonly'] ?? false,
          screenToOpenOnSuffixTap: field['action'] != null
              ? customScreens[field['action']]
              : field['new_screen'] != null
                  ? DynamicFormScreen(
                      apiUrl: field['new_screen'],
                    )
                  : null,
        );

      case 'datagenerator':
        final controller = controllers.putIfAbsent(
            field['name'],
            () {
              final c = TextEditingController(text: field['value']?.toString() ?? "");
              c.addListener(() {
                if (formData[field['name']] != c.text) {
                  formData[field['name']] = c.text;
                  _evaluateFormulas();
                }
              });
              return c;
            });
        return AppInput(
          hintText: field['label'],
          placeholder: field['placeholder'],
          controller: controller,
          errorLine: message?.errors?[field['name']],
          keyboardType: parseKeyboardType(field['keyboard_type']),
          info: field['info'],
          showInfoIcon: field['show_info_icon'] ?? false,
          fancy: field['fancy'] ?? false,
          multiline: field['multiline'] ?? false,
          readOnly: field['readonly'] ?? false,
          actionIcon: FontAwesomeIcons.wandMagicSparkles,
          actionIconProvider: input.InputIcon.fontAwesomeIcon,
          screenToOpenOnSuffixTap: field['action'] != null
              ? customScreens[field['action']]
              : field['new_screen'] != null
                  ? DynamicFormScreen(
                      apiUrl: field['new_screen'],
                    )
                  : null,
          onAction: () async {
            if (field['generator_url'] != null) {
              final SharedPreferences prefs =
                  await SharedPreferences.getInstance();
              String serverUrl =
                  prefs.getString(AppKeys.saleproInstallURL) ?? defaultApiURL;
              String spToken = prefs.getString(AppKeys.saleproSetupToken) ?? "";
              String token = prefs.getString(AppKeys.loginKey) ?? "";

              try {
                final response = await http.get(
                  Uri.parse(
                      "$serverUrl${field['generator_url']}?token=$spToken"),
                  headers: {
                    'Authorization': 'Bearer $token',
                    'Accept': 'application/json'
                  },
                );
                if (response.statusCode == 200) {
                  await Loading.stop(context);
                  controller.text = response.body;
                } else {
                  showSnackBar("Something went wrong...", context,
                      type: "error");
                }
              } on SocketException catch (_) {
                await Loading.stop(context);
                showSnackBar("You are currently in offline mode...", context,
                    type: "error");
              } catch (e) {
                showSnackBar("Something went wrong...", context, type: "error");
              }
            }
          },
        );

      case 'productinput':
        if (formData[field['name']] == null && field['value'] != null) {
          setState(() {
            formData[field['name']] = field['value'].toString();
          });
        }
        return AppSelect(
          hintText: field['label'],
          value: formData[field['name']],
          items: selectDataFromBody(
            field['options'] ?? [],
            logicField: 'logics',
          ),
          logicBuilder: (option) {
            if (logicBuilder(option, (logic) => formData[logic['field']])) {
              return option;
            } else {
              return null;
            }
          },
          onChange: (value) {
            setState(() {
              formData[field['name']] = value;
            });
            _evaluateFormulas();
          },
          enableFilter: field['enable_filter'] ?? false,
          enableSearch: field['enable_search'] ?? false,
          errorLine: message?.errors?[field['name']],
          info: field['info'],
          showInfoIcon: field['show_info_icon'] ?? false,
          fancy: field['fancy'] ?? false,
          screenToOpenOnSuffixTap: field['action'] != null
              ? customScreens[field['action']]
              : field['new_screen'] != null
                  ? DynamicFormScreen(
                      apiUrl: field['new_screen'],
                    )
                  : null,
        );

      case 'select':
        if (formData[field['name']] == null && field['value'] != null) {
          setState(() {
            formData[field['name']] = field['value'].toString();
          });
        }
        return AppSelect(
          hintText: field['label'],
          value: formData[field['name']],
          items: selectDataFromBody(
            field['options'] ?? [],
            logicField: 'logics',
          ),
          logicBuilder: (option) {
            if (logicBuilder(option, (logic) => formData[logic['field']])) {
              return option;
            } else {
              return null;
            }
          },
          onChange: (value) {
            setState(() {
              formData[field['name']] = value;
            });
            _evaluateFormulas();
          },
          enableFilter: field['enable_filter'] ?? false,
          enableSearch: field['enable_search'] ?? false,
          errorLine: message?.errors?[field['name']],
          info: field['info'],
          showInfoIcon: field['show_info_icon'] ?? false,
          fancy: field['fancy'] ?? false,
          screenToOpenOnSuffixTap: field['action'] != null
              ? customScreens[field['action']]
              : field['new_screen'] != null
                  ? DynamicFormScreen(
                      apiUrl: field['new_screen'],
                    )
                  : null,
        );

      case 'checkbox':
        // Ensure value is never null
        if (formData[field['name']] == null) {
          formData[field['name']] = field['value'] ?? false;
        }
        // Ensure value is always boolean
        final boolValue = formData[field['name']] == true ||
            formData[field['name']] == 1 ||
            formData[field['name']] == '1' ||
            formData[field['name']] == 'true';

        return AppCheckBox(
          hintText: field['label'],
          value: boolValue,
          onChanged: (value) {
            setState(() {
              formData[field['name']] = value!;
            });
            _evaluateFormulas();
          },
          info: field['info'],
          showInfoIcon: field['show_info_icon'] ?? false,
          errorLine: message?.errors?[field['name']],
        );

      case 'tags':
        // Data already initialized in initState
        return AppTagsInput(
          hintText: field['label'],
          placeholder: field['placeholder'],
          initialTags: formData[field['name']] is List
              ? List<String>.from(formData[field['name']])
              : <String>[],
          onChanged: (tags) {
            setState(() {
              formData[field['name']] = tags;
            });
          },
          errorLine: message?.errors?[field['name']]?.join(', '),
          info: field['info'],
          showInfoIcon: field['show_info_icon'] ?? false,
        );

      case 'file':
        final controller = controllers.putIfAbsent(
            field['name'], () => TextEditingController(text: ""));
        // Data already initialized in initState
        return AppFilePicker(
          allowedExtensions:
              List<String>.from(field['allowed_extensions'] ?? []),
          hintText: field['label'],
          controller: controller,
          allowMultiple: field['multiple'] ?? false,
          info: field['info'],
          showInfoIcon: field['show_info_icon'] ?? false,
          fancy: field['fancy'] ?? false,
          errorLine: message?.errors?[field['name']],
          onChanged: (img) {
            setState(() {
              images[field['name']] = field['multiple']
                  ? (img as List<File>).map((i) => i.path).toList()
                  : [(img as File).path];
            });
          },
        );

      case 'editor':
        final editorController = editorControllers.putIfAbsent(
            field['name'], () => QuillEditorController());
        editorController.setText(field["value"] ?? "");
        return Editor(
          controller: editorController,
          label: field['label'],
          errorLine: message?.errors?[field['name']],
        );

      case 'datepicker':
        final controller = controllers.putIfAbsent(field['name'],
            () => TextEditingController(text: field['value']?.toString()));
        return AppDatePicker(
          controller: controller,
          hintText: field['label'],
          value: DateTime.tryParse(controller.text),
          startingDate: formData[field['starting_date']] != null
              ? DateTime.tryParse(formData[field['starting_date']])
              : null,
          endingDate: formData[field['ending_date']] != null
              ? DateTime.tryParse(formData[field['ending_date']])
              : null,
          info: field['info'],
          showInfoIcon: field['show_info_icon'] ?? false,
          fancy: field['fancy'] ?? false,
          errorLine: message?.errors?[field['name']],
          formatSpecifier: field['format_specifier'],
          onChanged: (date) {
            selectedDates[field['name']] = date;
          },
        );

      case 'daterangepicker':
        final controller = controllers.putIfAbsent(field['name'],
            () => TextEditingController(text: field['value']?.toString()));
        return AppDateRangePicker(
          controller: controller,
          hintText: field['label'],
          value: DateTime.tryParse(controller.text),
          startingDate: formData[field['starting_date']] != null
              ? DateTime.tryParse(formData[field['starting_date']])
              : null,
          endingDate: formData[field['ending_date']] != null
              ? DateTime.tryParse(formData[field['ending_date']])
              : null,
          info: field['info'],
          showInfoIcon: field['show_info_icon'] ?? false,
          fancy: field['fancy'] ?? false,
          errorLine: message?.errors?[field['name']],
          formatSpecifier: field['format_specifier'],
          onChanged: (startDate, endDate) {
            selectedDateRanges[field['name']] = {
              'start': startDate,
              'end': endDate
            };
          },
        );

      case 'timepicker':
        final controller = controllers.putIfAbsent(field['name'],
            () => TextEditingController(text: field['value']?.toString()));
        return AppTimePicker(
          controller: controller,
          hintText: field['label'],
          value: DateTime.tryParse(controller.text),
          startingDate: formData[field['starting_date']] != null
              ? DateTime.tryParse(formData[field['starting_date']])
              : null,
          endingDate: formData[field['ending_date']] != null
              ? DateTime.tryParse(formData[field['ending_date']])
              : null,
          info: field['info'],
          showInfoIcon: field['show_info_icon'] ?? false,
          fancy: field['fancy'] ?? false,
          errorLine: message?.errors?[field['name']],
          formatSpecifier: field['format_specifier'],
          onChanged: (time) {
            selectedTimes[field['name']] =
                DateFormat(field['format_specifier'] ?? 'jm').format(time);
          },
        );

      case 'importdata':
        final controller = controllers.putIfAbsent(field['name'],
            () => TextEditingController(text: field['value']?.toString()));
        return ImportData(
          controller: controller,
          fileLink: field['file_link'],
          hintText: field['hint_text'],
          sampleFileName: field['sample_file_name'],
          downloadTitle: field['download_title'],
        );

      case 'helpertext':
        return Padding(
          padding: EdgeInsets.symmetric(
            vertical: AppSpacing.kDefaultPadding * 0.5,
          ),
          child: Text(
            field['text'],
            style: TextStyle(
              fontSize: AppSpacing.kDefaultPadding,
            ),
          ),
        );

      case 'table_generator':
        return TableGeneratorInput(
          config: field,
          formData: formData,
          onDataChanged: (data) {
            setState(() {
              // Store rows data directly with the field name (e.g., "products")
              final rows = data['rows'] as List<Map<String, dynamic>>;

              // Store the rows array directly
              formData[field['name']] = rows;

              // Also store totals for reference
              final totals = data['totals'] as Map<String, double>;
              formData['${field['name']}_totals'] = totals;
              
              // Map each total to formData top-level for easier formula access
              totals.forEach((key, value) {
                formData[key.toLowerCase().replaceAll(' ', '_')] = value;
              });
            });
            _evaluateFormulas();
          },
        );

      case 'variant_generator':
        // Get product code from formData if it exists
        String? productCode = formData['code']?.toString();

        return AppVariantGenerator(
          field: field,
          productCode: productCode,
          onChange: (variantOptions, variantValues, variantNames, itemCodes,
              additionalCosts, additionalPrices) {
            setState(() {
              // Store option/value arrays for backend
              formData['variant_option'] = variantOptions;
              formData['variant_value'] = variantValues;

              // Store generated variant detail arrays
              formData['variant_name'] = variantNames;
              formData['item_code'] = itemCodes;
              formData['additional_cost'] = additionalCosts;
              formData['additional_price'] = additionalPrices;
            });
          },
        );

      case 'hidden':
        // Data already initialized in initState
        return SizedBox.shrink();

      case 'group':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: generateInputGroups([
            if (field['label'] != null)
              Text(
                field['label'],
                style: TextStyle(
                  fontSize: AppSpacing.kDefaultPadding,
                  fontWeight: FontWeight.bold,
                  color: useThemeMode(
                    context,
                    light: getThemeColor(context)?.shade900,
                    dark: getThemeColor(context)?.shade200,
                  ),
                ),
              ),
            ...field['items']
                .map<Widget>(
                  (item) => AnimatedCrossFade(
                    duration: Duration(
                      milliseconds: 500,
                    ),
                    firstChild: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.kDefaultPadding * 0.5,
                      ),
                      child: buildField(item),
                    ),
                    secondChild: SizedBox.shrink(),
                    crossFadeState: generateCrossFadeState(item),
                  ),
                )
                .toList(),
          ]),
        );

      default:
        return const SizedBox.shrink();
    }
  }

  Widget buildField(Map<String, dynamic> field) {
    if (field['name'].toString().contains("[]")) {
      // ---------- GROUP ARRAYS ----------
      if (field['type'] == "group" && field['items'] != null) {
        final List items = List.from(field['items']);
        if (items.isEmpty) return const SizedBox.shrink();

        final String firstItem = items[0]['name'];

        // Compute current group indexes
        groupIndexes = formData.keys
            .where((k) => k.startsWith("$firstItem["))
            .map((k) =>
                int.parse(k.replaceAll("$firstItem[", "").replaceAll("]", "")))
            .toList()
          ..sort();

        setState(() {});

        // Delete a whole group at index `idx`
        void deleteGroupAt(int idx) {
          // Remove exact keys for this group
          for (var item in items) {
            final String name = item['name'];
            formData.remove("$name[$idx]");
            if (controllers.containsKey("$name[$idx]")) {
              controllers["$name[$idx]"]!.dispose();
              controllers.remove("$name[$idx]");
            }
            if (editorControllers.containsKey("$name[$idx]")) {
              editorControllers["$name[$idx]"]!.dispose();
              editorControllers.remove("$name[$idx]");
            }
          }

          // Shift higher indices down
          int nextIdx = idx + 1;
          bool shifted = true;
          while (shifted) {
            shifted = false;
            for (var item in items) {
              final String name = item['name'];
              if (formData.containsKey("$name[$nextIdx]")) {
                formData["$name[${nextIdx - 1}]"] = formData["$name[$nextIdx]"];
                formData.remove("$name[$nextIdx]");
                setState(() {});
                shifted = true;
              }
            }
            nextIdx++;
          }
          setState(() {});
        }

        // Add a new group
        void addGroup() {
          int maxIndex = -1;
          for (var item in items) {
            final String name = item['name'];
            final existingIndexes = formData.keys
                .where((k) => k.startsWith("$name["))
                .map((k) =>
                    int.parse(k.replaceAll("$name[", "").replaceAll("]", "")));
            if (existingIndexes.isNotEmpty) {
              final localMax = existingIndexes.reduce((a, b) => a > b ? a : b);
              if (localMax > maxIndex) maxIndex = localMax;
            }
          }
          final int newIndex = maxIndex + 1;
          for (var item in items) {
            formData["${item['name']}[$newIndex]"] = "";
          }
          setState(() {});
        }

        return Column(
          children: [
            ...generateInputGroups(
              groupIndexes.map((idx) {
                return Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: generateInputGroups([
                          if (field['label'] != null)
                            Text(
                              "${field['label']} ${idx + 1}",
                              style: TextStyle(
                                fontSize: AppSpacing.kDefaultPadding,
                                fontWeight: FontWeight.bold,
                                color: useThemeMode(
                                  context,
                                  light: getThemeColor(context)?.shade900,
                                  dark: getThemeColor(context)?.shade200,
                                ),
                              ),
                            ),
                          ...items.map<Widget>((it) {
                            final String indexedName = "${it['name']}[$idx]";
                            return AnimatedCrossFade(
                              duration: Duration(
                                milliseconds: 500,
                              ),
                              firstChild: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: AppSpacing.kDefaultPadding * 0.5,
                                ),
                                child: buildField({
                                  ...it,
                                  'name': indexedName,
                                  'value': formData[indexedName] ?? "",
                                  'label': it['label'],
                                }),
                              ),
                              secondChild: SizedBox.shrink(),
                              crossFadeState: generateCrossFadeState({
                                ...it,
                                'name': indexedName,
                                'value': formData[indexedName] ?? "",
                                'label': it['label'],
                              }),
                            );
                          }),
                        ]),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.kDefaultPadding * 0.5),
                    IconButton.outlined(
                      onPressed: () => deleteGroupAt(idx),
                      icon: HeroIcon(
                        HeroIcons.trash,
                        color: Colors.red,
                        size: AppSpacing.kDefaultPadding * 2,
                      ),
                    ),
                  ],
                );
              }).toList(),
              padding: EdgeInsets.symmetric(
                  vertical: AppSpacing.kDefaultPadding * 0.5),
            ),
            // Add button
            AppButton(
              title: "Add ${field['label']}",
              bgColor: getThemeColor(context),
              textColor: AppColors.white,
              width: getScreenSize(context, type: "width"),
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.kDefaultPadding * 2,
                vertical: AppSpacing.kDefaultPadding * 0.8,
              ),
              icon: HeroIcon(HeroIcons.plusCircle),
              fontSize: AppSpacing.kDefaultPadding,
              onPressed: addGroup,
            ),
          ],
        );
      }

      // ---------- NORMAL ARRAYS ----------
      String baseName = field['name'].toString().replaceAll('[]', '');
      var entries = formData.entries
          .where((e) =>
              e.key.startsWith("$baseName[") && e.value.toString().isNotEmpty)
          .toList()
        ..sort((a, b) {
          int aIndex =
              int.parse(a.key.replaceAll("$baseName[", "").replaceAll("]", ""));
          int bIndex =
              int.parse(b.key.replaceAll("$baseName[", "").replaceAll("]", ""));
          return aIndex.compareTo(bIndex);
        });

      return Column(
        children: [
          ...generateInputGroups(
            entries.map((e) {
              int index = int.parse(
                  e.key.replaceAll("$baseName[", "").replaceAll("]", ""));
              return Row(
                children: [
                  Expanded(
                    child: generateField({
                      ...field,
                      'label': "${field['label']} ${index + 1}",
                      'name': "$baseName[$index]",
                      'value': e.value,
                    }),
                  ),
                  const SizedBox(width: AppSpacing.kDefaultPadding * 0.5),
                  IconButton.outlined(
                    onPressed: () {
                      // Delete and shift down
                      int k = index;
                      while (formData.containsKey("$baseName[${k + 1}]")) {
                        formData["$baseName[$k]"] =
                            formData["$baseName[${k + 1}]"];
                        k++;
                      }
                      formData.remove("$baseName[$k]");
                      setState(() {});
                    },
                    icon: HeroIcon(
                      HeroIcons.trash,
                      color: Colors.red,
                      size: AppSpacing.kDefaultPadding * 2,
                    ),
                  ),
                ],
              );
            }).toList(),
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.kDefaultPadding * 0.5,
              vertical: AppSpacing.kDefaultPadding * 0.5,
            ),
          ),
          if (entries.isNotEmpty) SizedBox(height: AppSpacing.kDefaultPadding),
          AppButton(
            title: "Add ${field['label']}",
            bgColor: getThemeColor(context),
            textColor: AppColors.white,
            width: getScreenSize(context, type: "width"),
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.kDefaultPadding * 2,
              vertical: AppSpacing.kDefaultPadding * 0.8,
            ),
            icon: HeroIcon(HeroIcons.plusCircle),
            fontSize: AppSpacing.kDefaultPadding,
            onPressed: () {
              int next = entries.isEmpty
                  ? 0
                  : entries
                          .map((e) => int.parse(e.key
                              .replaceAll("$baseName[", "")
                              .replaceAll("]", "")))
                          .reduce((a, b) => a > b ? a : b) +
                      1;
              formData["$baseName[$next]"] = "";
              setState(() {});
            },
          ),
        ],
      );
    } else {
      return generateField(field);
    }
  }

  // Helper function to check if form has file fields
  bool hasFileFields() {
    bool hasFiles = false;

    void checkForFileFields(List<dynamic> fields) {
      for (final field in fields) {
        if (field is Map<String, dynamic>) {
          final String? type = field['type'];

          if (type == 'file') {
            hasFiles = true;
            return;
          }

          // Handle nested groups
          if (type == 'group' && field['items'] is List) {
            checkForFileFields(field['items'] as List<dynamic>);
          }
        }
      }
    }

    if (formSchema != null && formSchema!['fields'] is List) {
      checkForFileFields(formSchema!['fields'] as List<dynamic>);
    }

    return hasFiles;
  }

  Map<String, dynamic> prepareFormData(Map<String, dynamic> data) {
    final Map<String, dynamic> result = {};

    // Build field type map from formSchema
    final Map<String, String> fieldTypeMap = {};

    void extractFieldTypes(List<dynamic> fields, {String prefix = ''}) {
      for (final field in fields) {
        if (field is Map<String, dynamic>) {
          final String? type = field['type'];
          final String? name = field['name'];

          if (type != null && name != null) {
            final fullName = prefix.isEmpty ? name : '$prefix.$name';
            fieldTypeMap[fullName] = type;

            // Remove array markers for comparison
            final baseName = fullName.replaceAll(RegExp(r'\[\d*\]$'), '');
            if (baseName != fullName) {
              fieldTypeMap[baseName] = type;
            }
          }

          // Handle nested groups
          if (type == 'group' && field['items'] is List) {
            extractFieldTypes(field['items'] as List<dynamic>, prefix: prefix);
          }
        }
      }
    }

    if (formSchema != null && formSchema!['fields'] is List) {
      extractFieldTypes(formSchema!['fields'] as List<dynamic>);
    }

    data.forEach((key, value) {
      if (images[key] != null) {
        // Skip image fields from normal data
        return;
      }

      // ✅ Convert only booleans → 1/0 (int)
      dynamic processedValue = value;
      if (value is bool) {
        processedValue = value ? 1 : 0;
      }

      // 🔥 GLOBAL FIX: Convert empty strings to null for specific field types
      // Only text/textarea/editor fields should keep empty strings
      // All other fields (select, date, time, file, number) should send null
      if (processedValue is String && processedValue.isEmpty) {
        final fieldType = fieldTypeMap[key];

        // These field types should send null when empty
        const nullableTypes = [
          'select',
          'date',
          'datetime',
          'datepicker',
          'daterangepicker',
          'time',
          'timepicker',
          'file',
          'number',
          'datagenerator',
        ];

        if (fieldType != null && nullableTypes.contains(fieldType)) {
          processedValue = null;
        }
        // text, textarea, editor keep empty strings
      }

      final arrayMatch = RegExp(r"^([^\[]+)\[(\d+)\]$").firstMatch(key);
      if (arrayMatch != null) {
        final baseKey = arrayMatch.group(1)!;
        if (!result.containsKey(baseKey)) {
          result[baseKey] = [];
        }
        if (processedValue != null &&
            processedValue.toString().trim().isNotEmpty) {
          result[baseKey].add(processedValue);
        }
      } else {
        // Handle arrays/lists (e.g., tags) - keep as array
        if (processedValue is List) {
          if (processedValue.isNotEmpty) {
            result[key] = processedValue;
          }
        } else {
          // 🔥 IMPORTANT: Include null values (they're intentional for optional fields)
          // Only skip if it's an empty string that wasn't converted to null
          final shouldInclude = processedValue != null ||
              (processedValue == null && fieldTypeMap.containsKey(key));

          if (shouldInclude) {
            result[key] = processedValue;
          }
        }
      }
    });

    return result;
  }

  Future<http.Response> uploadFiles({
    required Uri url,
    required Map<String, String> data,
    required Map<String, List<String>> fileData,
    // key: form field name, value: list of file paths
    String? token,
  }) async {
    // For Laravel, always use POST for file uploads
    // If method is PUT/PATCH, we'll add _method field
    final originalMethod = formSchema?['method'] ?? "POST";
    var request = http.MultipartRequest("POST", url);

    if (token != null) {
      request.headers['Authorization'] = 'Bearer $token';
    }

    // Add Accept header for JSON responses
    request.headers['Accept'] = 'application/json';

    // Add regular fields
    request.fields.addAll(data);

    // If original method was PUT or PATCH, add _method field for Laravel
    if (originalMethod.toUpperCase() == 'PUT' ||
        originalMethod.toUpperCase() == 'PATCH') {
      request.fields['_method'] = originalMethod.toUpperCase();
    }

    // Add files for each key
    for (var entry in fileData.entries) {
      final key = entry.key; // e.g. "images[]" or "profile_pic"
      final paths = entry.value;

      for (var path in paths) {
        var file = File(path);
        var stream = http.ByteStream(file.openRead());
        var length = await file.length();

        var multipartFile = http.MultipartFile(
          key,
          stream,
          length,
          filename: path.split('/').last,
        );

        request.files.add(multipartFile);
      }
    }

    // Send request
    var streamedResponse = await request.send();
    var responseBody = await streamedResponse.stream.bytesToString();
    return http.Response(responseBody, streamedResponse.statusCode);
  }

  /// Submit dynamically to API from schema
  Future<void> handleSubmit() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    String serverUrl =
        prefs.getString(AppKeys.saleproInstallURL) ?? defaultApiURL;
    String spToken = prefs.getString(AppKeys.saleproSetupToken) ?? "";
    String token = prefs.getString(AppKeys.loginKey) ?? "";

    _showModalLoading(context);

    String cleanSubmitUrl = formSchema?['submit_url'] ?? "";
    if (cleanSubmitUrl.startsWith('/api/')) {
      cleanSubmitUrl = cleanSubmitUrl.substring(4);
    } else if (cleanSubmitUrl.startsWith('api/')) {
      cleanSubmitUrl = cleanSubmitUrl.substring(3);
    }
    final baseUrl = serverUrl.endsWith('/') ? serverUrl : '$serverUrl/';
    final url =
        Uri.parse("$baseUrl$cleanSubmitUrl?token=$spToken");
    final method = formSchema?['method'] ?? 'POST';

    // collect values from controllers and editors
    for (final entry in controllers.entries) {
      // Check if this is a date/time field and use the actual selected value
      if (selectedDates.containsKey(entry.key)) {
        // Send null if no date selected, otherwise send ISO format
        formData[entry.key] = selectedDates[entry.key]?.toIso8601String();
      } else if (selectedTimes.containsKey(entry.key)) {
        // Send the formatted time or null
        formData[entry.key] = selectedTimes[entry.key];
      } else if (selectedDateRanges.containsKey(entry.key) &&
          selectedDateRanges[entry.key] != null) {
        // For date ranges, send as formatted string
        final range = selectedDateRanges[entry.key]!;
        formData[entry.key] =
            "${range['start']!.toIso8601String()} - ${range['end']!.toIso8601String()}";
      } else if (entry.value.text == "Select a Date" ||
          entry.value.text == "Select a Time" ||
          entry.value.text == "Select Date Range" ||
          entry.value.text == "No file selected..." ||
          entry.value.text.startsWith("No file selected")) {
        // If placeholder text is still there, send null (don't send placeholder text)
        formData[entry.key] = null;
      } else {
        formData[entry.key] = entry.value.text;
      }
    }
    for (final entry in editorControllers.entries) {
      formData[entry.key] = await entry.value.getText();
    }
    final data = prepareFormData(formData);
    http.Response response;

    String? requestId;
    final startTime = DateTime.now();

    // Check if form has file fields (determines if we use multipart)
    final bool isMultipartForm = hasFileFields();

    try {
      if (isMultipartForm) {
        // Filter out null values AND empty strings for picker-based fields
        // Build field type map for filtering
        final Map<String, String> fieldTypeMap = {};
        void extractFieldTypes(List<dynamic> fields) {
          for (final field in fields) {
            if (field is Map<String, dynamic>) {
              final String? type = field['type'];
              final String? name = field['name'];
              if (type != null && name != null) {
                final baseName = name.replaceAll(RegExp(r'\[\d*\]$'), '');
                fieldTypeMap[baseName] = type;
                fieldTypeMap[name] = type;
              }
              if (type == 'group' && field['items'] is List) {
                extractFieldTypes(field['items'] as List<dynamic>);
              }
            }
          }
        }

        if (formSchema != null && formSchema!['fields'] is List) {
          extractFieldTypes(formSchema!['fields'] as List<dynamic>);
        }

        // Picker-based field types that should be removed if null or empty
        const pickerTypes = [
          'select',
          'datepicker',
          'daterangepicker',
          'timepicker',
          'file',
        ];

        // Common placeholder texts to exclude
        const placeholderTexts = [
          'Select a Date',
          'Select a Time',
          'Select Date Range',
          'No file selected...',
          'No file selected',
        ];

        final filteredData = Map.fromEntries(
          data.entries.where((entry) {
            final value = entry.value;
            final fieldType = fieldTypeMap[entry.key];

            // Remove if null
            if (value == null) return false;

            // For picker-based fields, also remove if empty string or placeholder text
            if (fieldType != null && pickerTypes.contains(fieldType)) {
              if (value is String) {
                if (value.isEmpty) return false;
                // Check if it's a placeholder text
                if (placeholderTexts
                    .any((placeholder) => value.startsWith(placeholder))) {
                  return false;
                }
              }
            }

            return true;
          }),
        );

        // Prepare multipart payload for logging (showing what will be sent)
        final multipartPayload = <String, dynamic>{};
        // Only include non-null values
        for (var entry in filteredData.entries) {
          multipartPayload[entry.key] = entry.value.toString();
        }
        // Add file info
        for (var entry in images.entries) {
          multipartPayload[entry.key] = entry.value.length == 1
              ? '[File: ${entry.value.first.split('/').last}]'
              : '[Files: ${entry.value.map((p) => p.split('/').last).join(", ")}]';
        }

        // Log file upload request
        if (mounted) {
          requestId = context.read<DebugProvider>().logRequest(
                method: method.toUpperCase(),
                url: url.toString(),
                headers: {
                  "Authorization": "Bearer $token",
                  "Content-Type": "multipart/form-data",
                },
                requestBody: jsonEncode(multipartPayload),
              );
        }

        response = await uploadFiles(
          url: url,
          data:
              filteredData.map((key, value) => MapEntry(key, value.toString())),
          fileData: images,
          token: token,
        );

        // Log file upload response
        if (mounted && requestId != null) {
          context.read<DebugProvider>().logResponse(
                id: requestId,
                statusCode: response.statusCode,
                responseBody: response.body,
                duration: DateTime.now().difference(startTime),
              );
        }
      } else {
        if (method.toUpperCase() == 'POST') {
          // Log POST request
          if (mounted) {
            requestId = context.read<DebugProvider>().logRequest(
                  method: 'POST',
                  url: url.toString(),
                  headers: {
                    "Content-Type": "application/json",
                    "Accept": "application/json",
                    "Authorization":
                        "Bearer ${context.read<CommonDataProvider>().token}",
                  },
                  requestBody: jsonEncode(data),
                );
          }

          response = await http.post(
            url,
            headers: {
              "Content-Type": "application/json",
              "Accept": "application/json",
              "Authorization":
                  "Bearer ${context.read<CommonDataProvider>().token}",
            },
            body: jsonEncode(data),
          );

          // Log POST response
          if (mounted && requestId != null) {
            context.read<DebugProvider>().logResponse(
                  id: requestId,
                  statusCode: response.statusCode,
                  responseBody: response.body,
                  duration: DateTime.now().difference(startTime),
                );
          }
        } else if (method.toUpperCase() == 'PUT') {
          // Log PUT request
          if (mounted) {
            requestId = context.read<DebugProvider>().logRequest(
                  method: 'PUT',
                  url: url.toString(),
                  headers: {
                    "Content-Type": "application/json",
                    "Accept": "application/json",
                    "Authorization": "Bearer $token",
                  },
                  requestBody: jsonEncode(data),
                );
          }

          response = await http.put(
            url,
            headers: {
              "Content-Type": "application/json",
              "Accept": "application/json",
              "Authorization": "Bearer $token",
            },
            body: jsonEncode(data),
          );

          // Log PUT response
          if (mounted && requestId != null) {
            context.read<DebugProvider>().logResponse(
                  id: requestId,
                  statusCode: response.statusCode,
                  responseBody: response.body,
                  duration: DateTime.now().difference(startTime),
                );
          }
        } else {
          throw Exception("Unsupported method $method");
        }
      }

      final responseJson = jsonDecode(response.body);
      message = Message.fromJson(responseJson);

      setState(() {});

      _hideModalLoading(context);

      if (message!.success) {
        showSnackBar(message!.message, context, type: "success");
        if (message?.navigateUrl != null &&
            message!.navigateUrl!.isNotEmpty &&
            mounted) {
          await context.read<CommonDataProvider>().getData();
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (ctx) => getNavScreen(
                context,
                NavLink(
                  title: "",
                  group: false,
                  apiUrl: message!.navigateUrl!,
                  type: message?.navigateType ?? "datatable",
                ),
              ),
            ),
          );
        } else if (widget.redirectScreen != null && mounted) {
          await context.read<CommonDataProvider>().getData();
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (ctx) => widget.redirectScreen!,
            ),
          );
        } else {
          await context.read<CommonDataProvider>().getData();
          Navigator.of(context).pop();
        }
      } else {
        showSnackBar(message!.message, context, type: "error");
        await context.read<CommonDataProvider>().getData();
      }
    } on SocketException catch (_) {
      _hideModalLoading(context);
      showSnackBar("You are currently offline...", context, type: "error");
    } catch (e) {
      _hideModalLoading(context);
      showSnackBar("Something went wrong: $e", context, type: "error");
    }
  }

  @override
  Widget build(BuildContext context) {
    final fields = (formSchema?['fields'] as List<dynamic>? ?? []);

    final ui = formSchema?['ui'];
    final bool isStepper = ui is Map && ui['type']?.toString() == 'stepper';
    final stepGroups = isStepper
        ? fields
            .where((f) => f is Map && (f['type']?.toString() == 'group'))
            .cast<Map<String, dynamic>>()
            .toList()
        : <Map<String, dynamic>>[];

    if (_isFetchingForm && (formSchema == null || fields.isEmpty)) {
      return FormScreen(
        scaffoldKey: _scaffoldKey,
        isModal: widget.isModal,
        onRefresh: () async {
          setState(() {
            formSchema = null;
          });
          await fetchForm(
            repeat: true,
          );
          setState(() {});
        },
        title: widget.title ?? "Loading...",
        debugBar: false,
        onSubmit: () {},
        children: const [
          SizedBox(height: 60),
          Center(child: CircularProgressIndicator.adaptive()),
          SizedBox(height: 12),
          Center(child: Text('Loading form...')),
        ],
      );
    }

    if (!_isFetchingForm && (formSchema == null || fields.isEmpty)) {
      return FormScreen(
        scaffoldKey: _scaffoldKey,
        isModal: widget.isModal,
        onRefresh: () async {
          setState(() {
            formSchema = null;
          });
          await fetchForm(repeat: true);
          setState(() {});
        },
        title: widget.title ?? "Dynamic Form",
        debugBar: false,
        onSubmit: () {},
        children: const [
          SizedBox(height: 48),
          Center(
            child: Text(
              'Could not load this form.',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          SizedBox(height: 8),
          Center(child: Text('Pull down to retry.')),
        ],
      );
    }

    if (isStepper && stepGroups.isNotEmpty) {
      final current = stepGroups[_activeStep.clamp(0, stepGroups.length - 1)];
      final isLast = _activeStep >= stepGroups.length - 1;

      Widget stepHeader() {
        return Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.kDefaultPadding,
            AppSpacing.kDefaultPadding * 0.5,
            AppSpacing.kDefaultPadding,
            0,
          ),
          child: Row(
            children: [
              for (int i = 0; i < stepGroups.length; i++) ...[
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: i == _activeStep
                          ? (getThemeColor(context)?.shade900 ??
                              Theme.of(context).colorScheme.primary)
                          : Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${i + 1}',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: i == _activeStep
                                ? Colors.white
                                : Colors.grey.shade700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          (stepGroups[i]['label'] ?? 'Step ${i + 1}')
                              .toString(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: i == _activeStep
                                ? Colors.white
                                : Colors.grey.shade700,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
                if (i != stepGroups.length - 1) const SizedBox(width: 8),
              ],
            ],
          ),
        );
      }

      Widget stepFooterButtons() {
        return Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.kDefaultPadding,
            vertical: AppSpacing.kDefaultPadding,
          ),
          child: Row(
            children: [
              Expanded(
                child: AppButton(
                  title: 'Back',
                  bgColor: Colors.grey.shade200,
                  textColor: Colors.grey.shade900,
                  onPressed: _activeStep == 0
                      ? null
                      : () {
                          setState(() {
                            _activeStep = (_activeStep - 1).clamp(0, stepGroups.length - 1);
                          });
                        },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppButton(
                  title: isLast ? 'Submit' : 'Continue',
                  bgColor: getThemeColor(context)?.shade900 ??
                      Theme.of(context).colorScheme.primary,
                  textColor: Colors.white,
                  onPressed: () async {
                    if (!isLast) {
                      setState(() {
                        _activeStep = (_activeStep + 1).clamp(0, stepGroups.length - 1);
                      });
                      return;
                    }
                    await handleSubmit();
                  },
                ),
              ),
            ],
          ),
        );
      }

      return FormScreen(
        scaffoldKey: _scaffoldKey,
        isModal: widget.isModal,
        onRefresh: () async {
          setState(() {
            formSchema = null;
            _activeStep = 0;
          });
          await fetchForm(repeat: true);
          setState(() {});
        },
        title: formSchema?['title'] ?? widget.title ?? "Dynamic Form",
        debugBar: formSchema?['debug_bar'] == true,
        onSubmit: () {},
        showSubmitButton: false,
        children: [
          stepHeader(),
          const SizedBox(height: 8),
          generateField(current),
          const SizedBox(height: 8),
          stepFooterButtons(),
        ],
      );
    }

    return FormScreen(
      scaffoldKey: _scaffoldKey,
      isModal: widget.isModal,
      onRefresh: () async {
        setState(() {
          formSchema = null;
        });
        await fetchForm(
          repeat: true,
        );
        setState(() {});
      },
      title: formSchema?['title'] ?? widget.title ?? "Dynamic Form",
      debugBar: formSchema?['debug_bar'] == true,
      onSubmit: handleSubmit,
      children: fields
          .map(
            (f) => AnimatedCrossFade(
              duration: Duration(
                milliseconds: 500,
              ),
              firstChild: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: AppSpacing.kDefaultPadding * 0.5,
                ),
                child: buildField(f),
              ),
              secondChild: SizedBox.shrink(),
              crossFadeState: generateCrossFadeState(f),
            ),
          )
          .toList(),
    );
  }
}
