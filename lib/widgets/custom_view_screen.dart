import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';
import 'package:provider/provider.dart';
import 'package:tillmate/api/client.dart';
import 'package:tillmate/constants/colors.dart';
import 'package:tillmate/constants/keys.dart';
import 'package:tillmate/constants/spacing.dart';
import 'package:tillmate/models/message.dart';
import 'package:tillmate/providers/common_data_provider.dart';
import 'package:tillmate/providers/debug_provider.dart';
import 'package:tillmate/screens/debug_screen.dart';
import 'package:tillmate/widgets/language_switch_button.dart';
import 'package:tillmate/widgets/pos_menu_button.dart';
import 'package:tillmate/utils/get_theme_color.dart';
import 'package:tillmate/utils/get_theme_font.dart';
import 'package:tillmate/utils/is_dark.dart';
import 'package:tillmate/widgets/drawer.dart';
import 'package:tillmate/widgets/profile_menu_button.dart';
import 'package:tillmate/l10n/app_localizations.dart';
import 'package:tillmate/widgets/summary_box.dart' as sb;
// import 'package:tillmate/widgets/webview_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:fl_chart/fl_chart.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

class CustomViewScreen extends StatefulWidget {
  final String apiUrl;
  final String title;

  const CustomViewScreen({
    super.key,
    required this.apiUrl,
    required this.title,
  });

  @override
  State<CustomViewScreen> createState() => _CustomViewScreenState();
}

class _CustomViewScreenState extends State<CustomViewScreen> {
  bool isLoading = true;
  Map<String, dynamic>? viewData;
  String? errorMessage;
  /// Selected bar index in cashflow chart; when non-null, show tooltip on tap.
  int? _cashflowTouchedBarIndex;
  /// Selected bar index in profit chart; when non-null, show tooltip on tap.
  int? _profitTouchedBarIndex;
  /// Dashboard filters (only used when apiUrl is dashboard)
  int _dashboardWarehouseId = 0;
  String _dashboardDateRangeKey = 'last7'; // 'today' | 'last7' | 'month' | 'year'
  bool _isFilteringDashboard = false;

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  /// Convert date range key to start and end dates
  Map<String, String> _getDateRangeFromKey(String key) {
    final now = DateTime.now();
    String startDate, endDate;
    
    switch (key) {
      case 'today':
        startDate = endDate = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
        break;
      case 'last7':
        final sevenDaysAgo = now.subtract(const Duration(days: 7));
        startDate = '${sevenDaysAgo.year}-${sevenDaysAgo.month.toString().padLeft(2, '0')}-${sevenDaysAgo.day.toString().padLeft(2, '0')}';
        endDate = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
        break;
      case 'month':
        startDate = '${now.year}-${now.month.toString().padLeft(2, '0')}-01';
        endDate = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
        break;
      case 'year':
        startDate = '${now.year}-01-01';
        endDate = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
        break;
      default:
        // Default to last7
        final sevenDaysAgo = now.subtract(const Duration(days: 7));
        startDate = '${sevenDaysAgo.year}-${sevenDaysAgo.month.toString().padLeft(2, '0')}-${sevenDaysAgo.day.toString().padLeft(2, '0')}';
        endDate = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    }
    
    return {'start': startDate, 'end': endDate};
  }

  /// Fetch filtered dashboard data
  Future<void> fetchFilteredDashboardData({int? warehouseId, String? dateRangeKey}) async {
    if (!widget.apiUrl.contains('dashboard')) return;
    
    // Use provided values or fall back to state
    final effectiveWarehouseId = warehouseId ?? _dashboardWarehouseId;
    final effectiveDateRangeKey = dateRangeKey ?? _dashboardDateRangeKey;
    
    print('[DASHBOARD FILTER] Starting filter fetch - warehouseId: $effectiveWarehouseId, dateRange: $effectiveDateRangeKey');
    
    setState(() {
      _isFilteringDashboard = true;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      String serverUrl = prefs.getString(AppKeys.saleproInstallURL) ?? defaultApiURL;
      String spToken = prefs.getString(AppKeys.saleproSetupToken) ?? "";
      String token = prefs.getString(AppKeys.loginKey) ?? "";

      final dateRange = _getDateRangeFromKey(effectiveDateRangeKey);
      final startDate = dateRange['start']!;
      final endDate = dateRange['end']!;

      // Build URL like fetchData: serverUrl is the API base (e.g. https://x.com/api)
      final cleanUrl = serverUrl.endsWith('/') ? serverUrl.substring(0, serverUrl.length - 1) : serverUrl;
      final url = '$cleanUrl/dashboard-filter/$startDate/$endDate/$effectiveWarehouseId?token=$spToken';
      print('[DASHBOARD FILTER] Requesting: $url (warehouseId=$effectiveWarehouseId, start=$startDate, end=$endDate)');

      String? logId;
      final startTime = DateTime.now();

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

      if (mounted && logId != null) {
        context.read<DebugProvider>().logResponse(
          id: logId,
          statusCode: response.statusCode,
          responseBody: response.body,
          duration: duration,
        );
      }

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        print('[DASHBOARD FILTER] Response success=${responseData['success']}, hasData=${responseData['data'] != null}');

        if (responseData['success'] == true && responseData['data'] != null) {
          final filteredData = responseData['data'] as Map<String, dynamic>;
          print('[DASHBOARD FILTER] Filtered data: $filteredData');

          if (viewData != null && viewData!['data'] != null) {
            // Create a new map so Flutter detects the state change and rebuilds
            final existingData = viewData!['data'] as Map<String, dynamic>;
            final newData = <String, dynamic>{
              ...existingData,
              ...filteredData,
            };
            final newViewData = Map<String, dynamic>.from(viewData!);
            newViewData['data'] = newData;
            // Merge top-level sections returned by the filter
            for (final key in ['sales_channel', 'payment_methods', 'sales_summary', 'cashflow_chart', 'profit_chart', 'top_physical_products', 'top_digital_products', 'low_stock_count', 'out_of_stock_count', 'stock_count']) {
              if (responseData[key] != null) {
                newViewData[key] = responseData[key];
              }
            }

            if (mounted) {
              setState(() {
                viewData = newViewData;
                _isFilteringDashboard = false;
              });
              print('[DASHBOARD FILTER] State updated with new viewData.data: ${viewData!['data']}');
            } else {
              setState(() => _isFilteringDashboard = false);
            }
          } else {
            if (mounted) setState(() => _isFilteringDashboard = false);
          }
        } else {
          if (mounted) setState(() => _isFilteringDashboard = false);
        }
      } else {
        print('[DASHBOARD FILTER] Non-200 status: ${response.statusCode}, body: ${response.body}');
        if (mounted) setState(() => _isFilteringDashboard = false);
      }
    } catch (e) {
      print('[DASHBOARD FILTER] Error: $e');
      if (mounted) setState(() => _isFilteringDashboard = false);
    }
  }

  Future<void> fetchData({bool repeat = false}) async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    context.read<CommonDataProvider>().getData();

    final prefs = await SharedPreferences.getInstance();
    String serverUrl =
        prefs.getString(AppKeys.saleproInstallURL) ?? defaultApiURL;
    String spToken = prefs.getString(AppKeys.saleproSetupToken) ?? "";
    String token = prefs.getString(AppKeys.loginKey) ?? "";

    String url =
        "$serverUrl${widget.apiUrl.split('?')[0]}?token=$spToken${widget.apiUrl.split('?').length > 1 ? "&${widget.apiUrl.split('?')[1]}" : ""}";
    // Pass timeframe for dashboard so sales channel, payment methods, etc. match the selected filter
    if (widget.apiUrl.toLowerCase().contains('dashboard')) {
      url = '$url&timeframe=$_dashboardDateRangeKey';
    }

    // CACHE DISABLED - Always fetch fresh data
    // // Load cached data first if available (unless it's a refresh)
    // if (!repeat) {
    //   if (prefs.getString(widget.apiUrl) != null &&
    //       prefs.getString(widget.apiUrl)!.isNotEmpty) {
    //     try {
    //       final cachedData = jsonDecode(prefs.getString(widget.apiUrl)!);
    //       setState(() {
    //         viewData = cachedData;
    //         isLoading = false;
    //       });
    //     } catch (e) {
    //       // Invalid cached data, continue to fetch from network
    //     }
    //   }
    // }

    String? logId;
    final startTime = DateTime.now();

    try {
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
        final responseData = jsonDecode(response.body);

        // CACHE DISABLED - Don't save response to cache
        // // Cache the response for offline access
        // prefs.setString(widget.apiUrl, response.body);

        // Handle success response wrapper if present
        if (responseData['success'] == true) {
          viewData = responseData;
        } else if (responseData['success'] == false) {
          // Backend returned error with success: false
          setState(() {
            errorMessage =
                responseData['message'] ?? 'Unknown error from server';
            isLoading = false;
          });
          return;
        } else {
          viewData = responseData;
        }

        setState(() {
          isLoading = false;
        });
      } else {
        Message message = Message.fromJson(jsonDecode(response.body));
        setState(() {
          errorMessage = message.message;
          isLoading = false;
        });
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

      // Try to load cached data on network error
      if (prefs.getString(widget.apiUrl) != null &&
          prefs.getString(widget.apiUrl)!.isNotEmpty) {
        try {
          final cachedData = jsonDecode(prefs.getString(widget.apiUrl)!);
          setState(() {
            viewData = cachedData;
            isLoading = false;
          });
          prefs.setString(AppKeys.noInternetKey, "true");
          await context.read<CommonDataProvider>().checkInternet();
        } catch (e) {
          // Failed to parse cached data
          prefs.setString(AppKeys.noInternetKey, "true");
          await context.read<CommonDataProvider>().checkInternet();
          setState(() {
            errorMessage = "No internet connection";
            isLoading = false;
          });
        }
      } else {
        // No cached data available
        prefs.setString(AppKeys.noInternetKey, "true");
        await context.read<CommonDataProvider>().checkInternet();
        setState(() {
          errorMessage =
              "You are currently in offline mode and this page is not available in offline mode...";
          isLoading = false;
        });
      }
    } catch (e) {
      // Log error
      if (mounted && logId != null) {
        context.read<DebugProvider>().logResponse(
              id: logId,
              error: e.toString(),
              duration: DateTime.now().difference(startTime),
            );
      }
      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(viewData?['title'] ?? widget.title),
        actions: [
          const LanguageSwitchButton(),
          const PosMenuButton(),
          // Debug icon button
          if (viewData?['debug_bar'] == true)
            IconButton(
              icon: const Icon(Icons.bug_report),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const DebugScreen()),
                );
              },
              tooltip: "Debug Console",
            ),
          const ProfileMenuButton(),
        ],
      ),
      drawer: AppDrawer(),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator.adaptive(),
      );
    }

    if (errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 60, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'Error loading data',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(errorMessage ?? 'Unknown error'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: fetchData,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (viewData == null) {
      return const Center(
        child: Text('No data available'),
      );
    }

    // Detect view type from response
    final viewType = viewData!['view_type'] ?? 'default';
    
    // Check if this is a dashboard (by URL or view_type)
    if (widget.apiUrl.toLowerCase().contains('/dashboard') || viewType == 'dashboard') {
      return _buildDashboardView();
    }

    switch (viewType) {
      case 'statistics':
        return _buildStatisticsView();
      case 'balance_sheet':
        return _buildBalanceSheet();
      case 'chart':
        return _buildChartView();
      case 'calendar':
        return _buildCalendarView();
      case 'report':
        return _buildReportView();
      case 'summary':
        return _buildSummaryView();
      default:
        return _buildDefaultView();
    }
  }

  Widget _buildBalanceSheet() {
    final data = viewData!['data'] as Map<String, dynamic>?;

    if (data == null) {
      return const Center(child: Text('No balance sheet data available'));
    }

    return RefreshIndicator(
      onRefresh: () => fetchData(repeat: true),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.all(AppSpacing.kDefaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Assets Section
            if (data['assets'] != null) ...[
              _buildSectionHeader('Assets'),
              SizedBox(height: AppSpacing.kDefaultPadding * 0.5),
              _buildBalanceSheetSection(data['assets'] as Map<String, dynamic>),
              SizedBox(height: AppSpacing.kDefaultPadding * 1.5),
            ],

            // Liabilities Section
            if (data['liabilities'] != null) ...[
              _buildSectionHeader('Liabilities'),
              SizedBox(height: AppSpacing.kDefaultPadding * 0.5),
              _buildBalanceSheetSection(
                  data['liabilities'] as Map<String, dynamic>),
              SizedBox(height: AppSpacing.kDefaultPadding * 1.5),
            ],

            // Equity Section
            if (data['equity'] != null) ...[
              _buildSectionHeader('Equity'),
              SizedBox(height: AppSpacing.kDefaultPadding * 0.5),
              _buildBalanceSheetSection(data['equity'] as Map<String, dynamic>),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildBalanceSheetSection(Map<String, dynamic> section) {
    return Container(
      decoration: BoxDecoration(
        color: useThemeMode(
          context,
          light: getThemeColor(context)?.shade50,
          dark: getThemeColor(context)?.shade900.withOpacity(0.2),
        ),
        borderRadius: BorderRadius.circular(AppSpacing.kDefaultPadding),
      ),
      padding: EdgeInsets.all(AppSpacing.kDefaultPadding * 1.2),
      child: Column(
        children: section.entries.map((entry) {
          return Padding(
            padding: EdgeInsets.symmetric(
              vertical: AppSpacing.kDefaultPadding * 0.5,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  entry.key,
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: getThemeFont(context),
                    color: useThemeMode(
                      context,
                      light: AppColors.slateColor[700],
                      dark: AppColors.slateColor[200],
                    ),
                  ),
                ),
                Text(
                  entry.value.toString(),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    fontFamily: getThemeFont(context),
                    color: useThemeMode(
                      context,
                      light: AppColors.slateColor[900],
                      dark: AppColors.slateColor[50],
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildChartView() {
    final chartData = viewData!['chart_data'] as Map<String, dynamic>?;
    final chartType = viewData!['chart_type'] ?? 'bar';
    final subtitle = viewData!['subtitle'];

    if (chartData == null) {
      return const Center(child: Text('No chart data available'));
    }

    return RefreshIndicator(
      onRefresh: () => fetchData(repeat: true),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (subtitle != null) ...[
              Padding(
                padding: const EdgeInsets.only(left: 8, right: 8),
                child: Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    fontFamily: getThemeFont(context),
                    color: useThemeMode(
                      context,
                      light: AppColors.slateColor[600],
                      dark: AppColors.slateColor[300],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
            Container(
              decoration: BoxDecoration(
                color: useThemeMode(
                  context,
                  light: getThemeColor(context)?.shade50,
                  dark: getThemeColor(context)?.shade900.withOpacity(0.2),
                ),
                borderRadius: BorderRadius.circular(AppSpacing.kDefaultPadding),
              ),
              padding: EdgeInsets.all(AppSpacing.kDefaultPadding * 1.2),
              child: Column(
                children: [
                  SizedBox(
                    height: 300,
                    child: chartType == 'bar'
                        ? _buildBarChart(chartData)
                        : chartType == 'pie'
                            ? _buildPieChart(chartData)
                            : chartType == 'line'
                                ? _buildLineChart(chartData)
                                : Center(
                                    child: Text(
                                        'Unsupported chart type: $chartType')),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReportView() {
    final reportData = viewData!['report_data'] as List<dynamic>?;
    final columns = viewData!['columns'] as List<dynamic>?;

    if (reportData == null || columns == null) {
      return const Center(child: Text('No report data available'));
    }

    return RefreshIndicator(
      onRefresh: () => fetchData(repeat: true),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.all(AppSpacing.kDefaultPadding),
        child: Column(
          children: [
            // Summary cards if available
            if (viewData!['summary'] != null) ...[
              _buildSummaryCards(viewData!['summary'] as Map<String, dynamic>),
              SizedBox(height: AppSpacing.kDefaultPadding),
            ],

            // Report table
            Container(
              decoration: BoxDecoration(
                color: useThemeMode(
                  context,
                  light: getThemeColor(context)?.shade50,
                  dark: getThemeColor(context)?.shade900.withOpacity(0.2),
                ),
                borderRadius: BorderRadius.circular(AppSpacing.kDefaultPadding),
              ),
              padding: EdgeInsets.all(AppSpacing.kDefaultPadding * 1.2),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  headingTextStyle: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontFamily: getThemeFont(context),
                    fontSize: 14,
                    color: useThemeMode(
                      context,
                      light: getThemeColor(context),
                      dark: getThemeColor(context)?.shade200,
                    ),
                  ),
                  dataTextStyle: TextStyle(
                    fontFamily: getThemeFont(context),
                    fontSize: 13,
                    color: useThemeMode(
                      context,
                      light: AppColors.slateColor[700],
                      dark: AppColors.slateColor[200],
                    ),
                  ),
                  columns: columns.map((col) {
                    return DataColumn(
                      label: Text(
                        col['label'] ?? col.toString(),
                      ),
                    );
                  }).toList(),
                  rows: reportData.map((row) {
                    return DataRow(
                      cells: columns.map((col) {
                        final field = col['field'] ?? '';
                        return DataCell(Text(row[field]?.toString() ?? ''));
                      }).toList(),
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryView() {
    // Check if we have summary_boxes array (new format)
    if (viewData!['summary_boxes'] != null) {
      final summaryBoxes = viewData!['summary_boxes'] as List<dynamic>;

      return RefreshIndicator(
        onRefresh: () => fetchData(repeat: true),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (viewData!['subtitle'] != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16, left: 8, right: 8),
                  child: Text(
                    viewData!['subtitle'],
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      fontFamily: getThemeFont(context),
                      color: useThemeMode(
                        context,
                        light: AppColors.slateColor[600],
                        dark: AppColors.slateColor[300],
                      ),
                    ),
                  ),
                ),
              ...summaryBoxes.map((box) {
                final boxMap = box as Map<String, dynamic>;
                final title = boxMap['title'] ?? '';
                final items = boxMap['items'] as List<dynamic>? ?? [];

                return sb.SummaryBox(
                  title: title,
                  children: items.map<Widget>((item) {
                    final label = item['label'] ?? '';
                    final value = item['value'] ?? '';
                    return sb.SummaryItem(
                      title: label,
                      value: value.toString(),
                    );
                  }).toList(),
                );
              }),
            ],
          ),
        ),
      );
    }

    // Fallback to old format with summary map
    final summaryData = viewData!['summary'] as Map<String, dynamic>?;

    if (summaryData == null) {
      return const Center(child: Text('No summary data available'));
    }

    return RefreshIndicator(
      onRefresh: () => fetchData(repeat: true),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: _buildSummaryCards(summaryData),
      ),
    );
  }

  Widget _buildSummaryCards(Map<String, dynamic> summary) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: AppSpacing.kDefaultPadding,
        mainAxisSpacing: AppSpacing.kDefaultPadding,
        childAspectRatio: 1.5,
      ),
      itemCount: summary.length,
      itemBuilder: (context, index) {
        final entry = summary.entries.elementAt(index);
        return Container(
          decoration: BoxDecoration(
            color: useThemeMode(
              context,
              light: getThemeColor(context)?.shade50,
              dark: getThemeColor(context)?.shade900.withOpacity(0.2),
            ),
            borderRadius: BorderRadius.circular(AppSpacing.kDefaultPadding),
          ),
          padding: EdgeInsets.all(AppSpacing.kDefaultPadding),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                entry.key,
                style: TextStyle(
                  fontSize: 14,
                  fontFamily: getThemeFont(context),
                  color: useThemeMode(
                    context,
                    light: AppColors.slateColor[600],
                    dark: AppColors.slateColor[400],
                  ),
                ),
              ),
              SizedBox(height: AppSpacing.kDefaultPadding * 0.5),
              Text(
                entry.value.toString(),
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  fontFamily: getThemeFont(context),
                  color: useThemeMode(
                    context,
                    light: getThemeColor(context),
                    dark: getThemeColor(context)?.shade200,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatisticsView() {
    final widgets = viewData!['widgets'] as List<dynamic>? ?? [];

    if (widgets.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.info_outline, size: 60),
            const SizedBox(height: 16),
            const Text('No statistics data available'),
            const SizedBox(height: 8),
            Text('Keys in response: ${viewData?.keys.join(", ")}'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: fetchData,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => fetchData(repeat: true),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.all(AppSpacing.kDefaultPadding * 0.5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: widgets.map((widget) {
            return Padding(
              padding:
                  EdgeInsets.only(bottom: AppSpacing.kDefaultPadding * 0.5),
              child: _buildStatisticsWidget(widget),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildStatisticsWidget(Map<String, dynamic> widget) {
    final type = widget['type'] as String?;

    try {
      switch (type) {
        case 'stat_cards':
          return _buildStatCards(widget);
        case 'line_chart':
          final chartData = widget['data'] as Map<String, dynamic>? ?? {};
          return _buildLineChart(
            chartData,
            chartTitle: widget['title']?.toString(),
          );
        case 'bar_chart':
          final chartData = widget['data'] as Map<String, dynamic>? ?? {};
          return _buildBarChart(chartData);
        case 'tabbed_table':
          return _buildTabbedTable(widget);
        case 'table':
          return _buildTable(widget);
        default:
          return const SizedBox.shrink();
      }
    } catch (e) {
      return Card(
        color: Colors.red.shade50,
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.kDefaultPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Error rendering $type widget',
                style: const TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                e.toString(),
                style: const TextStyle(fontSize: 12),
              ),
            ],
          ),
        ),
      );
    }
  }

  Widget _buildStatCards(Map<String, dynamic> data) {
    final cards = data['cards'] as List<dynamic>? ?? [];

    return Column(
      children: cards.map((card) {
        return Padding(
          padding: EdgeInsets.only(bottom: AppSpacing.kDefaultPadding * 0.5),
          child: Container(
            padding: EdgeInsets.all(AppSpacing.kDefaultPadding),
            decoration: BoxDecoration(
              color: useThemeMode(
                context,
                light: getThemeColor(context)?.shade50,
                dark: getThemeColor(context)?.shade900.withOpacity(0.2),
              ),
              borderRadius:
                  BorderRadius.circular(AppSpacing.kDefaultPadding * 0.5),
            ),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(AppSpacing.kDefaultPadding * 0.8),
                  decoration: BoxDecoration(
                    color: Color(
                      int.parse(
                        card['color'].toString().replaceAll('#', '0xFF'),
                      ),
                    ),
                    borderRadius: BorderRadius.circular(
                      AppSpacing.kDefaultPadding,
                    ),
                  ),
                  child: HeroIcon(
                    _getIconData(card['icon']),
                    color: Colors.white,
                    size: AppSpacing.kDefaultPadding * 2.5,
                  ),
                ),
                SizedBox(width: AppSpacing.kDefaultPadding),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        card['title'] ?? '',
                        style: TextStyle(
                          fontSize: AppSpacing.kDefaultPadding * 1.2,
                          fontFamily: getThemeFont(context),
                          color: useThemeMode(
                            context,
                            light: getThemeColor(context)?.shade600,
                            dark: getThemeColor(context)?.shade300,
                          ),
                        ),
                      ),
                      SizedBox(height: AppSpacing.kDefaultPadding * 0.3),
                      Text(
                        card['value'] ?? '',
                        style: TextStyle(
                          fontSize: AppSpacing.kDefaultPadding * 1.6,
                          fontWeight: FontWeight.bold,
                          fontFamily: getThemeFont(context),
                          color: useThemeMode(
                            context,
                            light: AppColors.textPrimary,
                            dark: AppColors.greyscaleColor[100]!,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildTabbedTable(Map<String, dynamic> data) {
    final title = data['title'] as String? ?? '';
    final tabs = data['tabs'] as List<dynamic>? ?? [];

    return Container(
      decoration: BoxDecoration(
        color: useThemeMode(
          context,
          light: getThemeColor(context)?.shade50,
          dark: getThemeColor(context)?.shade900.withOpacity(0.2),
        ),
        borderRadius: BorderRadius.circular(AppSpacing.kDefaultPadding * 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.all(AppSpacing.kDefaultPadding),
            child: Text(
              title,
              style: TextStyle(
                fontSize: AppSpacing.kDefaultPadding * 1.6,
                fontWeight: FontWeight.bold,
                fontFamily: getThemeFont(context),
                color: useThemeMode(
                  context,
                  light: AppColors.textPrimary,
                  dark: AppColors.greyscaleColor[100]!,
                ),
              ),
            ),
          ),
          SizedBox(
            height: AppSpacing.kDefaultPadding * 35,
            child: DefaultTabController(
              length: tabs.length,
              child: Column(
                children: [
                  TabBar(
                    isScrollable: true,
                    labelColor: useThemeMode(
                      context,
                      light: AppColors.textPrimary,
                      dark: AppColors.greyscaleColor[100]!,
                    ),
                    unselectedLabelColor: useThemeMode(
                      context,
                      light: getThemeColor(context)?.shade500,
                      dark: getThemeColor(context)?.shade500,
                    ),
                    indicatorColor: getThemeColor(context),
                    tabs: tabs
                        .map((tab) => Tab(text: tab['title'] as String? ?? ''))
                        .toList(),
                  ),
                  Expanded(
                    child: TabBarView(
                      children: tabs.map((tab) {
                        return _buildSimpleTable(tab);
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTable(Map<String, dynamic> data) {
    final title = data['title'] as String? ?? '';

    return Container(
      decoration: BoxDecoration(
        color: useThemeMode(
          context,
          light: getThemeColor(context)?.shade50,
          dark: getThemeColor(context)?.shade900.withOpacity(0.2),
        ),
        borderRadius: BorderRadius.circular(AppSpacing.kDefaultPadding * 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.all(AppSpacing.kDefaultPadding),
            child: Text(
              title,
              style: TextStyle(
                fontSize: AppSpacing.kDefaultPadding * 1.6,
                fontWeight: FontWeight.bold,
                fontFamily: getThemeFont(context),
                color: useThemeMode(
                  context,
                  light: AppColors.textPrimary,
                  dark: AppColors.greyscaleColor[100]!,
                ),
              ),
            ),
          ),
          _buildSimpleTable(data),
        ],
      ),
    );
  }

  Widget _buildSimpleTable(Map<String, dynamic> data) {
    final columns = data['columns'] as List<dynamic>? ?? [];
    final rows = data['rows'] as List<dynamic>? ?? [];

    if (rows.isEmpty) {
      return Padding(
        padding: EdgeInsets.all(AppSpacing.kDefaultPadding),
        child: Center(
          child: Text(
            'No data available',
            style: TextStyle(
              fontFamily: getThemeFont(context),
              color: useThemeMode(
                context,
                light: getThemeColor(context)?.shade500,
                dark: getThemeColor(context)?.shade400,
              ),
            ),
          ),
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.all(AppSpacing.kDefaultPadding * 0.5),
      child: DataTable(
        headingRowHeight: AppSpacing.kDefaultPadding * 4,
        columns: columns.map((col) {
          return DataColumn(
            label: Text(
              col['label'] as String? ?? '',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontFamily: getThemeFont(context),
                color: useThemeMode(
                  context,
                  light: AppColors.textPrimary,
                  dark: AppColors.greyscaleColor[100]!,
                ),
              ),
            ),
          );
        }).toList(),
        rows: rows.map((row) {
          final rowData = row as Map<String, dynamic>;
          return DataRow(
            cells: columns.map((col) {
              final field = col['field'] as String;
              final value = rowData[field]?.toString() ?? '';
              return DataCell(
                Text(
                  value,
                  style: TextStyle(
                    fontFamily: getThemeFont(context),
                    color: useThemeMode(
                      context,
                      light: getThemeColor(context)?.shade700,
                      dark: getThemeColor(context)?.shade300,
                    ),
                  ),
                ),
              );
            }).toList(),
          );
        }).toList(),
      ),
    );
  }

  HeroIcons _getIconData(String? iconName) {
    switch (iconName) {
      case 'chartBar':
        return HeroIcons.chartBar;
      case 'trophy':
        return HeroIcons.trophy;
      case 'backward':
        return HeroIcons.backward;
      case 'forward':
        return HeroIcons.forward;
      default:
        return HeroIcons.questionMarkCircle;
    }
  }

  Widget _buildDefaultView() {
    return RefreshIndicator(
      onRefresh: () => fetchData(repeat: true),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.all(AppSpacing.kDefaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              decoration: BoxDecoration(
                color: useThemeMode(
                  context,
                  light: getThemeColor(context)?.shade50,
                  dark: getThemeColor(context)?.shade900.withOpacity(0.2),
                ),
                borderRadius: BorderRadius.circular(AppSpacing.kDefaultPadding),
              ),
              padding: EdgeInsets.all(AppSpacing.kDefaultPadding * 1.2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: viewData!.entries.map((entry) {
                  if (entry.key == 'debug_bar' || entry.key == 'view_type') {
                    return const SizedBox.shrink();
                  }

                  return Padding(
                    padding: EdgeInsets.symmetric(
                      vertical: AppSpacing.kDefaultPadding * 0.5,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _formatKey(entry.key),
                          style: TextStyle(
                            fontSize: 14,
                            fontFamily: getThemeFont(context),
                            fontWeight: FontWeight.w500,
                            color: useThemeMode(
                              context,
                              light: AppColors.slateColor[600],
                              dark: AppColors.slateColor[400],
                            ),
                          ),
                        ),
                        SizedBox(height: AppSpacing.kDefaultPadding * 0.25),
                        Text(
                          entry.value.toString(),
                          style: TextStyle(
                            fontSize: 16,
                            fontFamily: getThemeFont(context),
                            color: useThemeMode(
                              context,
                              light: AppColors.slateColor[900],
                              dark: AppColors.slateColor[50],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: EdgeInsets.only(left: AppSpacing.kDefaultPadding * 0.5),
      child: Text(
        title,
        style: TextStyle(
          fontSize: AppSpacing.kDefaultPadding * 1.3,
          fontWeight: FontWeight.bold,
          fontFamily: getThemeFont(context),
          color: useThemeMode(
            context,
            light: getThemeColor(context),
            dark: getThemeColor(context)?.shade200,
          ),
        ),
      ),
    );
  }

  String _formatKey(String key) {
    return key
        .replaceAll('_', ' ')
        .split(' ')
        .map((word) =>
            word.isEmpty ? '' : word[0].toUpperCase() + word.substring(1))
        .join(' ');
  }

  // Chart rendering methods
  Widget _buildBarChart(Map<String, dynamic> chartData) {
    final labels = (chartData['labels'] as List?)?.cast<String>() ?? [];
    final datasets =
        (chartData['datasets'] as List?)?.cast<Map<String, dynamic>>() ?? [];

    if (datasets.isEmpty || labels.isEmpty) {
      return const Center(child: Text('No data available for chart'));
    }

    final dataList = datasets[0]['data'] as List?;
    if (dataList == null || dataList.isEmpty) {
      return const Center(child: Text('No data available for chart'));
    }

    // Safely parse data - backend may send strings from number_format()
    final data = dataList.map((e) {
      if (e is num) return e;
      if (e is String) return num.tryParse(e.replaceAll(',', '')) ?? 0;
      return 0;
    }).toList();

    if (data.isEmpty) {
      return const Center(child: Text('No data available for chart'));
    }

    // Calculate max value, ensure it's not zero to avoid infinity
    final maxValue = data.isEmpty ? 0 : data.reduce((a, b) => a > b ? a : b);
    final maxY = (maxValue > 0 ? maxValue : 100).toDouble() * 1.2;

    return SizedBox(
      height: 250, // Fixed height to prevent infinite size
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.kDefaultPadding),
        child: BarChart(
          BarChartData(
            alignment: BarChartAlignment.spaceAround,
            maxY: maxY,
            barTouchData: BarTouchData(enabled: true),
            titlesData: FlTitlesData(
              show: true,
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (value, meta) {
                    if (value.toInt() >= 0 && value.toInt() < labels.length) {
                      return Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          labels[value.toInt()],
                          style: const TextStyle(fontSize: 10),
                          textAlign: TextAlign.center,
                        ),
                      );
                    }
                    return const Text('');
                  },
                  reservedSize: 60,
                ),
              ),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 40,
                  getTitlesWidget: (value, meta) {
                    return Text(
                      value.toInt().toString(),
                      style: const TextStyle(fontSize: 10),
                    );
                  },
                ),
              ),
              topTitles:
                  const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              rightTitles:
                  const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            ),
            borderData: FlBorderData(show: false),
            barGroups: List.generate(
              data.length,
              (index) => BarChartGroupData(
                x: index,
                barRods: [
                  BarChartRodData(
                    toY: data[index].toDouble(),
                    color: const Color(0xFF733686),
                    width: 20,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(6),
                      topRight: Radius.circular(6),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPieChart(Map<String, dynamic> chartData) {
    final labels = (chartData['labels'] as List?)?.cast<String>() ?? [];
    final datasets =
        (chartData['datasets'] as List?)?.cast<Map<String, dynamic>>() ?? [];

    if (datasets.isEmpty || labels.isEmpty) {
      return const Center(child: Text('No data available for chart'));
    }

    final dataList = datasets[0]['data'] as List?;
    if (dataList == null || dataList.isEmpty) {
      return const Center(child: Text('No data available for chart'));
    }

    // Safely parse data - backend may send strings from number_format()
    final data = dataList.map((e) {
      if (e is num) return e;
      if (e is String) return num.tryParse(e.replaceAll(',', '')) ?? 0;
      return 0;
    }).toList();

    if (data.isEmpty) {
      return const Center(child: Text('No data available for chart'));
    }

    final colors = [
      const Color(0xFF733686),
      const Color(0xFF2ecc71),
      const Color(0xFF3498db),
      const Color(0xFFe74c3c),
      const Color(0xFFf39c12),
    ];

    return PieChart(
      PieChartData(
        sections: List.generate(
          data.length,
          (index) => PieChartSectionData(
            value: data[index].toDouble(),
            title: '${data[index]}',
            color: colors[index % colors.length],
            radius: 100,
          ),
        ),
      ),
    );
  }

  Widget _buildLineChart(Map<String, dynamic> chartData, {String? chartTitle}) {
    final labels = (chartData['labels'] as List?)?.cast<String>() ?? [];
    final datasets =
        (chartData['datasets'] as List?)?.cast<Map<String, dynamic>>() ?? [];

    if (datasets.isEmpty || labels.isEmpty) {
      return const Center(child: Text('No data available for chart'));
    }

    final dataList = datasets[0]['data'] as List?;
    if (dataList == null || dataList.isEmpty) {
      return const Center(child: Text('No data available for chart'));
    }

    // Safely parse data - backend may send strings from number_format()
    final data = dataList.map((e) {
      if (e is num) return e;
      if (e is String) return num.tryParse(e.replaceAll(',', '')) ?? 0;
      return 0;
    }).toList();

    // For payment-method trend charts (e.g. "Total Transaction Amount"),
    // remove methods that were intentionally removed from payment methods card.
    final lowerTitle = (chartTitle ?? chartData['title']?.toString() ?? '').toLowerCase();
    final shouldFilterPaymentMethods = lowerTitle.contains('total transaction amount') ||
        lowerTitle.contains('payment method') ||
        labels.any((l) {
          final x = l.toLowerCase().trim();
          return x == 'qr' || x == 'wallet' || x == 'credit/iou' || x == 'credit iou' || x == 'others';
        });

    final filteredLabels = <String>[];
    final filteredData = <num>[];
    if (shouldFilterPaymentMethods) {
      for (int i = 0; i < labels.length && i < data.length; i++) {
        final key = labels[i].toLowerCase().trim();
        if (key == 'qr' || key == 'wallet' || key == 'credit/iou' || key == 'credit iou' || key == 'others') {
          continue;
        }
        filteredLabels.add(labels[i]);
        filteredData.add(data[i]);
      }
    } else {
      filteredLabels.addAll(labels);
      filteredData.addAll(data);
    }

    if (filteredData.isEmpty) {
      return const Center(child: Text('No data available for chart'));
    }

    // Calculate max value, ensure it's not zero to avoid infinity
    final maxValue = filteredData.isEmpty ? 0 : filteredData.reduce((a, b) => a > b ? a : b);
    final minValue = filteredData.isEmpty ? 0 : filteredData.reduce((a, b) => a < b ? a : b);
    final maxY = (maxValue > 0 ? maxValue : 100).toDouble() * 1.2;
    final minY = (minValue < 0 ? minValue : 0).toDouble();

    return SizedBox(
      height: 250, // Fixed height to prevent infinite size
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.kDefaultPadding),
        child: LineChart(
          LineChartData(
            maxY: maxY,
            minY: minY,
            titlesData: FlTitlesData(
              show: true,
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (value, meta) {
                    if (value.toInt() >= 0 && value.toInt() < filteredLabels.length) {
                      return Text(
                        filteredLabels[value.toInt()],
                        style: const TextStyle(fontSize: 10),
                      );
                    }
                    return const Text('');
                  },
                ),
              ),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 40,
                ),
              ),
              topTitles:
                  const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              rightTitles:
                  const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            ),
            borderData: FlBorderData(show: true),
            lineBarsData: [
              LineChartBarData(
                spots: List.generate(
                  filteredData.length,
                  (index) => FlSpot(index.toDouble(), filteredData[index].toDouble()),
                ),
                isCurved: true,
                color: const Color(0xFF733686),
                barWidth: 3,
                dotData: const FlDotData(show: true),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Calendar view for daily reports
  Widget _buildCalendarView() {
    final calendarData = viewData!['calendar_data'] as Map<String, dynamic>?;
    final subtitle = viewData!['subtitle'];

    if (calendarData == null) {
      return const Center(child: Text('No calendar data available'));
    }

    // Convert days List to Map indexed by day number
    final daysList = calendarData['days'] as List<dynamic>? ?? [];
    final Map<String, dynamic> days = {};
    for (var dayData in daysList) {
      if (dayData is Map<String, dynamic> && dayData['day'] != null) {
        days[dayData['day'].toString()] = dayData;
      }
    }

    final numberOfDays =
        int.tryParse(calendarData['number_of_days'].toString()) ?? 30;
    final startDay = int.tryParse(calendarData['start_day'].toString()) ?? 1;
    final monthName = calendarData['month_name'] ?? '';
    final year = calendarData['year'];
    final prevYear = calendarData['prev_year'];
    final prevMonth = calendarData['prev_month'];
    final nextYear = calendarData['next_year'];
    final nextMonth = calendarData['next_month'];

    return _CalendarViewContent(
      days: days,
      numberOfDays: numberOfDays,
      startDay: startDay,
      monthName: monthName,
      year: year,
      subtitle: subtitle,
      prevYear: prevYear,
      prevMonth: prevMonth,
      nextYear: nextYear,
      nextMonth: nextMonth,
      apiUrl: widget.apiUrl,
      title: widget.title,
      onRefresh: () => fetchData(repeat: true),
    );
  }

  Widget _buildDashboardView() {
    final loc = AppLocalizations.of(context);
    final data = viewData!['data'] as Map<String, dynamic>?;
    // Fix currency - if it's "1" or numeric, default to "J$" (Jamaican Dollars)
    final rawCurrency = viewData!['currency'];
    final currency = (rawCurrency == null || rawCurrency == '1' || rawCurrency.toString().trim().isEmpty) 
        ? 'J\$' 
        : rawCurrency.toString();
    final decimal = viewData!['decimal'] ?? 2;
    final salesChannel = viewData!['sales_channel'] as Map<String, dynamic>?;
    final paymentMethods = viewData!['payment_methods'] as Map<String, dynamic>?;
    final salesSummary = viewData!['sales_summary'] as Map<String, dynamic>?;
    final cashflowChart = viewData!['cashflow_chart'] as Map<String, dynamic>?;

    // Log raw dashboard data received from backend
    print('[DASHBOARD] Raw data received from backend:');
    print('[DASHBOARD] data: $data');
    print('[DASHBOARD] currency: $currency');
    print('[DASHBOARD] decimal: $decimal');
    if (data != null) {
      print('[DASHBOARD] todays_sales (raw): ${data['todays_sales']} (type: ${data['todays_sales'].runtimeType})');
      print('[DASHBOARD] mtd_sales (raw): ${data['mtd_sales']} (type: ${data['mtd_sales'].runtimeType})');
      print('[DASHBOARD] wallet_balance (raw): ${data['wallet_balance']} (type: ${data['wallet_balance'].runtimeType})');
      print('[DASHBOARD] expense (raw): ${data['expense']} (type: ${data['expense'].runtimeType})');
      print('[DASHBOARD] profit (raw): ${data['profit']} (type: ${data['profit'].runtimeType})');
      print('[DASHBOARD] stock_value (raw): ${data['stock_value']} (type: ${data['stock_value'].runtimeType})');
    }

    if (data == null) {
      return Center(child: Text(loc.dashboardNoDataAvailable));
    }

    final userName = viewData!['user_name']?.toString() ?? '';
    final firstName = userName.trim().isEmpty ? 'there' : userName.split(' ').first;
    final warehousesList = viewData!['warehouses'] as List<dynamic>? ?? [];
    
    // Debug: Log warehouses to help diagnose dropdown issues
    print('[DASHBOARD] Warehouses received: ${warehousesList.length}');
    for (var i = 0; i < warehousesList.length && i < 3; i++) {
      print('[DASHBOARD] Warehouse $i: ${warehousesList[i]} (type: ${warehousesList[i].runtimeType})');
    }

    return RefreshIndicator(
      onRefresh: () => fetchData(repeat: true),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDashboardHeader(
              loc: loc,
              firstName: firstName,
              warehouses: warehousesList,
              selectedWarehouseId: _dashboardWarehouseId,
              selectedDateKey: _dashboardDateRangeKey,
              onWarehouseChanged: (id) {
                print('[DASHBOARD] Warehouse changed to: $id');
                setState(() {
                  _dashboardWarehouseId = id;
                });
                // Use the new id directly to avoid any timing issues
                fetchFilteredDashboardData(warehouseId: id);
              },
              onDateRangeChanged: (key) {
                print('[DASHBOARD] Date range changed to: $key');
                setState(() {
                  _dashboardDateRangeKey = key;
                });
                // Use the new key directly to avoid any timing issues
                fetchFilteredDashboardData(dateRangeKey: key);
              },
            ),
            if (_isFilteringDashboard)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8.0),
                child: Center(child: CircularProgressIndicator()),
              ),
            const SizedBox(height: 20),
            // Dashboard Cards Grid (2 columns) - includes Stock Count and Out of Stock SKU
            _buildDashboardCardsGrid(viewData!, currency, decimal, _dashboardDateRangeKey, loc),
            const SizedBox(height: 20),
            // Sales Channel Card - COMMENTED OUT (not deleted)
            // if (salesChannel != null) _buildSalesChannelCard(salesChannel, currency, decimal, _getTimeframeLabel(_dashboardDateRangeKey)),
            const SizedBox(height: 20),
            // Payment Methods Card
            if (paymentMethods != null) _buildPaymentMethodsCard(paymentMethods, currency, decimal, _getTimeframeLabel(loc, _dashboardDateRangeKey)),
            const SizedBox(height: 20),
            // Sales Summary Card
            if (salesSummary != null) _buildSalesSummaryCard(salesSummary, currency, decimal, _getTimeframeLabel(loc, _dashboardDateRangeKey)),
            const SizedBox(height: 20),
            // Cashflow Chart
            if (cashflowChart != null) _buildCashflowChart(cashflowChart, currency, decimal, _getTimeframeLabel(loc, _dashboardDateRangeKey)),
            const SizedBox(height: 20),
            // Profit Overview Chart
            if (viewData!['profit_chart'] != null) _buildProfitChart(viewData!['profit_chart'] as Map<String, dynamic>, currency, decimal, _getTimeframeLabel(loc, _dashboardDateRangeKey)),
            const SizedBox(height: 20),
            // Top Products Section
            _buildTopProductsSection(viewData!, currency, decimal, _getTimeframeLabel(loc, _dashboardDateRangeKey), loc),
            // const SizedBox(height: 20),
            // // Stock Status Cards
            // _buildStockStatusCards(viewData!),
            // const SizedBox(height: 20),
            // // Status Cards (Open Purchase Orders, Pending Refunds, Unpaid Invoices, Register Status)
            // _buildStatusCards(viewData!, currency, decimal),
            // const SizedBox(height: 20),
            // // Customer Insights and Top Spenders
            // _buildCustomerSection(viewData!, currency, decimal),
          ],
        ),
      ),
    );
  }

  static const String _whatsappCommunityUrl = 'https://chat.whatsapp.com/JrSgWukioAGCVuyoYZpa3b';

  List<DropdownMenuItem<int>> _buildWarehouseDropdownItems(BuildContext context, List<dynamic> warehouses, AppLocalizations loc) {
    final textStyle = TextStyle(
      fontSize: 14,
      fontFamily: getThemeFont(context),
      color: useThemeMode(context, light: const Color(0xFF030712), dark: Colors.white),
    );
    final list = <DropdownMenuItem<int>>[
      DropdownMenuItem<int>(value: 0, child: Text(loc.dashboardAllWarehouses, style: textStyle)),
    ];
    
    print('[DASHBOARD] Building warehouse dropdown from ${warehouses.length} warehouses');
    
    for (final w in warehouses) {
      int? id;
      String name = '';
      
      // Handle both Map and object types (from JSON decode)
      if (w is Map<String, dynamic>) {
        id = w['id'] is int ? w['id'] as int : int.tryParse(w['id']?.toString() ?? '');
        name = w['name']?.toString() ?? '';
      } else {
        // Try to access as object properties (JSON objects from Laravel)
        try {
          // Convert to Map if possible
          final wMap = w as Map<String, dynamic>?;
          if (wMap != null) {
            id = wMap['id'] is int ? wMap['id'] as int : int.tryParse(wMap['id']?.toString() ?? '');
            name = wMap['name']?.toString() ?? '';
          } else {
            // Try dynamic access
            final idValue = (w as dynamic).id;
            id = idValue is int ? idValue : int.tryParse(idValue?.toString() ?? '');
            name = (w as dynamic).name?.toString() ?? '';
          }
        } catch (e) {
          print('[DASHBOARD] Error parsing warehouse: $e, warehouse: $w');
          continue;
        }
      }
      
      if (id == null || id == 0) {
        print('[DASHBOARD] Skipping warehouse with invalid id: $id');
        continue;
      }
      
      print('[DASHBOARD] Adding warehouse: id=$id, name=$name');
      list.add(DropdownMenuItem<int>(value: id, child: Text(name.isEmpty ? loc.dashboardWarehouseNumber(id) : name, style: textStyle)));
    }
    
    print('[DASHBOARD] Total dropdown items: ${list.length}');
    return list;
  }

  List<DropdownMenuItem<String>> _buildDateRangeDropdownItems(BuildContext context, List<Map<String, String>> options) {
    final textStyle = TextStyle(
      fontSize: 14,
      fontFamily: getThemeFont(context),
      color: useThemeMode(context, light: const Color(0xFF030712), dark: Colors.white),
    );
    final list = <DropdownMenuItem<String>>[];
    for (final o in options) {
      list.add(DropdownMenuItem<String>(
        value: o['key'] ?? '',
        child: Text(o['label'] ?? '', style: textStyle),
      ));
    }
    return list;
  }

  Widget _buildDashboardHeader({
    required AppLocalizations loc,
    required String firstName,
    required List<dynamic> warehouses,
    required int selectedWarehouseId,
    required String selectedDateKey,
    required ValueChanged<int> onWarehouseChanged,
    required ValueChanged<String> onDateRangeChanged,
  }) {
    final dateOptions = <Map<String, String>>[
      {'key': 'today', 'label': loc.dashboardFilterToday},
      {'key': 'last7', 'label': loc.dashboardFilterLast7Days},
      {'key': 'month', 'label': loc.dashboardFilterThisMonth},
      {'key': 'year', 'label': loc.dashboardFilterThisYear},
    ];
    final displayName = firstName == 'there'
        ? loc.dashboardWelcomeGuestName
        : '${firstName[0].toUpperCase()}${firstName.length > 1 ? firstName.substring(1).toLowerCase() : ''}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Welcome + Join WhatsApp Community row
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    loc.dashboardWelcomeBack(displayName),
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w500,
                      fontFamily: getThemeFont(context),
                      color: useThemeMode(context, light: const Color(0xFF030712), dark: Colors.white),
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    loc.dashboardSubtitleAssessBusiness,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      fontFamily: getThemeFont(context),
                      color: useThemeMode(context, light: const Color(0xFF707070), dark: Colors.white70),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Material(
              color: const Color(0xFF25D366),
              borderRadius: BorderRadius.circular(10),
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () async {
                  if (!mounted) return;
                  // WebView flow kept for reference; external link handling is preferred.
                  // await Navigator.of(context).push(
                  //   MaterialPageRoute(
                  //     builder: (_) => const WebviewScreen(
                  //       title: 'Join our Whatsapp Community',
                  //       url: _whatsappCommunityUrl,
                  //       useAuthWrapper: false,
                  //       showBackOnlyAppBar: true,
                  //     ),
                  //   ),
                  // );

                  final communityUri = Uri.parse(_whatsappCommunityUrl);
                  await launchUrl(
                    communityUri,
                    mode: LaunchMode.externalApplication,
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const FaIcon(
                        FontAwesomeIcons.whatsapp,
                        color: Colors.white,
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        loc.dashboardJoinWhatsappCommunity,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          fontFamily: getThemeFont(context),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        // All locations + Date range filters
        Row(
          children: [
            // All locations dropdown
            Expanded(
              child: Container(
                height: 48,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: useThemeMode(context, light: Colors.white, dark: getThemeColor(context)?.shade800),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 1.5,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<int>(
                    value: selectedWarehouseId,
                    isExpanded: true,
                    icon: Icon(Icons.keyboard_arrow_down, color: useThemeMode(context, light: const Color(0xFF030712), dark: Colors.white70)),
                    items: _buildWarehouseDropdownItems(context, warehouses, loc),
                    onChanged: (v) {
                      print('[DASHBOARD] Dropdown onChanged called with value: $v');
                      onWarehouseChanged(v ?? 0);
                    },
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            // Date range dropdown
            Expanded(
              child: Container(
                height: 48,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: useThemeMode(context, light: Colors.white, dark: getThemeColor(context)?.shade800),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 1.5,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: selectedDateKey,
                    isExpanded: true,
                    icon: Icon(Icons.keyboard_arrow_down, color: useThemeMode(context, light: const Color(0xFF030712), dark: Colors.white70)),
                    items: _buildDateRangeDropdownItems(context, dateOptions),
                    onChanged: (v) => onDateRangeChanged(v ?? 'last7'),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Map<String, String> _periodSalesTitles(AppLocalizations loc) => {
        'today': loc.dashboardTodaysSales,
        'last7': loc.dashboardSalesLast7Days,
        'month': loc.dashboardSalesThisMonth,
        'year': loc.dashboardSalesThisYear,
      };

  Widget _buildDashboardCardsGrid(Map<String, dynamic> viewData, String currency, int decimal, String dateRangeKey, AppLocalizations loc) {
    final data = viewData['data'] as Map<String, dynamic>? ?? {};
    // Helper function to safely convert to double
    double toDouble(dynamic value) {
      if (value == null) return 0.0;
      if (value is double) return value;
      if (value is int) return value.toDouble();
      if (value is String) return double.tryParse(value) ?? 0.0;
      return 0.0;
    }

    final todaysSalesConverted = toDouble(data['todays_sales']);
    final periodSalesConverted = toDouble(data['period_sales']);
    final mtdSalesConverted = toDouble(data['mtd_sales']);
    final walletBalanceConverted = toDouble(data['wallet_balance']);
    final expenseConverted = toDouble(data['expense']);
    final profitConverted = toDouble(data['profit']);
    final stockValueConverted = toDouble(data['stock_value']);
    final stockCount = (data['stock_count'] ?? viewData['stock_count'] ?? 0) is int
        ? (data['stock_count'] ?? viewData['stock_count'] ?? 0) as int
        : int.tryParse((data['stock_count'] ?? viewData['stock_count'] ?? 0).toString()) ?? 0;
    final outOfStockCount = (data['out_of_stock_count'] ?? viewData['out_of_stock_count'] ?? 0) is int
        ? (data['out_of_stock_count'] ?? viewData['out_of_stock_count'] ?? 0) as int
        : int.tryParse((data['out_of_stock_count'] ?? viewData['out_of_stock_count'] ?? 0).toString()) ?? 0;

    // First card: when date range is "today" show today's sales; otherwise show period sales
    final firstCardValue = dateRangeKey == 'today' ? todaysSalesConverted : (periodSalesConverted > 0 ? periodSalesConverted : todaysSalesConverted);
    final periodTitles = _periodSalesTitles(loc);
    final firstCardTitle = periodTitles[dateRangeKey] ?? loc.dashboardPeriodSales;

    final cards = [
      {
        'title': firstCardTitle,
        'value': firstCardValue,
        'key': dateRangeKey == 'today' ? 'todays_sales' : 'period_sales',
      },
      {
        'title': loc.dashboardMtdSales,
        'value': mtdSalesConverted,
        'key': 'mtd_sales',
      },
      {
        'title': loc.dashboardWalletBalance,
        'value': walletBalanceConverted,
        'key': 'wallet_balance',
      },
      {
        'title': loc.dashboardTotalExpenses,
        'value': expenseConverted,
        'key': 'expense',
      },
      {
        'title': loc.dashboardNetProfit,
        'value': profitConverted,
        'key': 'profit',
      },
      {
        'title': loc.dashboardStockValue,
        'value': stockValueConverted,
        'key': 'stock_value',
        'isCurrency': false, // Stock value is not a currency amount
      },
      {
        'title': loc.dashboardStockCount,
        'value': stockCount.toDouble(),
        'key': 'stock_count',
        'isCurrency': false,
        'formatAsInt': true,
      },
      {
        'title': loc.dashboardOutOfStockSku,
        'value': outOfStockCount.toDouble(),
        'key': 'out_of_stock_count',
        'isCurrency': false,
        'formatAsInt': true,
        'suffix': loc.dashboardSkusSuffix,
      },
    ];

    return Wrap(
      spacing: 8,
      runSpacing: 15,
      children: cards.map((card) {
        return SizedBox(
          width: (MediaQuery.of(context).size.width - 30 - 8) / 2, // 2 columns with spacing
          child: _buildDashboardCard(
            title: card['title'] as String,
            value: card['value'] as double,
            currency: currency,
            decimal: decimal,
            isCurrency: card['isCurrency'] as bool? ?? true,
            formatAsInt: card['formatAsInt'] as bool? ?? false,
            suffix: card['suffix'] as String?,
          ),
        );
      }).toList(),
    );
  }

  Widget _buildDashboardCard({
    required String title,
    required double value,
    required String currency,
    required int decimal,
    bool isCurrency = true,
    bool formatAsInt = false,
    String? suffix,
  }) {
    // Format number with or without currency
    String formattedValue;
    if (isCurrency) {
      formattedValue = _formatCurrency(value, currency, decimal);
    } else if (formatAsInt) {
      final intVal = value.toInt();
      formattedValue = intVal.toString().replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (m) => '${m[1]},',
      );
      if (suffix != null) formattedValue = '$formattedValue$suffix';
    } else {
      formattedValue = _formatNumber(value, decimal);
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE8E8E9), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Color(0xFF161924),
              letterSpacing: -0.32,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 20),
          // Value
          Text(
            formattedValue,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w500,
              color: Color(0xFF0D141D),
              letterSpacing: -0.4,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }

  String _formatCurrency(double value, String currency, int decimal) {
    print('[FORMAT CURRENCY] Input: value=$value, currency="$currency", decimal=$decimal');
    
    // Format number with proper decimal places and thousand separators
    final formatted = value.toStringAsFixed(decimal);
    print('[FORMAT CURRENCY] After toStringAsFixed: "$formatted"');
    
    final parts = formatted.split('.');
    final integerPart = parts[0];
    final decimalPart = parts.length > 1 ? parts[1] : '';
    print('[FORMAT CURRENCY] Parts: integerPart="$integerPart", decimalPart="$decimalPart"');
    
    // Add thousand separators
    String formattedInteger = '';
    for (int i = integerPart.length - 1; i >= 0; i--) {
      formattedInteger = integerPart[i] + formattedInteger;
      if ((integerPart.length - i) % 3 == 0 && i > 0) {
        formattedInteger = ',' + formattedInteger;
      }
    }
    print('[FORMAT CURRENCY] After thousand separators: "$formattedInteger"');
    
    // Combine with currency symbol
    String result;
    if (currency == '\$' || currency == 'USD' || currency.trim().isEmpty) {
      result = '\$$formattedInteger${decimalPart.isNotEmpty ? '.$decimalPart' : ''}';
    } else if (currency == 'J\$' || currency == 'JMD') {
      result = 'J\$$formattedInteger${decimalPart.isNotEmpty ? '.$decimalPart' : ''}';
    } else {
      // For other currencies, prefix with symbol
      result = '$currency$formattedInteger${decimalPart.isNotEmpty ? '.$decimalPart' : ''}';
    }
    
    print('[FORMAT CURRENCY] Final result: "$result" (length: ${result.length}, bytes: ${result.codeUnits})');
    return result;
  }

  String _formatNumber(double value, int decimal) {
    // Format number without currency symbol
    final formatted = value.toStringAsFixed(decimal);
    final parts = formatted.split('.');
    final integerPart = parts[0];
    final decimalPart = parts.length > 1 ? parts[1] : '';
    
    // Add thousand separators
    String formattedInteger = '';
    for (int i = integerPart.length - 1; i >= 0; i--) {
      formattedInteger = integerPart[i] + formattedInteger;
      if ((integerPart.length - i) % 3 == 0 && i > 0) {
        formattedInteger = ',' + formattedInteger;
      }
    }
    
    return '$formattedInteger${decimalPart.isNotEmpty ? '.$decimalPart' : ''}';
  }

  /// Returns human-readable label for dashboard date range key
  String _getTimeframeLabel(AppLocalizations loc, String dateRangeKey) {
    switch (dateRangeKey) {
      case 'today':
        return loc.dashboardFilterToday;
      case 'last7':
        return loc.dashboardFilterLast7Days;
      case 'month':
        return loc.dashboardFilterThisMonth;
      case 'year':
        return loc.dashboardFilterThisYear;
      default:
        return loc.dashboardFilterThisMonth;
    }
  }

  // Helper to convert dynamic to double
  double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  Widget _buildSalesChannelCard(Map<String, dynamic> salesChannel, String currency, int decimal, String timeframeLabel) {
    final loc = AppLocalizations.of(context);
    final retail = _toDouble(salesChannel['retail']);
    final digital = _toDouble(salesChannel['digital_items']);
    final oneTime = _toDouble(salesChannel['one_time_payments']);
    final recurring = _toDouble(salesChannel['recurring_payments']);

    final maxValue = [retail, digital, oneTime, recurring].reduce((a, b) => a > b ? a : b);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                loc.dashboardSalesChannel,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF030712),
                ),
              ),
              const Spacer(),
              Text(
                timeframeLabel,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildChannelItem(loc.dashboardChannelRetail, retail, maxValue, currency, decimal),
          const SizedBox(height: 22),
          _buildChannelItem(loc.dashboardChannelDigitalItems, digital, maxValue, currency, decimal),
          const SizedBox(height: 22),
          _buildChannelItem(loc.dashboardOneTimePayments, oneTime, maxValue, currency, decimal),
          const SizedBox(height: 22),
          _buildChannelItem(loc.dashboardRecurringPayments, recurring, maxValue, currency, decimal),
        ],
      ),
    );
  }

  Widget _buildChannelItem(String label, double value, double maxValue, String currency, int decimal) {
    final percentage = maxValue > 0 ? (value / maxValue * 100) : 0.0;
    // Clamp widthFactor to be between 0.0 and 1.0
    final widthFactor = (percentage / 100).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Color(0xFF161924),
              ),
            ),
            Text(
              _formatCurrency(value, currency, decimal),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Color(0xFF161924),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          height: 8,
          decoration: BoxDecoration(
            color: const Color(0xFFF5F5F5),
            borderRadius: BorderRadius.circular(999),
          ),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: widthFactor,
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF2D71F8),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
        ),
      ],
    );
  }

  int _paymentMethodsTab = 0; // Tab state: 0 = All, 1 = Retail, 2 = Digital
  
  /// Returns the base URL without /api suffix (for image URLs)
  Future<String> _getServerUrl() async {
    final prefs = await SharedPreferences.getInstance();
    String serverUrl = prefs.getString(AppKeys.saleproInstallURL) ?? defaultApiURL;
    // Remove /api suffix if present (for image URLs, we need the base URL)
    serverUrl = serverUrl.trim();
    if (serverUrl.endsWith('/api/')) {
      serverUrl = serverUrl.substring(0, serverUrl.length - 5);
    } else if (serverUrl.endsWith('/api')) {
      serverUrl = serverUrl.substring(0, serverUrl.length - 4);
    }
    // Remove trailing slash
    if (serverUrl.endsWith('/')) {
      serverUrl = serverUrl.substring(0, serverUrl.length - 1);
    }
    return serverUrl;
  }
  
  Widget _buildPaymentMethodsCard(Map<String, dynamic> paymentMethods, String currency, int decimal, String timeframeLabel) {
    return StatefulBuilder(
      builder: (context, setState) {
        final loc = AppLocalizations.of(context);
        // Get data based on selected tab
        Map<String, dynamic>? selectedData;
        if (_paymentMethodsTab == 0) {
          selectedData = paymentMethods['combined'] as Map<String, dynamic>?;
        } else if (_paymentMethodsTab == 1) {
          selectedData = paymentMethods['retail'] as Map<String, dynamic>?;
        } else {
          selectedData = paymentMethods['digital'] as Map<String, dynamic>?;
        }
        
        // Fallback to combined if specific tab data not available
        if (selectedData == null) {
          selectedData = paymentMethods['combined'] as Map<String, dynamic>?;
        }
        
        if (selectedData == null) return const SizedBox.shrink();

        // final total = _toDouble(selectedData['total']);
        final transactions = selectedData['transactions'] ?? 0;
        final cash = _toDouble(selectedData['cash']);
        final cards = _toDouble(selectedData['cards']);
        // final qr = _toDouble(selectedData['qr']);
        // final creditIou = _toDouble(selectedData['credit_iou']);
        // final wallet = _toDouble(selectedData['wallet']);
        // final others = _toDouble(selectedData['others']);

        // Keep payment methods card aligned with active methods only (Cash + Cards).
        final total = cash + cards;
        // final maxPayment = [cash, cards, qr, creditIou, wallet, others].reduce((a, b) => a > b ? a : b);
        final maxPayment = [cash, cards].reduce((a, b) => a > b ? a : b);

        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    loc.dashboardPaymentMethods,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF030712),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    timeframeLabel,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              // Tab selector
              _buildTabSelector(
                tabs: [loc.dashboardTabAll, loc.dashboardTabRetail, loc.dashboardTabDigital],
                selectedIndex: _paymentMethodsTab,
                onTabChanged: (index) {
                  setState(() {
                    _paymentMethodsTab = index;
                  });
                },
              ),
              const SizedBox(height: 20),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    _formatCurrency(total, currency, decimal),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF030712),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '$transactions ${transactions == 1 ? loc.dashboardTransactionSingular : loc.dashboardTransactionPlural}',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ),
                ],
              ),
          const SizedBox(height: 24),
          // Progress bar
          Container(
            height: 16,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(4),
            ),
            child: Row(
              children: [
                if (maxPayment > 0) ...[
                  Expanded(
                    flex: (cash / maxPayment * 100).round().clamp(0, 100),
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Color(0xFF2D71F8),
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(4),
                          bottomLeft: Radius.circular(4),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    flex: (cards / maxPayment * 100).round().clamp(0, 100),
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Color(0xFF049228),
                        borderRadius: BorderRadius.only(
                          topRight: Radius.circular(4),
                          bottomRight: Radius.circular(4),
                        ),
                      ),
                    ),
                  ),
                  // Expanded(
                  //   flex: (qr / maxPayment * 100).round().clamp(0, 100),
                  //   child: Container(color: const Color(0xFFE99F00)),
                  // ),
                  // Expanded(
                  //   flex: (wallet / maxPayment * 100).round().clamp(0, 100),
                  //   child: Container(color: const Color(0xFFD54033)),
                  // ),
                  // Expanded(
                  //   flex: (creditIou / maxPayment * 100).round().clamp(0, 100),
                  //   child: Container(color: const Color(0xFFA5DA08)),
                  // ),
                  // Expanded(
                  //   flex: (others / maxPayment * 100).round().clamp(0, 100),
                  //   child: Container(
                  //     decoration: const BoxDecoration(
                  //       color: Color(0xFF4A5565),
                  //       borderRadius: BorderRadius.only(
                  //         topRight: Radius.circular(4),
                  //         bottomRight: Radius.circular(4),
                  //       ),
                  //     ),
                  //   ),
                  // ),
                ] else ...[
                  // Show empty progress bar when no payments
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
              const SizedBox(height: 20),
              // Payment method items in 2-column grid
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        _buildPaymentMethodItem(loc.dashboardCash, cash, const Color(0xFF2D71F8), currency, decimal),
                        // const SizedBox(height: 16),
                        // _buildPaymentMethodItem('QR', qr, const Color(0xFFE99F00), currency, decimal),
                        // const SizedBox(height: 16),
                        // _buildPaymentMethodItem('Wallet', wallet, const Color(0xFFD54033), currency, decimal),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      children: [
                        _buildPaymentMethodItem(loc.dashboardCards, cards, const Color(0xFF049228), currency, decimal),
                        // const SizedBox(height: 16),
                        // _buildPaymentMethodItem('Credit/IOU', creditIou, const Color(0xFFA5DA08), currency, decimal),
                        // const SizedBox(height: 16),
                        // _buildPaymentMethodItem('Others', others, const Color(0xFF4A5565), currency, decimal),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPaymentMethodItem(String label, double value, Color color, String currency, int decimal) {
    return Row(
      children: [
        Container(
          width: 2,
          height: 40,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _formatCurrency(value, currency, decimal),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF030712),
                ),
              ),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  int _salesSummaryTab = 2; // Tab state: 0 = Retail, 1 = Digital Items, 2 = Combined
  
  Widget _buildTabSelector({
    required List<String> tabs,
    required int selectedIndex,
    required Function(int) onTabChanged,
  }) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: tabs.asMap().entries.map((entry) {
          final index = entry.key;
          final tab = entry.value;
          final isSelected = index == selectedIndex;
          
          return Expanded(
            child: GestureDetector(
              onTap: () => onTabChanged(index),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  tab,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: isSelected ? const Color(0xFF030712) : Colors.grey.shade600,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
  
  Widget _buildSalesSummaryCard(Map<String, dynamic> salesSummary, String currency, int decimal, String timeframeLabel) {
    return StatefulBuilder(
      builder: (context, setState) {
        final loc = AppLocalizations.of(context);
        // Tab state: 0 = Retail, 1 = Digital Items, 2 = Combined
        int selectedTab = _salesSummaryTab;
        
        // Get data based on selected tab
        Map<String, dynamic>? summary;
        if (selectedTab == 0) {
          summary = salesSummary['retail'] as Map<String, dynamic>?;
        } else if (selectedTab == 1) {
          summary = salesSummary['digital'] as Map<String, dynamic>?;
        } else {
          summary = salesSummary['combined'] as Map<String, dynamic>?;
        }
        
        // Fallback to combined if specific tab data not available
        if (summary == null) {
          summary = salesSummary['combined'] as Map<String, dynamic>?;
        }
        
        if (summary == null) return const SizedBox.shrink();

        final sales = _toDouble(summary['sales']);
        final transactions = summary['transactions'] ?? 0;
        final margin = _toDouble(summary['margin']);

        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    loc.dashboardSalesSummary,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF030712),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    timeframeLabel,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              // Tab selector
              _buildTabSelector(
                tabs: [loc.dashboardTabRetail, loc.dashboardTabDigitalItems, loc.dashboardTabCombined],
                selectedIndex: selectedTab,
                onTabChanged: (index) {
                  setState(() {
                    _salesSummaryTab = index;
                    selectedTab = index;
                  });
                },
              ),
              const SizedBox(height: 20),
              // Sales Card (Full Width)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE8E8E9), width: 1),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      loc.dashboardSalesTitle,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF161924),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _formatCurrency(sales, currency, decimal),
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF030712),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              // Transactions and Margin Row (50-50 width)
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE8E8E9), width: 1),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            loc.dashboardTransactions,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF161924),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            transactions.toString(),
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF030712),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE8E8E9), width: 1),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            loc.dashboardNetProfit,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF161924),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _formatCurrency(margin, currency, decimal),
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF030712),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCashflowChart(Map<String, dynamic> cashflowChart, String currency, int decimal, String timeframeLabel) {
    final loc = AppLocalizations.of(context);
    final dates = cashflowChart['dates'] as List<dynamic>? ?? [];
    final sales = cashflowChart['sales'] as List<dynamic>? ?? [];
    final purchases = cashflowChart['purchases'] as List<dynamic>? ?? [];
    final expenses = cashflowChart['expenses'] as List<dynamic>? ?? [];
    final maxValue = _toDouble(cashflowChart['max_value']);
    final fullDates = cashflowChart['full_dates'] as List<dynamic>? ?? dates;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                loc.dashboardCashflowChart,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF030712),
                ),
              ),
              const Spacer(),
              Text(
                timeframeLabel,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (context, constraints) {
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onTapUp: (details) {
                      final count = dates.length;
                      if (count <= 0 || constraints.maxWidth <= 0) return;
                      final dx = details.localPosition.dx;
                      final tappedIndex =
                          ((dx / constraints.maxWidth) * count).floor().clamp(0, count - 1);
                      setState(() {
                        _cashflowTouchedBarIndex =
                            _cashflowTouchedBarIndex == tappedIndex ? null : tappedIndex;
                      });
                    },
                    child: SizedBox(
                      height: 237,
                      width: constraints.maxWidth,
                      child: _buildCashflowBarChart(
                        dates,
                        sales,
                        purchases,
                        expenses,
                        maxValue,
                        loc.dashboardNoChartData,
                      ),
                    ),
                  ),
                  if (_cashflowTouchedBarIndex != null &&
                      _cashflowTouchedBarIndex! >= 0 &&
                      _cashflowTouchedBarIndex! < dates.length)
                    Positioned(
                      left: () {
                        final index = _cashflowTouchedBarIndex!;
                        final count = dates.length;
                        if (count <= 0) return 0.0;
                        const tooltipWidth = 168.0;
                        const minLeft = 8.0;
                        final barCenter = (index + 0.5) / count * constraints.maxWidth;
                        final maxLeft = constraints.maxWidth - tooltipWidth - minLeft;
                        final safeMaxLeft = maxLeft < minLeft ? minLeft : maxLeft;
                        return (barCenter - (tooltipWidth / 2)).clamp(minLeft, safeMaxLeft);
                      }(),
                      top: -12,
                      child: IgnorePointer(
                        child: _buildCashflowTooltip(
                          loc: loc,
                          dateLabel: fullDates.length > _cashflowTouchedBarIndex!
                              ? fullDates[_cashflowTouchedBarIndex!].toString()
                              : dates[_cashflowTouchedBarIndex!].toString(),
                          sales: _cashflowTouchedBarIndex! < sales.length
                              ? _toDouble(sales[_cashflowTouchedBarIndex!])
                              : 0.0,
                          purchases: _cashflowTouchedBarIndex! < purchases.length
                              ? _toDouble(purchases[_cashflowTouchedBarIndex!])
                              : 0.0,
                          expenses: _cashflowTouchedBarIndex! < expenses.length
                              ? _toDouble(expenses[_cashflowTouchedBarIndex!])
                              : 0.0,
                          currency: currency,
                          decimal: decimal,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildLegendItem(_cashflowSalesColor, loc.dashboardChartSales),
              const SizedBox(width: 12),
              _buildLegendItem(_cashflowStockInColor, loc.dashboardChartStockIn),
              const SizedBox(width: 12),
              _buildLegendItem(_cashflowExpensesColor, loc.dashboardChartExpenses),
            ],
          ),
        ],
      ),
    );
  }

  /// Floating tooltip for cashflow chart (matches web: date, sales, stock in, expenses).
  Widget _buildCashflowTooltip({
    required AppLocalizations loc,
    required String dateLabel,
    required double sales,
    required double purchases,
    required double expenses,
    required String currency,
    required int decimal,
  }) {
    return Material(
      color: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        decoration: BoxDecoration(
          color: const Color(0xFF030712),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 5.11,
              offset: const Offset(0, 2.56),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              dateLabel,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w400,
              ),
            ),
            const SizedBox(height: 4),
            _tooltipRow(loc.dashboardChartSales, sales, currency, decimal),
            _tooltipRow(loc.dashboardChartStockIn, purchases, currency, decimal),
            _tooltipRow(loc.dashboardChartExpenses, expenses, currency, decimal),
          ],
        ),
      ),
    );
  }

  /// Floating tooltip for profit chart (matches web: date, sales, expenses, profit).
  Widget _buildProfitTooltip({
    required AppLocalizations loc,
    required String dateLabel,
    required double sales,
    required double expenses,
    required double profit,
    required String currency,
    required int decimal,
  }) {
    return Material(
      color: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        decoration: BoxDecoration(
          color: const Color(0xFF030712),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 5.11,
              offset: const Offset(0, 2.56),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              dateLabel,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w400,
              ),
            ),
            const SizedBox(height: 4),
            _tooltipRow(loc.dashboardChartSales, sales, currency, decimal),
            _tooltipRow(loc.dashboardChartExpenses, expenses, currency, decimal),
            _tooltipRow(loc.dashboardChartProfit, profit, currency, decimal),
          ],
        ),
      ),
    );
  }

  Widget _tooltipRow(String label, double value, String currency, int decimal) {
    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 64,
            child: Text(
              label,
              style: const TextStyle(
                color: Color(0xFF99A1AF),
                fontSize: 12,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            _formatCurrency(value, currency, decimal),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  /// Colors for cashflow chart: Blue (sales), Green (stock in/purchases), Orange (expenses)
  static const _cashflowSalesColor = Color(0xFF2D71F8);
  static const _cashflowStockInColor = Color(0xFF049228);
  static const _cashflowExpensesColor = Color(0xFFFF8C42);

  Widget _buildCashflowBarChart(
    List<dynamic> dates,
    List<dynamic> sales,
    List<dynamic> purchases,
    List<dynamic> expenses,
    double maxValue,
    String noDataMessage,
  ) {
    if (dates.isEmpty) {
      return Center(child: Text(noDataMessage));
    }
    final effectiveMaxY = maxValue > 0 ? maxValue : 1.0;

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: effectiveMaxY,
        minY: 0,
        // Keep fl_chart touch handling disabled so scrolling isn't blocked.
        barTouchData: BarTouchData(enabled: false),
        titlesData: FlTitlesData(
          show: true,
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index >= 0 && index < dates.length) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      dates[index].toString(),
                      style: const TextStyle(
                        fontSize: 10,
                        color: Color(0xFF6A7282),
                      ),
                    ),
                  );
                }
                return const Text('');
              },
              reservedSize: 30,
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              getTitlesWidget: (value, meta) {
                if (value == 0 || value == effectiveMaxY) {
                  return Text(
                    _formatCurrency(value, '\$', 0),
                    style: const TextStyle(
                      fontSize: 10,
                      color: Color(0xFF6A7282),
                    ),
                  );
                }
                return const Text('');
              },
            ),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
        ),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: effectiveMaxY > 0 ? effectiveMaxY / 4 : 1,
          getDrawingHorizontalLine: (value) {
            return FlLine(
              color: const Color(0xFFE5E7EB),
              strokeWidth: 1,
            );
          },
        ),
        borderData: FlBorderData(show: false),
        barGroups: List.generate(
          dates.length,
          (index) {
            final salesValue = index < sales.length ? _toDouble(sales[index]) : 0.0;
            final purchasesValue = index < purchases.length ? _toDouble(purchases[index]) : 0.0;
            final expensesValue = index < expenses.length ? _toDouble(expenses[index]) : 0.0;

            return BarChartGroupData(
              x: index,
              barsSpace: 4,
              barRods: [
                BarChartRodData(
                  fromY: 0,
                  toY: salesValue,
                  color: _cashflowSalesColor,
                  width: 6,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(2)),
                ),
                BarChartRodData(
                  fromY: 0,
                  toY: purchasesValue,
                  color: _cashflowStockInColor,
                  width: 6,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(2)),
                ),
                BarChartRodData(
                  fromY: 0,
                  toY: expensesValue,
                  color: _cashflowExpensesColor,
                  width: 6,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(2)),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildProfitChart(Map<String, dynamic> profitChart, String currency, int decimal, String timeframeLabel) {
    final loc = AppLocalizations.of(context);
    final dates = profitChart['dates'] as List<dynamic>? ?? [];
    final sales = profitChart['sales'] as List<dynamic>? ?? [];
    final expenses = profitChart['expenses'] as List<dynamic>? ?? [];
    final profits = profitChart['profits'] as List<dynamic>? ?? [];
    final maxAbsValue = _toDouble(profitChart['max_abs_value']);
    final fullDates = profitChart['full_dates'] as List<dynamic>? ?? dates;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                loc.dashboardProfitOverview,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF030712),
                ),
              ),
              const Spacer(),
              Text(
                timeframeLabel,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (context, constraints) {
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onTapUp: (details) {
                      final count = dates.length;
                      if (count <= 0 || constraints.maxWidth <= 0) return;
                      final dx = details.localPosition.dx;
                      final tappedIndex =
                          ((dx / constraints.maxWidth) * count).floor().clamp(0, count - 1);
                      setState(() {
                        _profitTouchedBarIndex =
                            _profitTouchedBarIndex == tappedIndex ? null : tappedIndex;
                      });
                    },
                    child: SizedBox(
                      height: 237,
                      width: constraints.maxWidth,
                      child: _buildProfitBarChart(
                        dates,
                        sales,
                        expenses,
                        profits,
                        maxAbsValue,
                        loc.dashboardNoChartData,
                      ),
                    ),
                  ),
                  if (_profitTouchedBarIndex != null &&
                      _profitTouchedBarIndex! >= 0 &&
                      _profitTouchedBarIndex! < dates.length)
                    Positioned(
                      left: () {
                        final index = _profitTouchedBarIndex!;
                        final count = dates.length;
                        if (count <= 0) return 0.0;
                        const tooltipWidth = 168.0;
                        const minLeft = 8.0;
                        final barCenter =
                            (index + 0.5) / count * constraints.maxWidth;
                        final maxLeft = constraints.maxWidth - tooltipWidth - minLeft;
                        final safeMaxLeft = maxLeft < minLeft ? minLeft : maxLeft;
                        return (barCenter - (tooltipWidth / 2)).clamp(minLeft, safeMaxLeft);
                      }(),
                      top: -12,
                      child: IgnorePointer(
                        child: _buildProfitTooltip(
                          loc: loc,
                          dateLabel: fullDates.length > _profitTouchedBarIndex!
                              ? fullDates[_profitTouchedBarIndex!].toString()
                              : dates[_profitTouchedBarIndex!].toString(),
                          sales: _profitTouchedBarIndex! < sales.length
                              ? _toDouble(sales[_profitTouchedBarIndex!])
                              : 0.0,
                          expenses: _profitTouchedBarIndex! < expenses.length
                              ? _toDouble(expenses[_profitTouchedBarIndex!])
                              : 0.0,
                          profit: _profitTouchedBarIndex! < profits.length
                              ? _toDouble(profits[_profitTouchedBarIndex!])
                              : 0.0,
                          currency: currency,
                          decimal: decimal,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          // Legend
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildLegendItem(const Color(0xFF2D71F8), loc.dashboardChartSales),
              const SizedBox(width: 12),
              _buildLegendItem(const Color(0xFFFF8075), loc.dashboardChartExpenses),
              const SizedBox(width: 12),
              _buildLegendItem(const Color(0xFF22C55E), loc.dashboardChartProfit),
            ],
          ),
        ],
      ),
    );
  }

  /// Colors for profit chart: Blue (sales), Orange (expenses), Green (profit)
  static const _profitSalesColor = Color(0xFF2D71F8);
  static const _profitExpensesColor = Color(0xFFFF8075);
  static const _profitProfitColor = Color(0xFF22C55E);
  static const _profitLossColor = Color(0xFFEF4444);

  Widget _buildProfitBarChart(
    List<dynamic> dates,
    List<dynamic> sales,
    List<dynamic> expenses,
    List<dynamic> profits,
    double maxAbsValue,
    String noDataMessage,
  ) {
    if (dates.isEmpty) {
      return Center(child: Text(noDataMessage));
    }
    final effectiveMaxY = maxAbsValue > 0 ? maxAbsValue : 1.0;

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: effectiveMaxY,
        minY: 0,
        // Keep fl_chart touch handling disabled so scrolling isn't blocked.
        barTouchData: BarTouchData(enabled: false),
        titlesData: FlTitlesData(
          show: true,
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index >= 0 && index < dates.length) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      dates[index].toString(),
                      style: const TextStyle(
                        fontSize: 10,
                        color: Color(0xFF6A7282),
                      ),
                    ),
                  );
                }
                return const Text('');
              },
              reservedSize: 30,
            ),
          ),
          leftTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
        ),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: effectiveMaxY > 0 ? effectiveMaxY / 4 : 1,
          getDrawingHorizontalLine: (value) {
            return FlLine(
              color: const Color(0xFFE5E7EB),
              strokeWidth: 1,
            );
          },
        ),
        borderData: FlBorderData(show: false),
        barGroups: List.generate(
          dates.length,
          (index) {
            final salesValue = index < sales.length ? _toDouble(sales[index]) : 0.0;
            final expensesValue = index < expenses.length ? _toDouble(expenses[index]) : 0.0;
            final profitValue = index < profits.length ? _toDouble(profits[index]) : 0.0;
            final profitAbs = profitValue.abs();
            final profitColor = profitValue >= 0 ? _profitProfitColor : _profitLossColor;

            return BarChartGroupData(
              x: index,
              barsSpace: 4,
              barRods: [
                BarChartRodData(
                  fromY: 0,
                  toY: salesValue,
                  color: _profitSalesColor,
                  width: 6,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(2)),
                ),
                BarChartRodData(
                  fromY: 0,
                  toY: expensesValue,
                  color: _profitExpensesColor,
                  width: 6,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(2)),
                ),
                BarChartRodData(
                  fromY: 0,
                  toY: profitAbs,
                  color: profitColor,
                  width: 6,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(2)),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildLegendItem(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Color(0xFF030712),
          ),
        ),
      ],
    );
  }

  Widget _buildTopProductsSection(Map<String, dynamic> viewData, String currency, int decimal, String timeframeLabel, AppLocalizations loc) {
    final topPhysical = viewData['top_physical_products'] as List<dynamic>? ?? [];
    final topDigital = viewData['top_digital_products'] as List<dynamic>? ?? [];

    return Column(
      children: [
        _buildTopProductsCard(
          loc.dashboardTopRetailProducts,
          topPhysical,
          currency,
          decimal,
          loc: loc,
          timeframeLabel: timeframeLabel,
          isPhysical: true,
        ),
        const SizedBox(height: 20),
        _buildTopProductsCard(
          loc.dashboardTopDigitalProducts,
          topDigital,
          currency,
          decimal,
          loc: loc,
          timeframeLabel: timeframeLabel,
          isPhysical: false,
        ),
      ],
    );
  }

  Widget _buildTopProductsCard(String title, List<dynamic> products, String currency, int decimal, {required AppLocalizations loc, required String timeframeLabel, required bool isPhysical}) {
    final rankColors = [
      const Color(0xFFE99F00), // Gold for #1
      const Color(0xFF2D71F8), // Blue for #2
      const Color(0xFF6A7282), // Gray for #3-5
      const Color(0xFF6A7282),
      const Color(0xFF6A7282),
    ];

    return FutureBuilder<String>(
      future: _getServerUrl(),
      builder: (context, snapshot) {
        final serverUrl = snapshot.data ?? '';
        
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF030712),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    timeframeLabel,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              if (products.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Center(
                    child: Text(
                      isPhysical
                          ? loc.dashboardNoPhysicalProductsSold(timeframeLabel)
                          : loc.dashboardNoDigitalProductsSold(timeframeLabel),
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ),
                )
              else
                ...products.asMap().entries.map((entry) {
                  final index = entry.key;
                  final product = entry.value as Map<String, dynamic>;
                  final rank = index + 1;
                  final color = rankColors[index < rankColors.length ? index : rankColors.length - 1];
                  
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      children: [
                        // Product image with rank border
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF9FAFB),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: color, width: 1),
                          ),
                          child: product['image'] != null && product['image'].toString().isNotEmpty
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(6),
                                  child: Image.network(
                                    '$serverUrl/images/product/${product['image'].toString()}',
                                    width: 40,
                                    height: 40,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Center(
                                        child: Text(
                                          product['name']?.toString().substring(0, 2).toUpperCase() ?? 'P',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey.shade600,
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                )
                              : Center(
                                  child: Text(
                                    product['name']?.toString().substring(0, 2).toUpperCase() ?? 'P',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                ),
                        ),
                        const SizedBox(width: 12),
                        // Product name and revenue
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                product['name']?.toString() ?? 'Unknown',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF030712),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _formatCurrency(_toDouble(product['revenue']), currency, decimal),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Rank badge
                        Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Center(
                            child: Text(
                              rank.toString(),
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStockStatusCards(Map<String, dynamic> viewData) {
    final slowMoving = viewData['slow_moving_count'] ?? 0;
    final lowStock = viewData['low_stock_count'] ?? 0;
    // Out of Stock SKU moved to dashboard cards grid above

    return Column(
      children: [
        // Slow Moving Items - Full Width
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE8E8E9), width: 1),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Slow Moving Items',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF161924),
                ),
              ),
              Text(
                slowMoving.toString(),
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF030712),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Low Stock SKUs - Full Width
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE8E8E9), width: 1),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Low Stock SKUs',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF161924),
                ),
              ),
              Text(
                '$lowStock SKUs',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF030712),
                ),
              ),
            ],
          ),
        ),
        // Out of Stock SKUs - REMOVED (moved to dashboard cards grid above)
        // const SizedBox(height: 16),
        // Container(...Out of Stock...),
      ],
    );
  }

  Widget _buildStatusCards(Map<String, dynamic> viewData, String currency, int decimal) {
    final openPurchaseOrders = viewData['open_purchase_orders'] ?? 0;
    final pendingRefunds = viewData['pending_refunds'] ?? 0;
    final unpaidInvoices = viewData['unpaid_invoices'] ?? 0;
    final registerStatus = viewData['register_status'] as Map<String, dynamic>?;

    return Column(
      children: [
        // First row: Open Purchase Orders and Pending Refunds
        Row(
          children: [
            Expanded(
              child: _buildStatusCard('Open Purchase Orders', '$openPurchaseOrders Orders'),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildStatusCard('Pending Refunds', '$pendingRefunds Refunds'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        // Second row: Unpaid Invoices and Register Status
        Row(
          children: [
            Expanded(
              child: _buildStatusCard('Unpaid Invoices', '$unpaidInvoices Invoices'),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: registerStatus != null
                  ? _buildRegisterStatusCard(registerStatus)
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatusCard(String title, String value) {
    return SizedBox(
      height: 120,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE8E8E9), width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Color(0xFF161924),
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            Flexible(
              child: Text(
                value,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF030712),
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRegisterStatusCard(Map<String, dynamic> registerStatus) {
    final isOpen = registerStatus['is_open'] ?? false;
    final statusText = registerStatus['text'] ?? 'Register Closed';
    final statusColor = isOpen ? const Color(0xFF049228) : Colors.grey.shade600;

    return SizedBox(
      height: 120,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE8E8E9), width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Register Status',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Color(0xFF161924),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: statusColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    statusText,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w500,
                      color: statusColor,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomerSection(Map<String, dynamic> viewData, String currency, int decimal) {
    final customerInsights = viewData['customer_insights'] as Map<String, dynamic>?;
    final topSpenders = viewData['top_spenders'] as List<dynamic>? ?? [];

    return Column(
      children: [
        _buildCustomerInsightsCard(customerInsights, currency, decimal),
        const SizedBox(height: 20),
        _buildTopSpendersCard(topSpenders, currency, decimal),
      ],
    );
  }

  Widget _buildCustomerInsightsCard(Map<String, dynamic>? insights, String currency, int decimal) {
    if (insights == null) return const SizedBox.shrink();

    final totalCustomers = insights['total_customers'] ?? 0;
    final newCustomers = insights['new_customers'] ?? 0;
    final returningCustomers = insights['returning_customers'] ?? 0;
    final outstandingCreditCustomers = insights['outstanding_credit_customers'] ?? 0;
    final outstandingCreditAmount = _toDouble(insights['outstanding_credit_amount']);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Customer Insights',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF030712),
                ),
              ),
              const Spacer(),
              Text(
                'Last 7 days',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildInsightRow('Total Customers', totalCustomers.toString()),
          const SizedBox(height: 12),
          _buildInsightRow('New Customers', newCustomers.toString()),
          const SizedBox(height: 12),
          _buildInsightRow('Returning Customers', returningCustomers.toString()),
          const SizedBox(height: 12),
          _buildInsightRow('Outstanding Credit', _formatCurrency(outstandingCreditAmount, currency, decimal)),
        ],
      ),
    );
  }

  Widget _buildInsightRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: Color(0xFF030712),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Color(0xFF030712),
          ),
        ),
      ],
    );
  }

  Widget _buildTopSpendersCard(List<dynamic> topSpenders, String currency, int decimal) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Top Spenders',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF030712),
                ),
              ),
              const Spacer(),
              Text(
                'Last 7 days',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (topSpenders.isEmpty)
            Padding(
              padding: const EdgeInsets.all(20),
              child: Center(
                child: Text(
                  'No spending data available',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
              ),
            )
          else
            ...topSpenders.map((spender) {
              final spenderData = spender as Map<String, dynamic>;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        spenderData['name']?.toString() ?? 'Unknown',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          color: Color(0xFF030712),
                        ),
                      ),
                    ),
                    Text(
                      _formatCurrency(_toDouble(spenderData['total_spent']), currency, decimal),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF030712),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
        ],
      ),
    );
  }
}

class _CalendarViewContent extends StatefulWidget {
  final Map<String, dynamic> days;
  final int numberOfDays;
  final int startDay;
  final String monthName;
  final String year;
  final String? subtitle;
  final String prevYear;
  final String prevMonth;
  final String nextYear;
  final String nextMonth;
  final String apiUrl;
  final String title;
  final Future<void> Function() onRefresh;

  const _CalendarViewContent({
    required this.days,
    required this.numberOfDays,
    required this.startDay,
    required this.monthName,
    required this.year,
    this.subtitle,
    required this.prevYear,
    required this.prevMonth,
    required this.nextYear,
    required this.nextMonth,
    required this.apiUrl,
    required this.title,
    required this.onRefresh,
  });

  @override
  State<_CalendarViewContent> createState() => _CalendarViewContentState();
}

class _CalendarViewContentState extends State<_CalendarViewContent> {
  int? selectedDay;

  @override
  void initState() {
    super.initState();
    // Find today's date and select it by default
    for (var entry in widget.days.entries) {
      if (entry.value['is_today'] == true) {
        selectedDay = int.tryParse(entry.key);
        break;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedDayData = selectedDay != null
        ? widget.days[selectedDay.toString()] as Map<String, dynamic>?
        : null;
    final data =
        (selectedDayData?['data'] as List?)?.cast<Map<String, dynamic>>() ?? [];

    return RefreshIndicator(
      onRefresh: widget.onRefresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.all(AppSpacing.kDefaultPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Navigation row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton.icon(
                  onPressed: () {
                    // Navigate to previous month
                    // Extract the base URL and construct new URL with prevYear/prevMonth
                    final parts = widget.apiUrl.split('/');
                    if (parts.length >= 3) {
                      parts[parts.length - 2] = widget.prevYear;
                      parts[parts.length - 1] = widget.prevMonth;
                      final newUrl = parts.join('/');

                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => CustomViewScreen(
                            apiUrl: newUrl,
                            title: widget.title,
                          ),
                        ),
                      );
                    }
                  },
                  icon: Icon(
                    Icons.arrow_back,
                    color: useThemeMode(
                      context,
                      light: getThemeColor(context)?.shade900,
                      dark: getThemeColor(context)?.shade200,
                    ),
                  ),
                  label: Text(
                    'Previous',
                    style: TextStyle(
                      color: useThemeMode(
                        context,
                        light: getThemeColor(context)?.shade900,
                        dark: getThemeColor(context)?.shade200,
                      ),
                    ),
                  ),
                ),
                Text(
                  widget.subtitle ?? '${widget.monthName} ${widget.year}',
                  style: TextStyle(
                    fontSize: AppSpacing.kDefaultPadding * 1.8,
                    fontWeight: FontWeight.bold,
                    fontFamily: getThemeFont(context),
                    color: useThemeMode(
                      context,
                      light: getThemeColor(context)?.shade900,
                      dark: getThemeColor(context)?.shade200,
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: () {
                    // Navigate to next month
                    // Extract the base URL and construct new URL with nextYear/nextMonth
                    final parts = widget.apiUrl.split('/');
                    if (parts.length >= 3) {
                      parts[parts.length - 2] = widget.nextYear;
                      parts[parts.length - 1] = widget.nextMonth;
                      final newUrl = parts.join('/');

                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => CustomViewScreen(
                            apiUrl: newUrl,
                            title: widget.title,
                          ),
                        ),
                      );
                    }
                  },
                  label: Text(
                    'Next',
                    style: TextStyle(
                      color: useThemeMode(
                        context,
                        light: getThemeColor(context)?.shade900,
                        dark: getThemeColor(context)?.shade200,
                      ),
                    ),
                  ),
                  icon: Icon(
                    Icons.arrow_forward,
                    color: useThemeMode(
                      context,
                      light: getThemeColor(context)?.shade900,
                      dark: getThemeColor(context)?.shade200,
                    ),
                  ),
                  iconAlignment: IconAlignment.end,
                ),
              ],
            ),
            SizedBox(height: AppSpacing.kDefaultPadding * 1.5),

            // Selected day data display
            if (selectedDay != null && data.isNotEmpty) ...[
              Container(
                margin:
                    EdgeInsets.only(bottom: AppSpacing.kDefaultPadding * 1.5),
                decoration: BoxDecoration(
                  color: useThemeMode(
                    context,
                    light: getThemeColor(context)?.shade100,
                    dark:
                        getThemeColor(context)?.shade900.withOpacity(0.2),
                  ),
                  borderRadius:
                      BorderRadius.circular(AppSpacing.kDefaultPadding),
                ),
                child: Padding(
                  padding: EdgeInsets.all(AppSpacing.kDefaultPadding * 1.2),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Date header
                      Row(
                        children: [
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: AppSpacing.kDefaultPadding * 0.8,
                              vertical: AppSpacing.kDefaultPadding * 0.4,
                            ),
                            decoration: BoxDecoration(
                              color: selectedDayData?['is_today'] == true
                                  ? useThemeMode(
                                      context,
                                      light: getThemeColor(context)?.shade900,
                                      dark: getThemeColor(context)?.shade200,
                                    )
                                  : useThemeMode(
                                      context,
                                      light: getThemeColor(context)?.shade200,
                                      dark: getThemeColor(context)
                                          ?.shade800
                                          .withOpacity(0.2),
                                    ),
                              borderRadius: BorderRadius.circular(
                                  AppSpacing.kDefaultPadding * 0.5),
                            ),
                            child: Text(
                              '$selectedDay ${widget.monthName}, ${widget.year}',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: AppSpacing.kDefaultPadding * 1.4,
                                fontFamily: getThemeFont(context),
                                color: selectedDayData?['is_today'] == true
                                    ? useThemeMode(
                                        context,
                                        light: Colors.white,
                                        dark: getThemeColor(context)
                                            ?.shade900
                                            .withOpacity(0.2),
                                      )
                                    : useThemeMode(
                                        context,
                                        light: getThemeColor(context)?.shade900,
                                        dark: getThemeColor(context)?.shade200,
                                      ),
                              ),
                            ),
                          ),
                          if (selectedDayData?['is_today'] == true) ...[
                            SizedBox(width: AppSpacing.kDefaultPadding * 0.5),
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: AppSpacing.kDefaultPadding * 0.6,
                                vertical: AppSpacing.kDefaultPadding * 0.3,
                              ),
                              decoration: BoxDecoration(
                                color: useThemeMode(
                                  context,
                                  light: Colors.red.shade100,
                                  dark: Colors.red.shade900,
                                ),
                                borderRadius: BorderRadius.circular(
                                    AppSpacing.kDefaultPadding * 0.4),
                              ),
                              child: Text(
                                'Today',
                                style: TextStyle(
                                  fontSize: AppSpacing.kDefaultPadding * 1.1,
                                  fontFamily: getThemeFont(context),
                                  color: useThemeMode(
                                    context,
                                    light: Colors.red.shade900,
                                    dark: Colors.red.shade100,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      SizedBox(height: AppSpacing.kDefaultPadding),

                      // Data items
                      ...data.map((item) {
                        return Padding(
                          padding: EdgeInsets.only(
                              bottom: AppSpacing.kDefaultPadding * 0.8),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  item['label'] ?? '',
                                  style: TextStyle(
                                    fontSize: AppSpacing.kDefaultPadding * 1.3,
                                    fontFamily: getThemeFont(context),
                                    color: useThemeMode(
                                      context,
                                      light: getThemeColor(context)?.shade700,
                                      dark: getThemeColor(context)?.shade300,
                                    ),
                                  ),
                                ),
                              ),
                              Text(
                                item['value']?.toString() ?? '',
                                style: TextStyle(
                                  fontSize: AppSpacing.kDefaultPadding * 1.3,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: getThemeFont(context),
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
                ),
              ),
            ] else if (selectedDay != null) ...[
              Container(
                margin:
                    EdgeInsets.only(bottom: AppSpacing.kDefaultPadding * 1.5),
                padding: EdgeInsets.all(AppSpacing.kDefaultPadding * 2),
                decoration: BoxDecoration(
                  color: useThemeMode(
                    context,
                    light: getThemeColor(context)?.shade100,
                    dark:
                        getThemeColor(context)?.shade900.withOpacity(0.2),
                  ),
                  borderRadius:
                      BorderRadius.circular(AppSpacing.kDefaultPadding),
                ),
                child: Center(
                  child: Text(
                    'No data for $selectedDay ${widget.monthName}, ${widget.year}',
                    style: TextStyle(
                      fontSize: AppSpacing.kDefaultPadding * 1.3,
                      fontFamily: getThemeFont(context),
                      color: useThemeMode(
                        context,
                        light: getThemeColor(context)?.shade600,
                        dark: getThemeColor(context)?.shade400,
                      ),
                    ),
                  ),
                ),
              ),
            ],

            // Calendar grid
            _buildInteractiveCalendar(),
          ],
        ),
      ),
    );
  }

  Widget _buildInteractiveCalendar() {
    List<Widget> weeks = [];
    int currentDay = 1;
    bool started = false;

    while (currentDay <= widget.numberOfDays) {
      List<Widget> weekDays = [];

      for (int i = 1; i <= 7; i++) {
        if (!started && i == widget.startDay) {
          started = true;
        }

        if (started && currentDay <= widget.numberOfDays) {
          final dayData =
              widget.days[currentDay.toString()] as Map<String, dynamic>?;
          final hasData = (dayData?['data'] as List?)?.isNotEmpty ?? false;
          final isToday = dayData?['is_today'] ?? false;
          final day = currentDay;

          weekDays.add(
            Expanded(
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    selectedDay = day;
                  });
                },
                child: Container(
                  height: 60,
                  margin: EdgeInsets.all(AppSpacing.kDefaultPadding * 0.2),
                  decoration: BoxDecoration(
                    color: selectedDay == day
                        ? useThemeMode(
                            context,
                            light: getThemeColor(context)?.shade900,
                            dark: getThemeColor(context)?.shade200,
                          )
                        : hasData
                            ? useThemeMode(
                                context,
                                light: getThemeColor(context)?.shade100,
                                dark: getThemeColor(context)
                                    ?.shade900
                                    .withOpacity(0.2),
                              )
                            : useThemeMode(
                                context,
                                light: getThemeColor(context)?.shade50,
                                dark: getThemeColor(context)
                                    ?.shade900
                                    .withOpacity(0.3),
                              ),
                    borderRadius:
                        BorderRadius.circular(AppSpacing.kDefaultPadding * 0.5),
                    border: isToday
                        ? Border.all(
                            color: useThemeMode(
                              context,
                              light: Colors.red,
                              dark: Colors.red.shade300,
                            ),
                            width: 2,
                          )
                        : null,
                  ),
                  child: Center(
                    child: Text(
                      day.toString(),
                      style: TextStyle(
                        fontWeight: selectedDay == day || isToday
                            ? FontWeight.bold
                            : FontWeight.normal,
                        fontSize: AppSpacing.kDefaultPadding * 1.4,
                        fontFamily: getThemeFont(context),
                        color: selectedDay == day
                            ? useThemeMode(
                                context,
                                light: Colors.white,
                                dark: getThemeColor(context)
                                    ?.shade900
                                    .withOpacity(0.2),
                              )
                            : hasData
                                ? useThemeMode(
                                    context,
                                    light: getThemeColor(context)?.shade900,
                                    dark: getThemeColor(context)?.shade100,
                                  )
                                : useThemeMode(
                                    context,
                                    light: getThemeColor(context)?.shade400,
                                    dark: getThemeColor(context)?.shade600,
                                  ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
          currentDay++;
        } else {
          weekDays.add(const Expanded(child: SizedBox()));
        }
      }

      weeks.add(
        Padding(
          padding:
              EdgeInsets.symmetric(vertical: AppSpacing.kDefaultPadding * 0.2),
          child: Row(children: weekDays),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: useThemeMode(
          context,
          light: getThemeColor(context)?.shade100,
          dark: getThemeColor(context)?.shade900.withOpacity(0.2),
        ),
        borderRadius: BorderRadius.circular(AppSpacing.kDefaultPadding),
      ),
      padding: EdgeInsets.all(AppSpacing.kDefaultPadding),
      child: Column(
        children: [
          // Day headers
          Row(
            children: ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat']
                .map((day) => Expanded(
                      child: Center(
                        child: Text(
                          day,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: AppSpacing.kDefaultPadding * 1.2,
                            fontFamily: getThemeFont(context),
                            color: useThemeMode(
                              context,
                              light: getThemeColor(context)?.shade700,
                              dark: getThemeColor(context)?.shade300,
                            ),
                          ),
                        ),
                      ),
                    ))
                .toList(),
          ),
          SizedBox(height: AppSpacing.kDefaultPadding * 0.5),
          ...weeks,
        ],
      ),
    );
  }
}
