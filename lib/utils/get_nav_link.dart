import 'package:flutter/material.dart';
import 'package:salepro/constants/nav_links.dart';
import 'package:salepro/models/nav_link.dart';
import 'package:salepro/screens/digital_items/digital_items_screen.dart';
import 'package:salepro/screens/wallet_webview_screen.dart';
import 'package:salepro/screens/wholesale/wholesale_screen.dart';
import 'package:salepro/widgets/dynamic_form_screen.dart';
import 'package:salepro/widgets/data_table.dart';
import 'package:salepro/widgets/tabbed_data_table.dart';
import 'package:salepro/widgets/custom_view_screen.dart';
import 'package:salepro/widgets/under_development.dart';
import 'package:salepro/widgets/webview_screen.dart';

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
