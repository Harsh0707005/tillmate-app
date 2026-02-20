import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:tillmate/constants/colors.dart';
import 'package:tillmate/utils/get_theme_color.dart';
import 'package:tillmate/utils/is_dark.dart';
import 'package:tillmate/widgets/data_table.dart';
import 'package:tillmate/widgets/drawer.dart';
import 'package:tillmate/widgets/profile_menu_button.dart';

class ExpenseScreen extends StatefulWidget {
  const ExpenseScreen({super.key, this.initialTabIndex = 0});

  /// 0 = Expense List, 1 = Expense Categories
  final int initialTabIndex;

  @override
  State<ExpenseScreen> createState() => _ExpenseScreenState();
}

class _ExpenseScreenState extends State<ExpenseScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialTabIndex.clamp(0, 1);
    _tabController = TabController(length: 2, vsync: this, initialIndex: initial);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: useThemeMode(
        context,
        light: AppColors.greyscaleColor[50]!,
        dark: AppColors.slateSwatch,
      ),
      appBar: AppBar(
        title: Text("Expenses").animate().slideX(
              begin: -1.0,
              end: 0.0,
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeInOut,
            ),
        actions: const [
          ProfileMenuButton(),
        ],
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
            light: getThemeColor(context)?.shade700.withOpacity(0.6),
            dark: Colors.white.withOpacity(0.6),
          ),
          tabs: const [
            Tab(text: "Expense List"),
            Tab(text: "Expense Categories"),
          ],
        ),
      ),
      drawer: const AppDrawer(),
      body: TabBarView(
        controller: _tabController,
        children: const [
          DataTableScreen(
            apiUrl: "/expenses/expense-data",
            title: "Expense List",
            isEmbedded: true,
          ),
          DataTableScreen(
            apiUrl: "/expense-categories",
            title: "Expense Categories",
            isEmbedded: true,
          ),
        ],
      ),
    );
  }
}

