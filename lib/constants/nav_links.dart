/*
  Author Name: Zarif Sadman
  Company: ZS Software Studio
  Website: https://zarifprogrammer.com/
  File Name: nav_links
*/

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:heroicons/heroicons.dart';
import 'package:tillmate/constants/keys.dart';
import 'package:tillmate/models/nav_link.dart';
import 'package:tillmate/screens/auth/login.dart';
import 'package:tillmate/screens/pos/pos_screen.dart';
import 'package:tillmate/screens/settings/business_settings.dart';
import 'package:tillmate/screens/settings/mail_settings.dart';
import 'package:tillmate/screens/settings/role_permissions.dart';
import 'package:tillmate/screens/settings/theming.dart';
import 'package:tillmate/screens/help_center/help_center_screen.dart';
import 'package:tillmate/screens/hrm/departments_screen.dart';
import 'package:tillmate/screens/wallet_webview_screen.dart';
import 'package:tillmate/screens/wallet_transactions_screen.dart';
import 'package:tillmate/screens/summary_report_screen.dart';
import 'package:tillmate/screens/sales_report_screen.dart';
import 'package:tillmate/screens/purchase_report_screen.dart';
import 'package:tillmate/screens/payment_report_screen.dart';
import 'package:tillmate/screens/product_report_screen.dart';
import 'package:tillmate/utils/control_loading.dart';
import 'package:tillmate/widgets/webview_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

final icons = {
  "dashboard": {
    'icon': "assets/images/dashboard_icon.png",
    'icon_type': NavLink.assetIcon,
  },
  "product": {
    'icon': HeroIcons.listBullet,
    'icon_type': NavLink.heroIcon,
  },
  "purchase": {
    'icon': HeroIcons.creditCard,
    'icon_type': NavLink.heroIcon,
  },
  "sale": {
    'icon': HeroIcons.shoppingCart,
    'icon_type': NavLink.heroIcon,
  },
  "manufacturing": {
    'icon': FontAwesomeIcons.industry,
    'icon_type': NavLink.fontAwesomeIcon,
  },
  "expense": {
    'icon': FontAwesomeIcons.sackXmark,
    'icon_type': NavLink.fontAwesomeIcon,
  },
  "income": {
    'icon': HeroIcons.rocketLaunch,
    'icon_type': NavLink.heroIcon,
  },
  "quotation": {
    'icon': FontAwesomeIcons.fileLines,
    'icon_type': NavLink.fontAwesomeIcon,
  },
  "transfer": {
    'icon': HeroIcons.arrowUturnRight,
    'icon_type': NavLink.heroIcon,
  },
  "return": {
    'icon': HeroIcons.arrowUturnLeft,
    'icon_type': NavLink.heroIcon,
  },
  "accounting": {
    'icon': FontAwesomeIcons.briefcase,
    'icon_type': NavLink.fontAwesomeIcon,
  },
  "hrm": {
    'icon': HeroIcons.users,
    'icon_type': NavLink.heroIcon,
  },
  "people": {
    'icon': HeroIcons.user,
    'icon_type': NavLink.heroIcon,
  },
  "addons": {
    'icon': FontAwesomeIcons.puzzlePiece,
    'icon_type': NavLink.fontAwesomeIcon,
  },
  "reports": {
    'icon': FontAwesomeIcons.fileContract,
    'icon_type': NavLink.fontAwesomeIcon,
  },
  "settings": {
    'icon': HeroIcons.cog6Tooth,
    'icon_type': NavLink.heroIcon,
  },
  "logout": {
    'icon': Icons.logout,
    'icon_type': NavLink.materialIcon,
  },
  "wallet": {
    'icon': FontAwesomeIcons.wallet,
    'icon_type': NavLink.fontAwesomeIcon,
  },
  "eye": {
    'icon': FontAwesomeIcons.eye,
    'icon_type': NavLink.fontAwesomeIcon,
  },
  "list": {
    'icon': FontAwesomeIcons.list,
    'icon_type': NavLink.fontAwesomeIcon,
  },
  "user": {
    'icon': FontAwesomeIcons.user,
    'icon_type': NavLink.fontAwesomeIcon,
  },
  "users": {
    'icon': FontAwesomeIcons.users,
    'icon_type': NavLink.fontAwesomeIcon,
  },
  "box": {
    'icon': FontAwesomeIcons.box,
    'icon_type': NavLink.fontAwesomeIcon,
  },
  "shopping-cart": {
    'icon': FontAwesomeIcons.cartShopping,
    'icon_type': NavLink.fontAwesomeIcon,
  },
  "shopping-bag": {
    'icon': FontAwesomeIcons.bagShopping,
    'icon_type': NavLink.fontAwesomeIcon,
  },
  "exchange": {
    'icon': FontAwesomeIcons.arrowRightArrowLeft,
    'icon_type': NavLink.fontAwesomeIcon,
  },
  "dollar": {
    'icon': FontAwesomeIcons.dollarSign,
    'icon_type': NavLink.fontAwesomeIcon,
  },
  "warehouse": {
    'icon': FontAwesomeIcons.warehouse,
    'icon_type': NavLink.fontAwesomeIcon,
  },
  "truck": {
    'icon': FontAwesomeIcons.truck,
    'icon_type': NavLink.fontAwesomeIcon,
  },
  "sliders": {
    'icon': FontAwesomeIcons.sliders,
    'icon_type': NavLink.fontAwesomeIcon,
  },
  "ticket": {
    'icon': FontAwesomeIcons.ticket,
    'icon_type': NavLink.fontAwesomeIcon,
  },
  "undo": {
    'icon': FontAwesomeIcons.arrowRotateLeft,
    'icon_type': NavLink.fontAwesomeIcon,
  },
  "reply": {
    'icon': FontAwesomeIcons.reply,
    'icon_type': NavLink.fontAwesomeIcon,
  },
  "percent": {
    'icon': FontAwesomeIcons.percent,
    'icon_type': NavLink.fontAwesomeIcon,
  },
  "book": {
    'icon': FontAwesomeIcons.book,
    'icon_type': NavLink.fontAwesomeIcon,
  },
  "category": {
    'icon': FontAwesomeIcons.layerGroup,
    'icon_type': NavLink.fontAwesomeIcon,
  },
  "pos": {
    'icon': FontAwesomeIcons.cashRegister,
    'icon_type': NavLink.fontAwesomeIcon,
  },
  "staff_img": {
    'icon': "assets/images/staff_icon.png",
    'icon_type': NavLink.assetIcon,
  },
  "contacts_img": {
    'icon': "assets/images/contacts_icon.png",
    'icon_type': NavLink.assetIcon,
  },
  "products_img": {
    'icon': "assets/images/products_icon.png",
    'icon_type': NavLink.assetIcon,
  },
  "inventory_img": {
    'icon': "assets/images/inventory_icon.png",
    'icon_type': NavLink.assetIcon,
  },
  "digital_cart": {
    'icon': FontAwesomeIcons.cartShopping,
    'icon_type': NavLink.fontAwesomeIcon,
  },
  "gift": {
    'icon': HeroIcons.gift,
    'icon_type': NavLink.heroIcon,
  },
  "money": {
    'icon': HeroIcons.currencyDollar,
    'icon_type': NavLink.heroIcon,
  },
  // Dripicons equivalents (web uses dripicons-store, dripicons-cart)
  "dripicons-store": {
    'icon': FontAwesomeIcons.store,
    'icon_type': NavLink.fontAwesomeIcon,
  },
  "dripicons-cart": {
    'icon': FontAwesomeIcons.cartShopping,
    'icon_type': NavLink.fontAwesomeIcon,
  },
  // Custom SVG icons - place your .svg files in assets/icons/
  // Use these keys in the backend drawer config (HomeController) for icon: 'dashboard_svg', etc.
  "dashboard_svg": {
    'icon': 'assets/icons/dashboard.svg',
    'icon_type': NavLink.svgIcon,
  },
  "staff_svg": {
    'icon': 'assets/icons/staff.svg',
    'icon_type': NavLink.svgIcon,
  },
  "contacts_svg": {
    'icon': 'assets/icons/contacts.svg',
    'icon_type': NavLink.svgIcon,
  },
  "products_svg": {
    'icon': 'assets/icons/products.svg',
    'icon_type': NavLink.svgIcon,
  },
  "inventory_svg": {
    'icon': 'assets/icons/inventory.svg',
    'icon_type': NavLink.svgIcon,
  },
  "sales_svg": {
    'icon': 'assets/icons/sales.svg',
    'icon_type': NavLink.svgIcon,
  },
  "digital_wallet_svg": {
    'icon': 'assets/icons/digital_wallet.svg',
    'icon_type': NavLink.svgIcon,
  },
  "purchases_svg": {
    'icon': 'assets/icons/purchases.svg',
    'icon_type': NavLink.svgIcon,
  },
  "transactions_svg": {
    'icon': 'assets/icons/transactions.svg',
    'icon_type': NavLink.svgIcon,
  },
  "finance_svg": {
    'icon': 'assets/icons/finance.svg',
    'icon_type': NavLink.svgIcon,
  },
  "reports_svg": {
    'icon': 'assets/icons/reports.svg',
    'icon_type': NavLink.svgIcon,
  },
  "settings_svg": {
    'icon': 'assets/icons/settings.svg',
    'icon_type': NavLink.svgIcon,
  },
  "help_svg": {
    'icon': 'assets/icons/help.svg',
    'icon_type': NavLink.svgIcon,
  },
};

// Action map for special screens
final Map<String, Widget?> customScreens = {
  "AccountSettingsScreen": const WebviewScreen(
    title: 'Account Settings',
    url: 'setting/account_setting',
  ),
  "BusinessSettingsScreen": const BusinessSettingsScreen(),
  "InvoicePosSettingsScreen": const WebviewScreen(
    title: 'Invoice & POS Settings',
    url: 'setting/invoice',
  ),
  "MailSettingsScreen": const MailSettingsScreen(),
  "RolePermissionsScreen": const RolePermissionsScreen(),
  "ThemeSettingsScreen": ThemeSettingsScreen(),
  "WalletOverviewScreen": const WalletWebviewScreen(),
  "WalletTransactionsScreen": const WalletTransactionsScreen(),
  "SummaryReportScreen": const SummaryReportScreen(),
  "SalesReportScreen": const SalesReportScreen(),
  "PurchaseReportScreen": const PurchaseReportScreen(),
  "PaymentReportScreen": const PaymentReportScreen(),
  "ProductReportScreen": const ProductReportScreen(),
  "CustomerReportScreen": const WebviewScreen(
    title: 'Customer Report',
    url: 'report/customer_report',
  ),
  "SupplierReportScreen": const WebviewScreen(
    title: 'Supplier Report',
    url: 'report/supplier',
  ),
  "LocationStockReportScreen": const WebviewScreen(
    title: 'Location & Stock',
    url: 'report/warehouse_stock',
  ),
  "StaffPerformanceReportScreen": const WebviewScreen(
    title: 'Staff Performance',
    url: 'report/user_report',
  ),
  "DailyObjectivesReportScreen": const WebviewScreen(
    title: 'Daily Objectives',
    url: 'report/daily-sale-objective',
  ),
  "POSScreen": const POSScreen(),
  "HelpCenterScreen": const HelpCenterScreen(),
  "DepartmentsScreen": const DepartmentsScreen(),
};

// Action map for methods
final Map<String, Future<void> Function(BuildContext)> customActions = {
  "logout": (context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppKeys.loginKey);
    Loading.stop(context);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  },
};

// final navLinks = [
//   NavLink(
//     title: "Dashboard",
//     icon: FontAwesomeIcons.gaugeHigh,
//     iconType: NavLink.fontAwesomeIcon,
//     group: false,
//     screen: const HomeScreen(),
//   ),
//   NavLink(
//     title: "Product",
//     icon: HeroIcons.listBullet,
//     iconType: NavLink.heroIcon,
//     group: true,
//     links: [
//       NavLink(
//         title: "Category",
//         group: false,
//         screen: const CategoriesScreen(),
//       ),
//       NavLink(
//         title: "Product List",
//         group: false,
//         screen: const ProductListScreen(),
//       ),
//       NavLink(
//         title: "Add Product",
//         group: false,
//         screen: const AddProductScreen(),
//       ),
//       NavLink(
//         title: "Print Barcode",
//         group: false,
//         screen: const PrintBarcodeScreen(),
//       ),
//       NavLink(
//         title: "Adjustment List",
//         group: false,
//         screen: const AdjustmentsListScreen(),
//       ),
//       NavLink(
//         title: "Add Adjustment",
//         group: false,
//         screen: const AddAdjustmentScreen(),
//       ),
//       NavLink(
//         title: "Stock Count",
//         group: false,
//         screen: const CountStocksScreen(),
//       ),
//     ],
//   ),
//   NavLink(
//     title: "Purchase",
//     icon: HeroIcons.creditCard,
//     iconType: NavLink.heroIcon,
//     group: true,
//     links: [
//       NavLink(
//         title: "Purchase List",
//         group: false,
//         screen: const PurchaseListScreen(),
//       ),
//       NavLink(
//         title: "Add Purchase",
//         group: false,
//         screen: const AddPurchaseScreen(),
//       ),
//       NavLink(
//         title: "Import Purchase by CSV",
//         group: false,
//         screen: const ImportPurchasesScreen(),
//       ),
//     ],
//   ),
//   NavLink(
//     title: "Sale",
//     icon: HeroIcons.shoppingCart,
//     iconType: NavLink.heroIcon,
//     group: true,
//     links: [
//       NavLink(
//         title: "Sale List",
//         group: false,
//         screen: const SalesListScreen(),
//       ),
//       NavLink(
//         title: "POS",
//         group: false,
//         screen: const POSScreen(),
//       ),
//       NavLink(
//         title: "Add Sale",
//         group: false,
//         screen: const AddSaleScreen(),
//       ),
//       NavLink(
//         title: "Import Sale by CSV",
//         group: false,
//         screen: const ImportSalesScreen(),
//       ),
//       NavLink(
//         title: "Packing Slip List",
//         group: false,
//         screen: const PackingSlipListScreen(),
//       ),
//       NavLink(
//         title: "Challan List",
//         group: false,
//         screen: const ChallanListScreen(),
//       ),
//       NavLink(
//         title: "Delivery List",
//         group: false,
//         screen: const DeliveryListScreen(),
//       ),
//       NavLink(
//         title: "Gift Card List",
//         group: false,
//         screen: const GiftCardListScreen(),
//       ),
//       NavLink(
//         title: "Coupon List",
//         group: false,
//         screen: const CouponListScreen(),
//       ),
//       NavLink(
//         title: "Courier List",
//         group: false,
//         screen: const CourierListScreen(),
//       ),
//     ],
//   ),
//   NavLink(
//     title: "Manufacturing",
//     icon: FontAwesomeIcons.industry,
//     iconType: NavLink.fontAwesomeIcon,
//     group: true,
//     links: [
//       NavLink(
//         title: "Production List",
//         group: false,
//         screen: const ProductionListScreen(),
//       ),
//       NavLink(
//         title: "Add Production",
//         group: false,
//         screen: const AddProductionScreen(),
//       ),
//     ],
//   ),
//   NavLink(
//     title: "Expense",
//     icon: FontAwesomeIcons.sackXmark,
//     iconType: NavLink.fontAwesomeIcon,
//     group: true,
//     links: [
//       NavLink(
//         title: "Expense Category",
//         group: false,
//         screen: const ExpenseCategoriesScreen(),
//       ),
//       NavLink(
//         title: "Expense List",
//         group: false,
//         screen: const ExpensesListScreen(),
//       ),
//       NavLink(
//         title: "Add Expense",
//         group: false,
//         screen: const AddExpenseScreen(),
//       ),
//     ],
//   ),
//   NavLink(
//     title: "Income",
//     icon: HeroIcons.rocketLaunch,
//     iconType: NavLink.heroIcon,
//     group: true,
//     links: [
//       NavLink(
//         title: "Income Category",
//         group: false,
//         screen: const IncomeCategoriesScreen(),
//       ),
//       NavLink(
//         title: "Income List",
//         group: false,
//         screen: const IncomesListScreen(),
//       ),
//       NavLink(
//         title: "Add Income",
//         group: false,
//         screen: const AddIncomeScreen(),
//       ),
//     ],
//   ),
//   NavLink(
//     title: "Quotation",
//     icon: FontAwesomeIcons.fileLines,
//     iconType: NavLink.fontAwesomeIcon,
//     group: true,
//     links: [
//       NavLink(
//         title: "Quotation List",
//         group: false,
//         screen: const QuotationsListScreen(),
//       ),
//       NavLink(
//         title: "Add Quotation",
//         group: false,
//         screen: const AddQuotationScreen(),
//       ),
//     ],
//   ),
//   NavLink(
//     title: "Transfer",
//     icon: HeroIcons.arrowUturnRight,
//     iconType: NavLink.heroIcon,
//     group: true,
//     links: [
//       NavLink(
//         title: "Transfer List",
//         group: false,
//         screen: const TransfersScreen(),
//       ),
//       NavLink(
//         title: "Add Transfer",
//         group: false,
//         screen: const AddTransferScreen(),
//       ),
//       NavLink(
//         title: "Import Transfer by CSV",
//         group: false,
//         screen: const ImportTransfersScreen(),
//       ),
//     ],
//   ),
//   NavLink(
//     title: "Return",
//     icon: HeroIcons.arrowUturnLeft,
//     iconType: NavLink.heroIcon,
//     group: true,
//     links: [
//       NavLink(
//         title: "Sale",
//         group: false,
//         screen: const SalesReturnScreen(),
//       ),
//       NavLink(
//         title: "Purchase",
//         group: false,
//         screen: const PurchasesReturnScreen(),
//       ),
//     ],
//   ),
//   NavLink(
//     title: "Accounting",
//     icon: FontAwesomeIcons.briefcase,
//     iconType: NavLink.fontAwesomeIcon,
//     group: true,
//     links: [
//       NavLink(
//         title: "Account List",
//         group: false,
//         screen: const AccountsListScreen(),
//       ),
//       NavLink(
//         title: "Add Account",
//         group: false,
//         screen: const AddAccountScreen(),
//       ),
//       NavLink(
//         title: "Money Tranfer",
//         group: false,
//         screen: const MoneyTransferListScreen(),
//       ),
//       NavLink(
//         title: "Balance Sheet",
//         group: false,
//         screen: const BalanceSheetScreen(),
//       ),
//       NavLink(
//         title: "Account Statement",
//         group: false,
//         screen: const AccountStatementsScreen(),
//       ),
//     ],
//   ),
//   NavLink(
//     title: "HRM",
//     icon: HeroIcons.users,
//     iconType: NavLink.heroIcon,
//     group: true,
//     links: [
//       NavLink(
//         title: "Department",
//         group: false,
//         screen: const DepartmentsListScreen(),
//       ),
//       NavLink(
//         title: "Employee",
//         group: false,
//         screen: const EmployeesListScreen(),
//       ),
//       NavLink(
//         title: "Attendance",
//         group: false,
//         screen: const AttendancesListScreen(),
//       ),
//       NavLink(
//         title: "Payroll",
//         group: false,
//         screen: const PayrollsListScreen(),
//       ),
//       NavLink(
//         title: "Holiday",
//         group: false,
//         screen: const HolidaysListScreen(),
//       ),
//     ],
//   ),
//   NavLink(
//     title: "People",
//     icon: HeroIcons.user,
//     iconType: NavLink.heroIcon,
//     group: true,
//     links: [
//       NavLink(
//         title: "User List",
//         group: false,
//         screen: const UsersListScreen(),
//       ),
//       NavLink(
//         title: "Add User",
//         group: false,
//         screen: const AddUserScreen(),
//       ),
//       NavLink(
//         title: "Customer List",
//         group: false,
//         screen: const CustomersListScreen(),
//       ),
//       NavLink(
//         title: "Add Customer",
//         group: false,
//         screen: const AddCustomerScreen(),
//       ),
//       NavLink(
//         title: "Biller List",
//         group: false,
//         screen: const BillersListScreen(),
//       ),
//       NavLink(
//         title: "Add Biller",
//         group: false,
//         screen: const AddBillerScreen(),
//       ),
//       NavLink(
//         title: "Supplier List",
//         group: false,
//         screen: const SuppliersListScreen(),
//       ),
//       NavLink(
//         title: "Add Supplier",
//         group: false,
//         screen: const AddSupplierScreen(),
//       ),
//     ],
//   ),
//   NavLink(
//     title: "Addons",
//     icon: FontAwesomeIcons.puzzlePiece,
//     iconType: NavLink.fontAwesomeIcon,
//     group: false,
//     screen: const AddonsListScreen(),
//   ),
//   NavLink(
//     title: "Reports",
//     icon: FontAwesomeIcons.fileContract,
//     iconType: NavLink.fontAwesomeIcon,
//     group: true,
//     links: [
//       NavLink(
//         title: "Summary Report",
//         group: false,
//         screen: const SummaryReportInputScreen(),
//       ),
//       NavLink(
//         title: "Best Seller",
//         group: false,
//         screen: const BestSellerScreen(),
//       ),
//       NavLink(
//         title: "Product Report",
//         group: false,
//         screen: const ProductReportInputScreen(),
//       ),
//       NavLink(
//         title: "Daily Sale",
//         group: false,
//         screen: const DailySaleScreen(),
//       ),
//       NavLink(
//         title: "Monthly Sale",
//         group: false,
//         screen: const MonthlySaleScreen(),
//       ),
//       NavLink(
//         title: "Daily Purchase",
//         group: false,
//         screen: const DailyPurchaseScreen(),
//       ),
//       NavLink(
//         title: "Monthly Purchase",
//         group: false,
//         screen: const MonthlyPurchaseScreen(),
//       ),
//       NavLink(
//         title: "Sale Report",
//         group: false,
//         screen: const SaleReportInputScreen(),
//       ),
//       NavLink(
//         title: "Challan Report",
//         group: false,
//         screen: const ChallanReportInputScreen(),
//       ),
//       NavLink(
//         title: "Sale Report Chart",
//         group: false,
//         screen: const SaleReportChartScreen(),
//       ),
//       NavLink(
//         title: "Payment Report",
//         group: false,
//         screen: const PaymentReportInputScreen(),
//       ),
//       NavLink(
//         title: "Purchase Report",
//         group: false,
//         screen: const PurchaseReportInputScreen(),
//       ),
//       NavLink(
//         title: "Customer Report",
//         group: false,
//         screen: const CustomerReportInputScreen(),
//       ),
//       NavLink(
//         title: "Customer Group Report",
//         group: false,
//         screen: const CustomerGroupReportInputScreen(),
//       ),
//       NavLink(
//         title: "Customer Due Report",
//         group: false,
//         screen: const CustomerDueReportInputScreen(),
//       ),
//       NavLink(
//         title: "Supplier Report",
//         group: false,
//         screen: const SupplierReportInputScreen(),
//       ),
//       NavLink(
//         title: "Supplier Due Report",
//         group: false,
//         screen: const SupplierDueReportInputScreen(),
//       ),
//       NavLink(
//         title: "Warehouse Report",
//         group: false,
//         screen: const WarehouseReportScreen(),
//       ),
//       NavLink(
//         title: "Warehouse Stock Chart",
//         group: false,
//         screen: const WarehouseStockChartScreen(),
//       ),
//       NavLink(
//         title: "Product Expiry Report",
//         group: false,
//         screen: const ProductExpiryReportScreen(),
//       ),
//       NavLink(
//         title: "Product Quantity Alert",
//         group: false,
//         screen: const ProductQuantityAlertScreen(),
//       ),
//       NavLink(
//         title: "Daily Sale Objective Report",
//         group: false,
//         screen: const DailySaleObjectiveReportScreen(),
//       ),
//       NavLink(
//         title: "User Report",
//         group: false,
//         screen: const UserReportInputScreen(),
//       ),
//       NavLink(
//         title: "Biller Report",
//         group: false,
//         screen: const BillerReportInputScreen(),
//       ),
//     ],
//   ),
//   NavLink(
//     title: "Settings",
//     icon: HeroIcons.cog6Tooth,
//     iconType: NavLink.heroIcon,
//     group: true,
//     links: [
//       NavLink(
//         title: "Theming",
//         group: false,
//         screen: const ThemeSettingsScreen(),
//       ),
//       NavLink(
//         title: "Role Permission",
//         group: false,
//         screen: const RolePermissionsListScreen(),
//       ),
//       NavLink(
//         title: "SMS Template",
//         group: false,
//         screen: const SMSListScreen(),
//       ),
//       NavLink(
//         title: "Custom Field List",
//         group: false,
//         screen: const CustomFieldListScreen(),
//       ),
//       NavLink(
//         title: "Discount Plan",
//         group: false,
//         screen: const DiscountPlansScreen(),
//       ),
//       NavLink(
//         title: "Discount",
//         group: false,
//         screen: const DiscountsListScreen(),
//       ),
//       NavLink(
//         title: "All Notification",
//         group: false,
//         screen: const AllNotificationScreen(),
//       ),
//       NavLink(
//         title: "Send Notification",
//         group: false,
//         screen: const SendNotificationScreen(),
//       ),
//       NavLink(
//         title: "Warehouse",
//         group: false,
//         screen: const WarehouseListScreen(),
//       ),
//       NavLink(
//         title: "Tables",
//         group: false,
//         screen: const TablesListScreen(),
//       ),
//       NavLink(
//         title: "Customer Group",
//         group: false,
//         screen: const CustomerGroupsListScreen(),
//       ),
//       NavLink(
//         title: "Brand",
//         group: false,
//         screen: const BrandsListScreen(),
//       ),
//       NavLink(
//         title: "Unit",
//         group: false,
//         screen: const UnitsListScreen(),
//       ),
//       NavLink(
//         title: "Currency",
//         group: false,
//         screen: const CurrenciesListScreen(),
//       ),
//       NavLink(
//         title: "Tax",
//         group: false,
//         screen: const TaxesListScreen(),
//       ),
//       NavLink(
//         title: "User Profile",
//         group: true,
//         links: [
//           NavLink(
//             title: "Update Profile",
//             group: false,
//             screen: const UpdateProfileScreen(),
//           ),
//           NavLink(
//             title: "Update Passwords",
//             group: false,
//             screen: const UpdatePasswordScreen(),
//           ),
//         ],
//       ),
//       NavLink(
//         title: "Create SMS",
//         group: false,
//         screen: const CreateSmsScreen(),
//       ),
//       NavLink(
//         title: "General Settings",
//         group: false,
//         screen: const GeneralSettingsScreen(),
//       ),
//       NavLink(
//         title: "Mail Settings",
//         group: false,
//         screen: const MailSettingsScreen(),
//       ),
//       NavLink(
//         title: "Reward Point Settings",
//         group: false,
//         screen: const RewardPointSettingsScreen(),
//       ),
//       NavLink(
//         title: "SMS Settings",
//         group: false,
//         screen: const SmsSettingsScreen(),
//       ),
//       NavLink(
//         title: "Payment Gateways",
//         group: false,
//         screen: const GatewaySettingsScreen(),
//       ),
//       NavLink(
//         title: "POS Settings",
//         group: false,
//         screen: const PosSettingsScreen(),
//       ),
//       NavLink(
//         title: "HRM Settings",
//         group: false,
//         screen: const HrmSettingsScreen(),
//       ),
//       NavLink(
//         title: "Barcode Settings",
//         group: false,
//         screen: const BarcodeSettingsScreen(),
//       ),
//       NavLink(
//         title: "Languages",
//         group: false,
//         screen: const LanguagesListScreen(),
//       ),
//     ],
//   ),
//   NavLink(
//     title: "Logout",
//     icon: Icons.logout,
//     iconType: NavLink.materialIcon,
//     group: false,
//     onTap: (context) async {
//       final SharedPreferences prefs = await SharedPreferences.getInstance();
//       await prefs.remove(AppKeys.loginKey);
//       Loading.stop(context);

//       Navigator.of(context).pushReplacement(
//         MaterialPageRoute(
//           builder: (ctx) => const LoginScreen(),
//         ),
//       );
//     },
//   ),
// ];
