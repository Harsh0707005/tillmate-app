import 'dart:convert';
import 'dart:io';
import 'package:countup/countup.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:liquid_pull_to_refresh/liquid_pull_to_refresh.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import 'package:salepro/api/client.dart';
import 'package:salepro/constants/keys.dart';
import 'package:salepro/models/message.dart';
import 'package:salepro/models/nav_link.dart';
import 'package:salepro/providers/common_data_provider.dart';
import 'package:salepro/providers/debug_provider.dart';
import 'package:salepro/screens/debug_screen.dart';
import 'package:salepro/utils/get_nav_link.dart';
import 'package:salepro/utils/show_success_snack_bar.dart';
import 'package:salepro/utils/formula_evaluator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

import '../constants/colors.dart';
import '../constants/spacing.dart';
import '../utils/get_screensize.dart';
import '../utils/get_theme_color.dart';
import '../utils/is_dark.dart';
import '../widgets/app_loader.dart';
import '../widgets/app_table_scroller.dart';
import '../widgets/checkbox.dart';
import 'dynamic_form_screen.dart';
import '../widgets/drawer.dart';
import '../widgets/sortable_table.dart';
import '../widgets/text_button.dart';

class DataTableScreen extends StatefulWidget {
  final String apiUrl;
  final String title;

  const DataTableScreen({
    super.key,
    required this.apiUrl,
    required this.title,
  });

  @override
  State<DataTableScreen> createState() => _DataTableScreenState();
}

class _DataTableScreenState extends State<DataTableScreen> {
  Map<String, dynamic>? jsonData;
  List<bool>? enabledColumns;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> fetchData({bool repeat = false}) async {
    setState(() {
      isLoading = true;
    });

    context.read<CommonDataProvider>().getData();

    final prefs = await SharedPreferences.getInstance();
    String serverUrl =
        prefs.getString(AppKeys.saleproInstallURL) ?? defaultApiURL;
    String spToken = prefs.getString(AppKeys.saleproSetupToken) ?? "";
    String token = prefs.getString(AppKeys.loginKey) ?? "";

    final url =
        "$serverUrl${widget.apiUrl.split('?')[0]}?token=$spToken${widget.apiUrl.split('?').length > 1 ? "&${widget.apiUrl.split('?')[1]}" : ""}";

    String? logId;
    final startTime = DateTime.now();

    try {
      if (!repeat &&
          prefs.getString(widget.apiUrl) != null &&
          prefs.getString(widget.apiUrl)!.isNotEmpty) {
        jsonData = jsonDecode(prefs.getString(widget.apiUrl)!);
        _initEnabledColumns();
        setState(() {
          isLoading = false;
        });
      }

      // Log request
      if (mounted) {
        logId = context.read<DebugProvider>().logRequest(
          method: 'GET',
          url: url,
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        );
      }

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json'
        },
      );

      final duration = DateTime.now().difference(startTime);

      // Log response
      if (mounted && logId != null) {
        context.read<DebugProvider>().logResponse(
              id: logId,
              statusCode: response.statusCode,
              responseBody: response.body,
              duration: duration,
            );
      }

      prefs.setString(AppKeys.noInternetKey, "false");
      await context.read<CommonDataProvider>().checkInternet();

      if (response.statusCode == 200) {
        prefs.setString(widget.apiUrl, response.body);
        jsonData = jsonDecode(response.body);

        _initEnabledColumns();
        setState(() {});
      } else {
        Message message = Message.fromJson(jsonDecode(response.body));
        showSnackBar(message.message, context, type: "error");
      }
    } on SocketException catch (e) {
      // Log error
      if (mounted && logId != null) {
        context.read<DebugProvider>().logResponse(
              id: logId,
              error: 'Network error: ${e.message}',
              duration: DateTime.now().difference(startTime),
            );
      }
      prefs.setString(AppKeys.noInternetKey, "true");
      await context.read<CommonDataProvider>().checkInternet();
    } catch (e) {
      // Log error
      if (mounted && logId != null) {
        context.read<DebugProvider>().logResponse(
              id: logId,
              error: e.toString(),
              duration: DateTime.now().difference(startTime),
            );
      }
      showSnackBar("Something went wrong...", context, type: "error");
    }

    setState(() {
      isLoading = false;
    });
  }

  void _initEnabledColumns() {
    if (jsonData != null && jsonData!['columns'] != null) {
      enabledColumns = List.generate(jsonData!['columns'].length, (_) => true);
    }
  }

  /// Calculate totals using formula evaluator
  Map<String, double> _calculateTotals() {
    if (jsonData == null ||
        jsonData!['totals'] == null ||
        jsonData!['rows'] == null) {
      return {};
    }

    final totals = <String, double>{};
    final totalsList = jsonData!['totals'] as List;
    final rows = List<Map<String, dynamic>>.from((jsonData!['rows'] as List)
        .map((row) => Map<String, dynamic>.from(row)));

    for (final totalConfig in totalsList) {
      final name = totalConfig['name'];
      final formula = totalConfig['formula'];

      if (name != null && formula != null) {
        if (formula == 'COUNT(*)') {
          totals[name] = rows.length.toDouble();
        } else if (FormulaEvaluator.hasAggregateFunction(formula)) {
          totals[name] =
              FormulaEvaluator.evaluateAggregateFormula(formula, rows);
        } else {
          totals[name] = 0.0;
        }
      }
    }

    return totals;
  }

  // Helper method to get column label (supports both old and new format)
  String _getColumnLabel(dynamic col) {
    if (col is Map<String, dynamic>) {
      return col['label'] ?? '';
    }
    return col.toString();
  }

  void _showModal(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext ctx) {
        return Material(
          color: Colors.transparent,
          child: Stack(
            children: [
              GestureDetector(
                onTap: () => Navigator.of(ctx).pop(),
                child: Container(
                  color:
                      const Color.fromARGB(255, 0, 0, 0).withValues(alpha: 0.4),
                  width: double.infinity,
                  height: double.infinity,
                ),
              ),
              Align(
                alignment: Alignment.center,
                child: Container(
                  margin: const EdgeInsets.all(AppSpacing.kDefaultPadding),
                  padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.kDefaultPadding,
                      horizontal: AppSpacing.kDefaultPadding * 1.5),
                  decoration: BoxDecoration(
                    color: useThemeMode(context,
                        light: AppColors.white, dark: AppColors.slateSwatch),
                    borderRadius:
                        BorderRadius.circular(AppSpacing.kDefaultPadding),
                  ),
                  child: StatefulBuilder(builder: (context, setModalState) {
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Enable or Disable Table Columns',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            AppTextButton(
                              child: const Icon(Icons.close),
                              onTap: () => Navigator.of(ctx).pop(),
                            ),
                          ],
                        ),
                        const SizedBox(
                            height: AppSpacing.kDefaultPadding * 0.5),
                        ...jsonData!['columns'].map<Widget>((col) {
                          int index = jsonData!['columns'].indexOf(col);
                          return AppCheckBox(
                            hintText: _getColumnLabel(col),
                            value: enabledColumns?[index] ?? true,
                            onChanged: (bool? value) {
                              setModalState(
                                  () => enabledColumns?[index] = value ?? true);
                              setState(
                                  () => enabledColumns?[index] = value ?? true);
                            },
                          );
                        }),
                        const SizedBox(
                            height: AppSpacing.kDefaultPadding * 0.5),
                      ],
                    );
                  }),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> deleteItem(String deleteUrl) async {
    final prefs = await SharedPreferences.getInstance();
    String serverUrl =
        prefs.getString(AppKeys.saleproInstallURL) ?? defaultApiURL;
    String spToken = prefs.getString(AppKeys.saleproSetupToken) ?? "";
    String token = prefs.getString(AppKeys.loginKey) ?? "";

    String? requestId;
    final startTime = DateTime.now();

    try {
      final url = "$serverUrl$deleteUrl?token=$spToken";

      // Log DELETE request
      if (mounted) {
        requestId = context.read<DebugProvider>().logRequest(
          method: 'DELETE',
          url: url,
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        );
      }

      final response = await http.delete(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json'
        },
      );

      // Log DELETE response
      if (mounted && requestId != null) {
        context.read<DebugProvider>().logResponse(
              id: requestId,
              statusCode: response.statusCode,
              responseBody: response.body,
              duration: DateTime.now().difference(startTime),
            );
      }

      if (response.statusCode == 200) {
        Message message = Message.fromJson(jsonDecode(response.body));
        showSnackBar(message.message, context, type: "success");
        await fetchData(repeat: true);
      } else {
        Message message = Message.fromJson(jsonDecode(response.body));
        showSnackBar(message.message, context, type: "error");
      }
    } on SocketException catch (e) {
      // Log error
      if (mounted && requestId != null) {
        context.read<DebugProvider>().logResponse(
              id: requestId,
              error: 'Network error: ${e.message}',
              duration: DateTime.now().difference(startTime),
            );
      }
      showSnackBar("You are in offline mode. Cannot delete.", context,
          type: "error");
    } catch (e) {
      // Log error
      if (mounted && requestId != null) {
        context.read<DebugProvider>().logResponse(
              id: requestId,
              error: e.toString(),
              duration: DateTime.now().difference(startTime),
            );
      }
      showSnackBar("An error occurred while deleting", context, type: "error");
    }
  }

  Future<void> _showDeleteDialog(BuildContext context, String deleteUrl) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Confirm Delete"),
          content: Text("Are you sure you want to delete this item?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false), // Cancel
              child: Text("Cancel"),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true), // Confirm
              child: Text("Delete", style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      // User confirmed deletion
      await deleteItem(deleteUrl);
    }
  }

  /// Build the totals section widget
  Widget _buildTotalsSection() {
    final totals = _calculateTotals();
    final totalsList = jsonData!['totals'] as List;
    final totalsStyle = jsonData!['totals_style'] as Map<String, dynamic>?;

    return Container(
      width: getScreenSize(context, type: "width"),
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.kDefaultPadding,
        vertical: AppSpacing.kDefaultPadding,
      ),
      padding: const EdgeInsets.all(AppSpacing.kDefaultPadding * 1.2),
      decoration: BoxDecoration(
        color: totalsStyle?['background_color'] != null
            ? Color(int.parse(totalsStyle!['background_color']
                .toString()
                .replaceFirst('#', '0xff')))
            : useThemeMode(
                context,
                light: getThemeColor(context)?.shade100,
                dark: getThemeColor(context)?.shade800,
              ),
        borderRadius: BorderRadius.circular(AppSpacing.kDefaultPadding * 0.8),
        border: Border.all(
          width: 1.0,
          color: useThemeMode(
            context,
            light: getThemeColor(context)!.shade300,
            dark: getThemeColor(context)!.shade600,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Summary',
            style: TextStyle(
              fontSize: AppSpacing.kDefaultPadding * 1.1,
              fontWeight: FontWeight.bold,
              color: useThemeMode(
                context,
                light: getThemeColor(context)?.shade900,
                dark: getThemeColor(context)?.shade100,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.kDefaultPadding * 0.8),
          ...totalsList.map((totalConfig) {
            final name = totalConfig['name'];
            final label = totalConfig['label'];
            final value = totals[name] ?? 0.0;
            final decimalPlaces = totalConfig['decimal_places'] ?? 2;
            final style = totalConfig['style'] as Map<String, dynamic>?;

            // Determine if this is a count/qty field
            final isCountField =
                name.toString().toLowerCase().contains('count') ||
                    name.toString().toLowerCase().contains('qty') ||
                    totalConfig['formula'] == 'COUNT(*)';

            String displayValue;
            if (isCountField) {
              displayValue = value.toInt().toString();
            } else {
              displayValue = value.toStringAsFixed(decimalPlaces);
            }

            return Container(
              margin: const EdgeInsets.only(
                  bottom: AppSpacing.kDefaultPadding * 0.5),
              padding: const EdgeInsets.symmetric(
                vertical: AppSpacing.kDefaultPadding * 0.6,
                horizontal: AppSpacing.kDefaultPadding * 0.8,
              ),
              decoration: BoxDecoration(
                color: style?['background_color'] != null
                    ? Color(int.parse(style!['background_color']
                        .toString()
                        .replaceFirst('#', '0xff')))
                    : Colors.transparent,
                borderRadius:
                    BorderRadius.circular(AppSpacing.kDefaultPadding * 0.5),
                border: style?['border_top'] != null
                    ? Border(
                        top: BorderSide(
                          width: 2.0,
                          color: Color(int.parse(style!['border_top']
                              .toString()
                              .split(' ')
                              .last
                              .replaceFirst('#', '0xff'))),
                        ),
                      )
                    : null,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: AppSpacing.kDefaultPadding * 0.95,
                      fontWeight: style?['font_weight'] == 'bold'
                          ? FontWeight.bold
                          : FontWeight.w500,
                      color: useThemeMode(
                        context,
                        light: getThemeColor(context)?.shade800,
                        dark: getThemeColor(context)?.shade200,
                      ),
                    ),
                  ),
                  Text(
                    displayValue,
                    style: TextStyle(
                      fontSize: AppSpacing.kDefaultPadding * 0.95,
                      fontWeight: FontWeight.bold,
                      color: useThemeMode(
                        context,
                        light: getThemeColor(context)?.shade900,
                        dark: getThemeColor(context)?.shade100,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.max,
          children: [
            Text(
              jsonData?['title'] ?? widget.title,
            ).animate().slideX(
                  begin: -1.0,
                  end: 0.0,
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.easeInOut,
                ),
            if (jsonData != null && jsonData!['rows'] != null)
              IconButton(
                icon: FittedBox(
                  child: Countup(
                    begin: 0,
                    end: jsonData!['rows'].length.toDouble(),
                    prefix: "(",
                    suffix: ")",
                    style: TextStyle(
                      fontSize: AppSpacing.kDefaultPadding * 1.2,
                    ),
                  ),
                ),
                onPressed: () {},
                tooltip: "Total Rows",
              ).animate().slideX(
                    begin: 1.0,
                    end: 0.0,
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeInOut,
                  ),
          ],
        ),
        actions: [
          // Debug icon button
          if (jsonData?['debug_bar'] == true)
            IconButton(
              icon: const Icon(Icons.bug_report),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const DebugScreen()),
                );
              },
              tooltip: "Debug Console",
            ).animate().slideX(
                  begin: 1.0,
                  end: 0.0,
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.easeInOut,
                ),
          IconButton(
            icon: const Icon(FontAwesomeIcons.eye),
            onPressed: () {
              _showModal(context);
            },
            tooltip: "Enable or Disable Table Column",
          ).animate().slideX(
                begin: 1.0,
                end: 0.0,
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeInOut,
              ),
          if (jsonData?['import_url'] != null)
            IconButton(
              icon: const Icon(FontAwesomeIcons.fileImport),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => DynamicFormScreen(
                      apiUrl: jsonData!['import_url'],
                      title: "Import",
                    ),
                  ),
                ).then((_) => fetchData(repeat: true));
              },
            ).animate().slideX(
                  begin: 1.0,
                  end: 0.0,
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.easeInOut,
                ),
        ],
      ),
      drawer: const AppDrawer(),
      body: AppLoader(
        isSyncing: isLoading,
        isForm: false,
        child: LiquidPullToRefresh(
          color: useThemeMode(
            context,
            light: getThemeColor(context)?.shade400.withValues(alpha: 0.2),
            dark: getThemeColor(context)?.shade900.withValues(alpha: 0.2),
          ),
          backgroundColor: useThemeMode(
            context,
            light: getThemeColor(context),
            dark: getThemeColor(context)?.shade100,
          ),
          onRefresh: () => fetchData(repeat: true),
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: jsonData == null
                ? Center(
                    child: CircularProgressIndicator.adaptive(),
                  )
                : jsonData!['rows'] == null ||
                        jsonData!['columns'] == null ||
                        (jsonData!['rows'] as List).isEmpty
                    ? Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.kDefaultPadding * 5,
                        ),
                        width: getScreenSize(context),
                        height: getScreenSize(context),
                        child: Column(
                          mainAxisSize: MainAxisSize.max,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Lottie.asset(
                              'assets/animations/no_data.json',
                              width: AppSpacing.kDefaultPadding * 15,
                              height: AppSpacing.kDefaultPadding * 15,
                            ),
                            Text(
                              "No Data Found...",
                              style: TextStyle(
                                fontSize: AppSpacing.kDefaultPadding * 1.8,
                                fontWeight: FontWeight.bold,
                                color: useThemeMode(
                                  context,
                                  light: getThemeColor(context)
                                      ?.shade900
                                      .withValues(alpha: 0.7),
                                  dark: getThemeColor(context)?.shade200,
                                ),
                              ),
                            ),
                          ],
                        )
                            .animate(
                                onPlay: (controller) => controller.repeat())
                            .shimmer(delay: 3.seconds, duration: 1800.ms)
                            .shake(hz: 4, curve: Curves.easeInOutCubic)
                            .scaleX(begin: 1.0, end: 1.1, duration: 600.ms)
                            .then(delay: 200.ms)
                            .scaleX(begin: 1.0, end: 1 / 1.1),
                      )
                    : SizedBox(
                        width: getScreenSize(context, type: "width"),
                        height: getScreenSize(context),
                        child: AppTableScroller(
                          controller: ScrollController(),
                          child: Column(
                            mainAxisSize: MainAxisSize.max,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SortableTable(
                                rows: jsonData!['rows'],
                                columns: jsonData!['columns'],
                                enabledColumns: enabledColumns,
                                dataRowHeight:
                                    jsonData!['row_height']?.toDouble() ?? 56.0,
                                onTap: (rowId) {
                                  // First, check if jsonData has a 'view' object
                                  if (jsonData!['view'] != null &&
                                      jsonData!['view'] is Map) {
                                    final viewAction = jsonData!['view']
                                        as Map<String, dynamic>;
                                    final apiUrlValue = viewAction['api_url'];
                                    final typeValue = viewAction['type'];

                                    if (apiUrlValue != null &&
                                        typeValue != null) {
                                      // Get the row data for placeholder replacement
                                      final row = jsonData!['rows'].firstWhere(
                                        (r) => r['id'] == rowId,
                                        orElse: () => null,
                                      );

                                      if (row != null) {
                                        // Replace placeholders in URL with row data
                                        String apiUrl = apiUrlValue.toString();
                                        final regex =
                                            RegExp(r'\{([a-zA-Z0-9_]+)\}');
                                        apiUrl = apiUrl.replaceAllMapped(regex,
                                            (match) {
                                          String fieldName = match.group(1)!;
                                          return row[fieldName]?.toString() ??
                                              match.group(0)!;
                                        });

                                        // Navigate to the screen
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => getNavScreen(
                                              context,
                                              NavLink(
                                                title: "",
                                                group: false,
                                                apiUrl: apiUrl,
                                                type: typeValue.toString(),
                                              ),
                                            ),
                                          ),
                                        ).then((_) => fetchData(repeat: true));
                                      }
                                      return;
                                    }
                                  }

                                  // If no view action, look for edit action in columns
                                  Map<String, dynamic>? editAction;
                                  for (var column in jsonData!['columns']) {
                                    if (column is Map<String, dynamic> &&
                                        column['type'] == 'row' &&
                                        column['children'] != null) {
                                      // Search for edit action in children
                                      for (var child in column['children']) {
                                        if (child is Map<String, dynamic> &&
                                            child['type'] == 'action' &&
                                            child['icon'] == 'edit' &&
                                            child['action'] != null &&
                                            child['action'] is Map) {
                                          editAction = child['action']
                                              as Map<String, dynamic>;
                                          break;
                                        }
                                      }
                                      if (editAction != null) break;
                                    }
                                  }

                                  // If found edit action, use it
                                  if (editAction != null) {
                                    final apiUrlValue = editAction['api_url'];
                                    final typeValue = editAction['type'];

                                    if (apiUrlValue != null &&
                                        typeValue != null) {
                                      // Get the row data for placeholder replacement
                                      final row = jsonData!['rows'].firstWhere(
                                        (r) => r['id'] == rowId,
                                        orElse: () => null,
                                      );

                                      if (row != null) {
                                        // Replace placeholders in URL with row data
                                        String apiUrl = apiUrlValue.toString();
                                        final regex =
                                            RegExp(r'\{([a-zA-Z0-9_]+)\}');
                                        apiUrl = apiUrl.replaceAllMapped(regex,
                                            (match) {
                                          String fieldName = match.group(1)!;
                                          return row[fieldName]?.toString() ??
                                              match.group(0)!;
                                        });

                                        // Navigate to the screen
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => getNavScreen(
                                              context,
                                              NavLink(
                                                title: "",
                                                group: false,
                                                apiUrl: apiUrl,
                                                type: typeValue.toString(),
                                              ),
                                            ),
                                          ),
                                        ).then((_) => fetchData(repeat: true));
                                      }
                                      return;
                                    }
                                  }

                                  // If neither view nor edit action exists, do nothing
                                },
                                onDelete: (apiUrl) async {
                                  await _showDeleteDialog(context, apiUrl);
                                },
                              ),

                              // Totals Section
                              if (jsonData!['totals'] != null &&
                                  (jsonData!['totals'] as List).isNotEmpty)
                                _buildTotalsSection(),

                              SizedBox(
                                height: (jsonData!['rows'] != null &&
                                        (jsonData!['rows'] as List).length > 20)
                                    ? AppSpacing.kDefaultPadding * 12
                                    : AppSpacing.kDefaultPadding * 20,
                              ),
                            ],
                          ),
                        ),
                      ),
          ),
        ),
      ).animate().fade(
            duration: Duration(
              seconds: 1,
            ),
            curve: Curves.easeInExpo,
          ),
      floatingActionButton: jsonData != null && jsonData!['add_url'] != null
          ? FloatingActionButton(
              backgroundColor: useThemeMode(
                context,
                light: getThemeColor(context)?.shade900,
                dark: getThemeColor(context)?.shade300,
              ),
              child: const Icon(Icons.add),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => DynamicFormScreen(
                      apiUrl: jsonData!['add_url'],
                      title: "Add",
                    ),
                  ),
                ).then((_) => fetchData(repeat: true));
              },
            ).animate().slideY(
                begin: 1.0,
                end: 0.0,
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeInOut,
              )
          : null,
    );
  }
}
