import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:tillmate/constants/colors.dart';
import 'package:tillmate/utils/get_theme_color.dart';
import 'package:tillmate/utils/is_dark.dart';
import 'package:tillmate/widgets/data_table.dart';
import 'package:tillmate/widgets/drawer.dart';
import 'package:tillmate/widgets/profile_menu_button.dart';

class IncomeScreen extends StatefulWidget {
  const IncomeScreen({super.key, this.initialTabIndex = 0});

  /// 0 = Income List, 1 = Income Categories
  final int initialTabIndex;

  @override
  State<IncomeScreen> createState() => _IncomeScreenState();
}

class _IncomeScreenState extends State<IncomeScreen> with SingleTickerProviderStateMixin {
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
        dark: AppColors.darkBG[getThemeColorKey(context)]!,
      ),
      appBar: AppBar(
        title: Text("Incomes").animate().slideX(
              begin: -1.0,
              end: 0.0,
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeInOut,
            ),
        actions: [
          const ProfileMenuButton(),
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
            Tab(text: "Income List"),
            Tab(text: "Income Categories"),
          ],
        ),
      ),
      drawer: const AppDrawer(),
      body: TabBarView(
        controller: _tabController,
        children: const [
          DataTableScreen(
            apiUrl: "/incomes/income-data",
            title: "Income List",
            isEmbedded: true,
          ),
          DataTableScreen(
            apiUrl: "/income-categories",
            title: "Income Categories",
            isEmbedded: true,
          ),
        ],
      ),
    );
  }
}
