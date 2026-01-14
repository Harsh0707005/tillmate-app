import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';
import 'package:provider/provider.dart';
import 'package:salepro/api/client.dart';
import 'package:salepro/constants/colors.dart';
import 'package:salepro/constants/keys.dart';
import 'package:salepro/constants/spacing.dart';
import 'package:salepro/models/message.dart';
import 'package:salepro/providers/common_data_provider.dart';
import 'package:salepro/providers/debug_provider.dart';
import 'package:salepro/screens/debug_screen.dart';
import 'package:salepro/utils/get_theme_color.dart';
import 'package:salepro/utils/get_theme_font.dart';
import 'package:salepro/utils/is_dark.dart';
import 'package:salepro/widgets/drawer.dart';
import 'package:salepro/widgets/summary_box.dart' as sb;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:fl_chart/fl_chart.dart';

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

  @override
  void initState() {
    super.initState();
    fetchData();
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

    final url =
        "$serverUrl${widget.apiUrl.split('?')[0]}?token=$spToken${widget.apiUrl.split('?').length > 1 ? "&${widget.apiUrl.split('?')[1]}" : ""}";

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
          dark: getThemeColor(context)?.shade900.withValues(alpha: 0.2),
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
                  dark: getThemeColor(context)?.shade900.withValues(alpha: 0.2),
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
                  dark: getThemeColor(context)?.shade900.withValues(alpha: 0.2),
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
              dark: getThemeColor(context)?.shade900.withValues(alpha: 0.2),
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
          return _buildLineChart(chartData);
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
                dark: getThemeColor(context)?.shade900.withValues(alpha: 0.2),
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
                            light: getThemeColor(context)?.shade900,
                            dark: getThemeColor(context)?.shade100,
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
          dark: getThemeColor(context)?.shade900.withValues(alpha: 0.2),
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
                  light: getThemeColor(context)?.shade900,
                  dark: getThemeColor(context)?.shade100,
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
                      light: getThemeColor(context)?.shade900,
                      dark: getThemeColor(context)?.shade100,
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
          dark: getThemeColor(context)?.shade900.withValues(alpha: 0.2),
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
                  light: getThemeColor(context)?.shade900,
                  dark: getThemeColor(context)?.shade100,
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
                  light: getThemeColor(context)?.shade900,
                  dark: getThemeColor(context)?.shade100,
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
                  dark: getThemeColor(context)?.shade900.withValues(alpha: 0.2),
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

  Widget _buildLineChart(Map<String, dynamic> chartData) {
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
    final minValue = data.isEmpty ? 0 : data.reduce((a, b) => a < b ? a : b);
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
                    if (value.toInt() >= 0 && value.toInt() < labels.length) {
                      return Text(
                        labels[value.toInt()],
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
                  data.length,
                  (index) => FlSpot(index.toDouble(), data[index].toDouble()),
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
                        getThemeColor(context)?.shade900.withValues(alpha: 0.2),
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
                                          .withValues(alpha: 0.2),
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
                                            .withValues(alpha: 0.2),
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
                        getThemeColor(context)?.shade900.withValues(alpha: 0.2),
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
                                    .withValues(alpha: 0.2),
                              )
                            : useThemeMode(
                                context,
                                light: getThemeColor(context)?.shade50,
                                dark: getThemeColor(context)
                                    ?.shade900
                                    .withValues(alpha: 0.3),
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
                                    .withValues(alpha: 0.2),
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
          dark: getThemeColor(context)?.shade900.withValues(alpha: 0.2),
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
