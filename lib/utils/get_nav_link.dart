import 'package:flutter/material.dart';
import 'package:tillmate/constants/nav_links.dart';
import 'package:tillmate/models/nav_link.dart';
import 'package:tillmate/screens/digital_items/digital_items_screen.dart';
import 'package:tillmate/screens/expense/expense_screen.dart';
import 'package:tillmate/screens/income/income_screen.dart';
import 'package:tillmate/screens/wallet_webview_screen.dart';
import 'package:tillmate/screens/wholesale/wholesale_screen.dart';
import 'package:tillmate/widgets/dynamic_form_screen.dart';
import 'package:tillmate/widgets/data_table.dart';
import 'package:tillmate/widgets/tabbed_data_table.dart';
import 'package:tillmate/widgets/custom_view_screen.dart';
import 'package:tillmate/widgets/under_development.dart';
import 'package:tillmate/widgets/webview_screen.dart';

Widget getNavScreen(BuildContext context, NavLink nav) {
  // Case 1: If it's a custom action (logout etc.)
  if (nav.action != null && customActions.containsKey(nav.action)) {
    customActions[nav.action]!(context);
    return const SizedBox.shrink();
  }

  // Case 2: If it's a custom screen
  if (nav.action != null && customScreens.containsKey(nav.action)) {
    return customScreens[nav.action]!;
  }

  // Case 3: Form
  if (nav.apiUrl != null && nav.type.toString().toLowerCase() == "form") {
    return DynamicFormScreen(title: nav.title, apiUrl: nav.apiUrl ?? "");
  }

  // Case 4: Dynamic List
  if (nav.apiUrl != null && nav.type.toString().toLowerCase() == "datatable") {
    // Special-case: Income screen is a tabbed UI (Income List + Categories).
    // Backend drawer items often point directly to datatable endpoints, so we
    // override those to open the tabbed IncomeScreen instead.
    final apiLower = nav.apiUrl!.toLowerCase();
    final titleLower = (nav.title ?? '').toLowerCase();
    final isIncomeList = apiLower.contains('incomes/income-data') ||
        apiLower.endsWith('/income-data') ||
        apiLower.contains('/income-data') ||
        apiLower.endsWith('/incomes') ||
        apiLower.contains('/incomes');
    final isIncomeCategories = apiLower.contains('income-categories') || titleLower.contains('income categor');

    if (isIncomeList || isIncomeCategories) {
      return IncomeScreen(initialTabIndex: isIncomeCategories ? 1 : 0);
    }

    // Special-case: Expense screen is a tabbed UI (Expense List + Categories).
    final isExpenseList = apiLower.contains('expenses/expense-data') ||
        apiLower.endsWith('/expense-data') ||
        apiLower.contains('/expense-data') ||
        apiLower.endsWith('/expenses') ||
        apiLower.contains('/expenses');
    final isExpenseCategories = apiLower.contains('expense-categories') ||
        apiLower.contains('expensecategories') ||
        titleLower.contains('expense categor');

    if (isExpenseList || isExpenseCategories) {
      return ExpenseScreen(initialTabIndex: isExpenseCategories ? 1 : 0);
    }

    return DataTableScreen(
      apiUrl: nav.apiUrl!,
      title: nav.title,
    );
  }

  // Case 5: Custom View (for reports, charts, balance sheets, etc.)
  // Wallet Overview - render webview directly (native screen kept in wallet_overview_screen.dart)
  if (nav.apiUrl != null &&
      nav.type.toString().toLowerCase() == "custom" &&
      nav.apiUrl!.contains('wallet/overview')) {
    return const WalletWebviewScreen();
  }
  if (nav.apiUrl != null && nav.type.toString().toLowerCase() == "custom") {
    return CustomViewScreen(
      apiUrl: nav.apiUrl!,
      title: nav.title,
    );
  }

  // Case 6: Webview Screen
  if (nav.apiUrl != null && nav.type.toString().toLowerCase() == "webview") {
    return WebviewScreen(
      url: nav.apiUrl!,
      title: nav.title,
    );
  }

  // Case 7: Dynamic Tabbed List
  if (nav.apiUrl != null &&
      nav.type.toString().toLowerCase() == "tabbeddatatable") {
    return TabbedDataTableScreen(
      apiUrl: nav.apiUrl!,
      title: nav.title,
    );
  }

  // Case 8: Wholesale
  if (nav.type.toString().toLowerCase() == "wholesale") {
    return const WholesaleScreen();
  }

  // Case 9: Digital Items
  if (nav.type.toString().toLowerCase() == "digital_items") {
    return const DigitalItemsScreen();
  }

  return UnderDevelopmentScreen();
}
