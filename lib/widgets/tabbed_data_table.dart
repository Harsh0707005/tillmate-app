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
import 'package:salepro/providers/common_data_provider.dart';
import 'package:salepro/providers/debug_provider.dart';
import 'package:salepro/screens/debug_screen.dart';
import 'package:salepro/utils/show_success_snack_bar.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

import '../constants/spacing.dart';
import '../utils/get_screensize.dart';
import '../utils/get_theme_color.dart';
import '../utils/is_dark.dart';
import '../widgets/app_loader.dart';
import 'dynamic_form_screen.dart';
import '../widgets/drawer.dart';
import '../widgets/sortable_table.dart';

class TabbedDataTableScreen extends StatefulWidget {
  final String apiUrl;
  final String title;

  const TabbedDataTableScreen({
    super.key,
    required this.apiUrl,
    required this.title,
  });

  @override
  State<TabbedDataTableScreen> createState() => _TabbedDataTableScreenState();
}

class _TabbedDataTableScreenState extends State<TabbedDataTableScreen>
    with TickerProviderStateMixin {
  Map<String, dynamic>? jsonData;
  List<bool>? enabledColumns;
  bool isLoading = true;
  bool isListView = true; // Default to ListView for better mobile experience
  int _activeIndex = 0;
  late PageController _pageController;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _tabController = TabController(length: 0, vsync: this);
    fetchData();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _tabController.dispose();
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

    try {
      // CACHE DISABLED - Always fetch fresh data
      // if (!repeat &&
      //     prefs.getString(widget.apiUrl) != null &&
      //     prefs.getString(widget.apiUrl)!.isNotEmpty) {
      //   jsonData = jsonDecode(prefs.getString(widget.apiUrl)!);
      //   _updateTabController();
      //   setState(() {
      //     isLoading = false;
      //   });
      // }

      final uri = Uri.parse(
          "$serverUrl${widget.apiUrl.split('?')[0]}?token=$spToken${widget.apiUrl.split('?').length > 1 ? "&${widget.apiUrl.split('?')[1]}" : ""}");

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
        // CACHE DISABLED - Don't save response to cache
        // prefs.setString(widget.apiUrl, response.body);
        jsonData = jsonDecode(response.body);
        
        // AUTO-TRANSFORM: If 'tabs' is missing but 'data' exists, convert it to a single tab
        if (jsonData != null && jsonData!['tabs'] == null && jsonData!['data'] != null && jsonData!['data'] is List) {
          debugPrint('[MOBILE APP] TabbedDataTableScreen: Auto-transforming DataTables format to tabs');
          List<dynamic> dataList = jsonData!['data'];
          
          // Generate columns if missing
          List<dynamic> columns = [];
          if (dataList.isNotEmpty && dataList.first is Map) {
            Map<String, dynamic> firstRow = dataList.first;
            columns = firstRow.keys
              .where((key) => !['sale', 'purchase', 'return', 'options'].contains(key))
              .map((key) => key.replaceAll('_', ' ').toUpperCase())
              .toList();
          }
          
          jsonData!['tabs'] = [
            {
              'title': widget.title,
              'rows': dataList,
              'columns': columns,
            }
          ];
        }
        
        _updateTabController();
        setState(() {});
      } else {
        Message message = Message.fromJson(jsonDecode(response.body));
        showSnackBar(message.message, context, type: "error");
      }
    } on SocketException catch (_) {
      prefs.setString(AppKeys.noInternetKey, "true");
      await context.read<CommonDataProvider>().checkInternet();
    } catch (e) {
      showSnackBar("Something went wrong...", context, type: "error");
    }

    setState(() {
      isLoading = false;
    });
  }

  void _updateTabController() {
    if (jsonData != null && jsonData!['tabs'] != null) {
      final tabsLength = (jsonData!['tabs'] as List).length;
      _tabController.dispose();
      _tabController = TabController(length: tabsLength, vsync: this);
    }
  }

  Widget _buildListView(int tabIndex) {
    final tab = jsonData!['tabs'][tabIndex];
    final rows = tab['rows'] as List;
    final columns = tab['columns'] as List;

    return ListView.builder(
      shrinkWrap: true,
      physics: const BouncingScrollPhysics(),
      itemCount: rows.length,
      itemBuilder: (context, index) {
        final row = rows[index];
        final id = row['id'] ?? index;
        
        // Find reference column or use ID
        String title = "Item #$id";
        String subtitle = "";
        
        // Try to find a good title
        final titleKeys = ['reference_no', 'name', 'date', 'reference'];
        for (var key in titleKeys) {
          if (row[key] != null && row[key].toString().isNotEmpty) {
            title = stripTags(row[key].toString());
            break;
          }
        }

        // Try to find a good subtitle
        final subtitleKeys = ['customer', 'biller', 'supplier', 'category'];
        for (var key in subtitleKeys) {
          if (row[key] != null && row[key].toString().isNotEmpty) {
            subtitle = stripTags(row[key].toString());
            break;
          }
        }

        return Card(
          margin: const EdgeInsets.symmetric(
            horizontal: AppSpacing.kDefaultPadding,
            vertical: AppSpacing.kDefaultPadding * 0.5,
          ),
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: ExpansionTile(
            title: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: subtitle.isNotEmpty ? Text(subtitle) : null,
            leading: CircleAvatar(
              backgroundColor: getThemeColor(context)?.shade100,
              child: Icon(
                Icons.receipt_long,
                color: getThemeColor(context)?.shade900,
              ),
            ),
            children: [
              Padding(
                padding: const EdgeInsets.all(AppSpacing.kDefaultPadding),
                child: Column(
                  children: [
                    ...columns.where((col) {
                      final name = col is Map ? col['name'] : col.toString();
                      return !['id', 'options', 'sale', 'purchase', 'return'].contains(name);
                    }).map((col) {
                      final name = col is Map ? col['name'] : col.toString();
                      final label = col is Map ? (col['label'] ?? name) : name;
                      final value = row[name];
                      
                      if (value == null || value.toString().isEmpty) return const SizedBox.shrink();
                      
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              label.toString().replaceAll('_', ' ').toUpperCase(),
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Flexible(
                              child: Text(
                                stripTags(value.toString()),
                                textAlign: TextAlign.right,
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () => _handleOnTap(tabIndex, id),
                        ),
                        IconButton(
                          icon: const Icon(Icons.visibility, color: Colors.green),
                          onPressed: () => _handleOnTap(tabIndex, id),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () async {
                            final deleteUrl = widget.apiUrl.replaceAll('api/', '') + "/$id";
                            await _showDeleteDialog(context, deleteUrl);
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String stripTags(String html) {
    return html.replaceAll(RegExp(r'<[^>]*>|&[^;]+;'), ' ').trim();
  }

  void _handleOnTap(int tabIndex, dynamic rowId) {
    final tab = jsonData!['tabs'][tabIndex];
    // Re-use logic from SortableTable onTap
    // Check if tab has a 'view' object
    if (tab['view'] != null && tab['view'] is Map) {
      final viewAction = tab['view'] as Map<String, dynamic>;
      final apiUrlValue = viewAction['api_url'];
      final typeValue = viewAction['type'];

      if (apiUrlValue != null && typeValue != null) {
        final row = (tab['rows'] as List).firstWhere(
          (r) => r['id'] == rowId,
          orElse: () => null,
        );

        if (row != null) {
          String apiUrl = apiUrlValue.toString();
          final regex = RegExp(r'\{([a-zA-Z0-9_]+)\}');
          apiUrl = apiUrl.replaceAllMapped(regex, (match) {
            String fieldName = match.group(1)!;
            return row[fieldName]?.toString() ?? match.group(0)!;
          });

          // Navigation logic would go here, but TabbedDataTable doesn't have it explicitly
          // It would likely use something similar to DataTableScreen's _handleOnTap
        }
      }
    }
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
            if (jsonData != null)
              IconButton(
                icon: FittedBox(
                  child: Countup(
                    begin: 0,
                    end: jsonData!['tabs'][_activeIndex]['rows']
                        .length
                        .toDouble(),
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
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: useThemeMode(
            context,
            light: getThemeColor(context)?.shade900,
            dark: getThemeColor(context)?.shade200,
          ),
          labelColor: useThemeMode(
            context,
            light: getThemeColor(context)?.shade900,
            dark: Colors.white,
          ),
          unselectedLabelColor: useThemeMode(
            context,
            light: getThemeColor(context)?.shade700.withValues(alpha: 0.6),
            dark: Colors.white.withValues(alpha: 0.6),
          ),
          onTap: (index) {
            setState(() {
              _activeIndex = index;
            });
            _pageController.animateToPage(
              index,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
            );
          },
          tabs: jsonData?['tabs']?.map<Widget>(
                (tab) {
                  return Tab(
                    text: tab['title']?.toString() ?? '',
                  );
                },
              ).toList() ??
              [],
        ),
        actions: [
          if (jsonData?['debug_bar'] == true)
            IconButton(
              icon: const Icon(Icons.bug_report),
              tooltip: 'Debug Console',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const DebugScreen(),
                  ),
                );
              },
            ).animate().slideX(
                  begin: 1.0,
                  end: 0.0,
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.easeInOut,
                ),
          IconButton(
            icon: Icon(isListView ? Icons.table_chart : Icons.list),
            onPressed: () {
              setState(() {
                isListView = !isListView;
              });
            },
            tooltip: isListView ? "Switch to Table View" : "Switch to List View",
          ).animate().slideX(
                begin: 1.0,
                end: 0.0,
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeInOut,
              ),
          if (jsonData?['tabs'][_activeIndex]['import_url'] != null)
            IconButton(
              icon: const Icon(FontAwesomeIcons.fileImport),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => DynamicFormScreen(
                      apiUrl: jsonData!['tabs'][_activeIndex]['import_url'],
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
        includeScrollView: false,
        child: jsonData == null
            ? Center(
                child: CircularProgressIndicator.adaptive(),
              )
            : jsonData!['tabs'] == null ||
                    jsonData!['tabs'].isEmpty ||
                    jsonData!['tabs'].length <= _activeIndex ||
                    (jsonData!['tabs'][_activeIndex]['rows'] as List).isEmpty
                ? Expanded(
                    child: LiquidPullToRefresh(
                      color: useThemeMode(
                        context,
                        light: getThemeColor(context)
                            ?.shade400
                            .withValues(alpha: 0.2),
                        dark: getThemeColor(context)
                            ?.shade900
                            .withValues(alpha: 0.2),
                      ),
                      backgroundColor: useThemeMode(
                        context,
                        light: getThemeColor(context),
                        dark: getThemeColor(context)?.shade100,
                      ),
                      onRefresh: () => fetchData(repeat: true),
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        child: Container(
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
                        ),
                      ),
                    ),
                  )
                : Expanded(
                    child: PageView(
                      allowImplicitScrolling: true,
                      controller: _pageController,
                      onPageChanged: (index) {
                        setState(() {
                          _activeIndex = index;
                          _tabController.animateTo(index);
                        });
                      },
                      children: jsonData!['tabs'].map<Widget>((tab) {
                        int tabIndex = (jsonData!['tabs'] as List).indexOf(tab);
                        return SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          child: isListView 
                            ? _buildListView(tabIndex)
                            : SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: SortableTable(
                                  rows: tab['rows'],
                                  columns: tab['columns']
                                      .map((c) => c.toString())
                                      .toList(),
                                  dataRowHeight:
                                      tab['row_height']?.toDouble() ?? 56.0,
                                  onDelete: (apiUrl) async {
                                    await _showDeleteDialog(context, apiUrl);
                                  },
                                ),
                              ),
                        );
                      }).toList(),
                    ),
                  ),
      ).animate().fade(
            duration: Duration(
              seconds: 1,
            ),
            curve: Curves.easeInExpo,
          ),
      floatingActionButton: jsonData != null &&
              jsonData!['tabs'] != null &&
              jsonData!['tabs'].length > _activeIndex &&
              jsonData!['tabs'][_activeIndex]['add_url'] != null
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
                      apiUrl: jsonData!['tabs'][_activeIndex]['add_url'],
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
