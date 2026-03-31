import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es')
  ];

  /// No description provided for @dashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboard;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languages.
  ///
  /// In en, this message translates to:
  /// **'Languages'**
  String get languages;

  /// No description provided for @revenue.
  ///
  /// In en, this message translates to:
  /// **'Revenue'**
  String get revenue;

  /// No description provided for @product.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get product;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @productList.
  ///
  /// In en, this message translates to:
  /// **'Product List'**
  String get productList;

  /// No description provided for @addProduct.
  ///
  /// In en, this message translates to:
  /// **'Add Product'**
  String get addProduct;

  /// No description provided for @importProduct.
  ///
  /// In en, this message translates to:
  /// **'Import Product'**
  String get importProduct;

  /// No description provided for @printBarcode.
  ///
  /// In en, this message translates to:
  /// **'Print Barcode'**
  String get printBarcode;

  /// No description provided for @welcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get welcome;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @parent.
  ///
  /// In en, this message translates to:
  /// **'Parent'**
  String get parent;

  /// No description provided for @action.
  ///
  /// In en, this message translates to:
  /// **'action'**
  String get action;

  /// No description provided for @lbl_import.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get lbl_import;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'submit'**
  String get submit;

  /// No description provided for @update.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get update;

  /// No description provided for @theFieldLabelsMarkedWithAreRequiredInputFields.
  ///
  /// In en, this message translates to:
  /// **'The field labels marked with * are required input fields'**
  String get theFieldLabelsMarkedWithAreRequiredInputFields;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'logout'**
  String get logout;

  /// No description provided for @lbl_return.
  ///
  /// In en, this message translates to:
  /// **'Return'**
  String get lbl_return;

  /// No description provided for @profit.
  ///
  /// In en, this message translates to:
  /// **'Profit'**
  String get profit;

  /// No description provided for @saleQty.
  ///
  /// In en, this message translates to:
  /// **'Sale Quantity'**
  String get saleQty;

  /// No description provided for @yearlyReport.
  ///
  /// In en, this message translates to:
  /// **'Yearly Report'**
  String get yearlyReport;

  /// No description provided for @saleAmount.
  ///
  /// In en, this message translates to:
  /// **'Sale Amount'**
  String get saleAmount;

  /// No description provided for @recentSales.
  ///
  /// In en, this message translates to:
  /// **'Recent Sales'**
  String get recentSales;

  /// No description provided for @latest.
  ///
  /// In en, this message translates to:
  /// **'Latest'**
  String get latest;

  /// No description provided for @bestSellingProduct.
  ///
  /// In en, this message translates to:
  /// **'Best Selling Product'**
  String get bestSellingProduct;

  /// No description provided for @top.
  ///
  /// In en, this message translates to:
  /// **'Top'**
  String get top;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @date2.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date2;

  /// No description provided for @reference.
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get reference;

  /// No description provided for @customer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get customer;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @grandTotal.
  ///
  /// In en, this message translates to:
  /// **'Grand Total'**
  String get grandTotal;

  /// No description provided for @productDetails.
  ///
  /// In en, this message translates to:
  /// **'Product Details'**
  String get productDetails;

  /// No description provided for @qty.
  ///
  /// In en, this message translates to:
  /// **'Qty'**
  String get qty;

  /// No description provided for @qty2.
  ///
  /// In en, this message translates to:
  /// **'Qty'**
  String get qty2;

  /// No description provided for @price.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get price;

  /// No description provided for @price2.
  ///
  /// In en, this message translates to:
  /// **'price'**
  String get price2;

  /// No description provided for @image.
  ///
  /// In en, this message translates to:
  /// **'Image'**
  String get image;

  /// No description provided for @code.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get code;

  /// No description provided for @brand.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get brand;

  /// No description provided for @quantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantity;

  /// No description provided for @unit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get unit;

  /// No description provided for @type.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get type;

  /// No description provided for @barcodeSymbology.
  ///
  /// In en, this message translates to:
  /// **'Barcode Symbology'**
  String get barcodeSymbology;

  /// No description provided for @sale.
  ///
  /// In en, this message translates to:
  /// **'Sale'**
  String get sale;

  /// No description provided for @purchase.
  ///
  /// In en, this message translates to:
  /// **'Purchase'**
  String get purchase;

  /// No description provided for @cost.
  ///
  /// In en, this message translates to:
  /// **'Cost'**
  String get cost;

  /// No description provided for @alert.
  ///
  /// In en, this message translates to:
  /// **'Alert'**
  String get alert;

  /// No description provided for @promotionalPrice.
  ///
  /// In en, this message translates to:
  /// **'Promotional Price'**
  String get promotionalPrice;

  /// No description provided for @promotion.
  ///
  /// In en, this message translates to:
  /// **'Promotion'**
  String get promotion;

  /// No description provided for @featured.
  ///
  /// In en, this message translates to:
  /// **'Featured'**
  String get featured;

  /// No description provided for @tax.
  ///
  /// In en, this message translates to:
  /// **'Tax'**
  String get tax;

  /// No description provided for @invoiceDetails.
  ///
  /// In en, this message translates to:
  /// **'Invoice Details'**
  String get invoiceDetails;

  /// No description provided for @generate.
  ///
  /// In en, this message translates to:
  /// **'Generate'**
  String get generate;

  /// No description provided for @promotionStarts.
  ///
  /// In en, this message translates to:
  /// **'Promotion Starts'**
  String get promotionStarts;

  /// No description provided for @promotionEnds.
  ///
  /// In en, this message translates to:
  /// **'Promotion Ends'**
  String get promotionEnds;

  /// No description provided for @starting.
  ///
  /// In en, this message translates to:
  /// **'Starting'**
  String get starting;

  /// No description provided for @ending.
  ///
  /// In en, this message translates to:
  /// **'Ending'**
  String get ending;

  /// No description provided for @print.
  ///
  /// In en, this message translates to:
  /// **'Print'**
  String get print;

  /// No description provided for @barcode.
  ///
  /// In en, this message translates to:
  /// **'Barcode'**
  String get barcode;

  /// No description provided for @supplier.
  ///
  /// In en, this message translates to:
  /// **'Supplier'**
  String get supplier;

  /// No description provided for @paid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get paid;

  /// No description provided for @balance.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get balance;

  /// No description provided for @payment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get payment;

  /// No description provided for @view.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get view;

  /// No description provided for @warehouse.
  ///
  /// In en, this message translates to:
  /// **'Warehouse'**
  String get warehouse;

  /// No description provided for @attachDocument.
  ///
  /// In en, this message translates to:
  /// **'Attach Document'**
  String get attachDocument;

  /// No description provided for @selectProduct.
  ///
  /// In en, this message translates to:
  /// **'Select Product'**
  String get selectProduct;

  /// No description provided for @order.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get order;

  /// No description provided for @orderTable.
  ///
  /// In en, this message translates to:
  /// **'Order Table'**
  String get orderTable;

  /// No description provided for @discount.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get discount;

  /// No description provided for @unitCost.
  ///
  /// In en, this message translates to:
  /// **'Unit Cost'**
  String get unitCost;

  /// No description provided for @unitPrice.
  ///
  /// In en, this message translates to:
  /// **'Unit Price'**
  String get unitPrice;

  /// No description provided for @netUnitCost.
  ///
  /// In en, this message translates to:
  /// **'Net Unit Cost'**
  String get netUnitCost;

  /// No description provided for @netUnitPrice.
  ///
  /// In en, this message translates to:
  /// **'Net Unit Price'**
  String get netUnitPrice;

  /// No description provided for @shippingCost.
  ///
  /// In en, this message translates to:
  /// **'Shipping Cost'**
  String get shippingCost;

  /// No description provided for @subtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get subtotal;

  /// No description provided for @note.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get note;

  /// No description provided for @items.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get items;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @recieved.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get recieved;

  /// No description provided for @uploadCSVFile.
  ///
  /// In en, this message translates to:
  /// **'Upload CSV File'**
  String get uploadCSVFile;

  /// No description provided for @downloadSampleFile.
  ///
  /// In en, this message translates to:
  /// **'Download Sample File'**
  String get downloadSampleFile;

  /// No description provided for @sampleFile.
  ///
  /// In en, this message translates to:
  /// **'Sample File'**
  String get sampleFile;

  /// No description provided for @download.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get download;

  /// No description provided for @theCorrectColumnOrderIs.
  ///
  /// In en, this message translates to:
  /// **'The correct column order is'**
  String get theCorrectColumnOrderIs;

  /// No description provided for @andYouMustFollowThis.
  ///
  /// In en, this message translates to:
  /// **'and you must follow this'**
  String get andYouMustFollowThis;

  /// No description provided for @allColumnsAreRequired.
  ///
  /// In en, this message translates to:
  /// **'All columns are required'**
  String get allColumnsAreRequired;

  /// No description provided for @biller.
  ///
  /// In en, this message translates to:
  /// **'Biller'**
  String get biller;

  /// No description provided for @lbl_from.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get lbl_from;

  /// No description provided for @lbl_to.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get lbl_to;

  /// No description provided for @createdBy.
  ///
  /// In en, this message translates to:
  /// **'Created By'**
  String get createdBy;

  /// No description provided for @addedBy.
  ///
  /// In en, this message translates to:
  /// **'Added By'**
  String get addedBy;

  /// No description provided for @cashier.
  ///
  /// In en, this message translates to:
  /// **'Cashier'**
  String get cashier;

  /// No description provided for @amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// No description provided for @staff.
  ///
  /// In en, this message translates to:
  /// **'Staff'**
  String get staff;

  /// No description provided for @quotation.
  ///
  /// In en, this message translates to:
  /// **'Quotation'**
  String get quotation;

  /// No description provided for @create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// No description provided for @adjustment.
  ///
  /// In en, this message translates to:
  /// **'Adjustment'**
  String get adjustment;

  /// No description provided for @subtraction.
  ///
  /// In en, this message translates to:
  /// **'Subtraction'**
  String get subtraction;

  /// No description provided for @addition.
  ///
  /// In en, this message translates to:
  /// **'Addition'**
  String get addition;

  /// No description provided for @transfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get transfer;

  /// No description provided for @user.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get user;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @companyName.
  ///
  /// In en, this message translates to:
  /// **'Company Name'**
  String get companyName;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phoneNumber;

  /// No description provided for @role.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get role;

  /// No description provided for @userName.
  ///
  /// In en, this message translates to:
  /// **'UserName'**
  String get userName;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @logIn.
  ///
  /// In en, this message translates to:
  /// **'LogIn'**
  String get logIn;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get changePassword;

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// No description provided for @customerGroup.
  ///
  /// In en, this message translates to:
  /// **'Customer Group'**
  String get customerGroup;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @city.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get city;

  /// No description provided for @postalCode.
  ///
  /// In en, this message translates to:
  /// **'Postal Code'**
  String get postalCode;

  /// No description provided for @country.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get country;

  /// No description provided for @state.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get state;

  /// No description provided for @uploadFile.
  ///
  /// In en, this message translates to:
  /// **'Upload File'**
  String get uploadFile;

  /// No description provided for @list.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get list;

  /// No description provided for @vATNumber.
  ///
  /// In en, this message translates to:
  /// **'VAT Number'**
  String get vATNumber;

  /// No description provided for @chooseYourDate.
  ///
  /// In en, this message translates to:
  /// **'Choose Your Date'**
  String get chooseYourDate;

  /// No description provided for @loss.
  ///
  /// In en, this message translates to:
  /// **'Loss'**
  String get loss;

  /// No description provided for @or.
  ///
  /// In en, this message translates to:
  /// **'Or'**
  String get or;

  /// No description provided for @sent.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get sent;

  /// No description provided for @netProfit.
  ///
  /// In en, this message translates to:
  /// **'Net Profit'**
  String get netProfit;

  /// No description provided for @bestSeller.
  ///
  /// In en, this message translates to:
  /// **'Best Seller'**
  String get bestSeller;

  /// No description provided for @bestSellerFrom.
  ///
  /// In en, this message translates to:
  /// **'Best Seller From'**
  String get bestSellerFrom;

  /// No description provided for @productReport.
  ///
  /// In en, this message translates to:
  /// **'Product Report'**
  String get productReport;

  /// No description provided for @purchased.
  ///
  /// In en, this message translates to:
  /// **'Purchased'**
  String get purchased;

  /// No description provided for @sold.
  ///
  /// In en, this message translates to:
  /// **'Sold'**
  String get sold;

  /// No description provided for @inStock.
  ///
  /// In en, this message translates to:
  /// **'In Stock'**
  String get inStock;

  /// No description provided for @reports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get reports;

  /// No description provided for @salesReports.
  ///
  /// In en, this message translates to:
  /// **'Sales Reports'**
  String get salesReports;

  /// No description provided for @manageYourStoreLocationsBranchesAndFinances.
  ///
  /// In en, this message translates to:
  /// **'Manage your store locations, branches, and finances'**
  String get manageYourStoreLocationsBranchesAndFinances;

  /// No description provided for @allLocations.
  ///
  /// In en, this message translates to:
  /// **'All Locations'**
  String get allLocations;

  /// No description provided for @weekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get weekly;

  /// No description provided for @dailySale.
  ///
  /// In en, this message translates to:
  /// **'Daily Sale'**
  String get dailySale;

  /// No description provided for @dailySaleReport.
  ///
  /// In en, this message translates to:
  /// **'Daily Sale Report'**
  String get dailySaleReport;

  /// No description provided for @monthlySale.
  ///
  /// In en, this message translates to:
  /// **'Monthly Sale'**
  String get monthlySale;

  /// No description provided for @monthlySaleReport.
  ///
  /// In en, this message translates to:
  /// **'Monthly Sale Report'**
  String get monthlySaleReport;

  /// No description provided for @dailyPurchase.
  ///
  /// In en, this message translates to:
  /// **'Daily Purchase'**
  String get dailyPurchase;

  /// No description provided for @dailyPurchaseReport.
  ///
  /// In en, this message translates to:
  /// **'Daily Purchase Report'**
  String get dailyPurchaseReport;

  /// No description provided for @monthlyPurchase.
  ///
  /// In en, this message translates to:
  /// **'Monthly Purchase'**
  String get monthlyPurchase;

  /// No description provided for @monthlyPurchaseReport.
  ///
  /// In en, this message translates to:
  /// **'Monthly Purchase Report'**
  String get monthlyPurchaseReport;

  /// No description provided for @month.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get month;

  /// No description provided for @year.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get year;

  /// No description provided for @purchaseReports.
  ///
  /// In en, this message translates to:
  /// **'Purchase Reports'**
  String get purchaseReports;

  /// No description provided for @manageYourStorePurchasesAndInventory.
  ///
  /// In en, this message translates to:
  /// **'Manage your store purchases and inventory'**
  String get manageYourStorePurchasesAndInventory;

  /// No description provided for @previous.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get previous;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @stockChart.
  ///
  /// In en, this message translates to:
  /// **'Stock Chart'**
  String get stockChart;

  /// No description provided for @due.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get due;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @changePermission.
  ///
  /// In en, this message translates to:
  /// **'Change Permission'**
  String get changePermission;

  /// No description provided for @groupPermission.
  ///
  /// In en, this message translates to:
  /// **'Group Permission'**
  String get groupPermission;

  /// No description provided for @permissions.
  ///
  /// In en, this message translates to:
  /// **'Permissions'**
  String get permissions;

  /// No description provided for @percentage.
  ///
  /// In en, this message translates to:
  /// **'Percentage'**
  String get percentage;

  /// No description provided for @title.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get title;

  /// No description provided for @baseUnit.
  ///
  /// In en, this message translates to:
  /// **'Base Unit'**
  String get baseUnit;

  /// No description provided for @lbl_operator.
  ///
  /// In en, this message translates to:
  /// **'Operator'**
  String get lbl_operator;

  /// No description provided for @operationValue.
  ///
  /// In en, this message translates to:
  /// **'Operation Value'**
  String get operationValue;

  /// No description provided for @rate.
  ///
  /// In en, this message translates to:
  /// **'Rate'**
  String get rate;

  /// No description provided for @generalSetting.
  ///
  /// In en, this message translates to:
  /// **'General Setting'**
  String get generalSetting;

  /// No description provided for @siteTitle.
  ///
  /// In en, this message translates to:
  /// **'Site Title'**
  String get siteTitle;

  /// No description provided for @siteLogo.
  ///
  /// In en, this message translates to:
  /// **'Site Logo'**
  String get siteLogo;

  /// No description provided for @currentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current Password'**
  String get currentPassword;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get newPassword;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPassword;

  /// No description provided for @pOSSetting.
  ///
  /// In en, this message translates to:
  /// **'POS Setting'**
  String get pOSSetting;

  /// No description provided for @developedBy.
  ///
  /// In en, this message translates to:
  /// **'Developed By'**
  String get developedBy;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @lbl_by.
  ///
  /// In en, this message translates to:
  /// **'By'**
  String get lbl_by;

  /// No description provided for @chequeNumber.
  ///
  /// In en, this message translates to:
  /// **'Cheque Number'**
  String get chequeNumber;

  /// No description provided for @invoice.
  ///
  /// In en, this message translates to:
  /// **'Invoice'**
  String get invoice;

  /// No description provided for @shipping.
  ///
  /// In en, this message translates to:
  /// **'Shipping'**
  String get shipping;

  /// No description provided for @finalizeSale.
  ///
  /// In en, this message translates to:
  /// **'Finalize Sale'**
  String get finalizeSale;

  /// No description provided for @people.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get people;

  /// No description provided for @option.
  ///
  /// In en, this message translates to:
  /// **'Option'**
  String get option;

  /// No description provided for @bill.
  ///
  /// In en, this message translates to:
  /// **'Bill'**
  String get bill;

  /// No description provided for @goTo.
  ///
  /// In en, this message translates to:
  /// **'Go To'**
  String get goTo;

  /// No description provided for @mode.
  ///
  /// In en, this message translates to:
  /// **'Mode'**
  String get mode;

  /// No description provided for @inWords.
  ///
  /// In en, this message translates to:
  /// **'In Words'**
  String get inWords;

  /// No description provided for @stamp.
  ///
  /// In en, this message translates to:
  /// **'Stamp'**
  String get stamp;

  /// No description provided for @signature.
  ///
  /// In en, this message translates to:
  /// **'Signature'**
  String get signature;

  /// No description provided for @developed.
  ///
  /// In en, this message translates to:
  /// **'Developed'**
  String get developed;

  /// No description provided for @attachFile.
  ///
  /// In en, this message translates to:
  /// **'Attach File'**
  String get attachFile;

  /// No description provided for @fileLink.
  ///
  /// In en, this message translates to:
  /// **'File Link'**
  String get fileLink;

  /// No description provided for @delivery.
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get delivery;

  /// No description provided for @delivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get delivered;

  /// No description provided for @forDigitalProductSaleUnitWillBeNA.
  ///
  /// In en, this message translates to:
  /// **'For Digital product sale_unit will be n\\/a'**
  String get forDigitalProductSaleUnitWillBeNA;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get forgotPassword;

  /// No description provided for @doNotHaveAnAccount.
  ///
  /// In en, this message translates to:
  /// **'Do not have an account?'**
  String get doNotHaveAnAccount;

  /// No description provided for @register.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get register;

  /// No description provided for @expenseCategory.
  ///
  /// In en, this message translates to:
  /// **'Expense Category'**
  String get expenseCategory;

  /// No description provided for @expense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get expense;

  /// No description provided for @giftCard.
  ///
  /// In en, this message translates to:
  /// **'Gift Card'**
  String get giftCard;

  /// No description provided for @card.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get card;

  /// No description provided for @expiryDate.
  ///
  /// In en, this message translates to:
  /// **'Expiry Date'**
  String get expiryDate;

  /// No description provided for @recharge.
  ///
  /// In en, this message translates to:
  /// **'Recharge'**
  String get recharge;

  /// No description provided for @deposit.
  ///
  /// In en, this message translates to:
  /// **'Deposit'**
  String get deposit;

  /// No description provided for @chooseWarehouse.
  ///
  /// In en, this message translates to:
  /// **'Choose Warehouse'**
  String get chooseWarehouse;

  /// No description provided for @chooseSupplier.
  ///
  /// In en, this message translates to:
  /// **'Choose Supplier'**
  String get chooseSupplier;

  /// No description provided for @chooseCustomer.
  ///
  /// In en, this message translates to:
  /// **'Choose Customer'**
  String get chooseCustomer;

  /// No description provided for @touchscreenKeybord.
  ///
  /// In en, this message translates to:
  /// **'Touchscreen keybord'**
  String get touchscreenKeybord;

  /// No description provided for @alreadyHaveAnAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account'**
  String get alreadyHaveAnAccount;

  /// No description provided for @currency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get currency;

  /// No description provided for @mailSetting.
  ///
  /// In en, this message translates to:
  /// **'Mail Setting'**
  String get mailSetting;

  /// No description provided for @addons.
  ///
  /// In en, this message translates to:
  /// **'Addons'**
  String get addons;

  /// No description provided for @mailHost.
  ///
  /// In en, this message translates to:
  /// **'Mail Host'**
  String get mailHost;

  /// No description provided for @mailPort.
  ///
  /// In en, this message translates to:
  /// **'Mail Port'**
  String get mailPort;

  /// No description provided for @mailFromName.
  ///
  /// In en, this message translates to:
  /// **'Mail From Name'**
  String get mailFromName;

  /// No description provided for @mailAddress.
  ///
  /// In en, this message translates to:
  /// **'Mail Address'**
  String get mailAddress;

  /// No description provided for @encryption.
  ///
  /// In en, this message translates to:
  /// **'Encryption'**
  String get encryption;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @last7Days.
  ///
  /// In en, this message translates to:
  /// **'Last 7 Days'**
  String get last7Days;

  /// No description provided for @thisMonth.
  ///
  /// In en, this message translates to:
  /// **'This Month'**
  String get thisMonth;

  /// No description provided for @thisYear.
  ///
  /// In en, this message translates to:
  /// **'This Year'**
  String get thisYear;

  /// No description provided for @cashInHand.
  ///
  /// In en, this message translates to:
  /// **'Cash in Hand'**
  String get cashInHand;

  /// No description provided for @inHand.
  ///
  /// In en, this message translates to:
  /// **'In Hand'**
  String get inHand;

  /// No description provided for @summaryReport.
  ///
  /// In en, this message translates to:
  /// **'Summary Report'**
  String get summaryReport;

  /// No description provided for @draft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get draft;

  /// No description provided for @coupon.
  ///
  /// In en, this message translates to:
  /// **'Coupon'**
  String get coupon;

  /// No description provided for @available.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get available;

  /// No description provided for @minimumSale.
  ///
  /// In en, this message translates to:
  /// **'Minimum Sale'**
  String get minimumSale;

  /// No description provided for @addSale.
  ///
  /// In en, this message translates to:
  /// **'Add Sale'**
  String get addSale;

  /// No description provided for @importSale.
  ///
  /// In en, this message translates to:
  /// **'Import Sale'**
  String get importSale;

  /// No description provided for @saleStatus.
  ///
  /// In en, this message translates to:
  /// **'Sale Status'**
  String get saleStatus;

  /// No description provided for @paymentStatus.
  ///
  /// In en, this message translates to:
  /// **'Payment Status'**
  String get paymentStatus;

  /// No description provided for @generateInvoice.
  ///
  /// In en, this message translates to:
  /// **'Generate Invoice'**
  String get generateInvoice;

  /// No description provided for @addPayment.
  ///
  /// In en, this message translates to:
  /// **'Add Payment'**
  String get addPayment;

  /// No description provided for @viewPayment.
  ///
  /// In en, this message translates to:
  /// **'View Payment'**
  String get viewPayment;

  /// No description provided for @addDelivery.
  ///
  /// In en, this message translates to:
  /// **'Add Delivery'**
  String get addDelivery;

  /// No description provided for @pDF.
  ///
  /// In en, this message translates to:
  /// **'PDF'**
  String get pDF;

  /// No description provided for @cSV.
  ///
  /// In en, this message translates to:
  /// **'CSV'**
  String get cSV;

  /// No description provided for @columnVisibility.
  ///
  /// In en, this message translates to:
  /// **'Column visibility'**
  String get columnVisibility;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @recordsPerPage.
  ///
  /// In en, this message translates to:
  /// **'records per page'**
  String get recordsPerPage;

  /// No description provided for @showing.
  ///
  /// In en, this message translates to:
  /// **'Showing'**
  String get showing;

  /// No description provided for @stockWorth.
  ///
  /// In en, this message translates to:
  /// **'Stock Worth'**
  String get stockWorth;

  /// No description provided for @orderDiscount.
  ///
  /// In en, this message translates to:
  /// **'Order Discount'**
  String get orderDiscount;

  /// No description provided for @orderTax.
  ///
  /// In en, this message translates to:
  /// **'Order Tax'**
  String get orderTax;

  /// No description provided for @saleNote.
  ///
  /// In en, this message translates to:
  /// **'Sale Note'**
  String get saleNote;

  /// No description provided for @staffNote.
  ///
  /// In en, this message translates to:
  /// **'Staff Note'**
  String get staffNote;

  /// No description provided for @paidAmount.
  ///
  /// In en, this message translates to:
  /// **'Paid Amount'**
  String get paidAmount;

  /// No description provided for @saleDetails.
  ///
  /// In en, this message translates to:
  /// **'Sale Details'**
  String get saleDetails;

  /// No description provided for @purchaseList.
  ///
  /// In en, this message translates to:
  /// **'Purchase List'**
  String get purchaseList;

  /// No description provided for @addPurchase.
  ///
  /// In en, this message translates to:
  /// **'Add Purchase'**
  String get addPurchase;

  /// No description provided for @importPurchaseByCSV.
  ///
  /// In en, this message translates to:
  /// **'Import Purchase By CSV'**
  String get importPurchaseByCSV;

  /// No description provided for @saleList.
  ///
  /// In en, this message translates to:
  /// **'Sale List'**
  String get saleList;

  /// No description provided for @importSaleByCSV.
  ///
  /// In en, this message translates to:
  /// **'Import Sale By CSV'**
  String get importSaleByCSV;

  /// No description provided for @filter.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get filter;

  /// No description provided for @filter2.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get filter2;

  /// No description provided for @importCsv.
  ///
  /// In en, this message translates to:
  /// **'Import CSV'**
  String get importCsv;

  /// No description provided for @filterByDate.
  ///
  /// In en, this message translates to:
  /// **'Filter by Date'**
  String get filterByDate;

  /// No description provided for @filterByLocation.
  ///
  /// In en, this message translates to:
  /// **'Filter by Location'**
  String get filterByLocation;

  /// No description provided for @filterByStatus.
  ///
  /// In en, this message translates to:
  /// **'Filter by Status'**
  String get filterByStatus;

  /// No description provided for @applyFilter.
  ///
  /// In en, this message translates to:
  /// **'Apply Filter'**
  String get applyFilter;

  /// No description provided for @exportPrintList.
  ///
  /// In en, this message translates to:
  /// **'Export/Print List'**
  String get exportPrintList;

  /// No description provided for @exportAsPDF.
  ///
  /// In en, this message translates to:
  /// **'Export as .PDF'**
  String get exportAsPDF;

  /// No description provided for @exportAsXLSX.
  ///
  /// In en, this message translates to:
  /// **'Export as .XLSX'**
  String get exportAsXLSX;

  /// No description provided for @exportAsCSV.
  ///
  /// In en, this message translates to:
  /// **'Export as .CSV'**
  String get exportAsCSV;

  /// No description provided for @printSaleList.
  ///
  /// In en, this message translates to:
  /// **'Print Sale List'**
  String get printSaleList;

  /// No description provided for @showRow.
  ///
  /// In en, this message translates to:
  /// **'Show Row'**
  String get showRow;

  /// No description provided for @showAll.
  ///
  /// In en, this message translates to:
  /// **'Show all'**
  String get showAll;

  /// No description provided for @searchByReferenceOrCustomer.
  ///
  /// In en, this message translates to:
  /// **'Search by reference or customer'**
  String get searchByReferenceOrCustomer;

  /// No description provided for @giftCardList.
  ///
  /// In en, this message translates to:
  /// **'Gift Card List'**
  String get giftCardList;

  /// No description provided for @couponList.
  ///
  /// In en, this message translates to:
  /// **'Coupon List'**
  String get couponList;

  /// No description provided for @deliveryList.
  ///
  /// In en, this message translates to:
  /// **'Delivery List'**
  String get deliveryList;

  /// No description provided for @expenseList.
  ///
  /// In en, this message translates to:
  /// **'Expense List'**
  String get expenseList;

  /// No description provided for @addExpense.
  ///
  /// In en, this message translates to:
  /// **'Add Expense'**
  String get addExpense;

  /// No description provided for @quotationList.
  ///
  /// In en, this message translates to:
  /// **'Quotation List'**
  String get quotationList;

  /// No description provided for @addQuotation.
  ///
  /// In en, this message translates to:
  /// **'Add Quotation'**
  String get addQuotation;

  /// No description provided for @transferList.
  ///
  /// In en, this message translates to:
  /// **'Transfer List'**
  String get transferList;

  /// No description provided for @addTransfer.
  ///
  /// In en, this message translates to:
  /// **'Add Transfer'**
  String get addTransfer;

  /// No description provided for @importTransferByCSV.
  ///
  /// In en, this message translates to:
  /// **'Import Transfer By CSV'**
  String get importTransferByCSV;

  /// No description provided for @returnList.
  ///
  /// In en, this message translates to:
  /// **'Return List'**
  String get returnList;

  /// No description provided for @addReturn.
  ///
  /// In en, this message translates to:
  /// **'Add Return'**
  String get addReturn;

  /// No description provided for @quantityAdjustment.
  ///
  /// In en, this message translates to:
  /// **'Quantity Adjustment'**
  String get quantityAdjustment;

  /// No description provided for @adjustmentList.
  ///
  /// In en, this message translates to:
  /// **'Adjustment List'**
  String get adjustmentList;

  /// No description provided for @addAdjustment.
  ///
  /// In en, this message translates to:
  /// **'Add Adjustment'**
  String get addAdjustment;

  /// No description provided for @userList.
  ///
  /// In en, this message translates to:
  /// **'User List'**
  String get userList;

  /// No description provided for @addUser.
  ///
  /// In en, this message translates to:
  /// **'Add User'**
  String get addUser;

  /// No description provided for @customerList.
  ///
  /// In en, this message translates to:
  /// **'Customer List'**
  String get customerList;

  /// No description provided for @addCustomer.
  ///
  /// In en, this message translates to:
  /// **'Add Customer'**
  String get addCustomer;

  /// No description provided for @billerList.
  ///
  /// In en, this message translates to:
  /// **'Biller List'**
  String get billerList;

  /// No description provided for @addBiller.
  ///
  /// In en, this message translates to:
  /// **'Add Biller'**
  String get addBiller;

  /// No description provided for @supplierList.
  ///
  /// In en, this message translates to:
  /// **'Supplier List'**
  String get supplierList;

  /// No description provided for @addSupplier.
  ///
  /// In en, this message translates to:
  /// **'Add Supplier'**
  String get addSupplier;

  /// No description provided for @saleReport.
  ///
  /// In en, this message translates to:
  /// **'Sale Report'**
  String get saleReport;

  /// No description provided for @purchaseReport.
  ///
  /// In en, this message translates to:
  /// **'Purchase Report'**
  String get purchaseReport;

  /// No description provided for @paymentReport.
  ///
  /// In en, this message translates to:
  /// **'Payment Report'**
  String get paymentReport;

  /// No description provided for @warehouseStockChart.
  ///
  /// In en, this message translates to:
  /// **'Warehouse Stock Chart'**
  String get warehouseStockChart;

  /// No description provided for @productQuantityAlert.
  ///
  /// In en, this message translates to:
  /// **'Product Quantity Alert'**
  String get productQuantityAlert;

  /// No description provided for @customerReport.
  ///
  /// In en, this message translates to:
  /// **'Customer Report'**
  String get customerReport;

  /// No description provided for @supplierReport.
  ///
  /// In en, this message translates to:
  /// **'Supplier Report'**
  String get supplierReport;

  /// No description provided for @dueReport.
  ///
  /// In en, this message translates to:
  /// **'Due Report'**
  String get dueReport;

  /// No description provided for @userProfile.
  ///
  /// In en, this message translates to:
  /// **'User Profile'**
  String get userProfile;

  /// No description provided for @cashFlow.
  ///
  /// In en, this message translates to:
  /// **'Cash Flow'**
  String get cashFlow;

  /// No description provided for @addCategory.
  ///
  /// In en, this message translates to:
  /// **'Add Category'**
  String get addCategory;

  /// No description provided for @importCategory.
  ///
  /// In en, this message translates to:
  /// **'Import Category'**
  String get importCategory;

  /// No description provided for @parentCategory.
  ///
  /// In en, this message translates to:
  /// **'Parent Category'**
  String get parentCategory;

  /// No description provided for @productImage.
  ///
  /// In en, this message translates to:
  /// **'Product Image'**
  String get productImage;

  /// No description provided for @productName.
  ///
  /// In en, this message translates to:
  /// **'Product Name'**
  String get productName;

  /// No description provided for @productCode.
  ///
  /// In en, this message translates to:
  /// **'Product Code'**
  String get productCode;

  /// No description provided for @productType.
  ///
  /// In en, this message translates to:
  /// **'Product Type'**
  String get productType;

  /// No description provided for @productUnit.
  ///
  /// In en, this message translates to:
  /// **'Product Unit'**
  String get productUnit;

  /// No description provided for @saleUnit.
  ///
  /// In en, this message translates to:
  /// **'Sale Unit'**
  String get saleUnit;

  /// No description provided for @purchaseUnit.
  ///
  /// In en, this message translates to:
  /// **'Purchase Unit'**
  String get purchaseUnit;

  /// No description provided for @productCost.
  ///
  /// In en, this message translates to:
  /// **'Product Cost'**
  String get productCost;

  /// No description provided for @productPrice.
  ///
  /// In en, this message translates to:
  /// **'Product Price'**
  String get productPrice;

  /// No description provided for @alertQuantity.
  ///
  /// In en, this message translates to:
  /// **'Alert Quantity'**
  String get alertQuantity;

  /// No description provided for @addPromotionalPrice.
  ///
  /// In en, this message translates to:
  /// **'Add Promotional Price'**
  String get addPromotionalPrice;

  /// No description provided for @productTax.
  ///
  /// In en, this message translates to:
  /// **'Product Tax'**
  String get productTax;

  /// No description provided for @taxMethod.
  ///
  /// In en, this message translates to:
  /// **'Tax Method'**
  String get taxMethod;

  /// No description provided for @featuredProductWillBeDisplayedInPOS.
  ///
  /// In en, this message translates to:
  /// **'Featured product will be displayed in POS'**
  String get featuredProductWillBeDisplayedInPOS;

  /// No description provided for @productInvoiceDetails.
  ///
  /// In en, this message translates to:
  /// **'Product Invoice Details'**
  String get productInvoiceDetails;

  /// No description provided for @purchaseStatus.
  ///
  /// In en, this message translates to:
  /// **'Purchase Status'**
  String get purchaseStatus;

  /// No description provided for @addGiftCard.
  ///
  /// In en, this message translates to:
  /// **'Add Gift Card'**
  String get addGiftCard;

  /// No description provided for @cardNo.
  ///
  /// In en, this message translates to:
  /// **'Card No'**
  String get cardNo;

  /// No description provided for @referenceNo.
  ///
  /// In en, this message translates to:
  /// **'Reference No'**
  String get referenceNo;

  /// No description provided for @addCoupon.
  ///
  /// In en, this message translates to:
  /// **'Add Coupon'**
  String get addCoupon;

  /// No description provided for @couponCode.
  ///
  /// In en, this message translates to:
  /// **'Coupon Code'**
  String get couponCode;

  /// No description provided for @minimumAmount.
  ///
  /// In en, this message translates to:
  /// **'Minimum Amount'**
  String get minimumAmount;

  /// No description provided for @updateCoupon.
  ///
  /// In en, this message translates to:
  /// **'Update Coupon'**
  String get updateCoupon;

  /// No description provided for @updatePurchase.
  ///
  /// In en, this message translates to:
  /// **'Update Purchase'**
  String get updatePurchase;

  /// No description provided for @updateSale.
  ///
  /// In en, this message translates to:
  /// **'Update Sale'**
  String get updateSale;

  /// No description provided for @updateProduct.
  ///
  /// In en, this message translates to:
  /// **'Update Product'**
  String get updateProduct;

  /// No description provided for @updateCategory.
  ///
  /// In en, this message translates to:
  /// **'Update Category'**
  String get updateCategory;

  /// No description provided for @updateGiftCard.
  ///
  /// In en, this message translates to:
  /// **'Update Gift Card'**
  String get updateGiftCard;

  /// No description provided for @deliveryReference.
  ///
  /// In en, this message translates to:
  /// **'Delivery Reference'**
  String get deliveryReference;

  /// No description provided for @saleReference.
  ///
  /// In en, this message translates to:
  /// **'Sale Reference'**
  String get saleReference;

  /// No description provided for @addExpenseCategory.
  ///
  /// In en, this message translates to:
  /// **'Add Expense Category'**
  String get addExpenseCategory;

  /// No description provided for @importExpenseCategory.
  ///
  /// In en, this message translates to:
  /// **'Import Expense Category'**
  String get importExpenseCategory;

  /// No description provided for @updateExpense.
  ///
  /// In en, this message translates to:
  /// **'Update Expense'**
  String get updateExpense;

  /// No description provided for @quotationStatus.
  ///
  /// In en, this message translates to:
  /// **'Quotation Status'**
  String get quotationStatus;

  /// No description provided for @createSale.
  ///
  /// In en, this message translates to:
  /// **'Create Sale'**
  String get createSale;

  /// No description provided for @createPurchase.
  ///
  /// In en, this message translates to:
  /// **'Create Purchase'**
  String get createPurchase;

  /// No description provided for @purchaseDetails.
  ///
  /// In en, this message translates to:
  /// **'Purchase Details'**
  String get purchaseDetails;

  /// No description provided for @quotationDetails.
  ///
  /// In en, this message translates to:
  /// **'Quotation Details'**
  String get quotationDetails;

  /// No description provided for @importTransfer.
  ///
  /// In en, this message translates to:
  /// **'Import Transfer'**
  String get importTransfer;

  /// No description provided for @updateTransfer.
  ///
  /// In en, this message translates to:
  /// **'Update Transfer'**
  String get updateTransfer;

  /// No description provided for @transferStatus.
  ///
  /// In en, this message translates to:
  /// **'Transfer Status'**
  String get transferStatus;

  /// No description provided for @transferDetails.
  ///
  /// In en, this message translates to:
  /// **'Transfer Details'**
  String get transferDetails;

  /// No description provided for @returnDetails.
  ///
  /// In en, this message translates to:
  /// **'Return Details'**
  String get returnDetails;

  /// No description provided for @returnNote.
  ///
  /// In en, this message translates to:
  /// **'Return Note'**
  String get returnNote;

  /// No description provided for @updateReturn.
  ///
  /// In en, this message translates to:
  /// **'Update Return'**
  String get updateReturn;

  /// No description provided for @cardDetails.
  ///
  /// In en, this message translates to:
  /// **'Card Details'**
  String get cardDetails;

  /// No description provided for @updateAdjustment.
  ///
  /// In en, this message translates to:
  /// **'Update Adjustment'**
  String get updateAdjustment;

  /// No description provided for @updateUser.
  ///
  /// In en, this message translates to:
  /// **'Update User'**
  String get updateUser;

  /// No description provided for @updateCustomer.
  ///
  /// In en, this message translates to:
  /// **'Update Customer'**
  String get updateCustomer;

  /// No description provided for @importCustomer.
  ///
  /// In en, this message translates to:
  /// **'Import Customer'**
  String get importCustomer;

  /// No description provided for @addDeposit.
  ///
  /// In en, this message translates to:
  /// **'Add Deposit'**
  String get addDeposit;

  /// No description provided for @viewDeposit.
  ///
  /// In en, this message translates to:
  /// **'View Deposit'**
  String get viewDeposit;

  /// No description provided for @importBiller.
  ///
  /// In en, this message translates to:
  /// **'Import Biller'**
  String get importBiller;

  /// No description provided for @updateBiller.
  ///
  /// In en, this message translates to:
  /// **'Update Biller'**
  String get updateBiller;

  /// No description provided for @toDisplayImageItMustBeStoredIn.
  ///
  /// In en, this message translates to:
  /// **'To display Image it must be stored in'**
  String get toDisplayImageItMustBeStoredIn;

  /// No description provided for @directory.
  ///
  /// In en, this message translates to:
  /// **'directory'**
  String get directory;

  /// No description provided for @importSupplier.
  ///
  /// In en, this message translates to:
  /// **'Import Supplier'**
  String get importSupplier;

  /// No description provided for @updateSupplier.
  ///
  /// In en, this message translates to:
  /// **'Update Supplier'**
  String get updateSupplier;

  /// No description provided for @purchasedAmount.
  ///
  /// In en, this message translates to:
  /// **'Purchased Amount'**
  String get purchasedAmount;

  /// No description provided for @purchasedQty.
  ///
  /// In en, this message translates to:
  /// **'Purchased Qty'**
  String get purchasedQty;

  /// No description provided for @soldAmount.
  ///
  /// In en, this message translates to:
  /// **'Sold Amount'**
  String get soldAmount;

  /// No description provided for @soldQty.
  ///
  /// In en, this message translates to:
  /// **'Sold Qty'**
  String get soldQty;

  /// No description provided for @paymentReference.
  ///
  /// In en, this message translates to:
  /// **'Payment Reference'**
  String get paymentReference;

  /// No description provided for @purchaseReference.
  ///
  /// In en, this message translates to:
  /// **'Purchase Reference'**
  String get purchaseReference;

  /// No description provided for @paidBy.
  ///
  /// In en, this message translates to:
  /// **'Paid By'**
  String get paidBy;

  /// No description provided for @totalItem.
  ///
  /// In en, this message translates to:
  /// **'Total Item'**
  String get totalItem;

  /// No description provided for @totalQuantity.
  ///
  /// In en, this message translates to:
  /// **'Total Quantity'**
  String get totalQuantity;

  /// No description provided for @paidMethod.
  ///
  /// In en, this message translates to:
  /// **'Paid Method'**
  String get paidMethod;

  /// No description provided for @customerDetails.
  ///
  /// In en, this message translates to:
  /// **'Customer Details'**
  String get customerDetails;

  /// No description provided for @billNo.
  ///
  /// In en, this message translates to:
  /// **'Bill No'**
  String get billNo;

  /// No description provided for @addRole.
  ///
  /// In en, this message translates to:
  /// **'Add Role'**
  String get addRole;

  /// No description provided for @updateRole.
  ///
  /// In en, this message translates to:
  /// **'Update Role'**
  String get updateRole;

  /// No description provided for @importWarehouse.
  ///
  /// In en, this message translates to:
  /// **'Import Warehouse'**
  String get importWarehouse;

  /// No description provided for @updateWarehouse.
  ///
  /// In en, this message translates to:
  /// **'Update Warehouse'**
  String get updateWarehouse;

  /// No description provided for @importCustomerGroup.
  ///
  /// In en, this message translates to:
  /// **'Import Customer Group'**
  String get importCustomerGroup;

  /// No description provided for @updateCustomerGroup.
  ///
  /// In en, this message translates to:
  /// **'Update Customer Group'**
  String get updateCustomerGroup;

  /// No description provided for @importBrand.
  ///
  /// In en, this message translates to:
  /// **'Import Brand'**
  String get importBrand;

  /// No description provided for @updateBrand.
  ///
  /// In en, this message translates to:
  /// **'Update Brand'**
  String get updateBrand;

  /// No description provided for @importUnit.
  ///
  /// In en, this message translates to:
  /// **'Import Unit'**
  String get importUnit;

  /// No description provided for @updateUnit.
  ///
  /// In en, this message translates to:
  /// **'Update Unit'**
  String get updateUnit;

  /// No description provided for @importTax.
  ///
  /// In en, this message translates to:
  /// **'Import Tax'**
  String get importTax;

  /// No description provided for @updateTax.
  ///
  /// In en, this message translates to:
  /// **'Update Tax'**
  String get updateTax;

  /// No description provided for @updateUserProfile.
  ///
  /// In en, this message translates to:
  /// **'Update User Profile'**
  String get updateUserProfile;

  /// No description provided for @defaultCustomer.
  ///
  /// In en, this message translates to:
  /// **'Default Customer'**
  String get defaultCustomer;

  /// No description provided for @defaultBiller.
  ///
  /// In en, this message translates to:
  /// **'Default Biller'**
  String get defaultBiller;

  /// No description provided for @defaultWarehouse.
  ///
  /// In en, this message translates to:
  /// **'Default Warehouse'**
  String get defaultWarehouse;

  /// No description provided for @displayedNumberOfProductRow.
  ///
  /// In en, this message translates to:
  /// **'Displayed Number of Product Row'**
  String get displayedNumberOfProductRow;

  /// No description provided for @addBrand.
  ///
  /// In en, this message translates to:
  /// **'Add Brand'**
  String get addBrand;

  /// No description provided for @allDeposit.
  ///
  /// In en, this message translates to:
  /// **'All Deposit'**
  String get allDeposit;

  /// No description provided for @updateDeposit.
  ///
  /// In en, this message translates to:
  /// **'Update Deposit'**
  String get updateDeposit;

  /// No description provided for @addCustomerGroup.
  ///
  /// In en, this message translates to:
  /// **'Add Customer Group'**
  String get addCustomerGroup;

  /// No description provided for @deliveredBy.
  ///
  /// In en, this message translates to:
  /// **'Delivered By'**
  String get deliveredBy;

  /// No description provided for @recievedBy.
  ///
  /// In en, this message translates to:
  /// **'Received By'**
  String get recievedBy;

  /// No description provided for @updateDelivery.
  ///
  /// In en, this message translates to:
  /// **'Update Delivery'**
  String get updateDelivery;

  /// No description provided for @updateExpenseCategory.
  ///
  /// In en, this message translates to:
  /// **'Update Expense Category'**
  String get updateExpenseCategory;

  /// No description provided for @taxRate.
  ///
  /// In en, this message translates to:
  /// **'Tax Rate'**
  String get taxRate;

  /// No description provided for @unitDiscount.
  ///
  /// In en, this message translates to:
  /// **'Unit Discount'**
  String get unitDiscount;

  /// No description provided for @importPurchase.
  ///
  /// In en, this message translates to:
  /// **'Import Purchase'**
  String get importPurchase;

  /// No description provided for @paymentNote.
  ///
  /// In en, this message translates to:
  /// **'Payment Note'**
  String get paymentNote;

  /// No description provided for @allPayment.
  ///
  /// In en, this message translates to:
  /// **'All Payment'**
  String get allPayment;

  /// No description provided for @updatePayment.
  ///
  /// In en, this message translates to:
  /// **'Update Payment'**
  String get updatePayment;

  /// No description provided for @updateQuotation.
  ///
  /// In en, this message translates to:
  /// **'Update Quotation'**
  String get updateQuotation;

  /// No description provided for @couponDiscount.
  ///
  /// In en, this message translates to:
  /// **'Coupon Discount'**
  String get couponDiscount;

  /// No description provided for @paymentMode.
  ///
  /// In en, this message translates to:
  /// **'Payment Mode'**
  String get paymentMode;

  /// No description provided for @billTo.
  ///
  /// In en, this message translates to:
  /// **'Bill To'**
  String get billTo;

  /// No description provided for @stampSignature.
  ///
  /// In en, this message translates to:
  /// **'Stamp & Signature'**
  String get stampSignature;

  /// No description provided for @invoiceGeneratedBy.
  ///
  /// In en, this message translates to:
  /// **'Invoice Generated By'**
  String get invoiceGeneratedBy;

  /// No description provided for @addTax.
  ///
  /// In en, this message translates to:
  /// **'Add Tax'**
  String get addTax;

  /// No description provided for @taxName.
  ///
  /// In en, this message translates to:
  /// **'Tax Name'**
  String get taxName;

  /// No description provided for @taxPleaseEnterTaxName.
  ///
  /// In en, this message translates to:
  /// **'Please enter tax name'**
  String get taxPleaseEnterTaxName;

  /// No description provided for @taxPleaseEnterTaxRate.
  ///
  /// In en, this message translates to:
  /// **'Please enter tax rate'**
  String get taxPleaseEnterTaxRate;

  /// No description provided for @taxPleaseEnterValidNumber.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid number'**
  String get taxPleaseEnterValidNumber;

  /// No description provided for @taxRateBetween0And100.
  ///
  /// In en, this message translates to:
  /// **'Rate must be between 0 and 100'**
  String get taxRateBetween0And100;

  /// No description provided for @taxCreatedSuccessfullyFallback.
  ///
  /// In en, this message translates to:
  /// **'Tax created successfully'**
  String get taxCreatedSuccessfullyFallback;

  /// No description provided for @taxFailedToCreateTaxFallback.
  ///
  /// In en, this message translates to:
  /// **'Failed to create tax'**
  String get taxFailedToCreateTaxFallback;

  /// No description provided for @taxFailedWithStatus.
  ///
  /// In en, this message translates to:
  /// **'Failed with status: {status}'**
  String taxFailedWithStatus(String status);

  /// No description provided for @fromWarehouse.
  ///
  /// In en, this message translates to:
  /// **'From Warehouse'**
  String get fromWarehouse;

  /// No description provided for @toWarehouse.
  ///
  /// In en, this message translates to:
  /// **'To Warehouse'**
  String get toWarehouse;

  /// No description provided for @addUnit.
  ///
  /// In en, this message translates to:
  /// **'Add Unit'**
  String get addUnit;

  /// No description provided for @addWarehouse.
  ///
  /// In en, this message translates to:
  /// **'Add Warehouse'**
  String get addWarehouse;

  /// No description provided for @allWarehouse.
  ///
  /// In en, this message translates to:
  /// **'All Warehouse'**
  String get allWarehouse;

  /// No description provided for @netLoss.
  ///
  /// In en, this message translates to:
  /// **'Net Loss'**
  String get netLoss;

  /// No description provided for @netSale.
  ///
  /// In en, this message translates to:
  /// **'Net Sale'**
  String get netSale;

  /// No description provided for @netPurchase.
  ///
  /// In en, this message translates to:
  /// **'Net Purchase'**
  String get netPurchase;

  /// No description provided for @netReturn.
  ///
  /// In en, this message translates to:
  /// **'Net Return'**
  String get netReturn;

  /// No description provided for @paymentRecieved.
  ///
  /// In en, this message translates to:
  /// **'Payment Received'**
  String get paymentRecieved;

  /// No description provided for @paymentSent.
  ///
  /// In en, this message translates to:
  /// **'Payment Sent'**
  String get paymentSent;

  /// No description provided for @productDiscount.
  ///
  /// In en, this message translates to:
  /// **'Product Discount'**
  String get productDiscount;

  /// No description provided for @completed.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completed;

  /// No description provided for @pending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pending;

  /// No description provided for @partial.
  ///
  /// In en, this message translates to:
  /// **'Partial'**
  String get partial;

  /// No description provided for @packing.
  ///
  /// In en, this message translates to:
  /// **'Packing'**
  String get packing;

  /// No description provided for @delivering.
  ///
  /// In en, this message translates to:
  /// **'Delivering'**
  String get delivering;

  /// No description provided for @ordered.
  ///
  /// In en, this message translates to:
  /// **'Ordered'**
  String get ordered;

  /// No description provided for @noTax.
  ///
  /// In en, this message translates to:
  /// **'No Tax'**
  String get noTax;

  /// No description provided for @stockValueByPrice.
  ///
  /// In en, this message translates to:
  /// **'Stock Value by Price'**
  String get stockValueByPrice;

  /// No description provided for @stockValueByCost.
  ///
  /// In en, this message translates to:
  /// **'Stock Value by Cost'**
  String get stockValueByCost;

  /// No description provided for @estimateProfit.
  ///
  /// In en, this message translates to:
  /// **'Estimate Profit'**
  String get estimateProfit;

  /// No description provided for @timeZone.
  ///
  /// In en, this message translates to:
  /// **'Time Zone'**
  String get timeZone;

  /// No description provided for @currencyPosition.
  ///
  /// In en, this message translates to:
  /// **'Currency Position'**
  String get currencyPosition;

  /// No description provided for @prefix.
  ///
  /// In en, this message translates to:
  /// **'Prefix'**
  String get prefix;

  /// No description provided for @suffix.
  ///
  /// In en, this message translates to:
  /// **'Suffix'**
  String get suffix;

  /// No description provided for @exclusive.
  ///
  /// In en, this message translates to:
  /// **'Exclusive'**
  String get exclusive;

  /// No description provided for @inclusive.
  ///
  /// In en, this message translates to:
  /// **'Inclusive'**
  String get inclusive;

  /// No description provided for @comboProducts.
  ///
  /// In en, this message translates to:
  /// **'Combo Products'**
  String get comboProducts;

  /// No description provided for @imageNameMustBeSameAsProductName.
  ///
  /// In en, this message translates to:
  /// **'Image name must be same as product name'**
  String get imageNameMustBeSameAsProductName;

  /// No description provided for @payingAmount.
  ///
  /// In en, this message translates to:
  /// **'Paying Amount'**
  String get payingAmount;

  /// No description provided for @payableAmount.
  ///
  /// In en, this message translates to:
  /// **'Payable Amount'**
  String get payableAmount;

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @rolePermission.
  ///
  /// In en, this message translates to:
  /// **'Role Permission'**
  String get rolePermission;

  /// No description provided for @exclusivePoductPriceActualProductPriceTaxInclusiveActualProductPriceProductPriceTax.
  ///
  /// In en, this message translates to:
  /// **'Exclusive => Poduct price = Actual product price + Tax. Inclusive => Actual product price = Product price - Tax'**
  String
      get exclusivePoductPriceActualProductPriceTaxInclusiveActualProductPriceProductPriceTax;

  /// No description provided for @accounting.
  ///
  /// In en, this message translates to:
  /// **'Accounting'**
  String get accounting;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @accountList.
  ///
  /// In en, this message translates to:
  /// **'Account List'**
  String get accountList;

  /// No description provided for @addAccount.
  ///
  /// In en, this message translates to:
  /// **'Add Account'**
  String get addAccount;

  /// No description provided for @accountNo.
  ///
  /// In en, this message translates to:
  /// **'Account No'**
  String get accountNo;

  /// No description provided for @initialBalance.
  ///
  /// In en, this message translates to:
  /// **'Initial Balance'**
  String get initialBalance;

  /// No description provided for @updateAccount.
  ///
  /// In en, this message translates to:
  /// **'Update Account'**
  String get updateAccount;

  /// No description provided for @lbl_default.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get lbl_default;

  /// No description provided for @balanceSheet.
  ///
  /// In en, this message translates to:
  /// **'Balance Sheet'**
  String get balanceSheet;

  /// No description provided for @debit.
  ///
  /// In en, this message translates to:
  /// **'Debit'**
  String get debit;

  /// No description provided for @credit.
  ///
  /// In en, this message translates to:
  /// **'Credit'**
  String get credit;

  /// No description provided for @accountStatement.
  ///
  /// In en, this message translates to:
  /// **'Account Statement'**
  String get accountStatement;

  /// No description provided for @department.
  ///
  /// In en, this message translates to:
  /// **'Department'**
  String get department;

  /// No description provided for @addDepartment.
  ///
  /// In en, this message translates to:
  /// **'Add Department'**
  String get addDepartment;

  /// No description provided for @updateDepartment.
  ///
  /// In en, this message translates to:
  /// **'Update Department'**
  String get updateDepartment;

  /// No description provided for @employee.
  ///
  /// In en, this message translates to:
  /// **'Employee'**
  String get employee;

  /// No description provided for @addEmployee.
  ///
  /// In en, this message translates to:
  /// **'Add Employee'**
  String get addEmployee;

  /// No description provided for @updateEmployee.
  ///
  /// In en, this message translates to:
  /// **'Update Employee'**
  String get updateEmployee;

  /// No description provided for @payroll.
  ///
  /// In en, this message translates to:
  /// **'Payroll'**
  String get payroll;

  /// No description provided for @addPayroll.
  ///
  /// In en, this message translates to:
  /// **'Add Payroll'**
  String get addPayroll;

  /// No description provided for @updatePayroll.
  ///
  /// In en, this message translates to:
  /// **'Update Payroll'**
  String get updatePayroll;

  /// No description provided for @method.
  ///
  /// In en, this message translates to:
  /// **'Method'**
  String get method;

  /// No description provided for @saleReturn.
  ///
  /// In en, this message translates to:
  /// **'Sale Return'**
  String get saleReturn;

  /// No description provided for @purchaseReturn.
  ///
  /// In en, this message translates to:
  /// **'Purchase Return'**
  String get purchaseReturn;

  /// No description provided for @netSaleReturn.
  ///
  /// In en, this message translates to:
  /// **'Net Sale Return'**
  String get netSaleReturn;

  /// No description provided for @netPurchaseReturn.
  ///
  /// In en, this message translates to:
  /// **'Net Purchase Return'**
  String get netPurchaseReturn;

  /// No description provided for @attendance.
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get attendance;

  /// No description provided for @addAttendance.
  ///
  /// In en, this message translates to:
  /// **'Add Attendance'**
  String get addAttendance;

  /// No description provided for @hRMSetting.
  ///
  /// In en, this message translates to:
  /// **'HRM Setting'**
  String get hRMSetting;

  /// No description provided for @checkIn.
  ///
  /// In en, this message translates to:
  /// **'CheckIn'**
  String get checkIn;

  /// No description provided for @checkOut.
  ///
  /// In en, this message translates to:
  /// **'CheckOut'**
  String get checkOut;

  /// No description provided for @defaultCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Default CheckIn'**
  String get defaultCheckIn;

  /// No description provided for @defaultCheckOut.
  ///
  /// In en, this message translates to:
  /// **'Default CheckOut'**
  String get defaultCheckOut;

  /// No description provided for @present.
  ///
  /// In en, this message translates to:
  /// **'Present'**
  String get present;

  /// No description provided for @lbl_late.
  ///
  /// In en, this message translates to:
  /// **'Late'**
  String get lbl_late;

  /// No description provided for @userReport.
  ///
  /// In en, this message translates to:
  /// **'User Report'**
  String get userReport;

  /// No description provided for @chooseUser.
  ///
  /// In en, this message translates to:
  /// **'Choose User'**
  String get chooseUser;

  /// No description provided for @recievedAmount.
  ///
  /// In en, this message translates to:
  /// **'Received Amount'**
  String get recievedAmount;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @staffAccess.
  ///
  /// In en, this message translates to:
  /// **'Staff Access'**
  String get staffAccess;

  /// No description provided for @allRecords.
  ///
  /// In en, this message translates to:
  /// **'All Records'**
  String get allRecords;

  /// No description provided for @ownRecords.
  ///
  /// In en, this message translates to:
  /// **'Own Records'**
  String get ownRecords;

  /// No description provided for @dateFormat.
  ///
  /// In en, this message translates to:
  /// **'Date Format'**
  String get dateFormat;

  /// No description provided for @emptyDatabase.
  ///
  /// In en, this message translates to:
  /// **'Empty Database'**
  String get emptyDatabase;

  /// No description provided for @stockCount.
  ///
  /// In en, this message translates to:
  /// **'Stock Count'**
  String get stockCount;

  /// No description provided for @countStock.
  ///
  /// In en, this message translates to:
  /// **'Count Stock'**
  String get countStock;

  /// No description provided for @full.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get full;

  /// No description provided for @finalize.
  ///
  /// In en, this message translates to:
  /// **'Finalize'**
  String get finalize;

  /// No description provided for @initialFile.
  ///
  /// In en, this message translates to:
  /// **'Initial File'**
  String get initialFile;

  /// No description provided for @finalFile.
  ///
  /// In en, this message translates to:
  /// **'Final File'**
  String get finalFile;

  /// No description provided for @finalReport.
  ///
  /// In en, this message translates to:
  /// **'Final Report'**
  String get finalReport;

  /// No description provided for @finalizeStockCount.
  ///
  /// In en, this message translates to:
  /// **'Finalize Stock Count'**
  String get finalizeStockCount;

  /// No description provided for @youJustNeedToUpdateTheCountedColumnInTheInitialFile.
  ///
  /// In en, this message translates to:
  /// **'You just need to update the Counted column in the initial file'**
  String get youJustNeedToUpdateTheCountedColumnInTheInitialFile;

  /// No description provided for @files.
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get files;

  /// No description provided for @expected.
  ///
  /// In en, this message translates to:
  /// **'Expected'**
  String get expected;

  /// No description provided for @counted.
  ///
  /// In en, this message translates to:
  /// **'Counted'**
  String get counted;

  /// No description provided for @difference.
  ///
  /// In en, this message translates to:
  /// **'Difference'**
  String get difference;

  /// No description provided for @miscellaneous.
  ///
  /// In en, this message translates to:
  /// **'Miscellaneous'**
  String get miscellaneous;

  /// No description provided for @sMSSetting.
  ///
  /// In en, this message translates to:
  /// **'SMS Setting'**
  String get sMSSetting;

  /// No description provided for @sendSMS.
  ///
  /// In en, this message translates to:
  /// **'Send SMS'**
  String get sendSMS;

  /// No description provided for @gateway.
  ///
  /// In en, this message translates to:
  /// **'Gateway'**
  String get gateway;

  /// No description provided for @selectSMSGateway.
  ///
  /// In en, this message translates to:
  /// **'Select SMS gateway...'**
  String get selectSMSGateway;

  /// No description provided for @createSMS.
  ///
  /// In en, this message translates to:
  /// **'Create SMS'**
  String get createSMS;

  /// No description provided for @mobile.
  ///
  /// In en, this message translates to:
  /// **'Mobile'**
  String get mobile;

  /// No description provided for @message.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get message;

  /// No description provided for @addMobileNumbersBySelectingTheCustomers.
  ///
  /// In en, this message translates to:
  /// **'Add mobile numbers by selecting the customers'**
  String get addMobileNumbersBySelectingTheCustomers;

  /// No description provided for @help.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get help;

  /// No description provided for @typeProductNameOrCode.
  ///
  /// In en, this message translates to:
  /// **'Type Product Name or Code...'**
  String get typeProductNameOrCode;

  /// No description provided for @typeDateOrSaleReference.
  ///
  /// In en, this message translates to:
  /// **'Type date or sale reference...'**
  String get typeDateOrSaleReference;

  /// No description provided for @typeDateOrPurchaseReference.
  ///
  /// In en, this message translates to:
  /// **'Type date or purchase reference...'**
  String get typeDateOrPurchaseReference;

  /// No description provided for @taxNumber.
  ///
  /// In en, this message translates to:
  /// **'Tax Number'**
  String get taxNumber;

  /// No description provided for @holiday.
  ///
  /// In en, this message translates to:
  /// **'Holiday'**
  String get holiday;

  /// No description provided for @addHoliday.
  ///
  /// In en, this message translates to:
  /// **'Add Holiday'**
  String get addHoliday;

  /// No description provided for @updateHoliday.
  ///
  /// In en, this message translates to:
  /// **'Update Holiday'**
  String get updateHoliday;

  /// No description provided for @approve.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get approve;

  /// No description provided for @myHoliday.
  ///
  /// In en, this message translates to:
  /// **'My Holiday'**
  String get myHoliday;

  /// No description provided for @holidayApprove.
  ///
  /// In en, this message translates to:
  /// **'Holiday Approve'**
  String get holidayApprove;

  /// No description provided for @myTransaction.
  ///
  /// In en, this message translates to:
  /// **'My Transactions'**
  String get myTransaction;

  /// No description provided for @saleGenerated.
  ///
  /// In en, this message translates to:
  /// **'Sale Generated'**
  String get saleGenerated;

  /// No description provided for @purchaseGenerated.
  ///
  /// In en, this message translates to:
  /// **'Purchase Generated'**
  String get purchaseGenerated;

  /// No description provided for @quotationGenerated.
  ///
  /// In en, this message translates to:
  /// **'Quotation Generated'**
  String get quotationGenerated;

  /// No description provided for @warehouseReport.
  ///
  /// In en, this message translates to:
  /// **'Warehouse Report'**
  String get warehouseReport;

  /// No description provided for @quickCash.
  ///
  /// In en, this message translates to:
  /// **'Quick Cash'**
  String get quickCash;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @youCanUploadMultipleImageOnlyJpegJpgPngGifFileCanBeUploadedFirstImageWillBeBaseImage.
  ///
  /// In en, this message translates to:
  /// **'You can upload multiple image. Only .jpeg, .jpg, .png, .gif file can be uploaded. First image will be base image.'**
  String
      get youCanUploadMultipleImageOnlyJpegJpgPngGifFileCanBeUploadedFirstImageWillBeBaseImage;

  /// No description provided for @thisProductHasVariant.
  ///
  /// In en, this message translates to:
  /// **'This product has variant'**
  String get thisProductHasVariant;

  /// No description provided for @enterVariantValueSeperatedByComma.
  ///
  /// In en, this message translates to:
  /// **'Enter variant value seperated by comma'**
  String get enterVariantValueSeperatedByComma;

  /// No description provided for @itemCode.
  ///
  /// In en, this message translates to:
  /// **'Item Code'**
  String get itemCode;

  /// No description provided for @additionalPrice.
  ///
  /// In en, this message translates to:
  /// **'Additional Price'**
  String get additionalPrice;

  /// No description provided for @variant.
  ///
  /// In en, this message translates to:
  /// **'Variant'**
  String get variant;

  /// No description provided for @warehouseQuantity.
  ///
  /// In en, this message translates to:
  /// **'Warehouse Quantity'**
  String get warehouseQuantity;

  /// No description provided for @warehouseQuantityOfProductVariants.
  ///
  /// In en, this message translates to:
  /// **'Warehouse quantity of product variants'**
  String get warehouseQuantityOfProductVariants;

  /// No description provided for @thankYouForShoppingWithUsPleaseComeAgain.
  ///
  /// In en, this message translates to:
  /// **'Thank you for shopping with us. Please come again'**
  String get thankYouForShoppingWithUsPleaseComeAgain;

  /// No description provided for @moneyTransfer.
  ///
  /// In en, this message translates to:
  /// **'Money Transfer'**
  String get moneyTransfer;

  /// No description provided for @addMoneyTransfer.
  ///
  /// In en, this message translates to:
  /// **'Add Money Transfer'**
  String get addMoneyTransfer;

  /// No description provided for @fromAccount.
  ///
  /// In en, this message translates to:
  /// **'From Account'**
  String get fromAccount;

  /// No description provided for @toAccount.
  ///
  /// In en, this message translates to:
  /// **'To Account'**
  String get toAccount;

  /// No description provided for @updateMoneyTransfer.
  ///
  /// In en, this message translates to:
  /// **'Update Money Transfer'**
  String get updateMoneyTransfer;

  /// No description provided for @transferPleaseSelectFromAccount.
  ///
  /// In en, this message translates to:
  /// **'Please select From Account'**
  String get transferPleaseSelectFromAccount;

  /// No description provided for @transferPleaseSelectToAccount.
  ///
  /// In en, this message translates to:
  /// **'Please select To Account'**
  String get transferPleaseSelectToAccount;

  /// No description provided for @transferFromToAccountsCannotBeSame.
  ///
  /// In en, this message translates to:
  /// **'From and To accounts cannot be the same'**
  String get transferFromToAccountsCannotBeSame;

  /// No description provided for @transferFailedToLoadDetails.
  ///
  /// In en, this message translates to:
  /// **'Failed to load details'**
  String get transferFailedToLoadDetails;

  /// No description provided for @transferMoneyTransferredSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Money transferred successfully'**
  String get transferMoneyTransferredSuccessfully;

  /// No description provided for @transferFailedToTransferMoney.
  ///
  /// In en, this message translates to:
  /// **'Failed to transfer money'**
  String get transferFailedToTransferMoney;

  /// No description provided for @transferFailedWithStatus.
  ///
  /// In en, this message translates to:
  /// **'Failed with status: {status}'**
  String transferFailedWithStatus(String status);

  /// No description provided for @stockQuantity.
  ///
  /// In en, this message translates to:
  /// **'Stock Quantity'**
  String get stockQuantity;

  /// No description provided for @stockWorthPriceCost.
  ///
  /// In en, this message translates to:
  /// **'Stock Worth (Price\\/Cost)'**
  String get stockWorthPriceCost;

  /// No description provided for @numberOfProduct.
  ///
  /// In en, this message translates to:
  /// **'Number of Product'**
  String get numberOfProduct;

  /// No description provided for @addCashRegister.
  ///
  /// In en, this message translates to:
  /// **'Add Cash Register'**
  String get addCashRegister;

  /// No description provided for @cashRegisterDetails.
  ///
  /// In en, this message translates to:
  /// **'Cash Register Details'**
  String get cashRegisterDetails;

  /// No description provided for @pleaseReviewTheTransactionAndPayments.
  ///
  /// In en, this message translates to:
  /// **'Please review the transaction and payments.'**
  String get pleaseReviewTheTransactionAndPayments;

  /// No description provided for @seeRecentTransactions.
  ///
  /// In en, this message translates to:
  /// **'See Recent Transactions'**
  String get seeRecentTransactions;

  /// No description provided for @printLastReceipt.
  ///
  /// In en, this message translates to:
  /// **'Print Last Receipt'**
  String get printLastReceipt;

  /// No description provided for @seeCashRegisterDetails.
  ///
  /// In en, this message translates to:
  /// **'See Cash Register Details'**
  String get seeCashRegisterDetails;

  /// No description provided for @seeTodaySSaleProfit.
  ///
  /// In en, this message translates to:
  /// **'See Today\'s Sale & Profit'**
  String get seeTodaySSaleProfit;

  /// No description provided for @heldTransaction.
  ///
  /// In en, this message translates to:
  /// **'Held Transaction'**
  String get heldTransaction;

  /// No description provided for @heldTransactions.
  ///
  /// In en, this message translates to:
  /// **'Held Transactions'**
  String get heldTransactions;

  /// No description provided for @cardQR.
  ///
  /// In en, this message translates to:
  /// **'Card/QR'**
  String get cardQR;

  /// No description provided for @totalSaleAmount.
  ///
  /// In en, this message translates to:
  /// **'Total Sale Amount'**
  String get totalSaleAmount;

  /// No description provided for @totalSaleReturn.
  ///
  /// In en, this message translates to:
  /// **'Total Sale Return'**
  String get totalSaleReturn;

  /// No description provided for @totalPayment.
  ///
  /// In en, this message translates to:
  /// **'Total Payment'**
  String get totalPayment;

  /// No description provided for @cashPayment.
  ///
  /// In en, this message translates to:
  /// **'Cash Payment'**
  String get cashPayment;

  /// No description provided for @creditCardPayment.
  ///
  /// In en, this message translates to:
  /// **'Credit Card Payment'**
  String get creditCardPayment;

  /// No description provided for @giftCardPayment.
  ///
  /// In en, this message translates to:
  /// **'Gift Card Payment'**
  String get giftCardPayment;

  /// No description provided for @chequePayment.
  ///
  /// In en, this message translates to:
  /// **'Cheque Payment'**
  String get chequePayment;

  /// No description provided for @paypalPayment.
  ///
  /// In en, this message translates to:
  /// **'Paypal Payment'**
  String get paypalPayment;

  /// No description provided for @totalExpense.
  ///
  /// In en, this message translates to:
  /// **'Total Expense'**
  String get totalExpense;

  /// No description provided for @totalCash.
  ///
  /// In en, this message translates to:
  /// **'Total Cash'**
  String get totalCash;

  /// No description provided for @cashRegisterList.
  ///
  /// In en, this message translates to:
  /// **'Cash Register List'**
  String get cashRegisterList;

  /// No description provided for @closed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get closed;

  /// No description provided for @closeRegister.
  ///
  /// In en, this message translates to:
  /// **'Close Register'**
  String get closeRegister;

  /// No description provided for @openedAt.
  ///
  /// In en, this message translates to:
  /// **'Opened at'**
  String get openedAt;

  /// No description provided for @closedAt.
  ///
  /// In en, this message translates to:
  /// **'Closed at'**
  String get closedAt;

  /// No description provided for @deliveryDetails.
  ///
  /// In en, this message translates to:
  /// **'Delivery Details'**
  String get deliveryDetails;

  /// No description provided for @printLastReciept.
  ///
  /// In en, this message translates to:
  /// **'Print Last Reciept'**
  String get printLastReciept;

  /// No description provided for @todaySale.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Sale'**
  String get todaySale;

  /// No description provided for @todayProfit.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Profit'**
  String get todayProfit;

  /// No description provided for @productRevenue.
  ///
  /// In en, this message translates to:
  /// **'Product Revenue'**
  String get productRevenue;

  /// No description provided for @fullScreen.
  ///
  /// In en, this message translates to:
  /// **'Full Screen'**
  String get fullScreen;

  /// No description provided for @sendNotification.
  ///
  /// In en, this message translates to:
  /// **'Send Notification'**
  String get sendNotification;

  /// No description provided for @addCurrency.
  ///
  /// In en, this message translates to:
  /// **'Add Currency'**
  String get addCurrency;

  /// No description provided for @updateCurrency.
  ///
  /// In en, this message translates to:
  /// **'Update Currency'**
  String get updateCurrency;

  /// No description provided for @currencyName.
  ///
  /// In en, this message translates to:
  /// **'Currency Name'**
  String get currencyName;

  /// No description provided for @currencyCode.
  ///
  /// In en, this message translates to:
  /// **'Currency Code'**
  String get currencyCode;

  /// No description provided for @exchangeRate.
  ///
  /// In en, this message translates to:
  /// **'Exchange Rate'**
  String get exchangeRate;

  /// No description provided for @systemTitle.
  ///
  /// In en, this message translates to:
  /// **'System Title'**
  String get systemTitle;

  /// No description provided for @systemLogo.
  ///
  /// In en, this message translates to:
  /// **'System Logo'**
  String get systemLogo;

  /// No description provided for @thisProductHasDifferentPriceForDifferentWarehouse.
  ///
  /// In en, this message translates to:
  /// **'This product has different price for different warehouse'**
  String get thisProductHasDifferentPriceForDifferentWarehouse;

  /// No description provided for @backupDatabase.
  ///
  /// In en, this message translates to:
  /// **'Backup Database'**
  String get backupDatabase;

  /// No description provided for @depositPayment.
  ///
  /// In en, this message translates to:
  /// **'Deposit Payment'**
  String get depositPayment;

  /// No description provided for @invoiceFormat.
  ///
  /// In en, this message translates to:
  /// **'Invoice Format'**
  String get invoiceFormat;

  /// No description provided for @transactionReference.
  ///
  /// In en, this message translates to:
  /// **'Transaction Reference'**
  String get transactionReference;

  /// No description provided for @batchNo.
  ///
  /// In en, this message translates to:
  /// **'Batch No'**
  String get batchNo;

  /// No description provided for @thisProductHasBatchAndExpiredDate.
  ///
  /// In en, this message translates to:
  /// **'This product has batch and expired date'**
  String get thisProductHasBatchAndExpiredDate;

  /// No description provided for @rewardPointSetting.
  ///
  /// In en, this message translates to:
  /// **'Reward Point Setting'**
  String get rewardPointSetting;

  /// No description provided for @soldAmountPerPoint.
  ///
  /// In en, this message translates to:
  /// **'Sold amount per point'**
  String get soldAmountPerPoint;

  /// No description provided for @minumumSoldAmountToGetPoint.
  ///
  /// In en, this message translates to:
  /// **'Minumum sold amount to get point'**
  String get minumumSoldAmountToGetPoint;

  /// No description provided for @pointExpiryDuration.
  ///
  /// In en, this message translates to:
  /// **'Point Expiry Duration'**
  String get pointExpiryDuration;

  /// No description provided for @durationType.
  ///
  /// In en, this message translates to:
  /// **'Duration Type'**
  String get durationType;

  /// No description provided for @thisMeansHowMuchPointCustomerWillGetAccordingToSoldAmountForExampleIfYouPut100ThenForEvery100DollarSpentCustomerWillGetOnePointAsReward.
  ///
  /// In en, this message translates to:
  /// **'This means how much point customer will get according to sold amount. For example, if you put 100 then for every 100 dollar spent customer will get one point as reward.'**
  String
      get thisMeansHowMuchPointCustomerWillGetAccordingToSoldAmountForExampleIfYouPut100ThenForEvery100DollarSpentCustomerWillGetOnePointAsReward;

  /// No description provided for @forExampleIfYouPut100ThenCustomerWillOnlyGetPointAfterSpending100DollarOrMore.
  ///
  /// In en, this message translates to:
  /// **'For example, if you put 100 then customer will only get point after spending 100 dollar or more.'**
  String
      get forExampleIfYouPut100ThenCustomerWillOnlyGetPointAfterSpending100DollarOrMore;

  /// No description provided for @activeRewardPoint.
  ///
  /// In en, this message translates to:
  /// **'Active reward point'**
  String get activeRewardPoint;

  /// No description provided for @rewardPoints.
  ///
  /// In en, this message translates to:
  /// **'Reward Points'**
  String get rewardPoints;

  /// No description provided for @onePointIsEquivalentTo.
  ///
  /// In en, this message translates to:
  /// **'One Point is Equivalent to =>'**
  String get onePointIsEquivalentTo;

  /// No description provided for @thisProductHasIMEIOrSerialNumbers.
  ///
  /// In en, this message translates to:
  /// **'This product has IMEI or Serial numbers'**
  String get thisProductHasIMEIOrSerialNumbers;

  /// No description provided for @iMEIOrSerialNumbers.
  ///
  /// In en, this message translates to:
  /// **'IMEI or Serial Numbers'**
  String get iMEIOrSerialNumbers;

  /// No description provided for @rTLLayout.
  ///
  /// In en, this message translates to:
  /// **'RTL Layout'**
  String get rTLLayout;

  /// No description provided for @cheque.
  ///
  /// In en, this message translates to:
  /// **'Cheque'**
  String get cheque;

  /// No description provided for @cash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get cash;

  /// No description provided for @payPal.
  ///
  /// In en, this message translates to:
  /// **'PayPal'**
  String get payPal;

  /// No description provided for @points.
  ///
  /// In en, this message translates to:
  /// **'Points'**
  String get points;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @recentTransaction.
  ///
  /// In en, this message translates to:
  /// **'Recent Transaction'**
  String get recentTransaction;

  /// No description provided for @discountPlan.
  ///
  /// In en, this message translates to:
  /// **'Discount Plan'**
  String get discountPlan;

  /// No description provided for @createDiscountPlan.
  ///
  /// In en, this message translates to:
  /// **'Create Discount Plan'**
  String get createDiscountPlan;

  /// No description provided for @inactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get inactive;

  /// No description provided for @createDiscount.
  ///
  /// In en, this message translates to:
  /// **'Create Discount'**
  String get createDiscount;

  /// No description provided for @validFrom.
  ///
  /// In en, this message translates to:
  /// **'Valid From'**
  String get validFrom;

  /// No description provided for @validTill.
  ///
  /// In en, this message translates to:
  /// **'Valid Till'**
  String get validTill;

  /// No description provided for @discountType.
  ///
  /// In en, this message translates to:
  /// **'Discount Type'**
  String get discountType;

  /// No description provided for @value.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get value;

  /// No description provided for @minimumQty.
  ///
  /// In en, this message translates to:
  /// **'Minimum Qty'**
  String get minimumQty;

  /// No description provided for @maximumQty.
  ///
  /// In en, this message translates to:
  /// **'Maximum Qty'**
  String get maximumQty;

  /// No description provided for @typeProductCodeSeperatedByComma.
  ///
  /// In en, this message translates to:
  /// **'Type product code seperated by comma'**
  String get typeProductCodeSeperatedByComma;

  /// No description provided for @applicableFor.
  ///
  /// In en, this message translates to:
  /// **'Applicable For'**
  String get applicableFor;

  /// No description provided for @allProducts.
  ///
  /// In en, this message translates to:
  /// **'All Products'**
  String get allProducts;

  /// No description provided for @specificProducts.
  ///
  /// In en, this message translates to:
  /// **'Specific Products'**
  String get specificProducts;

  /// No description provided for @validOnTheFollowingDays.
  ///
  /// In en, this message translates to:
  /// **'Valid on the following days'**
  String get validOnTheFollowingDays;

  /// No description provided for @validity.
  ///
  /// In en, this message translates to:
  /// **'Validity'**
  String get validity;

  /// No description provided for @days.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get days;

  /// No description provided for @products.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get products;

  /// No description provided for @updateDiscountPlan.
  ///
  /// In en, this message translates to:
  /// **'Update Discount Plan'**
  String get updateDiscountPlan;

  /// No description provided for @updateDiscount.
  ///
  /// In en, this message translates to:
  /// **'Update Discount'**
  String get updateDiscount;

  /// No description provided for @orderDiscountType.
  ///
  /// In en, this message translates to:
  /// **'Order Discount Type'**
  String get orderDiscountType;

  /// No description provided for @orderDiscountValue.
  ///
  /// In en, this message translates to:
  /// **'Order Discount Value'**
  String get orderDiscountValue;

  /// No description provided for @flat.
  ///
  /// In en, this message translates to:
  /// **'Flat'**
  String get flat;

  /// No description provided for @revenueAndProfitSummary.
  ///
  /// In en, this message translates to:
  /// **'Revenue and Profit Summary'**
  String get revenueAndProfitSummary;

  /// No description provided for @monthlySummary.
  ///
  /// In en, this message translates to:
  /// **'Monthly Summary'**
  String get monthlySummary;

  /// No description provided for @switchTheme.
  ///
  /// In en, this message translates to:
  /// **'Switch Theme'**
  String get switchTheme;

  /// No description provided for @documentation.
  ///
  /// In en, this message translates to:
  /// **'Documentation'**
  String get documentation;

  /// No description provided for @productExpiryReport.
  ///
  /// In en, this message translates to:
  /// **'Product Expiry Report'**
  String get productExpiryReport;

  /// No description provided for @saleReturnList.
  ///
  /// In en, this message translates to:
  /// **'Sale Return List'**
  String get saleReturnList;

  /// No description provided for @purchaseReturnList.
  ///
  /// In en, this message translates to:
  /// **'Purchase Return List'**
  String get purchaseReturnList;

  /// No description provided for @purchaseReturnDetails.
  ///
  /// In en, this message translates to:
  /// **'Purchase Return Details'**
  String get purchaseReturnDetails;

  /// No description provided for @purchasePayment.
  ///
  /// In en, this message translates to:
  /// **'Purchase Payment'**
  String get purchasePayment;

  /// No description provided for @salePayment.
  ///
  /// In en, this message translates to:
  /// **'Sale Payment'**
  String get salePayment;

  /// No description provided for @saleReportChart.
  ///
  /// In en, this message translates to:
  /// **'Sale Report Chart'**
  String get saleReportChart;

  /// No description provided for @timePeriod.
  ///
  /// In en, this message translates to:
  /// **'Time Period'**
  String get timePeriod;

  /// No description provided for @notificationList.
  ///
  /// In en, this message translates to:
  /// **'Notification List'**
  String get notificationList;

  /// No description provided for @document.
  ///
  /// In en, this message translates to:
  /// **'Document'**
  String get document;

  /// No description provided for @allNotification.
  ///
  /// In en, this message translates to:
  /// **'All Notification'**
  String get allNotification;

  /// No description provided for @read.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get read;

  /// No description provided for @unread.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get unread;

  /// No description provided for @dailySaleObjective.
  ///
  /// In en, this message translates to:
  /// **'Daily Sale Objective'**
  String get dailySaleObjective;

  /// No description provided for @productInfo.
  ///
  /// In en, this message translates to:
  /// **'Product Info'**
  String get productInfo;

  /// No description provided for @numberOfProducts.
  ///
  /// In en, this message translates to:
  /// **'Number of Products'**
  String get numberOfProducts;

  /// No description provided for @dailySaleObjectiveReport.
  ///
  /// In en, this message translates to:
  /// **'Daily Sale Objective Report'**
  String get dailySaleObjectiveReport;

  /// No description provided for @embeddedBarcode.
  ///
  /// In en, this message translates to:
  /// **'Embedded Barcode'**
  String get embeddedBarcode;

  /// No description provided for @minimumQtyWhichMustBeSoldInADayIfNotYouWillBeNotifiedOnDashboardButYouHaveToSetUpTheCronJobProperlyForThatFollowTheDocumentationInThatRegard.
  ///
  /// In en, this message translates to:
  /// **'Minimum qty which must be sold in a day. If not, you will be notified on dashboard. But you have to set up the cron job properly for that. Follow the documentation in that regard.'**
  String
      get minimumQtyWhichMustBeSoldInADayIfNotYouWillBeNotifiedOnDashboardButYouHaveToSetUpTheCronJobProperlyForThatFollowTheDocumentationInThatRegard;

  /// No description provided for @depositedBalance.
  ///
  /// In en, this message translates to:
  /// **'Deposited Balance'**
  String get depositedBalance;

  /// No description provided for @totalDue.
  ///
  /// In en, this message translates to:
  /// **'Total Due'**
  String get totalDue;

  /// No description provided for @clearDue.
  ///
  /// In en, this message translates to:
  /// **'Clear Due'**
  String get clearDue;

  /// No description provided for @bothCustomerAndSupplier.
  ///
  /// In en, this message translates to:
  /// **'Both Customer and Supplier'**
  String get bothCustomerAndSupplier;

  /// No description provided for @checkThisIfThisProductWillBeUsedInWeightScaleMachine.
  ///
  /// In en, this message translates to:
  /// **'Check this if this product will be used in weight scale machine.'**
  String get checkThisIfThisProductWillBeUsedInWeightScaleMachine;

  /// No description provided for @addMoreVariant.
  ///
  /// In en, this message translates to:
  /// **'Add More Variant'**
  String get addMoreVariant;

  /// No description provided for @additionalCost.
  ///
  /// In en, this message translates to:
  /// **'Additional Cost'**
  String get additionalCost;

  /// No description provided for @productVariantInformation.
  ///
  /// In en, this message translates to:
  /// **'Product Variant Information'**
  String get productVariantInformation;

  /// No description provided for @productHistory.
  ///
  /// In en, this message translates to:
  /// **'Product History'**
  String get productHistory;

  /// No description provided for @deliveryStatus.
  ///
  /// In en, this message translates to:
  /// **'Delivery Status'**
  String get deliveryStatus;

  /// No description provided for @supplierDetails.
  ///
  /// In en, this message translates to:
  /// **'Supplier Details'**
  String get supplierDetails;

  /// No description provided for @customerDueReport.
  ///
  /// In en, this message translates to:
  /// **'Customer Due Report'**
  String get customerDueReport;

  /// No description provided for @supplierDueReport.
  ///
  /// In en, this message translates to:
  /// **'Supplier Due Report'**
  String get supplierDueReport;

  /// No description provided for @returnedAmount.
  ///
  /// In en, this message translates to:
  /// **'Returned Amount'**
  String get returnedAmount;

  /// No description provided for @relatedTransaction.
  ///
  /// In en, this message translates to:
  /// **'Related Transaction'**
  String get relatedTransaction;

  /// No description provided for @tenantName.
  ///
  /// In en, this message translates to:
  /// **'Tenant Name'**
  String get tenantName;

  /// No description provided for @domainPrefix.
  ///
  /// In en, this message translates to:
  /// **'Domain Prefix'**
  String get domainPrefix;

  /// No description provided for @createdAt.
  ///
  /// In en, this message translates to:
  /// **'Created At'**
  String get createdAt;

  /// No description provided for @clientList.
  ///
  /// In en, this message translates to:
  /// **'Client List'**
  String get clientList;

  /// No description provided for @addClient.
  ///
  /// In en, this message translates to:
  /// **'Add Client'**
  String get addClient;

  /// No description provided for @invoiceSize.
  ///
  /// In en, this message translates to:
  /// **'Invoice Size'**
  String get invoiceSize;

  /// No description provided for @a4.
  ///
  /// In en, this message translates to:
  /// **'A4'**
  String get a4;

  /// No description provided for @thermalPOSReceipt.
  ///
  /// In en, this message translates to:
  /// **'Thermal POS receipt'**
  String get thermalPOSReceipt;

  /// No description provided for @totalBeforeTax.
  ///
  /// In en, this message translates to:
  /// **'Total Before Tax'**
  String get totalBeforeTax;

  /// No description provided for @digitsAfterDeciamlPoint.
  ///
  /// In en, this message translates to:
  /// **'Digits after deciaml point'**
  String get digitsAfterDeciamlPoint;

  /// No description provided for @subscriptionEndsAt.
  ///
  /// In en, this message translates to:
  /// **'Subscription Ends at'**
  String get subscriptionEndsAt;

  /// No description provided for @customerGroupReport.
  ///
  /// In en, this message translates to:
  /// **'Customer Group Report'**
  String get customerGroupReport;

  /// No description provided for @ifYouWantToSellYourProductAtDefaultPriceThenThePercentageValueMustBeZero.
  ///
  /// In en, this message translates to:
  /// **'If you want to sell your product at default price, then the percentage value must be zero.'**
  String
      get ifYouWantToSellYourProductAtDefaultPriceThenThePercentageValueMustBeZero;

  /// No description provided for @ifThisIsYourDefaultCurrencyTheExchangeRateMustBe1.
  ///
  /// In en, this message translates to:
  /// **'If this is your default currency, the exchange rate must be 1.'**
  String get ifThisIsYourDefaultCurrencyTheExchangeRateMustBe1;

  /// No description provided for @addPurchaseReturn.
  ///
  /// In en, this message translates to:
  /// **'Add Purchase Return'**
  String get addPurchaseReturn;

  /// No description provided for @onlyDefaultCurrencyCanHave1AsExchangeRatePleaseChangeTheExchangeRateOfYourDefaultCurrency.
  ///
  /// In en, this message translates to:
  /// **'Only default currency can have 1 as exchange rate. Please change the exchange rate of your default currency'**
  String
      get onlyDefaultCurrencyCanHave1AsExchangeRatePleaseChangeTheExchangeRateOfYourDefaultCurrency;

  /// No description provided for @clickToAdd.
  ///
  /// In en, this message translates to:
  /// **'Click to Add'**
  String get clickToAdd;

  /// No description provided for @freeTrialLimit.
  ///
  /// In en, this message translates to:
  /// **'Free Trial Limit'**
  String get freeTrialLimit;

  /// No description provided for @renewSubscription.
  ///
  /// In en, this message translates to:
  /// **'Renew Subscription'**
  String get renewSubscription;

  /// No description provided for @updateClientDB.
  ///
  /// In en, this message translates to:
  /// **'Update Client DB'**
  String get updateClientDB;

  /// No description provided for @client.
  ///
  /// In en, this message translates to:
  /// **'Client'**
  String get client;

  /// No description provided for @domain.
  ///
  /// In en, this message translates to:
  /// **'Domain'**
  String get domain;

  /// No description provided for @package.
  ///
  /// In en, this message translates to:
  /// **'Package'**
  String get package;

  /// No description provided for @packageList.
  ///
  /// In en, this message translates to:
  /// **'Package List'**
  String get packageList;

  /// No description provided for @addPackage.
  ///
  /// In en, this message translates to:
  /// **'Add Package'**
  String get addPackage;

  /// No description provided for @updatePackage.
  ///
  /// In en, this message translates to:
  /// **'Update Package'**
  String get updatePackage;

  /// No description provided for @freeTrial.
  ///
  /// In en, this message translates to:
  /// **'Free Trial'**
  String get freeTrial;

  /// No description provided for @weeklyFee.
  ///
  /// In en, this message translates to:
  /// **'Weekly Fee'**
  String get weeklyFee;

  /// No description provided for @monthlyFee.
  ///
  /// In en, this message translates to:
  /// **'Monthly Fee'**
  String get monthlyFee;

  /// No description provided for @yearlyFee.
  ///
  /// In en, this message translates to:
  /// **'Yearly Fee'**
  String get yearlyFee;

  /// No description provided for @numberOfWarehouses.
  ///
  /// In en, this message translates to:
  /// **'Number of Locations'**
  String get numberOfWarehouses;

  /// No description provided for @numberOfInvoices.
  ///
  /// In en, this message translates to:
  /// **'Number of Invoices'**
  String get numberOfInvoices;

  /// No description provided for @numberOfUserAccount.
  ///
  /// In en, this message translates to:
  /// **'Number of User Account'**
  String get numberOfUserAccount;

  /// No description provided for @numberOfEmployees.
  ///
  /// In en, this message translates to:
  /// **'Number of Employees'**
  String get numberOfEmployees;

  /// No description provided for @infinity.
  ///
  /// In en, this message translates to:
  /// **'Infinity'**
  String get infinity;

  /// No description provided for @features.
  ///
  /// In en, this message translates to:
  /// **'Features'**
  String get features;

  /// No description provided for @unlimited.
  ///
  /// In en, this message translates to:
  /// **'Unlimited'**
  String get unlimited;

  /// No description provided for @packageName.
  ///
  /// In en, this message translates to:
  /// **'Package Name'**
  String get packageName;

  /// No description provided for @changePackage.
  ///
  /// In en, this message translates to:
  /// **'Change Package'**
  String get changePackage;

  /// No description provided for @activePaymentGateway.
  ///
  /// In en, this message translates to:
  /// **'Active Payment Gateway'**
  String get activePaymentGateway;

  /// No description provided for @noPaymentGateway.
  ///
  /// In en, this message translates to:
  /// **'No Payment Gateway'**
  String get noPaymentGateway;

  /// No description provided for @paymentSetting.
  ///
  /// In en, this message translates to:
  /// **'Payment Setting'**
  String get paymentSetting;

  /// No description provided for @subscriptionType.
  ///
  /// In en, this message translates to:
  /// **'Subscription Type'**
  String get subscriptionType;

  /// No description provided for @updateSuperAdminDB.
  ///
  /// In en, this message translates to:
  /// **'Update SuperAdmin DB'**
  String get updateSuperAdminDB;

  /// No description provided for @payments.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get payments;

  /// No description provided for @cMS.
  ///
  /// In en, this message translates to:
  /// **'CMS'**
  String get cMS;

  /// No description provided for @supportTickets.
  ///
  /// In en, this message translates to:
  /// **'Support Tickets'**
  String get supportTickets;

  /// No description provided for @testimonials.
  ///
  /// In en, this message translates to:
  /// **'Testimonials'**
  String get testimonials;

  /// No description provided for @blog.
  ///
  /// In en, this message translates to:
  /// **'Blog'**
  String get blog;

  /// No description provided for @page.
  ///
  /// In en, this message translates to:
  /// **'Page'**
  String get page;

  /// No description provided for @allBlogPosts.
  ///
  /// In en, this message translates to:
  /// **'All Blog Posts'**
  String get allBlogPosts;

  /// No description provided for @allPages.
  ///
  /// In en, this message translates to:
  /// **'All Pages'**
  String get allPages;

  /// No description provided for @subscriptionValue.
  ///
  /// In en, this message translates to:
  /// **'Subscription value'**
  String get subscriptionValue;

  /// No description provided for @totalClients.
  ///
  /// In en, this message translates to:
  /// **'Total Clients'**
  String get totalClients;

  /// No description provided for @packages.
  ///
  /// In en, this message translates to:
  /// **'Packages'**
  String get packages;

  /// No description provided for @sendMessageToTenants.
  ///
  /// In en, this message translates to:
  /// **'Send message to tenants'**
  String get sendMessageToTenants;

  /// No description provided for @sEOSetting.
  ///
  /// In en, this message translates to:
  /// **'SEO Setting'**
  String get sEOSetting;

  /// No description provided for @metaTitle.
  ///
  /// In en, this message translates to:
  /// **'Meta Title'**
  String get metaTitle;

  /// No description provided for @k5060Characters.
  ///
  /// In en, this message translates to:
  /// **'50-60 characters'**
  String get k5060Characters;

  /// No description provided for @metaDescription.
  ///
  /// In en, this message translates to:
  /// **'Meta Description'**
  String get metaDescription;

  /// No description provided for @k150160Characters.
  ///
  /// In en, this message translates to:
  /// **'150-160 characters'**
  String get k150160Characters;

  /// No description provided for @ogTitle.
  ///
  /// In en, this message translates to:
  /// **'og Title'**
  String get ogTitle;

  /// No description provided for @ogDescription.
  ///
  /// In en, this message translates to:
  /// **'og Description'**
  String get ogDescription;

  /// No description provided for @ogImage.
  ///
  /// In en, this message translates to:
  /// **'og Image'**
  String get ogImage;

  /// No description provided for @analyticsSetting.
  ///
  /// In en, this message translates to:
  /// **'Analytics Setting'**
  String get analyticsSetting;

  /// No description provided for @googleAnalyticsScript.
  ///
  /// In en, this message translates to:
  /// **'Google Analytics Script'**
  String get googleAnalyticsScript;

  /// No description provided for @facebookPixelScript.
  ///
  /// In en, this message translates to:
  /// **'Facebook Pixel Script'**
  String get facebookPixelScript;

  /// No description provided for @chatScript.
  ///
  /// In en, this message translates to:
  /// **'Chat Script'**
  String get chatScript;

  /// No description provided for @heroSection.
  ///
  /// In en, this message translates to:
  /// **'Hero Section'**
  String get heroSection;

  /// No description provided for @heading.
  ///
  /// In en, this message translates to:
  /// **'Heading'**
  String get heading;

  /// No description provided for @subHeading.
  ///
  /// In en, this message translates to:
  /// **'Sub Heading'**
  String get subHeading;

  /// No description provided for @heroImage.
  ///
  /// In en, this message translates to:
  /// **'Hero Image'**
  String get heroImage;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @moduleSection.
  ///
  /// In en, this message translates to:
  /// **'Module Section'**
  String get moduleSection;

  /// No description provided for @clickToChooseIcon.
  ///
  /// In en, this message translates to:
  /// **'Click to choose icon'**
  String get clickToChooseIcon;

  /// No description provided for @description2.
  ///
  /// In en, this message translates to:
  /// **'description'**
  String get description2;

  /// No description provided for @addMore.
  ///
  /// In en, this message translates to:
  /// **'Add More'**
  String get addMore;

  /// No description provided for @icon.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get icon;

  /// No description provided for @featureSection.
  ///
  /// In en, this message translates to:
  /// **'Feature Section'**
  String get featureSection;

  /// No description provided for @fAQSection.
  ///
  /// In en, this message translates to:
  /// **'FAQ Section'**
  String get fAQSection;

  /// No description provided for @question.
  ///
  /// In en, this message translates to:
  /// **'Question'**
  String get question;

  /// No description provided for @answer.
  ///
  /// In en, this message translates to:
  /// **'Answer'**
  String get answer;

  /// No description provided for @updateFAQ.
  ///
  /// In en, this message translates to:
  /// **'Update FAQ'**
  String get updateFAQ;

  /// No description provided for @updateModule.
  ///
  /// In en, this message translates to:
  /// **'Update Module'**
  String get updateModule;

  /// No description provided for @updateFeature.
  ///
  /// In en, this message translates to:
  /// **'Update Feature'**
  String get updateFeature;

  /// No description provided for @testimonialSection.
  ///
  /// In en, this message translates to:
  /// **'Testimonial Section'**
  String get testimonialSection;

  /// No description provided for @blogSection.
  ///
  /// In en, this message translates to:
  /// **'Blog Section'**
  String get blogSection;

  /// No description provided for @pageSection.
  ///
  /// In en, this message translates to:
  /// **'Page Section'**
  String get pageSection;

  /// No description provided for @socialSection.
  ///
  /// In en, this message translates to:
  /// **'Social Section'**
  String get socialSection;

  /// No description provided for @businessName.
  ///
  /// In en, this message translates to:
  /// **'Business Name'**
  String get businessName;

  /// No description provided for @text.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get text;

  /// No description provided for @updateTestimonial.
  ///
  /// In en, this message translates to:
  /// **'Update Testimonial'**
  String get updateTestimonial;

  /// No description provided for @addPost.
  ///
  /// In en, this message translates to:
  /// **'Add Post'**
  String get addPost;

  /// No description provided for @blogTitle.
  ///
  /// In en, this message translates to:
  /// **'Blog Title'**
  String get blogTitle;

  /// No description provided for @pageTitle.
  ///
  /// In en, this message translates to:
  /// **'Page Title'**
  String get pageTitle;

  /// No description provided for @action2.
  ///
  /// In en, this message translates to:
  /// **'Action'**
  String get action2;

  /// No description provided for @updateBlog.
  ///
  /// In en, this message translates to:
  /// **'Update Blog'**
  String get updateBlog;

  /// No description provided for @updatePage.
  ///
  /// In en, this message translates to:
  /// **'Update Page'**
  String get updatePage;

  /// No description provided for @openGraphTitle.
  ///
  /// In en, this message translates to:
  /// **'Open Graph Title'**
  String get openGraphTitle;

  /// No description provided for @openGraphDescription.
  ///
  /// In en, this message translates to:
  /// **'Open Graph Description'**
  String get openGraphDescription;

  /// No description provided for @submit2.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit2;

  /// No description provided for @link.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get link;

  /// No description provided for @updateSocial.
  ///
  /// In en, this message translates to:
  /// **'Update Social'**
  String get updateSocial;

  /// No description provided for @allBlogs.
  ///
  /// In en, this message translates to:
  /// **'All Blogs'**
  String get allBlogs;

  /// No description provided for @addPage.
  ///
  /// In en, this message translates to:
  /// **'Add Page'**
  String get addPage;

  /// No description provided for @fieldBelongsTo.
  ///
  /// In en, this message translates to:
  /// **'Field Belongs To'**
  String get fieldBelongsTo;

  /// No description provided for @fieldName.
  ///
  /// In en, this message translates to:
  /// **'Field Name'**
  String get fieldName;

  /// No description provided for @fieldType.
  ///
  /// In en, this message translates to:
  /// **'Field Type'**
  String get fieldType;

  /// No description provided for @defaultValue.
  ///
  /// In en, this message translates to:
  /// **'Default Value'**
  String get defaultValue;

  /// No description provided for @gridBootstrapColumnEq12MaxIs12.
  ///
  /// In en, this message translates to:
  /// **'Grid (Bootstrap Column eq. 12) - Max is 12'**
  String get gridBootstrapColumnEq12MaxIs12;

  /// No description provided for @lbl_required.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get lbl_required;

  /// No description provided for @adminOnly.
  ///
  /// In en, this message translates to:
  /// **'Admin Only'**
  String get adminOnly;

  /// No description provided for @disabled.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get disabled;

  /// No description provided for @visibility.
  ///
  /// In en, this message translates to:
  /// **'Visibility'**
  String get visibility;

  /// No description provided for @showOnTable.
  ///
  /// In en, this message translates to:
  /// **'Show on Table'**
  String get showOnTable;

  /// No description provided for @showOnInvoice.
  ///
  /// In en, this message translates to:
  /// **'Show on Invoice'**
  String get showOnInvoice;

  /// No description provided for @nothingSelected.
  ///
  /// In en, this message translates to:
  /// **'Nothing Selected'**
  String get nothingSelected;

  /// No description provided for @customField.
  ///
  /// In en, this message translates to:
  /// **'Custom Field'**
  String get customField;

  /// No description provided for @customFieldList.
  ///
  /// In en, this message translates to:
  /// **'Custom Field List'**
  String get customFieldList;

  /// No description provided for @createCustomField.
  ///
  /// In en, this message translates to:
  /// **'Create Custom Field'**
  String get createCustomField;

  /// No description provided for @options.
  ///
  /// In en, this message translates to:
  /// **'Options'**
  String get options;

  /// No description provided for @updateCustomField.
  ///
  /// In en, this message translates to:
  /// **'Update Custom Field'**
  String get updateCustomField;

  /// No description provided for @totalPrice.
  ///
  /// In en, this message translates to:
  /// **'Total Price'**
  String get totalPrice;

  /// No description provided for @reminderDate.
  ///
  /// In en, this message translates to:
  /// **'Reminder Date'**
  String get reminderDate;

  /// No description provided for @totalCost.
  ///
  /// In en, this message translates to:
  /// **'Total Cost'**
  String get totalCost;

  /// No description provided for @mailDriver.
  ///
  /// In en, this message translates to:
  /// **'Mail Driver'**
  String get mailDriver;

  /// No description provided for @updateExistingClientsWhoAreUsingThisPackage.
  ///
  /// In en, this message translates to:
  /// **'Update existing clients who are using this package'**
  String get updateExistingClientsWhoAreUsingThisPackage;

  /// No description provided for @zATCAQrCode.
  ///
  /// In en, this message translates to:
  /// **'ZATCA QrCode'**
  String get zATCAQrCode;

  /// No description provided for @vATRegistrationNumber.
  ///
  /// In en, this message translates to:
  /// **'VAT Registration Number'**
  String get vATRegistrationNumber;

  /// No description provided for @buttonText.
  ///
  /// In en, this message translates to:
  /// **'Button Text'**
  String get buttonText;

  /// No description provided for @modules.
  ///
  /// In en, this message translates to:
  /// **'Modules'**
  String get modules;

  /// No description provided for @addModule.
  ///
  /// In en, this message translates to:
  /// **'Add Module'**
  String get addModule;

  /// No description provided for @addFaq.
  ///
  /// In en, this message translates to:
  /// **'Add Faq'**
  String get addFaq;

  /// No description provided for @tenantSignupDescription.
  ///
  /// In en, this message translates to:
  /// **'Tenant Signup Description'**
  String get tenantSignupDescription;

  /// No description provided for @addLanguage.
  ///
  /// In en, this message translates to:
  /// **'Add Language'**
  String get addLanguage;

  /// No description provided for @updateLanguage.
  ///
  /// In en, this message translates to:
  /// **'Update Language'**
  String get updateLanguage;

  /// No description provided for @numberOfPerson.
  ///
  /// In en, this message translates to:
  /// **'Number of Person'**
  String get numberOfPerson;

  /// No description provided for @addTable.
  ///
  /// In en, this message translates to:
  /// **'Add Table'**
  String get addTable;

  /// No description provided for @updateTable.
  ///
  /// In en, this message translates to:
  /// **'Update Table'**
  String get updateTable;

  /// No description provided for @tables.
  ///
  /// In en, this message translates to:
  /// **'Tables'**
  String get tables;

  /// No description provided for @table.
  ///
  /// In en, this message translates to:
  /// **'Table'**
  String get table;

  /// No description provided for @tableManagement.
  ///
  /// In en, this message translates to:
  /// **'Table Management'**
  String get tableManagement;

  /// No description provided for @initialStock.
  ///
  /// In en, this message translates to:
  /// **'Initial Stock'**
  String get initialStock;

  /// No description provided for @thisFeatureWillNotWorkForProductWithVariantsAndBatches.
  ///
  /// In en, this message translates to:
  /// **'This feature will not work for product with variants and batches'**
  String get thisFeatureWillNotWorkForProductWithVariantsAndBatches;

  /// No description provided for @queue.
  ///
  /// In en, this message translates to:
  /// **'Queue'**
  String get queue;

  /// No description provided for @addonList.
  ///
  /// In en, this message translates to:
  /// **'Addon List'**
  String get addonList;

  /// No description provided for @syncProductCategories.
  ///
  /// In en, this message translates to:
  /// **'Sync Product Categories'**
  String get syncProductCategories;

  /// No description provided for @sync.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get sync;

  /// No description provided for @syncLog.
  ///
  /// In en, this message translates to:
  /// **'Sync Log'**
  String get syncLog;

  /// No description provided for @resetSyncedCategory.
  ///
  /// In en, this message translates to:
  /// **'Reset Synced Category'**
  String get resetSyncedCategory;

  /// No description provided for @syncProducts.
  ///
  /// In en, this message translates to:
  /// **'Sync Products'**
  String get syncProducts;

  /// No description provided for @resetSyncedProduct.
  ///
  /// In en, this message translates to:
  /// **'Reset Synced Product'**
  String get resetSyncedProduct;

  /// No description provided for @taxRatesMapping.
  ///
  /// In en, this message translates to:
  /// **'Tax Rates Mapping'**
  String get taxRatesMapping;

  /// No description provided for @pOSTaxRate.
  ///
  /// In en, this message translates to:
  /// **'POS Tax Rate'**
  String get pOSTaxRate;

  /// No description provided for @equivalentWooCommerceTaxRate.
  ///
  /// In en, this message translates to:
  /// **'Equivalent WooCommerce Tax Rate'**
  String get equivalentWooCommerceTaxRate;

  /// No description provided for @syncOrdersNewOrderOnly.
  ///
  /// In en, this message translates to:
  /// **'Sync Orders(New Order Only)'**
  String get syncOrdersNewOrderOnly;

  /// No description provided for @syncType.
  ///
  /// In en, this message translates to:
  /// **'Sync Type'**
  String get syncType;

  /// No description provided for @operation.
  ///
  /// In en, this message translates to:
  /// **'Operation'**
  String get operation;

  /// No description provided for @records.
  ///
  /// In en, this message translates to:
  /// **'Records'**
  String get records;

  /// No description provided for @syncedBy.
  ///
  /// In en, this message translates to:
  /// **'Synced By'**
  String get syncedBy;

  /// No description provided for @instructions.
  ///
  /// In en, this message translates to:
  /// **'Instructions'**
  String get instructions;

  /// No description provided for @aPISettings.
  ///
  /// In en, this message translates to:
  /// **'API Settings'**
  String get aPISettings;

  /// No description provided for @productSyncSettings.
  ///
  /// In en, this message translates to:
  /// **'Product Sync Settings'**
  String get productSyncSettings;

  /// No description provided for @orderSyncSettings.
  ///
  /// In en, this message translates to:
  /// **'Order Sync Settings'**
  String get orderSyncSettings;

  /// No description provided for @webhookSettings.
  ///
  /// In en, this message translates to:
  /// **'Webhook Settings'**
  String get webhookSettings;

  /// No description provided for @wooCommerceAppURL.
  ///
  /// In en, this message translates to:
  /// **'WooCommerce App URL'**
  String get wooCommerceAppURL;

  /// No description provided for @wooCommerceConsumerKey.
  ///
  /// In en, this message translates to:
  /// **'WooCommerce Consumer Key'**
  String get wooCommerceConsumerKey;

  /// No description provided for @wooCommerceConsumerSecret.
  ///
  /// In en, this message translates to:
  /// **'WooCommerce Consumer Secret'**
  String get wooCommerceConsumerSecret;

  /// No description provided for @wooCommerceSettings.
  ///
  /// In en, this message translates to:
  /// **'WooCommerce Settings'**
  String get wooCommerceSettings;

  /// No description provided for @defaultTaxClass.
  ///
  /// In en, this message translates to:
  /// **'Default Tax Class'**
  String get defaultTaxClass;

  /// No description provided for @syncProductPrice.
  ///
  /// In en, this message translates to:
  /// **'Sync Product Price'**
  String get syncProductPrice;

  /// No description provided for @manageStock.
  ///
  /// In en, this message translates to:
  /// **'Manage Stock'**
  String get manageStock;

  /// No description provided for @stockStatus.
  ///
  /// In en, this message translates to:
  /// **'Stock Status'**
  String get stockStatus;

  /// No description provided for @defaultCustomerGroup.
  ///
  /// In en, this message translates to:
  /// **'Default Customer Group'**
  String get defaultCustomerGroup;

  /// No description provided for @wooCommerceOrderStatus.
  ///
  /// In en, this message translates to:
  /// **'WooCommerce Order Status'**
  String get wooCommerceOrderStatus;

  /// No description provided for @equivalentPOSSellStatus.
  ///
  /// In en, this message translates to:
  /// **'Equivalent POS Sell Status'**
  String get equivalentPOSSellStatus;

  /// No description provided for @toObtainWooCommerceAPIDetailsNavigateToWooCommerceSettingsAdvanceRESTAPIProvideADescriptionSelectAUserAndGrantReadWritePermission.
  ///
  /// In en, this message translates to:
  /// **'To obtain WooCommerce API details, navigate to WooCommerce -> Settings -> Advance -> REST API. Provide a description, select a user, and grant Read\\/Write Permission.'**
  String
      get toObtainWooCommerceAPIDetailsNavigateToWooCommerceSettingsAdvanceRESTAPIProvideADescriptionSelectAUserAndGrantReadWritePermission;

  /// No description provided for @whileSynchronizingRefrainFromRefreshingThePageOrLeavingIt.
  ///
  /// In en, this message translates to:
  /// **'While synchronizing, refrain from refreshing the page or leaving it.'**
  String get whileSynchronizingRefrainFromRefreshingThePageOrLeavingIt;

  /// No description provided for @inTheWordPressPermalinkOptionSelectPostNameAsThePermalinksOption.
  ///
  /// In en, this message translates to:
  /// **'In the WordPress permalink option, select Post Name as the permalinks option.'**
  String get inTheWordPressPermalinkOptionSelectPostNameAsThePermalinksOption;

  /// No description provided for @buyNow.
  ///
  /// In en, this message translates to:
  /// **'Buy Now'**
  String get buyNow;

  /// No description provided for @install.
  ///
  /// In en, this message translates to:
  /// **'Install'**
  String get install;

  /// No description provided for @staffId.
  ///
  /// In en, this message translates to:
  /// **'Staff Id'**
  String get staffId;

  /// No description provided for @importCSVFileDevice.
  ///
  /// In en, this message translates to:
  /// **'Import CSV file (Device)'**
  String get importCSVFileDevice;

  /// No description provided for @attendanceDeviceDateFormat.
  ///
  /// In en, this message translates to:
  /// **'Attendance Device Date Format'**
  String get attendanceDeviceDateFormat;

  /// No description provided for @disableWoocommerceSync.
  ///
  /// In en, this message translates to:
  /// **'Disable Woocommerce Sync'**
  String get disableWoocommerceSync;

  /// No description provided for @productStatus.
  ///
  /// In en, this message translates to:
  /// **'Product Status'**
  String get productStatus;

  /// No description provided for @categoryNotSynced.
  ///
  /// In en, this message translates to:
  /// **'Category not synced'**
  String get categoryNotSynced;

  /// No description provided for @categoriesNotSynced.
  ///
  /// In en, this message translates to:
  /// **'Categories not synced'**
  String get categoriesNotSynced;

  /// No description provided for @categoryCanBeUpdated.
  ///
  /// In en, this message translates to:
  /// **'Category can be updated'**
  String get categoryCanBeUpdated;

  /// No description provided for @categoriesCanBeUpdated.
  ///
  /// In en, this message translates to:
  /// **'Categories can be updated'**
  String get categoriesCanBeUpdated;

  /// No description provided for @productNotSynced.
  ///
  /// In en, this message translates to:
  /// **'Product not synced'**
  String get productNotSynced;

  /// No description provided for @productsNotSynced.
  ///
  /// In en, this message translates to:
  /// **'Products not synced'**
  String get productsNotSynced;

  /// No description provided for @productCanBeUpdated.
  ///
  /// In en, this message translates to:
  /// **'Product can be updated'**
  String get productCanBeUpdated;

  /// No description provided for @productsCanBeUpdated.
  ///
  /// In en, this message translates to:
  /// **'Products can be updated'**
  String get productsCanBeUpdated;

  /// No description provided for @pleaseConnectWithWooCommerce.
  ///
  /// In en, this message translates to:
  /// **'Please connect with WooCommerce'**
  String get pleaseConnectWithWooCommerce;

  /// No description provided for @somethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get somethingWentWrong;

  /// No description provided for @syncedCategorySuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Synced category successfully'**
  String get syncedCategorySuccessfully;

  /// No description provided for @resetSyncedCategorySuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Reset synced category successfully'**
  String get resetSyncedCategorySuccessfully;

  /// No description provided for @syncedProductSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Synced product successfully'**
  String get syncedProductSuccessfully;

  /// No description provided for @resetSyncedProductSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Reset synced product successfully'**
  String get resetSyncedProductSuccessfully;

  /// No description provided for @taxMapedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Tax maped successfully'**
  String get taxMapedSuccessfully;

  /// No description provided for @syncedOrderSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Synced order successfully'**
  String get syncedOrderSuccessfully;

  /// No description provided for @pleaseSelectDefaultCustomerGroupDefaultWarehouseDefaultBillerEquivalentPOSSellStatusInOrderSyncSettings.
  ///
  /// In en, this message translates to:
  /// **'Please select Default Customer Group\\/ Default Warehouse\\/ Default Biller\\/ Equivalent POS Sell Status in Order Sync Settings'**
  String
      get pleaseSelectDefaultCustomerGroupDefaultWarehouseDefaultBillerEquivalentPOSSellStatusInOrderSyncSettings;

  /// No description provided for @moduleImage.
  ///
  /// In en, this message translates to:
  /// **'Module Image'**
  String get moduleImage;

  /// No description provided for @courier.
  ///
  /// In en, this message translates to:
  /// **'Courier'**
  String get courier;

  /// No description provided for @courierList.
  ///
  /// In en, this message translates to:
  /// **'Courier List'**
  String get courierList;

  /// No description provided for @addCourier.
  ///
  /// In en, this message translates to:
  /// **'Add Courier'**
  String get addCourier;

  /// No description provided for @updateCourier.
  ///
  /// In en, this message translates to:
  /// **'Update Courier'**
  String get updateCourier;

  /// No description provided for @saleAndQuotationWithoutStock.
  ///
  /// In en, this message translates to:
  /// **'Sale and Quotation without stock'**
  String get saleAndQuotationWithoutStock;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @returned.
  ///
  /// In en, this message translates to:
  /// **'Returned'**
  String get returned;

  /// No description provided for @getInTouch.
  ///
  /// In en, this message translates to:
  /// **'Get in touch'**
  String get getInTouch;

  /// No description provided for @contactInfo.
  ///
  /// In en, this message translates to:
  /// **'Contact Info'**
  String get contactInfo;

  /// No description provided for @bugSetting.
  ///
  /// In en, this message translates to:
  /// **'Bug Setting'**
  String get bugSetting;

  /// No description provided for @fileName.
  ///
  /// In en, this message translates to:
  /// **'File Name'**
  String get fileName;

  /// No description provided for @typeFileName.
  ///
  /// In en, this message translates to:
  /// **'Type File Name'**
  String get typeFileName;

  /// No description provided for @logs.
  ///
  /// In en, this message translates to:
  /// **'Logs'**
  String get logs;

  /// No description provided for @typeLog.
  ///
  /// In en, this message translates to:
  /// **'Type Log'**
  String get typeLog;

  /// No description provided for @shortNote.
  ///
  /// In en, this message translates to:
  /// **'Short Note'**
  String get shortNote;

  /// No description provided for @productMode.
  ///
  /// In en, this message translates to:
  /// **'Product Mode'**
  String get productMode;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get version;

  /// No description provided for @bugNo.
  ///
  /// In en, this message translates to:
  /// **'Bug No'**
  String get bugNo;

  /// No description provided for @minimumRequiredVersion.
  ///
  /// In en, this message translates to:
  /// **'Minimum Required Version'**
  String get minimumRequiredVersion;

  /// No description provided for @versionUpgrade.
  ///
  /// In en, this message translates to:
  /// **'Version Upgrade'**
  String get versionUpgrade;

  /// No description provided for @latestVersionUpgrade.
  ///
  /// In en, this message translates to:
  /// **'Latest Version Upgrade'**
  String get latestVersionUpgrade;

  /// No description provided for @latestVersionDBMigrate.
  ///
  /// In en, this message translates to:
  /// **'.Latest Version DB Migrate'**
  String get latestVersionDBMigrate;

  /// No description provided for @versionUpgradeURL.
  ///
  /// In en, this message translates to:
  /// **'Version Upgrade URL'**
  String get versionUpgradeURL;

  /// No description provided for @bugUpdate.
  ///
  /// In en, this message translates to:
  /// **'Bug Update'**
  String get bugUpdate;

  /// No description provided for @bugDBMigrate.
  ///
  /// In en, this message translates to:
  /// **'Bug DB Migrate'**
  String get bugDBMigrate;

  /// No description provided for @bugUpdateURL.
  ///
  /// In en, this message translates to:
  /// **'Bug Update URL'**
  String get bugUpdateURL;

  /// No description provided for @versionUpgradeSetting.
  ///
  /// In en, this message translates to:
  /// **'Version Upgrade Setting'**
  String get versionUpgradeSetting;

  /// No description provided for @bugUpdateSetting.
  ///
  /// In en, this message translates to:
  /// **'Bug Update Setting'**
  String get bugUpdateSetting;

  /// No description provided for @myAccount.
  ///
  /// In en, this message translates to:
  /// **'My Account'**
  String get myAccount;

  /// No description provided for @email2.
  ///
  /// In en, this message translates to:
  /// **'email'**
  String get email2;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// No description provided for @myAddresses.
  ///
  /// In en, this message translates to:
  /// **'My Addresses'**
  String get myAddresses;

  /// No description provided for @editAddress.
  ///
  /// In en, this message translates to:
  /// **'Edit Address'**
  String get editAddress;

  /// No description provided for @zipPostalCode.
  ///
  /// In en, this message translates to:
  /// **'Zip \\/ Postal code'**
  String get zipPostalCode;

  /// No description provided for @cart.
  ///
  /// In en, this message translates to:
  /// **'Cart'**
  String get cart;

  /// No description provided for @shopCart.
  ///
  /// In en, this message translates to:
  /// **'Shop Cart'**
  String get shopCart;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @subTotal.
  ///
  /// In en, this message translates to:
  /// **'Sub Total'**
  String get subTotal;

  /// No description provided for @continueShopping.
  ///
  /// In en, this message translates to:
  /// **'Continue Shopping'**
  String get continueShopping;

  /// No description provided for @proceedToCheckout.
  ///
  /// In en, this message translates to:
  /// **'Proceed to Checkout'**
  String get proceedToCheckout;

  /// No description provided for @pay.
  ///
  /// In en, this message translates to:
  /// **'Pay'**
  String get pay;

  /// No description provided for @returningCustomer.
  ///
  /// In en, this message translates to:
  /// **'Returning customer?'**
  String get returningCustomer;

  /// No description provided for @shippingDetails.
  ///
  /// In en, this message translates to:
  /// **'Shipping Details'**
  String get shippingDetails;

  /// No description provided for @defaultAddress.
  ///
  /// In en, this message translates to:
  /// **'Default Address'**
  String get defaultAddress;

  /// No description provided for @addADifferentAddress.
  ///
  /// In en, this message translates to:
  /// **'Add a different address'**
  String get addADifferentAddress;

  /// No description provided for @orderNotes.
  ///
  /// In en, this message translates to:
  /// **'Order Notes'**
  String get orderNotes;

  /// No description provided for @billingAddressSameAsShippingAddress.
  ///
  /// In en, this message translates to:
  /// **'Billing address same as Shipping Address'**
  String get billingAddressSameAsShippingAddress;

  /// No description provided for @yourOrder.
  ///
  /// In en, this message translates to:
  /// **'Your order'**
  String get yourOrder;

  /// No description provided for @productS.
  ///
  /// In en, this message translates to:
  /// **'Product(s)'**
  String get productS;

  /// No description provided for @shippingCost2.
  ///
  /// In en, this message translates to:
  /// **'Shipping cost'**
  String get shippingCost2;

  /// No description provided for @iHaveACoupon.
  ///
  /// In en, this message translates to:
  /// **'I have a coupon'**
  String get iHaveACoupon;

  /// No description provided for @enterCouponCode.
  ///
  /// In en, this message translates to:
  /// **'Enter coupon code'**
  String get enterCouponCode;

  /// No description provided for @iHaveReadAndAcceptThe.
  ///
  /// In en, this message translates to:
  /// **'I have read and accept the'**
  String get iHaveReadAndAcceptThe;

  /// No description provided for @cashOnDelivery.
  ///
  /// In en, this message translates to:
  /// **'Cash on Delivery'**
  String get cashOnDelivery;

  /// No description provided for @rememberMe.
  ///
  /// In en, this message translates to:
  /// **'Remember Me'**
  String get rememberMe;

  /// No description provided for @logIn2.
  ///
  /// In en, this message translates to:
  /// **'Log In'**
  String get logIn2;

  /// No description provided for @signUpNow.
  ///
  /// In en, this message translates to:
  /// **'sign up now'**
  String get signUpNow;

  /// No description provided for @myProfile.
  ///
  /// In en, this message translates to:
  /// **'My Profile'**
  String get myProfile;

  /// No description provided for @myOrders.
  ///
  /// In en, this message translates to:
  /// **'My Orders'**
  String get myOrders;

  /// No description provided for @myWishlist.
  ///
  /// In en, this message translates to:
  /// **'My Wishlist'**
  String get myWishlist;

  /// No description provided for @accountDetails.
  ///
  /// In en, this message translates to:
  /// **'Account Details'**
  String get accountDetails;

  /// No description provided for @weHaveSentYouAnEmail.
  ///
  /// In en, this message translates to:
  /// **'We have sent you an email'**
  String get weHaveSentYouAnEmail;

  /// No description provided for @justClickOnTheLinkInThatEmailToVerify.
  ///
  /// In en, this message translates to:
  /// **'Just click on the link in that email to verify'**
  String get justClickOnTheLinkInThatEmailToVerify;

  /// No description provided for @thankYouForVerifyingYourEmail.
  ///
  /// In en, this message translates to:
  /// **'Thank you for verifying your email'**
  String get thankYouForVerifyingYourEmail;

  /// No description provided for @orderDetails.
  ///
  /// In en, this message translates to:
  /// **'Order Details'**
  String get orderDetails;

  /// No description provided for @customerName.
  ///
  /// In en, this message translates to:
  /// **'Customer Name'**
  String get customerName;

  /// No description provided for @enterCustomerName.
  ///
  /// In en, this message translates to:
  /// **'Enter customer name'**
  String get enterCustomerName;

  /// No description provided for @salesReferenceNumber.
  ///
  /// In en, this message translates to:
  /// **'Sales Reference Number'**
  String get salesReferenceNumber;

  /// No description provided for @enterReferenceNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter reference number'**
  String get enterReferenceNumber;

  /// No description provided for @processPayment.
  ///
  /// In en, this message translates to:
  /// **'Process Payment'**
  String get processPayment;

  /// No description provided for @startAddingItemsToTheCart.
  ///
  /// In en, this message translates to:
  /// **'Start adding items to the cart'**
  String get startAddingItemsToTheCart;

  /// No description provided for @purchasedItemsWillAppearHere.
  ///
  /// In en, this message translates to:
  /// **'Purchased items will appear here'**
  String get purchasedItemsWillAppearHere;

  /// No description provided for @scanBarcode.
  ///
  /// In en, this message translates to:
  /// **'Scan Barcode'**
  String get scanBarcode;

  /// No description provided for @exitPOSMode.
  ///
  /// In en, this message translates to:
  /// **'Exit POS Mode'**
  String get exitPOSMode;

  /// No description provided for @youHaveNotOrderedAnythingYet.
  ///
  /// In en, this message translates to:
  /// **'You have not ordered anything yet!'**
  String get youHaveNotOrderedAnythingYet;

  /// No description provided for @tags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get tags;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @thankYouForYourOrder.
  ///
  /// In en, this message translates to:
  /// **'Thank you for your order'**
  String get thankYouForYourOrder;

  /// No description provided for @hereIsYourOrderReferenceNo.
  ///
  /// In en, this message translates to:
  /// **'Here is your order reference no'**
  String get hereIsYourOrderReferenceNo;

  /// No description provided for @youWillReceiveAnEmailWithDeliveryDetailsShortly.
  ///
  /// In en, this message translates to:
  /// **'You will receive an email with delivery details shortly'**
  String get youWillReceiveAnEmailWithDeliveryDetailsShortly;

  /// No description provided for @addCollection.
  ///
  /// In en, this message translates to:
  /// **'Add Collection'**
  String get addCollection;

  /// No description provided for @collectionName.
  ///
  /// In en, this message translates to:
  /// **'Collection Name'**
  String get collectionName;

  /// No description provided for @permalink.
  ///
  /// In en, this message translates to:
  /// **'Permalink'**
  String get permalink;

  /// No description provided for @saveAsDraft.
  ///
  /// In en, this message translates to:
  /// **'Save as Draft'**
  String get saveAsDraft;

  /// No description provided for @publish.
  ///
  /// In en, this message translates to:
  /// **'Publish'**
  String get publish;

  /// No description provided for @collection.
  ///
  /// In en, this message translates to:
  /// **'Collection'**
  String get collection;

  /// No description provided for @slug.
  ///
  /// In en, this message translates to:
  /// **'Slug'**
  String get slug;

  /// No description provided for @addFAQ.
  ///
  /// In en, this message translates to:
  /// **'Add FAQ'**
  String get addFAQ;

  /// No description provided for @sliders.
  ///
  /// In en, this message translates to:
  /// **'Sliders'**
  String get sliders;

  /// No description provided for @menu.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get menu;

  /// No description provided for @collections.
  ///
  /// In en, this message translates to:
  /// **'Collections'**
  String get collections;

  /// No description provided for @pages.
  ///
  /// In en, this message translates to:
  /// **'Pages'**
  String get pages;

  /// No description provided for @widgets.
  ///
  /// In en, this message translates to:
  /// **'Widgets'**
  String get widgets;

  /// No description provided for @faqCategory.
  ///
  /// In en, this message translates to:
  /// **'Faq Category'**
  String get faqCategory;

  /// No description provided for @faqs.
  ///
  /// In en, this message translates to:
  /// **'Faqs'**
  String get faqs;

  /// No description provided for @socialLinks.
  ///
  /// In en, this message translates to:
  /// **'Social Links'**
  String get socialLinks;

  /// No description provided for @paymentGateways.
  ///
  /// In en, this message translates to:
  /// **'Payment Gateways'**
  String get paymentGateways;

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// No description provided for @addMenu.
  ///
  /// In en, this message translates to:
  /// **'Add Menu'**
  String get addMenu;

  /// No description provided for @addMenuItems.
  ///
  /// In en, this message translates to:
  /// **'Add Menu Items'**
  String get addMenuItems;

  /// No description provided for @categories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categories;

  /// No description provided for @selectAll.
  ///
  /// In en, this message translates to:
  /// **'Select All'**
  String get selectAll;

  /// No description provided for @addToMenu.
  ///
  /// In en, this message translates to:
  /// **'Add to Menu'**
  String get addToMenu;

  /// No description provided for @brands.
  ///
  /// In en, this message translates to:
  /// **'Brands'**
  String get brands;

  /// No description provided for @customLinks.
  ///
  /// In en, this message translates to:
  /// **'Custom Links'**
  String get customLinks;

  /// No description provided for @uRL.
  ///
  /// In en, this message translates to:
  /// **'URL'**
  String get uRL;

  /// No description provided for @linkText.
  ///
  /// In en, this message translates to:
  /// **'Link Text'**
  String get linkText;

  /// No description provided for @menuStructure.
  ///
  /// In en, this message translates to:
  /// **'Menu Structure'**
  String get menuStructure;

  /// No description provided for @selectCategoriesPagesOrAddCustomLinksToMenus.
  ///
  /// In en, this message translates to:
  /// **'Select categories, pages or add custom links to menus'**
  String get selectCategoriesPagesOrAddCustomLinksToMenus;

  /// No description provided for @linkName.
  ///
  /// In en, this message translates to:
  /// **'Link Name'**
  String get linkName;

  /// No description provided for @openInANewTab.
  ///
  /// In en, this message translates to:
  /// **'Open in a new tab'**
  String get openInANewTab;

  /// No description provided for @saveMenu.
  ///
  /// In en, this message translates to:
  /// **'Save Menu'**
  String get saveMenu;

  /// No description provided for @pageName.
  ///
  /// In en, this message translates to:
  /// **'Page Name'**
  String get pageName;

  /// No description provided for @pageLayout.
  ///
  /// In en, this message translates to:
  /// **'Page Layout'**
  String get pageLayout;

  /// No description provided for @clickOnTheWidgetsBelowToAddItToYourLayout.
  ///
  /// In en, this message translates to:
  /// **'click on the widgets below to add it to your layout'**
  String get clickOnTheWidgetsBelowToAddItToYourLayout;

  /// No description provided for @productCategory.
  ///
  /// In en, this message translates to:
  /// **'Product Category'**
  String get productCategory;

  /// No description provided for @tabbedProductCategories.
  ///
  /// In en, this message translates to:
  /// **'Tabbed Product Categories'**
  String get tabbedProductCategories;

  /// No description provided for @categorySlider.
  ///
  /// In en, this message translates to:
  /// **'Category Slider'**
  String get categorySlider;

  /// No description provided for @productCollection.
  ///
  /// In en, this message translates to:
  /// **'Product Collection'**
  String get productCollection;

  /// No description provided for @tabbedProductCollections.
  ///
  /// In en, this message translates to:
  /// **'Tabbed Product Collections'**
  String get tabbedProductCollections;

  /// No description provided for @brandSlider.
  ///
  /// In en, this message translates to:
  /// **'Brand Slider'**
  String get brandSlider;

  /// No description provided for @ogTitle2.
  ///
  /// In en, this message translates to:
  /// **'Og_Title'**
  String get ogTitle2;

  /// No description provided for @ogTitle3.
  ///
  /// In en, this message translates to:
  /// **'Og Title'**
  String get ogTitle3;

  /// No description provided for @ogDescription2.
  ///
  /// In en, this message translates to:
  /// **'Og_description'**
  String get ogDescription2;

  /// No description provided for @ogDescription3.
  ///
  /// In en, this message translates to:
  /// **'Og Description'**
  String get ogDescription3;

  /// No description provided for @ogImage2.
  ///
  /// In en, this message translates to:
  /// **'Og_Image'**
  String get ogImage2;

  /// No description provided for @templates.
  ///
  /// In en, this message translates to:
  /// **'Templates'**
  String get templates;

  /// No description provided for @chooseCategory.
  ///
  /// In en, this message translates to:
  /// **'Choose Category'**
  String get chooseCategory;

  /// No description provided for @layoutType.
  ///
  /// In en, this message translates to:
  /// **'Layout Type'**
  String get layoutType;

  /// No description provided for @sliderLoop.
  ///
  /// In en, this message translates to:
  /// **'Slider Loop'**
  String get sliderLoop;

  /// No description provided for @sliderAutoplay.
  ///
  /// In en, this message translates to:
  /// **'Slider Autoplay'**
  String get sliderAutoplay;

  /// No description provided for @sliderAutoplaySpeed.
  ///
  /// In en, this message translates to:
  /// **'Slider Autoplay Speed'**
  String get sliderAutoplaySpeed;

  /// No description provided for @numberOfProductsToShow.
  ///
  /// In en, this message translates to:
  /// **'Number of products to show'**
  String get numberOfProductsToShow;

  /// No description provided for @chooseCategories.
  ///
  /// In en, this message translates to:
  /// **'Choose Categories'**
  String get chooseCategories;

  /// No description provided for @chooseCollection.
  ///
  /// In en, this message translates to:
  /// **'Choose Collection'**
  String get chooseCollection;

  /// No description provided for @tabbedProductCollections2.
  ///
  /// In en, this message translates to:
  /// **'Tabbed Product collections'**
  String get tabbedProductCollections2;

  /// No description provided for @chooseCollections.
  ///
  /// In en, this message translates to:
  /// **'Choose collections'**
  String get chooseCollections;

  /// No description provided for @chooseBrands.
  ///
  /// In en, this message translates to:
  /// **'Choose Brands'**
  String get chooseBrands;

  /// No description provided for @editPage.
  ///
  /// In en, this message translates to:
  /// **'Edit Page'**
  String get editPage;

  /// No description provided for @chooseCollections2.
  ///
  /// In en, this message translates to:
  /// **'Choose Collections'**
  String get chooseCollections2;

  /// No description provided for @ecommerceSettings.
  ///
  /// In en, this message translates to:
  /// **'Ecommerce Settings'**
  String get ecommerceSettings;

  /// No description provided for @favicon.
  ///
  /// In en, this message translates to:
  /// **'Favicon'**
  String get favicon;

  /// No description provided for @homePage.
  ///
  /// In en, this message translates to:
  /// **'Home Page'**
  String get homePage;

  /// No description provided for @storePhone.
  ///
  /// In en, this message translates to:
  /// **'Store Phone'**
  String get storePhone;

  /// No description provided for @storeEmail.
  ///
  /// In en, this message translates to:
  /// **'Store Email'**
  String get storeEmail;

  /// No description provided for @storeAddress.
  ///
  /// In en, this message translates to:
  /// **'Store Address'**
  String get storeAddress;

  /// No description provided for @contactFromEmail.
  ///
  /// In en, this message translates to:
  /// **'Contact From Email'**
  String get contactFromEmail;

  /// No description provided for @minAmountForFreeShipping.
  ///
  /// In en, this message translates to:
  /// **'Min amount for free shipping'**
  String get minAmountForFreeShipping;

  /// No description provided for @flatRateShipping.
  ///
  /// In en, this message translates to:
  /// **'Flat Rate Shipping'**
  String get flatRateShipping;

  /// No description provided for @pagesToReadAcceptBeforeCheckout.
  ///
  /// In en, this message translates to:
  /// **'Pages to read & accept before checkout'**
  String get pagesToReadAcceptBeforeCheckout;

  /// No description provided for @customCSS.
  ///
  /// In en, this message translates to:
  /// **'Custom CSS'**
  String get customCSS;

  /// No description provided for @customJS.
  ///
  /// In en, this message translates to:
  /// **'Custom JS'**
  String get customJS;

  /// No description provided for @chatCode.
  ///
  /// In en, this message translates to:
  /// **'Chat Code'**
  String get chatCode;

  /// No description provided for @googleAnalyticsCode.
  ///
  /// In en, this message translates to:
  /// **'Google Analytics Code'**
  String get googleAnalyticsCode;

  /// No description provided for @facebookPixel.
  ///
  /// In en, this message translates to:
  /// **'Facebook Pixel'**
  String get facebookPixel;

  /// No description provided for @details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// No description provided for @addSlider.
  ///
  /// In en, this message translates to:
  /// **'Add Slider'**
  String get addSlider;

  /// No description provided for @desktop.
  ///
  /// In en, this message translates to:
  /// **'Desktop'**
  String get desktop;

  /// No description provided for @tab.
  ///
  /// In en, this message translates to:
  /// **'Tab'**
  String get tab;

  /// No description provided for @addSocialLink.
  ///
  /// In en, this message translates to:
  /// **'Add Social Link'**
  String get addSocialLink;

  /// No description provided for @availableWidgets.
  ///
  /// In en, this message translates to:
  /// **'Available Widgets'**
  String get availableWidgets;

  /// No description provided for @toAddAWidgetToASectionDragItOntoThatSection.
  ///
  /// In en, this message translates to:
  /// **'To add a widget to a section, drag it onto that section'**
  String get toAddAWidgetToASectionDragItOntoThatSection;

  /// No description provided for @customMenu.
  ///
  /// In en, this message translates to:
  /// **'Custom Menu'**
  String get customMenu;

  /// No description provided for @selectMenu.
  ///
  /// In en, this message translates to:
  /// **'Select menu'**
  String get selectMenu;

  /// No description provided for @siteFeatures.
  ///
  /// In en, this message translates to:
  /// **'Site Features'**
  String get siteFeatures;

  /// No description provided for @siteInformation.
  ///
  /// In en, this message translates to:
  /// **'Site Information'**
  String get siteInformation;

  /// No description provided for @hours.
  ///
  /// In en, this message translates to:
  /// **'Hours'**
  String get hours;

  /// No description provided for @newsletterForm.
  ///
  /// In en, this message translates to:
  /// **'Newsletter form'**
  String get newsletterForm;

  /// No description provided for @sectionAboveFooter.
  ///
  /// In en, this message translates to:
  /// **'Section Above Footer'**
  String get sectionAboveFooter;

  /// No description provided for @footerSection.
  ///
  /// In en, this message translates to:
  /// **'Footer Section'**
  String get footerSection;

  /// No description provided for @productDetailsSidebar.
  ///
  /// In en, this message translates to:
  /// **'Product Details Sidebar'**
  String get productDetailsSidebar;

  /// No description provided for @yourEmail.
  ///
  /// In en, this message translates to:
  /// **'Your email'**
  String get yourEmail;

  /// No description provided for @forgotPassword2.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password'**
  String get forgotPassword2;

  /// No description provided for @subscribe.
  ///
  /// In en, this message translates to:
  /// **'Subscribe'**
  String get subscribe;

  /// No description provided for @sellOnline.
  ///
  /// In en, this message translates to:
  /// **'Sell Online'**
  String get sellOnline;

  /// No description provided for @outOfStock.
  ///
  /// In en, this message translates to:
  /// **'Out of stock'**
  String get outOfStock;

  /// No description provided for @duplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get duplicate;

  /// No description provided for @allProductInStock.
  ///
  /// In en, this message translates to:
  /// **'All Product In Stock'**
  String get allProductInStock;

  /// No description provided for @showAllProductOnline.
  ///
  /// In en, this message translates to:
  /// **'Show All Product Online'**
  String get showAllProductOnline;

  /// No description provided for @ohSnapWeAreLost.
  ///
  /// In en, this message translates to:
  /// **'Oh snap! We are lost...'**
  String get ohSnapWeAreLost;

  /// No description provided for @itSeemsWeCanNotFindWhatYouAreLookingForPerhapsSearchingCanHelpOrGoBackTo.
  ///
  /// In en, this message translates to:
  /// **'It seems we can not find what you are looking for. Perhaps searching can help or go back to'**
  String
      get itSeemsWeCanNotFindWhatYouAreLookingForPerhapsSearchingCanHelpOrGoBackTo;

  /// No description provided for @sorryThisPageIsDead.
  ///
  /// In en, this message translates to:
  /// **'Sorry this page is dead!'**
  String get sorryThisPageIsDead;

  /// No description provided for @thePageIsExpiredDueToSessionExpirationJustRefreshThePageOrHitTheButtonBelow.
  ///
  /// In en, this message translates to:
  /// **'The page is expired due to session expiration. Just refresh the page or hit the button below.'**
  String
      get thePageIsExpiredDueToSessionExpirationJustRefreshThePageOrHitTheButtonBelow;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @ohServerJustSnapped.
  ///
  /// In en, this message translates to:
  /// **'Oh server just snapped!'**
  String get ohServerJustSnapped;

  /// No description provided for @anErrorOccuredDueToServerNotBeingToAbleToHandleYourRequest.
  ///
  /// In en, this message translates to:
  /// **'An error occured due to server not being to able to handle your request.'**
  String get anErrorOccuredDueToServerNotBeingToAbleToHandleYourRequest;

  /// No description provided for @anErrorOccuredBecauseTheServiceIsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'An error occured because the service is unavailable.'**
  String get anErrorOccuredBecauseTheServiceIsUnavailable;

  /// No description provided for @pleaseTypeAProductNameToSearch.
  ///
  /// In en, this message translates to:
  /// **'Please type a product name to search'**
  String get pleaseTypeAProductNameToSearch;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @donTHaveAnAccount.
  ///
  /// In en, this message translates to:
  /// **'don\'t have an account'**
  String get donTHaveAnAccount;

  /// No description provided for @clickHereToLogin.
  ///
  /// In en, this message translates to:
  /// **'Click here to login'**
  String get clickHereToLogin;

  /// No description provided for @zipPostCode.
  ///
  /// In en, this message translates to:
  /// **'Zip \\/ Post Code'**
  String get zipPostCode;

  /// No description provided for @youMayAlsoLike.
  ///
  /// In en, this message translates to:
  /// **'You may also like'**
  String get youMayAlsoLike;

  /// No description provided for @addToCart.
  ///
  /// In en, this message translates to:
  /// **'Add to cart'**
  String get addToCart;

  /// No description provided for @noItemInYourCart.
  ///
  /// In en, this message translates to:
  /// **'No item in your cart'**
  String get noItemInYourCart;

  /// No description provided for @filterSales.
  ///
  /// In en, this message translates to:
  /// **'Filter Sales'**
  String get filterSales;

  /// No description provided for @saleType.
  ///
  /// In en, this message translates to:
  /// **'Sale Type'**
  String get saleType;

  /// No description provided for @pOS.
  ///
  /// In en, this message translates to:
  /// **'POS'**
  String get pOS;

  /// No description provided for @eCommerce.
  ///
  /// In en, this message translates to:
  /// **'eCommerce'**
  String get eCommerce;

  /// No description provided for @pleaseLoginFirst.
  ///
  /// In en, this message translates to:
  /// **'Please login first'**
  String get pleaseLoginFirst;

  /// No description provided for @productAddedToWishlist.
  ///
  /// In en, this message translates to:
  /// **'Product added to wishlist'**
  String get productAddedToWishlist;

  /// No description provided for @youHaveNotAddedAnythingToWishlistYet.
  ///
  /// In en, this message translates to:
  /// **'You have not added anything to wishlist yet'**
  String get youHaveNotAddedAnythingToWishlistYet;

  /// No description provided for @productRemovedFromWishlist.
  ///
  /// In en, this message translates to:
  /// **'Product removed from wishlist'**
  String get productRemovedFromWishlist;

  /// No description provided for @productAlreadyOnWishlist.
  ///
  /// In en, this message translates to:
  /// **'Product already on wishlist'**
  String get productAlreadyOnWishlist;

  /// No description provided for @recentlyViewed.
  ///
  /// In en, this message translates to:
  /// **'Recently Viewed'**
  String get recentlyViewed;

  /// No description provided for @verify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verify;

  /// No description provided for @trackOrder.
  ///
  /// In en, this message translates to:
  /// **'Track Order'**
  String get trackOrder;

  /// No description provided for @track.
  ///
  /// In en, this message translates to:
  /// **'Track'**
  String get track;

  /// No description provided for @time.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get time;

  /// No description provided for @orderStatus.
  ///
  /// In en, this message translates to:
  /// **'Order Status'**
  String get orderStatus;

  /// No description provided for @paymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Payment Method'**
  String get paymentMethod;

  /// No description provided for @shippingStatus.
  ///
  /// In en, this message translates to:
  /// **'Shipping Status'**
  String get shippingStatus;

  /// No description provided for @pendingConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Pending Confirmation'**
  String get pendingConfirmation;

  /// No description provided for @trackAnotherOrder.
  ///
  /// In en, this message translates to:
  /// **'Track another order'**
  String get trackAnotherOrder;

  /// No description provided for @postTitle.
  ///
  /// In en, this message translates to:
  /// **'Post Title'**
  String get postTitle;

  /// No description provided for @postThumbnail.
  ///
  /// In en, this message translates to:
  /// **'Post Thumbnail'**
  String get postThumbnail;

  /// No description provided for @payWithGiftCard.
  ///
  /// In en, this message translates to:
  /// **'Pay with gift card'**
  String get payWithGiftCard;

  /// No description provided for @zipPostCode2.
  ///
  /// In en, this message translates to:
  /// **'Zip / Post Code'**
  String get zipPostCode2;

  /// No description provided for @warehouseWise.
  ///
  /// In en, this message translates to:
  /// **'Warehouse Wise'**
  String get warehouseWise;

  /// No description provided for @paymentReceiver.
  ///
  /// In en, this message translates to:
  /// **'Payment Receiver'**
  String get paymentReceiver;

  /// No description provided for @sMSTemplate.
  ///
  /// In en, this message translates to:
  /// **'SMS Template'**
  String get sMSTemplate;

  /// No description provided for @addTemplate.
  ///
  /// In en, this message translates to:
  /// **'Add Template'**
  String get addTemplate;

  /// No description provided for @sMSTemplateList.
  ///
  /// In en, this message translates to:
  /// **'SMS Template List'**
  String get sMSTemplateList;

  /// No description provided for @content.
  ///
  /// In en, this message translates to:
  /// **'Content'**
  String get content;

  /// No description provided for @updateTemplate.
  ///
  /// In en, this message translates to:
  /// **'Update Template'**
  String get updateTemplate;

  /// No description provided for @sendSMSAfterSale.
  ///
  /// In en, this message translates to:
  /// **'Send SMS After Sale'**
  String get sendSMSAfterSale;

  /// No description provided for @defaultSMSSale.
  ///
  /// In en, this message translates to:
  /// **'Default SMS Sale'**
  String get defaultSMSSale;

  /// No description provided for @defaultSMSECommerce.
  ///
  /// In en, this message translates to:
  /// **'Default SMS E-Commerce'**
  String get defaultSMSECommerce;

  /// No description provided for @defaultOnline.
  ///
  /// In en, this message translates to:
  /// **'Default Online'**
  String get defaultOnline;

  /// No description provided for @topUp.
  ///
  /// In en, this message translates to:
  /// **'Top Up'**
  String get topUp;

  /// No description provided for @couponName.
  ///
  /// In en, this message translates to:
  /// **'Coupon Name'**
  String get couponName;

  /// No description provided for @emailSent.
  ///
  /// In en, this message translates to:
  /// **'Email Sent'**
  String get emailSent;

  /// No description provided for @status2.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status2;

  /// No description provided for @wholesalePrice.
  ///
  /// In en, this message translates to:
  /// **'Wholesale Price'**
  String get wholesalePrice;

  /// No description provided for @priceOption.
  ///
  /// In en, this message translates to:
  /// **'Price Option'**
  String get priceOption;

  /// No description provided for @productTags.
  ///
  /// In en, this message translates to:
  /// **'Product Tags'**
  String get productTags;

  /// No description provided for @selectedItems.
  ///
  /// In en, this message translates to:
  /// **'Selected Items'**
  String get selectedItems;

  /// No description provided for @relatedProducts.
  ///
  /// In en, this message translates to:
  /// **'Related Products'**
  String get relatedProducts;

  /// No description provided for @productS2.
  ///
  /// In en, this message translates to:
  /// **'product(s)'**
  String get productS2;

  /// No description provided for @trackInventory.
  ///
  /// In en, this message translates to:
  /// **'Track Inventory'**
  String get trackInventory;

  /// No description provided for @registerMeAsAUser.
  ///
  /// In en, this message translates to:
  /// **'Register me as a user'**
  String get registerMeAsAUser;

  /// No description provided for @verifyClose.
  ///
  /// In en, this message translates to:
  /// **'Verify & Close'**
  String get verifyClose;

  /// No description provided for @enableGiftCardPaymentOnCheckoutPage.
  ///
  /// In en, this message translates to:
  /// **'Enable Gift Card payment on checkout page'**
  String get enableGiftCardPaymentOnCheckoutPage;

  /// No description provided for @themeColor.
  ///
  /// In en, this message translates to:
  /// **'Theme Color'**
  String get themeColor;

  /// No description provided for @productCategory2.
  ///
  /// In en, this message translates to:
  /// **'Product Category'**
  String get productCategory2;

  /// No description provided for @productCollection2.
  ///
  /// In en, this message translates to:
  /// **'Product Collection'**
  String get productCollection2;

  /// No description provided for @enterGiftCardNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter gift card number'**
  String get enterGiftCardNumber;

  /// No description provided for @pageSaved.
  ///
  /// In en, this message translates to:
  /// **'Page saved'**
  String get pageSaved;

  /// No description provided for @widgetSaved.
  ///
  /// In en, this message translates to:
  /// **'Widget saved'**
  String get widgetSaved;

  /// No description provided for @template.
  ///
  /// In en, this message translates to:
  /// **'Template'**
  String get template;

  /// No description provided for @threeColumnBanner.
  ///
  /// In en, this message translates to:
  /// **'Three Column Banner'**
  String get threeColumnBanner;

  /// No description provided for @bannerImage.
  ///
  /// In en, this message translates to:
  /// **'Banner Image'**
  String get bannerImage;

  /// No description provided for @income.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get income;

  /// No description provided for @incomeCategory.
  ///
  /// In en, this message translates to:
  /// **'Income Category'**
  String get incomeCategory;

  /// No description provided for @incomeList.
  ///
  /// In en, this message translates to:
  /// **'Income List'**
  String get incomeList;

  /// No description provided for @addIncome.
  ///
  /// In en, this message translates to:
  /// **'Add Income'**
  String get addIncome;

  /// No description provided for @addIncomeCategory.
  ///
  /// In en, this message translates to:
  /// **'Add Income Category'**
  String get addIncomeCategory;

  /// No description provided for @updateIncomeCategory.
  ///
  /// In en, this message translates to:
  /// **'Update Income Category'**
  String get updateIncomeCategory;

  /// No description provided for @packingSlipToManageOrdersSales.
  ///
  /// In en, this message translates to:
  /// **'Packing Slip to manage orders/sales'**
  String get packingSlipToManageOrdersSales;

  /// No description provided for @enable.
  ///
  /// In en, this message translates to:
  /// **'Enable'**
  String get enable;

  /// No description provided for @disable.
  ///
  /// In en, this message translates to:
  /// **'Disable'**
  String get disable;

  /// No description provided for @createPackingSlip.
  ///
  /// In en, this message translates to:
  /// **'Create Packing Slip'**
  String get createPackingSlip;

  /// No description provided for @packed.
  ///
  /// In en, this message translates to:
  /// **'Packed'**
  String get packed;

  /// No description provided for @processing.
  ///
  /// In en, this message translates to:
  /// **'Processing'**
  String get processing;

  /// No description provided for @packingSlipList.
  ///
  /// In en, this message translates to:
  /// **'Packing Slip List'**
  String get packingSlipList;

  /// No description provided for @packingSlipReference.
  ///
  /// In en, this message translates to:
  /// **'Packing Slip Reference'**
  String get packingSlipReference;

  /// No description provided for @challanList.
  ///
  /// In en, this message translates to:
  /// **'Challan List'**
  String get challanList;

  /// No description provided for @challanReport.
  ///
  /// In en, this message translates to:
  /// **'Challan Report'**
  String get challanReport;

  /// No description provided for @packingSlipChallan.
  ///
  /// In en, this message translates to:
  /// **'Packing Slip & Challan'**
  String get packingSlipChallan;

  /// No description provided for @filterProducts.
  ///
  /// In en, this message translates to:
  /// **'Filter Products'**
  String get filterProducts;

  /// No description provided for @expiryDurationType.
  ///
  /// In en, this message translates to:
  /// **'Expiry Duration Type'**
  String get expiryDurationType;

  /// No description provided for @expiryValue.
  ///
  /// In en, this message translates to:
  /// **'Expiry Value'**
  String get expiryValue;

  /// No description provided for @billerReport.
  ///
  /// In en, this message translates to:
  /// **'Biller Report'**
  String get billerReport;

  /// No description provided for @chooseBiller.
  ///
  /// In en, this message translates to:
  /// **'Choose Biller'**
  String get chooseBiller;

  /// No description provided for @thermalInvoiceSize.
  ///
  /// In en, this message translates to:
  /// **'Thermal Invoice Size'**
  String get thermalInvoiceSize;

  /// No description provided for @invoiceOption.
  ///
  /// In en, this message translates to:
  /// **'Invoice Option'**
  String get invoiceOption;

  /// No description provided for @k80mm.
  ///
  /// In en, this message translates to:
  /// **'80mm'**
  String get k80mm;

  /// No description provided for @k58mm.
  ///
  /// In en, this message translates to:
  /// **'58mm'**
  String get k58mm;

  /// No description provided for @saleSuccessfullyAddedToDraft.
  ///
  /// In en, this message translates to:
  /// **'Sale successfully added to draft'**
  String get saleSuccessfullyAddedToDraft;

  /// No description provided for @barcodeSettings.
  ///
  /// In en, this message translates to:
  /// **'Barcode Settings'**
  String get barcodeSettings;

  /// No description provided for @addBarcodeStickerSetting.
  ///
  /// In en, this message translates to:
  /// **'Add barcode sticker setting'**
  String get addBarcodeStickerSetting;

  /// No description provided for @editBarcodeStickerSetting.
  ///
  /// In en, this message translates to:
  /// **'Edit Barcode Sticker Setting'**
  String get editBarcodeStickerSetting;

  /// No description provided for @stickerSheetSettingName.
  ///
  /// In en, this message translates to:
  /// **'Sticker Sheet setting Name'**
  String get stickerSheetSettingName;

  /// No description provided for @stickerSheetSettingDescription.
  ///
  /// In en, this message translates to:
  /// **'Sticker Sheet setting Description'**
  String get stickerSheetSettingDescription;

  /// No description provided for @continuousFeedOrRolls.
  ///
  /// In en, this message translates to:
  /// **'Continuous feed or rolls'**
  String get continuousFeedOrRolls;

  /// No description provided for @inInches.
  ///
  /// In en, this message translates to:
  /// **'In Inches'**
  String get inInches;

  /// No description provided for @additionalTopMargin.
  ///
  /// In en, this message translates to:
  /// **'Additional top margin'**
  String get additionalTopMargin;

  /// No description provided for @additionalLeftMargin.
  ///
  /// In en, this message translates to:
  /// **'Additional left margin'**
  String get additionalLeftMargin;

  /// No description provided for @widthOfSticker.
  ///
  /// In en, this message translates to:
  /// **'Width of sticker'**
  String get widthOfSticker;

  /// No description provided for @heightOfSticker.
  ///
  /// In en, this message translates to:
  /// **'Height of sticker'**
  String get heightOfSticker;

  /// No description provided for @paperWidth.
  ///
  /// In en, this message translates to:
  /// **'Paper width'**
  String get paperWidth;

  /// No description provided for @paperHeight.
  ///
  /// In en, this message translates to:
  /// **'Paper height'**
  String get paperHeight;

  /// No description provided for @stickersInOneRow.
  ///
  /// In en, this message translates to:
  /// **'Stickers in one row'**
  String get stickersInOneRow;

  /// No description provided for @distanceBetweenTwoRows.
  ///
  /// In en, this message translates to:
  /// **'Distance between two rows'**
  String get distanceBetweenTwoRows;

  /// No description provided for @distanceBetweenTwoColumns.
  ///
  /// In en, this message translates to:
  /// **'Distance between two columns'**
  String get distanceBetweenTwoColumns;

  /// No description provided for @noOfStickersPerSheet.
  ///
  /// In en, this message translates to:
  /// **'No. of Stickers per sheet'**
  String get noOfStickersPerSheet;

  /// No description provided for @setAsDefault.
  ///
  /// In en, this message translates to:
  /// **'Set as default'**
  String get setAsDefault;

  /// No description provided for @addNewSetting.
  ///
  /// In en, this message translates to:
  /// **'Add New Setting'**
  String get addNewSetting;

  /// No description provided for @printLabels.
  ///
  /// In en, this message translates to:
  /// **'Print Labels'**
  String get printLabels;

  /// No description provided for @informationOnLabel.
  ///
  /// In en, this message translates to:
  /// **'Information on Label'**
  String get informationOnLabel;

  /// No description provided for @addProduction.
  ///
  /// In en, this message translates to:
  /// **'Add Production'**
  String get addProduction;

  /// No description provided for @productionList.
  ///
  /// In en, this message translates to:
  /// **'Production List'**
  String get productionList;

  /// No description provided for @expiredDate.
  ///
  /// In en, this message translates to:
  /// **'Expired Date'**
  String get expiredDate;

  /// No description provided for @manufacturing.
  ///
  /// In en, this message translates to:
  /// **'Manufacturing'**
  String get manufacturing;

  /// No description provided for @totalTax.
  ///
  /// In en, this message translates to:
  /// **'Total Tax'**
  String get totalTax;

  /// No description provided for @productionDetails.
  ///
  /// In en, this message translates to:
  /// **'Production Details'**
  String get productionDetails;

  /// No description provided for @addCustomSize.
  ///
  /// In en, this message translates to:
  /// **'Add Custom Size'**
  String get addCustomSize;

  /// No description provided for @rTL.
  ///
  /// In en, this message translates to:
  /// **'RTL'**
  String get rTL;

  /// No description provided for @lTR.
  ///
  /// In en, this message translates to:
  /// **'LTR'**
  String get lTR;

  /// No description provided for @rTLLayout2.
  ///
  /// In en, this message translates to:
  /// **'RTL layout'**
  String get rTLLayout2;

  /// No description provided for @showSearchResultsIn.
  ///
  /// In en, this message translates to:
  /// **'Show search results in'**
  String get showSearchResultsIn;

  /// No description provided for @fullPage.
  ///
  /// In en, this message translates to:
  /// **'Full Page'**
  String get fullPage;

  /// No description provided for @dropdown.
  ///
  /// In en, this message translates to:
  /// **'Dropdown'**
  String get dropdown;

  /// No description provided for @stockWorthPriceCost2.
  ///
  /// In en, this message translates to:
  /// **'Stock Worth (Price/Cost)'**
  String get stockWorthPriceCost2;

  /// No description provided for @saving.
  ///
  /// In en, this message translates to:
  /// **'Saving'**
  String get saving;

  /// No description provided for @multiplePayment.
  ///
  /// In en, this message translates to:
  /// **'Multiple Payment'**
  String get multiplePayment;

  /// No description provided for @finalizeSaleMultiplePayment.
  ///
  /// In en, this message translates to:
  /// **'Finalize Sale(Multiple Payment)'**
  String get finalizeSaleMultiplePayment;

  /// No description provided for @cashReceived.
  ///
  /// In en, this message translates to:
  /// **'Cash Received'**
  String get cashReceived;

  /// No description provided for @addMorePayment.
  ///
  /// In en, this message translates to:
  /// **'Add More Payment'**
  String get addMorePayment;

  /// No description provided for @received.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get received;

  /// No description provided for @productionStatus.
  ///
  /// In en, this message translates to:
  /// **'Production Status'**
  String get productionStatus;

  /// No description provided for @return2.
  ///
  /// In en, this message translates to:
  /// **'Return'**
  String get return2;

  /// No description provided for @product2.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get product2;

  /// No description provided for @profit2.
  ///
  /// In en, this message translates to:
  /// **'Profit'**
  String get profit2;

  /// No description provided for @purchasedItems.
  ///
  /// In en, this message translates to:
  /// **'Purchased Items'**
  String get purchasedItems;

  /// No description provided for @searchByNameOrID.
  ///
  /// In en, this message translates to:
  /// **'Search by name or ID'**
  String get searchByNameOrID;

  /// No description provided for @hold.
  ///
  /// In en, this message translates to:
  /// **'Hold'**
  String get hold;

  /// No description provided for @profile2.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile2;

  /// No description provided for @dashboard2.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboard2;

  /// No description provided for @employees.
  ///
  /// In en, this message translates to:
  /// **'Employees'**
  String get employees;

  /// No description provided for @award.
  ///
  /// In en, this message translates to:
  /// **'Award'**
  String get award;

  /// No description provided for @travel.
  ///
  /// In en, this message translates to:
  /// **'Travel'**
  String get travel;

  /// No description provided for @resignations.
  ///
  /// In en, this message translates to:
  /// **'Resignations'**
  String get resignations;

  /// No description provided for @complaints.
  ///
  /// In en, this message translates to:
  /// **'Complaints'**
  String get complaints;

  /// No description provided for @warnings.
  ///
  /// In en, this message translates to:
  /// **'Warnings'**
  String get warnings;

  /// No description provided for @terminations.
  ///
  /// In en, this message translates to:
  /// **'Terminations'**
  String get terminations;

  /// No description provided for @organization.
  ///
  /// In en, this message translates to:
  /// **'Organization'**
  String get organization;

  /// No description provided for @company.
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get company;

  /// No description provided for @designation.
  ///
  /// In en, this message translates to:
  /// **'Designation'**
  String get designation;

  /// No description provided for @announcements.
  ///
  /// In en, this message translates to:
  /// **'Announcements'**
  String get announcements;

  /// No description provided for @timesheets.
  ///
  /// In en, this message translates to:
  /// **'Timesheets'**
  String get timesheets;

  /// No description provided for @attendances.
  ///
  /// In en, this message translates to:
  /// **'Attendances'**
  String get attendances;

  /// No description provided for @recruitment.
  ///
  /// In en, this message translates to:
  /// **'Recruitment'**
  String get recruitment;

  /// No description provided for @training.
  ///
  /// In en, this message translates to:
  /// **'Training'**
  String get training;

  /// No description provided for @trainers.
  ///
  /// In en, this message translates to:
  /// **'Trainers'**
  String get trainers;

  /// No description provided for @events.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get events;

  /// No description provided for @meetings.
  ///
  /// In en, this message translates to:
  /// **'Meetings'**
  String get meetings;

  /// No description provided for @finance.
  ///
  /// In en, this message translates to:
  /// **'Finance'**
  String get finance;

  /// No description provided for @dear.
  ///
  /// In en, this message translates to:
  /// **'Dear'**
  String get dear;

  /// No description provided for @thankYouForYourPurchaseYourInvoiceNumberIs.
  ///
  /// In en, this message translates to:
  /// **'Thank you for your purchase! Your invoice number is'**
  String get thankYouForYourPurchaseYourInvoiceNumberIs;

  /// No description provided for @ifYouHaveAnyQuestionsOrConcernsPleaseDonTHesitateToReachOutToUsWeAreHereToHelp.
  ///
  /// In en, this message translates to:
  /// **'If you have any questions or concerns, please don\'t hesitate to reach out to us. We are here to help!'**
  String
      get ifYouHaveAnyQuestionsOrConcernsPleaseDonTHesitateToReachOutToUsWeAreHereToHelp;

  /// No description provided for @bestRegards.
  ///
  /// In en, this message translates to:
  /// **'Best regards'**
  String get bestRegards;

  /// No description provided for @whatsappNotification.
  ///
  /// In en, this message translates to:
  /// **'Whatsapp Notification'**
  String get whatsappNotification;

  /// No description provided for @addMorePaymentOption.
  ///
  /// In en, this message translates to:
  /// **'Add More Payment Option'**
  String get addMorePaymentOption;

  /// No description provided for @typeDateOrQuotationReference.
  ///
  /// In en, this message translates to:
  /// **'Type date or quotation reference...'**
  String get typeDateOrQuotationReference;

  /// No description provided for @forDigitalProductSaleUnitWillBeNA2.
  ///
  /// In en, this message translates to:
  /// **'For Digital product sale_unit will be n/a'**
  String get forDigitalProductSaleUnitWillBeNA2;

  /// No description provided for @saleReferenceNo.
  ///
  /// In en, this message translates to:
  /// **'Sale Reference No.'**
  String get saleReferenceNo;

  /// No description provided for @myTransactions.
  ///
  /// In en, this message translates to:
  /// **'My Transactions'**
  String get myTransactions;

  /// No description provided for @onePointIsEquivalentTo2.
  ///
  /// In en, this message translates to:
  /// **'One Point is Equivalent to:'**
  String get onePointIsEquivalentTo2;

  /// No description provided for @updateIncome.
  ///
  /// In en, this message translates to:
  /// **'Update Income'**
  String get updateIncome;

  /// No description provided for @onlyUseForSelectMultiSelectCheckboxRadioButtonTypesPopulateTheFieldBySeparatingTheOptionsByComaEqAppleOrangeBanana.
  ///
  /// In en, this message translates to:
  /// **'Only use for Select, Multi Select, Checkbox, Radio Button types. Populate the field by separating the options by coma. eq. apple,orange,banana'**
  String
      get onlyUseForSelectMultiSelectCheckboxRadioButtonTypesPopulateTheFieldBySeparatingTheOptionsByComaEqAppleOrangeBanana;

  /// No description provided for @exclusivePoductPriceActualProductPriceTaxInclusiveActualProductPriceProductPriceTax2.
  ///
  /// In en, this message translates to:
  /// **'Exclusive: Poduct price = Actual product price + Tax. Inclusive: Actual product price = Product price - Tax'**
  String
      get exclusivePoductPriceActualProductPriceTaxInclusiveActualProductPriceProductPriceTax2;

  /// No description provided for @fAQ.
  ///
  /// In en, this message translates to:
  /// **'FAQ'**
  String get fAQ;

  /// No description provided for @pricing.
  ///
  /// In en, this message translates to:
  /// **'Pricing'**
  String get pricing;

  /// No description provided for @contact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get contact;

  /// No description provided for @tryNow.
  ///
  /// In en, this message translates to:
  /// **'Try Now'**
  String get tryNow;

  /// No description provided for @allRightsReserved.
  ///
  /// In en, this message translates to:
  /// **'All rights reserved'**
  String get allRightsReserved;

  /// No description provided for @openGraphTitle2.
  ///
  /// In en, this message translates to:
  /// **'Open graph Title'**
  String get openGraphTitle2;

  /// No description provided for @areYouSureYouWantToDelete.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete?'**
  String get areYouSureYouWantToDelete;

  /// No description provided for @addCustomDomain.
  ///
  /// In en, this message translates to:
  /// **'Add Custom Domain'**
  String get addCustomDomain;

  /// No description provided for @customDomain.
  ///
  /// In en, this message translates to:
  /// **'Custom Domain'**
  String get customDomain;

  /// No description provided for @name2.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name2;

  /// No description provided for @dedicatedIP.
  ///
  /// In en, this message translates to:
  /// **'Dedicated IP'**
  String get dedicatedIP;

  /// No description provided for @disableFrontendSignup.
  ///
  /// In en, this message translates to:
  /// **'Disable frontend signup'**
  String get disableFrontendSignup;

  /// No description provided for @ifYouPurchaseDedicatedIPFromYourHostingServiceProviderPutItDownHereByDoingThisYourClientWillBeAbleToSetCustomDomain.
  ///
  /// In en, this message translates to:
  /// **'If you purchase dedicated IP from your hosting service provider put it down here. By doing this your client will be able to set custom domain.'**
  String
      get ifYouPurchaseDedicatedIPFromYourHostingServiceProviderPutItDownHereByDoingThisYourClientWillBeAbleToSetCustomDomain;

  /// No description provided for @pricingPlans.
  ///
  /// In en, this message translates to:
  /// **'Pricing Plans'**
  String get pricingPlans;

  /// No description provided for @monthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get monthly;

  /// No description provided for @yearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get yearly;

  /// No description provided for @plan.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get plan;

  /// No description provided for @clickHereForDetails.
  ///
  /// In en, this message translates to:
  /// **'Click here for details'**
  String get clickHereForDetails;

  /// No description provided for @settingUpDedicatedIP.
  ///
  /// In en, this message translates to:
  /// **'Setting up Dedicated IP'**
  String get settingUpDedicatedIP;

  /// No description provided for @businessName2.
  ///
  /// In en, this message translates to:
  /// **'Business name'**
  String get businessName2;

  /// No description provided for @text2.
  ///
  /// In en, this message translates to:
  /// **'text'**
  String get text2;

  /// No description provided for @backupClientDB.
  ///
  /// In en, this message translates to:
  /// **'Backup Client DB'**
  String get backupClientDB;

  /// No description provided for @receivedAmount.
  ///
  /// In en, this message translates to:
  /// **'Received Amount'**
  String get receivedAmount;

  /// No description provided for @contactUs.
  ///
  /// In en, this message translates to:
  /// **'Contact Us'**
  String get contactUs;

  /// No description provided for @connectWithUs.
  ///
  /// In en, this message translates to:
  /// **'Connect with Us'**
  String get connectWithUs;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match!'**
  String get passwordsDoNotMatch;

  /// No description provided for @lastLoginAt.
  ///
  /// In en, this message translates to:
  /// **'Last Login at'**
  String get lastLoginAt;

  /// No description provided for @free.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get free;

  /// No description provided for @frontend.
  ///
  /// In en, this message translates to:
  /// **'Frontend'**
  String get frontend;

  /// No description provided for @batches.
  ///
  /// In en, this message translates to:
  /// **'Batches'**
  String get batches;

  /// No description provided for @tenantCoupons.
  ///
  /// In en, this message translates to:
  /// **'Tenant Coupons'**
  String get tenantCoupons;

  /// No description provided for @marketplace.
  ///
  /// In en, this message translates to:
  /// **'Marketplace'**
  String get marketplace;

  /// No description provided for @subcategories.
  ///
  /// In en, this message translates to:
  /// **'Subcategories'**
  String get subcategories;

  /// No description provided for @distributors.
  ///
  /// In en, this message translates to:
  /// **'Distributors'**
  String get distributors;

  /// No description provided for @orders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get orders;

  /// No description provided for @supportPortal.
  ///
  /// In en, this message translates to:
  /// **'Support Portal'**
  String get supportPortal;

  /// No description provided for @mails.
  ///
  /// In en, this message translates to:
  /// **'Mails'**
  String get mails;

  /// No description provided for @helpCenter.
  ///
  /// In en, this message translates to:
  /// **'Help Center'**
  String get helpCenter;

  /// No description provided for @helpCenterMyTickets.
  ///
  /// In en, this message translates to:
  /// **'My Tickets'**
  String get helpCenterMyTickets;

  /// No description provided for @helpCenterCreateTicket.
  ///
  /// In en, this message translates to:
  /// **'Create Ticket'**
  String get helpCenterCreateTicket;

  /// No description provided for @helpCenterSearchArticles.
  ///
  /// In en, this message translates to:
  /// **'Search articles...'**
  String get helpCenterSearchArticles;

  /// No description provided for @helpCenterNoArticlesAvailable.
  ///
  /// In en, this message translates to:
  /// **'No help articles available at the moment.'**
  String get helpCenterNoArticlesAvailable;

  /// No description provided for @helpCenterCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get helpCenterCategory;

  /// No description provided for @helpCenterSection.
  ///
  /// In en, this message translates to:
  /// **'Section'**
  String get helpCenterSection;

  /// No description provided for @helpCenterArticle.
  ///
  /// In en, this message translates to:
  /// **'Article'**
  String get helpCenterArticle;

  /// No description provided for @createSupportTicket.
  ///
  /// In en, this message translates to:
  /// **'Create Support Ticket'**
  String get createSupportTicket;

  /// No description provided for @ticketNumber.
  ///
  /// In en, this message translates to:
  /// **'Ticket #{id}'**
  String ticketNumber(String id);

  /// No description provided for @debugConsole.
  ///
  /// In en, this message translates to:
  /// **'Debug Console'**
  String get debugConsole;

  /// No description provided for @walletOverview.
  ///
  /// In en, this message translates to:
  /// **'Wallet Overview'**
  String get walletOverview;

  /// No description provided for @walletTransactions.
  ///
  /// In en, this message translates to:
  /// **'Wallet Transactions'**
  String get walletTransactions;

  /// No description provided for @invoicePosSettings.
  ///
  /// In en, this message translates to:
  /// **'Invoice & POS Settings'**
  String get invoicePosSettings;

  /// No description provided for @walletFailedToLoad.
  ///
  /// In en, this message translates to:
  /// **'Failed to load wallet'**
  String get walletFailedToLoad;

  /// No description provided for @walletFailedToLoadOverview.
  ///
  /// In en, this message translates to:
  /// **'Failed to load wallet overview'**
  String get walletFailedToLoadOverview;

  /// No description provided for @walletNetworkError.
  ///
  /// In en, this message translates to:
  /// **'Network error'**
  String get walletNetworkError;

  /// No description provided for @walletUnableOpenFundBusiness.
  ///
  /// In en, this message translates to:
  /// **'Unable to open Fund My Business. Please try again.'**
  String get walletUnableOpenFundBusiness;

  /// No description provided for @walletRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get walletRetry;

  /// No description provided for @walletFundMyBusiness.
  ///
  /// In en, this message translates to:
  /// **'Fund My Business'**
  String get walletFundMyBusiness;

  /// No description provided for @walletAddBalance.
  ///
  /// In en, this message translates to:
  /// **'Add Balance'**
  String get walletAddBalance;

  /// No description provided for @walletInfoBanner.
  ///
  /// In en, this message translates to:
  /// **'Top-ups clear in 24-48 hours for digital products. Store Credit is available immediately for other Tillmate purchases.'**
  String get walletInfoBanner;

  /// No description provided for @walletAvailableStoreCredits.
  ///
  /// In en, this message translates to:
  /// **'Available Store Credits'**
  String get walletAvailableStoreCredits;

  /// No description provided for @walletDigitalProductSpendLimit.
  ///
  /// In en, this message translates to:
  /// **'Digital Product Spend Limit'**
  String get walletDigitalProductSpendLimit;

  /// No description provided for @walletClearing24To48Hours.
  ///
  /// In en, this message translates to:
  /// **'Clearing (24-48 hours)'**
  String get walletClearing24To48Hours;

  /// No description provided for @walletReservedBalance.
  ///
  /// In en, this message translates to:
  /// **'Reserved Balance'**
  String get walletReservedBalance;

  /// No description provided for @walletFundingRequestSummary.
  ///
  /// In en, this message translates to:
  /// **'Funding Request Summary'**
  String get walletFundingRequestSummary;

  /// No description provided for @walletRequestSent.
  ///
  /// In en, this message translates to:
  /// **'Request Sent'**
  String get walletRequestSent;

  /// No description provided for @walletRecentTransactions.
  ///
  /// In en, this message translates to:
  /// **'Recent Transactions'**
  String get walletRecentTransactions;

  /// No description provided for @walletSeeWalletTransactions.
  ///
  /// In en, this message translates to:
  /// **'See Wallet Transactions'**
  String get walletSeeWalletTransactions;

  /// No description provided for @walletNoRecentTransactions.
  ///
  /// In en, this message translates to:
  /// **'No recent transactions'**
  String get walletNoRecentTransactions;

  /// No description provided for @walletTopUp.
  ///
  /// In en, this message translates to:
  /// **'Wallet Top-up'**
  String get walletTopUp;

  /// No description provided for @walletUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get walletUnknown;

  /// No description provided for @walletNoTransactionsFound.
  ///
  /// In en, this message translates to:
  /// **'No transactions found'**
  String get walletNoTransactionsFound;

  /// No description provided for @walletNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'N/A'**
  String get walletNotAvailable;

  /// No description provided for @walletTransactionCount.
  ///
  /// In en, this message translates to:
  /// **'{count} transactions'**
  String walletTransactionCount(String count);

  /// No description provided for @invoicePosSettingsDescription.
  ///
  /// In en, this message translates to:
  /// **'Configure invoice templates and POS defaults.'**
  String get invoicePosSettingsDescription;

  /// No description provided for @invoiceTemplates.
  ///
  /// In en, this message translates to:
  /// **'Invoice Templates'**
  String get invoiceTemplates;

  /// No description provided for @invoiceTemplatesDescription.
  ///
  /// In en, this message translates to:
  /// **'Templates used for printing invoices'**
  String get invoiceTemplatesDescription;

  /// No description provided for @noInvoiceTemplatesYet.
  ///
  /// In en, this message translates to:
  /// **'No invoice templates yet.'**
  String get noInvoiceTemplatesYet;

  /// No description provided for @posSettings.
  ///
  /// In en, this message translates to:
  /// **'POS Settings'**
  String get posSettings;

  /// No description provided for @posSettingsDescription.
  ///
  /// In en, this message translates to:
  /// **'Default customer, warehouse, biller and payment options'**
  String get posSettingsDescription;

  /// No description provided for @permissionsForRole.
  ///
  /// In en, this message translates to:
  /// **'Permissions: {roleName}'**
  String permissionsForRole(String roleName);

  /// No description provided for @wholesale.
  ///
  /// In en, this message translates to:
  /// **'Wholesale'**
  String get wholesale;

  /// No description provided for @shoppingCart.
  ///
  /// In en, this message translates to:
  /// **'Shopping Cart'**
  String get shoppingCart;

  /// No description provided for @checkout.
  ///
  /// In en, this message translates to:
  /// **'Checkout'**
  String get checkout;

  /// No description provided for @receipt.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get receipt;

  /// No description provided for @mENU.
  ///
  /// In en, this message translates to:
  /// **'MENU'**
  String get mENU;

  /// No description provided for @oVERVIEW.
  ///
  /// In en, this message translates to:
  /// **'OVERVIEW'**
  String get oVERVIEW;

  /// No description provided for @departments.
  ///
  /// In en, this message translates to:
  /// **'Departments'**
  String get departments;

  /// No description provided for @menu2.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get menu2;

  /// No description provided for @posDigitalItems.
  ///
  /// In en, this message translates to:
  /// **'Digital Items'**
  String get posDigitalItems;

  /// No description provided for @posMobileTopups.
  ///
  /// In en, this message translates to:
  /// **'Mobile Topups'**
  String get posMobileTopups;

  /// No description provided for @posSearchMobileTopupsHint.
  ///
  /// In en, this message translates to:
  /// **'Search mobile topups...'**
  String get posSearchMobileTopupsHint;

  /// No description provided for @posNoProductsFound.
  ///
  /// In en, this message translates to:
  /// **'No products found'**
  String get posNoProductsFound;

  /// No description provided for @posCartIsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Cart is empty'**
  String get posCartIsEmpty;

  /// No description provided for @posAddProductsToGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Add products to get started'**
  String get posAddProductsToGetStarted;

  /// No description provided for @posFindingProduct.
  ///
  /// In en, this message translates to:
  /// **'Finding product...'**
  String get posFindingProduct;

  /// No description provided for @posOrderNumber.
  ///
  /// In en, this message translates to:
  /// **'Order #{orderNumber}'**
  String posOrderNumber(String orderNumber);

  /// No description provided for @posAddMarkup.
  ///
  /// In en, this message translates to:
  /// **'Add Markup'**
  String get posAddMarkup;

  /// No description provided for @posMarkupAmount.
  ///
  /// In en, this message translates to:
  /// **'Markup: {amount}'**
  String posMarkupAmount(String amount);

  /// No description provided for @posPlusMarkupAmount.
  ///
  /// In en, this message translates to:
  /// **'+ {amount} markup'**
  String posPlusMarkupAmount(String amount);

  /// No description provided for @posUnknownProduct.
  ///
  /// In en, this message translates to:
  /// **'Unknown Product'**
  String get posUnknownProduct;

  /// No description provided for @posEnterReferenceOptional.
  ///
  /// In en, this message translates to:
  /// **'Enter reference (optional)...'**
  String get posEnterReferenceOptional;

  /// No description provided for @posQrPaymentUnavailable.
  ///
  /// In en, this message translates to:
  /// **'QR Payment is not available. Please configure Powertranz in General Settings.'**
  String get posQrPaymentUnavailable;

  /// No description provided for @posCancelTransactionConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to cancel this transaction?'**
  String get posCancelTransactionConfirm;

  /// No description provided for @posTransactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get posTransactions;

  /// No description provided for @posRegister.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get posRegister;

  /// No description provided for @posLastReceipt.
  ///
  /// In en, this message translates to:
  /// **'Last Receipt'**
  String get posLastReceipt;

  /// No description provided for @posWallet.
  ///
  /// In en, this message translates to:
  /// **'Wallet'**
  String get posWallet;

  /// No description provided for @posCreditSale.
  ///
  /// In en, this message translates to:
  /// **'Credit Sale'**
  String get posCreditSale;

  /// No description provided for @posItemList.
  ///
  /// In en, this message translates to:
  /// **'Item list'**
  String get posItemList;

  /// No description provided for @posSearchByNameOrCode.
  ///
  /// In en, this message translates to:
  /// **'Search by name or code'**
  String get posSearchByNameOrCode;

  /// No description provided for @posLoadingMobileTopups.
  ///
  /// In en, this message translates to:
  /// **'Loading mobile topups...'**
  String get posLoadingMobileTopups;

  /// No description provided for @posStartTypingToSeeResults.
  ///
  /// In en, this message translates to:
  /// **'Start typing to see results'**
  String get posStartTypingToSeeResults;

  /// No description provided for @posSearchForMobileTopups.
  ///
  /// In en, this message translates to:
  /// **'Search for mobile topups'**
  String get posSearchForMobileTopups;

  /// No description provided for @posNoMatchesAvailable.
  ///
  /// In en, this message translates to:
  /// **'No available'**
  String get posNoMatchesAvailable;

  /// No description provided for @posTryDifferentSearch.
  ///
  /// In en, this message translates to:
  /// **'Try a different search term'**
  String get posTryDifferentSearch;

  /// No description provided for @posAuthenticationError.
  ///
  /// In en, this message translates to:
  /// **'Authentication error. Please re-configure the app and login again.'**
  String get posAuthenticationError;

  /// No description provided for @posDigitalItemsProcessedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Digital items processed successfully!'**
  String get posDigitalItemsProcessedSuccess;

  /// No description provided for @posPaymentFailed.
  ///
  /// In en, this message translates to:
  /// **'Payment failed: {error}'**
  String posPaymentFailed(String error);

  /// No description provided for @posCustomerSelectorComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Customer selector coming soon'**
  String get posCustomerSelectorComingSoon;

  /// No description provided for @posNoRecentReceipt.
  ///
  /// In en, this message translates to:
  /// **'No recent receipt found'**
  String get posNoRecentReceipt;

  /// No description provided for @posFailedPrintLastReceipt.
  ///
  /// In en, this message translates to:
  /// **'Failed to print last receipt: {error}'**
  String posFailedPrintLastReceipt(String error);

  /// No description provided for @posFailedScanBarcode.
  ///
  /// In en, this message translates to:
  /// **'Failed to scan barcode: {error}'**
  String posFailedScanBarcode(String error);

  /// No description provided for @posNoProductWithBarcode.
  ///
  /// In en, this message translates to:
  /// **'No product found with barcode: {code}'**
  String posNoProductWithBarcode(String code);

  /// No description provided for @posFailedSearchProduct.
  ///
  /// In en, this message translates to:
  /// **'Failed to search for product'**
  String get posFailedSearchProduct;

  /// No description provided for @posGiftCardPurchaseFailed.
  ///
  /// In en, this message translates to:
  /// **'Warning: Gift card purchase failed — {message}'**
  String posGiftCardPurchaseFailed(String message);

  /// No description provided for @posMobileTopupFailed.
  ///
  /// In en, this message translates to:
  /// **'Warning: Mobile topup failed — {message}'**
  String posMobileTopupFailed(String message);

  /// No description provided for @posFailedPrintReceipt.
  ///
  /// In en, this message translates to:
  /// **'Failed to print receipt: {error}'**
  String posFailedPrintReceipt(String error);

  /// No description provided for @posScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'POS'**
  String get posScreenTitle;

  /// No description provided for @posProductCode.
  ///
  /// In en, this message translates to:
  /// **'Code: {code}'**
  String posProductCode(String code);

  /// No description provided for @posGenericError.
  ///
  /// In en, this message translates to:
  /// **'Error: {error}'**
  String posGenericError(String error);

  /// No description provided for @posCompleteSale.
  ///
  /// In en, this message translates to:
  /// **'Complete Sale'**
  String get posCompleteSale;

  /// No description provided for @posScan.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get posScan;

  /// No description provided for @posProcessingSale.
  ///
  /// In en, this message translates to:
  /// **'Processing sale...'**
  String get posProcessingSale;

  /// No description provided for @posReferenceNumber.
  ///
  /// In en, this message translates to:
  /// **'Reference Number'**
  String get posReferenceNumber;

  /// No description provided for @posPriceEachWithMarkup.
  ///
  /// In en, this message translates to:
  /// **'{price} each{markupPart}'**
  String posPriceEachWithMarkup(String price, String markupPart);

  /// No description provided for @posMobileTopupBadge.
  ///
  /// In en, this message translates to:
  /// **'Mobile Topup'**
  String get posMobileTopupBadge;

  /// No description provided for @posCashPaymentTitle.
  ///
  /// In en, this message translates to:
  /// **'Cash Payment'**
  String get posCashPaymentTitle;

  /// No description provided for @posEnterAmountReceived.
  ///
  /// In en, this message translates to:
  /// **'Enter amount received'**
  String get posEnterAmountReceived;

  /// No description provided for @posAddNotesOptional.
  ///
  /// In en, this message translates to:
  /// **'Add notes (optional)...'**
  String get posAddNotesOptional;

  /// No description provided for @posExact.
  ///
  /// In en, this message translates to:
  /// **'Exact'**
  String get posExact;

  /// No description provided for @posAmountShort.
  ///
  /// In en, this message translates to:
  /// **'Amount Short'**
  String get posAmountShort;

  /// No description provided for @posCompleteOrder.
  ///
  /// In en, this message translates to:
  /// **'Complete Order'**
  String get posCompleteOrder;

  /// No description provided for @posCompletePaymentQrCard.
  ///
  /// In en, this message translates to:
  /// **'Complete Payment - QR/Card'**
  String get posCompletePaymentQrCard;

  /// No description provided for @posCompletePaymentQr.
  ///
  /// In en, this message translates to:
  /// **'Complete Payment - QR'**
  String get posCompletePaymentQr;

  /// No description provided for @posQrShort.
  ///
  /// In en, this message translates to:
  /// **'QR'**
  String get posQrShort;

  /// No description provided for @posOfflineTerminal.
  ///
  /// In en, this message translates to:
  /// **'Offline Terminal'**
  String get posOfflineTerminal;

  /// No description provided for @posPowertranzNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Powertranz not configured'**
  String get posPowertranzNotConfigured;

  /// No description provided for @posGrandTotalAllCaps.
  ///
  /// In en, this message translates to:
  /// **'GRAND TOTAL'**
  String get posGrandTotalAllCaps;

  /// No description provided for @posAmountToCharge.
  ///
  /// In en, this message translates to:
  /// **'AMOUNT TO CHARGE'**
  String get posAmountToCharge;

  /// No description provided for @posNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get posNotesLabel;

  /// No description provided for @posOptionalReferenceOrNote.
  ///
  /// In en, this message translates to:
  /// **'Optional reference or note...'**
  String get posOptionalReferenceOrNote;

  /// No description provided for @posConfirmPayment.
  ///
  /// In en, this message translates to:
  /// **'Confirm Payment'**
  String get posConfirmPayment;

  /// No description provided for @posGeneratingQr.
  ///
  /// In en, this message translates to:
  /// **'Generating QR Code...'**
  String get posGeneratingQr;

  /// No description provided for @posQrCodeExpired.
  ///
  /// In en, this message translates to:
  /// **'QR Code Expired'**
  String get posQrCodeExpired;

  /// No description provided for @posQrExpiredBody.
  ///
  /// In en, this message translates to:
  /// **'The QR code has expired. Generate a new one to continue.'**
  String get posQrExpiredBody;

  /// No description provided for @posGenerateNewQrCode.
  ///
  /// In en, this message translates to:
  /// **'Generate New QR Code'**
  String get posGenerateNewQrCode;

  /// No description provided for @posWaitingForPayment.
  ///
  /// In en, this message translates to:
  /// **'Waiting for Payment'**
  String get posWaitingForPayment;

  /// No description provided for @posQrUnavailable.
  ///
  /// In en, this message translates to:
  /// **'QR unavailable'**
  String get posQrUnavailable;

  /// No description provided for @posSupportedByPrefix.
  ///
  /// In en, this message translates to:
  /// **'Supported by '**
  String get posSupportedByPrefix;

  /// No description provided for @posQrExpiringSoon.
  ///
  /// In en, this message translates to:
  /// **'QR code expiring soon'**
  String get posQrExpiringSoon;

  /// No description provided for @posScanOrShareQr.
  ///
  /// In en, this message translates to:
  /// **'Scan or share this QR Code to complete payment'**
  String get posScanOrShareQr;

  /// No description provided for @posChooseOtherMethods.
  ///
  /// In en, this message translates to:
  /// **'Choose Other Methods'**
  String get posChooseOtherMethods;

  /// No description provided for @posRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get posRetry;

  /// No description provided for @posTransactionHeldFor.
  ///
  /// In en, this message translates to:
  /// **'Transaction held for {customerName}'**
  String posTransactionHeldFor(String customerName);

  /// No description provided for @posFailedToHoldTransaction.
  ///
  /// In en, this message translates to:
  /// **'Failed to hold transaction'**
  String get posFailedToHoldTransaction;

  /// No description provided for @posOrderRestoredFor.
  ///
  /// In en, this message translates to:
  /// **'Order restored for {customerName}'**
  String posOrderRestoredFor(String customerName);

  /// No description provided for @posFailedToRestoreOrder.
  ///
  /// In en, this message translates to:
  /// **'Failed to restore order'**
  String get posFailedToRestoreOrder;

  /// No description provided for @dashboardNoDataAvailable.
  ///
  /// In en, this message translates to:
  /// **'No dashboard data available'**
  String get dashboardNoDataAvailable;

  /// No description provided for @dashboardWelcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back, {name}!'**
  String dashboardWelcomeBack(String name);

  /// No description provided for @dashboardWelcomeGuestName.
  ///
  /// In en, this message translates to:
  /// **'there'**
  String get dashboardWelcomeGuestName;

  /// No description provided for @dashboardSubtitleAssessBusiness.
  ///
  /// In en, this message translates to:
  /// **'Let\'s take a moment to assess the current state of your business'**
  String get dashboardSubtitleAssessBusiness;

  /// No description provided for @dashboardJoinWhatsappCommunity.
  ///
  /// In en, this message translates to:
  /// **'Join our Whatsapp Community'**
  String get dashboardJoinWhatsappCommunity;

  /// No description provided for @dashboardFilterToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get dashboardFilterToday;

  /// No description provided for @dashboardFilterLast7Days.
  ///
  /// In en, this message translates to:
  /// **'Last 7 Days'**
  String get dashboardFilterLast7Days;

  /// No description provided for @dashboardFilterThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This Month'**
  String get dashboardFilterThisMonth;

  /// No description provided for @dashboardFilterThisYear.
  ///
  /// In en, this message translates to:
  /// **'This Year'**
  String get dashboardFilterThisYear;

  /// No description provided for @dashboardAllWarehouses.
  ///
  /// In en, this message translates to:
  /// **'All Warehouse'**
  String get dashboardAllWarehouses;

  /// No description provided for @dashboardWarehouseNumber.
  ///
  /// In en, this message translates to:
  /// **'Warehouse {id}'**
  String dashboardWarehouseNumber(int id);

  /// No description provided for @dashboardTodaysSales.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Sales'**
  String get dashboardTodaysSales;

  /// No description provided for @dashboardSalesLast7Days.
  ///
  /// In en, this message translates to:
  /// **'Sales (Last 7 Days)'**
  String get dashboardSalesLast7Days;

  /// No description provided for @dashboardSalesThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Sales (This Month)'**
  String get dashboardSalesThisMonth;

  /// No description provided for @dashboardSalesThisYear.
  ///
  /// In en, this message translates to:
  /// **'Sales (This Year)'**
  String get dashboardSalesThisYear;

  /// No description provided for @dashboardPeriodSales.
  ///
  /// In en, this message translates to:
  /// **'Period Sales'**
  String get dashboardPeriodSales;

  /// No description provided for @dashboardMtdSales.
  ///
  /// In en, this message translates to:
  /// **'MTD Sales'**
  String get dashboardMtdSales;

  /// No description provided for @dashboardWalletBalance.
  ///
  /// In en, this message translates to:
  /// **'Wallet Balance'**
  String get dashboardWalletBalance;

  /// No description provided for @dashboardTotalExpenses.
  ///
  /// In en, this message translates to:
  /// **'Total Expenses'**
  String get dashboardTotalExpenses;

  /// No description provided for @dashboardNetProfit.
  ///
  /// In en, this message translates to:
  /// **'Net Profit'**
  String get dashboardNetProfit;

  /// No description provided for @dashboardStockValue.
  ///
  /// In en, this message translates to:
  /// **'Stock Value'**
  String get dashboardStockValue;

  /// No description provided for @dashboardStockCount.
  ///
  /// In en, this message translates to:
  /// **'Stock Count'**
  String get dashboardStockCount;

  /// No description provided for @dashboardOutOfStockSku.
  ///
  /// In en, this message translates to:
  /// **'Out of Stock SKU'**
  String get dashboardOutOfStockSku;

  /// No description provided for @dashboardSkusSuffix.
  ///
  /// In en, this message translates to:
  /// **' SKUs'**
  String get dashboardSkusSuffix;

  /// No description provided for @dashboardSalesSummary.
  ///
  /// In en, this message translates to:
  /// **'Sales Summary'**
  String get dashboardSalesSummary;

  /// No description provided for @dashboardTabRetail.
  ///
  /// In en, this message translates to:
  /// **'Retail'**
  String get dashboardTabRetail;

  /// No description provided for @dashboardTabDigitalItems.
  ///
  /// In en, this message translates to:
  /// **'Digital Items'**
  String get dashboardTabDigitalItems;

  /// No description provided for @dashboardTabCombined.
  ///
  /// In en, this message translates to:
  /// **'Combined'**
  String get dashboardTabCombined;

  /// No description provided for @dashboardSalesTitle.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get dashboardSalesTitle;

  /// No description provided for @dashboardTransactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get dashboardTransactions;

  /// No description provided for @dashboardCashflowChart.
  ///
  /// In en, this message translates to:
  /// **'Cashflow Chart'**
  String get dashboardCashflowChart;

  /// No description provided for @dashboardChartSales.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get dashboardChartSales;

  /// No description provided for @dashboardChartStockIn.
  ///
  /// In en, this message translates to:
  /// **'Stock in'**
  String get dashboardChartStockIn;

  /// No description provided for @dashboardChartExpenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get dashboardChartExpenses;

  /// No description provided for @dashboardChartProfit.
  ///
  /// In en, this message translates to:
  /// **'Profit'**
  String get dashboardChartProfit;

  /// No description provided for @dashboardProfitOverview.
  ///
  /// In en, this message translates to:
  /// **'Profit Overview'**
  String get dashboardProfitOverview;

  /// No description provided for @dashboardPaymentMethods.
  ///
  /// In en, this message translates to:
  /// **'Payment Methods'**
  String get dashboardPaymentMethods;

  /// No description provided for @dashboardTabAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get dashboardTabAll;

  /// No description provided for @dashboardTabDigital.
  ///
  /// In en, this message translates to:
  /// **'Digital'**
  String get dashboardTabDigital;

  /// No description provided for @dashboardCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get dashboardCash;

  /// No description provided for @dashboardCards.
  ///
  /// In en, this message translates to:
  /// **'Cards'**
  String get dashboardCards;

  /// No description provided for @dashboardTransactionSingular.
  ///
  /// In en, this message translates to:
  /// **'transaction'**
  String get dashboardTransactionSingular;

  /// No description provided for @dashboardTransactionPlural.
  ///
  /// In en, this message translates to:
  /// **'transactions'**
  String get dashboardTransactionPlural;

  /// No description provided for @dashboardTopRetailProducts.
  ///
  /// In en, this message translates to:
  /// **'Top Retail Products'**
  String get dashboardTopRetailProducts;

  /// No description provided for @dashboardTopDigitalProducts.
  ///
  /// In en, this message translates to:
  /// **'Top Digital Products'**
  String get dashboardTopDigitalProducts;

  /// No description provided for @dashboardNoPhysicalProductsSold.
  ///
  /// In en, this message translates to:
  /// **'No physical products sold in {timeframe}'**
  String dashboardNoPhysicalProductsSold(String timeframe);

  /// No description provided for @dashboardNoDigitalProductsSold.
  ///
  /// In en, this message translates to:
  /// **'No digital products sold in {timeframe}'**
  String dashboardNoDigitalProductsSold(String timeframe);

  /// No description provided for @dashboardNoChartData.
  ///
  /// In en, this message translates to:
  /// **'No data available'**
  String get dashboardNoChartData;

  /// No description provided for @dashboardSalesChannel.
  ///
  /// In en, this message translates to:
  /// **'Sales Channel'**
  String get dashboardSalesChannel;

  /// No description provided for @dashboardChannelRetail.
  ///
  /// In en, this message translates to:
  /// **'Retail'**
  String get dashboardChannelRetail;

  /// No description provided for @dashboardChannelDigitalItems.
  ///
  /// In en, this message translates to:
  /// **'Digital Items'**
  String get dashboardChannelDigitalItems;

  /// No description provided for @dashboardOneTimePayments.
  ///
  /// In en, this message translates to:
  /// **'One Time Payments'**
  String get dashboardOneTimePayments;

  /// No description provided for @dashboardRecurringPayments.
  ///
  /// In en, this message translates to:
  /// **'Recurring Payments'**
  String get dashboardRecurringPayments;

  /// No description provided for @digitalItemsTitle.
  ///
  /// In en, this message translates to:
  /// **'Digital Items'**
  String get digitalItemsTitle;

  /// No description provided for @digitalWalletBalance.
  ///
  /// In en, this message translates to:
  /// **'Wallet Balance'**
  String get digitalWalletBalance;

  /// No description provided for @digitalTabGiftCards.
  ///
  /// In en, this message translates to:
  /// **'Gift Cards'**
  String get digitalTabGiftCards;

  /// No description provided for @digitalTabTopups.
  ///
  /// In en, this message translates to:
  /// **'Topups'**
  String get digitalTabTopups;

  /// No description provided for @digitalSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search...'**
  String get digitalSearchHint;

  /// No description provided for @digitalAllCountries.
  ///
  /// In en, this message translates to:
  /// **'All Countries'**
  String get digitalAllCountries;

  /// No description provided for @digitalNoTopupProducts.
  ///
  /// In en, this message translates to:
  /// **'No topup products found'**
  String get digitalNoTopupProducts;

  /// No description provided for @digitalNoGiftCards.
  ///
  /// In en, this message translates to:
  /// **'No gift cards found'**
  String get digitalNoGiftCards;

  /// No description provided for @digitalSelect.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get digitalSelect;

  /// No description provided for @digitalTopupDefaultName.
  ///
  /// In en, this message translates to:
  /// **'Topup'**
  String get digitalTopupDefaultName;

  /// No description provided for @digitalGiftCardDefaultName.
  ///
  /// In en, this message translates to:
  /// **'Gift Card'**
  String get digitalGiftCardDefaultName;

  /// No description provided for @digitalMobileTopupTitle.
  ///
  /// In en, this message translates to:
  /// **'Mobile Topup'**
  String get digitalMobileTopupTitle;

  /// No description provided for @digitalLabelMobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Mobile Number'**
  String get digitalLabelMobileNumber;

  /// No description provided for @digitalHintMobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter mobile number'**
  String get digitalHintMobileNumber;

  /// No description provided for @digitalLabelEmailShort.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get digitalLabelEmailShort;

  /// No description provided for @digitalHintEmailAddress.
  ///
  /// In en, this message translates to:
  /// **'Enter email address'**
  String get digitalHintEmailAddress;

  /// No description provided for @digitalLabelAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get digitalLabelAmount;

  /// No description provided for @digitalHintEnterAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter amount'**
  String get digitalHintEnterAmount;

  /// No description provided for @digitalEnterAmountBetweenRange.
  ///
  /// In en, this message translates to:
  /// **'Enter amount between {range}'**
  String digitalEnterAmountBetweenRange(String range);

  /// No description provided for @digitalFixedAmount.
  ///
  /// In en, this message translates to:
  /// **'Fixed Amount'**
  String get digitalFixedAmount;

  /// No description provided for @digitalDeliveredAmountLabel.
  ///
  /// In en, this message translates to:
  /// **'Delivered Amount:'**
  String get digitalDeliveredAmountLabel;

  /// No description provided for @digitalExchangeRateLine.
  ///
  /// In en, this message translates to:
  /// **'Exchange Rate: 1 USD = {rate} JMD'**
  String digitalExchangeRateLine(String rate);

  /// No description provided for @digitalSalesTaxLine.
  ///
  /// In en, this message translates to:
  /// **'Sales Tax: {amount}'**
  String digitalSalesTaxLine(String amount);

  /// No description provided for @digitalPurchase.
  ///
  /// In en, this message translates to:
  /// **'Purchase'**
  String get digitalPurchase;

  /// No description provided for @digitalAddToCart.
  ///
  /// In en, this message translates to:
  /// **'Add to Cart'**
  String get digitalAddToCart;

  /// No description provided for @digitalTopupSentSuccess.
  ///
  /// In en, this message translates to:
  /// **'Mobile topup sent successfully.'**
  String get digitalTopupSentSuccess;

  /// No description provided for @digitalPurchaseFailed.
  ///
  /// In en, this message translates to:
  /// **'Purchase failed'**
  String get digitalPurchaseFailed;

  /// No description provided for @digitalErrorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Error: {error}'**
  String digitalErrorGeneric(String error);

  /// No description provided for @digitalAmountMin.
  ///
  /// In en, this message translates to:
  /// **'Amount must be at least {amount}'**
  String digitalAmountMin(String amount);

  /// No description provided for @digitalAmountMax.
  ///
  /// In en, this message translates to:
  /// **'Amount must be at most {amount}'**
  String digitalAmountMax(String amount);

  /// No description provided for @digitalPurchaseGiftCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Purchase Gift Card'**
  String get digitalPurchaseGiftCardTitle;

  /// No description provided for @digitalSelectAmount.
  ///
  /// In en, this message translates to:
  /// **'Select Amount'**
  String get digitalSelectAmount;

  /// No description provided for @digitalCustomAmount.
  ///
  /// In en, this message translates to:
  /// **'Custom Amount'**
  String get digitalCustomAmount;

  /// No description provided for @digitalRecipientDetails.
  ///
  /// In en, this message translates to:
  /// **'Recipient Details'**
  String get digitalRecipientDetails;

  /// No description provided for @digitalRecipientEmail.
  ///
  /// In en, this message translates to:
  /// **'Recipient Email'**
  String get digitalRecipientEmail;

  /// No description provided for @digitalErrorConvertingCurrency.
  ///
  /// In en, this message translates to:
  /// **'Error converting currency: {error}'**
  String digitalErrorConvertingCurrency(String error);

  /// No description provided for @digitalGiftCardAmountInRange.
  ///
  /// In en, this message translates to:
  /// **'Amount ({range})'**
  String digitalGiftCardAmountInRange(String range);

  /// No description provided for @digitalTaxLine.
  ///
  /// In en, this message translates to:
  /// **'Tax: {amount}'**
  String digitalTaxLine(String amount);

  /// No description provided for @digitalDeliversLine.
  ///
  /// In en, this message translates to:
  /// **'Delivers: {value}'**
  String digitalDeliversLine(String value);

  /// No description provided for @digitalAddCustomerTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Customer'**
  String get digitalAddCustomerTitle;

  /// No description provided for @digitalAddCustomerButton.
  ///
  /// In en, this message translates to:
  /// **'Add Customer'**
  String get digitalAddCustomerButton;

  /// No description provided for @digitalCustomerGroupRequired.
  ///
  /// In en, this message translates to:
  /// **'Customer Group *'**
  String get digitalCustomerGroupRequired;

  /// No description provided for @digitalSelectCustomerGroupHint.
  ///
  /// In en, this message translates to:
  /// **'Select Customer Group'**
  String get digitalSelectCustomerGroupHint;

  /// No description provided for @digitalCustomerNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Customer Name *'**
  String get digitalCustomerNameRequired;

  /// No description provided for @digitalPhoneRequired.
  ///
  /// In en, this message translates to:
  /// **'Phone Number *'**
  String get digitalPhoneRequired;

  /// No description provided for @digitalEmailOptional.
  ///
  /// In en, this message translates to:
  /// **'Email (Optional)'**
  String get digitalEmailOptional;

  /// No description provided for @digitalAddressOptional.
  ///
  /// In en, this message translates to:
  /// **'Address (Optional)'**
  String get digitalAddressOptional;

  /// No description provided for @digitalCityOptional.
  ///
  /// In en, this message translates to:
  /// **'City (Optional)'**
  String get digitalCityOptional;

  /// No description provided for @digitalCustomerCreatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Customer created successfully'**
  String get digitalCustomerCreatedSuccess;

  /// No description provided for @digitalFailedLoadCustomerGroups.
  ///
  /// In en, this message translates to:
  /// **'Failed to load customer groups'**
  String get digitalFailedLoadCustomerGroups;

  /// No description provided for @digitalFailedCreateCustomer.
  ///
  /// In en, this message translates to:
  /// **'Failed to create customer'**
  String get digitalFailedCreateCustomer;

  /// No description provided for @hrmSearchDepartmentsHint.
  ///
  /// In en, this message translates to:
  /// **'Search departments...'**
  String get hrmSearchDepartmentsHint;

  /// No description provided for @hrmNoDepartmentsYet.
  ///
  /// In en, this message translates to:
  /// **'No departments yet'**
  String get hrmNoDepartmentsYet;

  /// No description provided for @hrmNoDepartmentsFound.
  ///
  /// In en, this message translates to:
  /// **'No departments found'**
  String get hrmNoDepartmentsFound;

  /// No description provided for @hrmTapPlusAddDepartment.
  ///
  /// In en, this message translates to:
  /// **'Tap + to add a department.'**
  String get hrmTapPlusAddDepartment;

  /// No description provided for @hrmTryDifferentSearchTerm.
  ///
  /// In en, this message translates to:
  /// **'Try a different search term.'**
  String get hrmTryDifferentSearchTerm;

  /// No description provided for @hrmEditDepartment.
  ///
  /// In en, this message translates to:
  /// **'Edit Department'**
  String get hrmEditDepartment;

  /// No description provided for @hrmDepartmentNameHint.
  ///
  /// In en, this message translates to:
  /// **'Department name'**
  String get hrmDepartmentNameHint;

  /// No description provided for @hrmNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get hrmNameRequired;

  /// No description provided for @hrmDepartmentCreatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Department created successfully'**
  String get hrmDepartmentCreatedSuccess;

  /// No description provided for @hrmDepartmentUpdatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Department updated successfully'**
  String get hrmDepartmentUpdatedSuccess;

  /// No description provided for @hrmDepartmentSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to save department'**
  String get hrmDepartmentSaveFailed;

  /// No description provided for @hrmDepartmentDeletedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Department deleted successfully'**
  String get hrmDepartmentDeletedSuccess;

  /// No description provided for @hrmDepartmentDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete department'**
  String get hrmDepartmentDeleteFailed;

  /// No description provided for @hrmDeleteDepartmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Department'**
  String get hrmDeleteDepartmentTitle;

  /// No description provided for @hrmDeleteDepartmentConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete \"{name}\"?'**
  String hrmDeleteDepartmentConfirm(String name);

  /// No description provided for @hrmThisDepartment.
  ///
  /// In en, this message translates to:
  /// **'this department'**
  String get hrmThisDepartment;

  /// No description provided for @hrmServerUrlMissing.
  ///
  /// In en, this message translates to:
  /// **'Server URL is missing'**
  String get hrmServerUrlMissing;

  /// No description provided for @hrmSomeDataFailedToLoad.
  ///
  /// In en, this message translates to:
  /// **'Some data failed to load:\n{errors}'**
  String hrmSomeDataFailedToLoad(String errors);

  /// No description provided for @hrmFailedToLoadOptions.
  ///
  /// In en, this message translates to:
  /// **'Failed to load options: {error}'**
  String hrmFailedToLoadOptions(String error);

  /// No description provided for @hrmSelectDepartment.
  ///
  /// In en, this message translates to:
  /// **'Please select a department'**
  String get hrmSelectDepartment;

  /// No description provided for @hrmRolePasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Role and Password are required for user account'**
  String get hrmRolePasswordRequired;

  /// No description provided for @hrmEmployeeAddedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Employee added successfully'**
  String get hrmEmployeeAddedSuccess;

  /// No description provided for @hrmFailedToAddEmployee.
  ///
  /// In en, this message translates to:
  /// **'Failed to add employee'**
  String get hrmFailedToAddEmployee;

  /// No description provided for @hrmFailedToAddEmployeeWithStatus.
  ///
  /// In en, this message translates to:
  /// **'Failed to add employee ({status})'**
  String hrmFailedToAddEmployeeWithStatus(String status);

  /// No description provided for @hrmErrorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Error: {error}'**
  String hrmErrorGeneric(String error);

  /// No description provided for @hrmFailedToPickImage.
  ///
  /// In en, this message translates to:
  /// **'Failed to pick image: {error}'**
  String hrmFailedToPickImage(String error);

  /// No description provided for @hrmEmployeePhoto.
  ///
  /// In en, this message translates to:
  /// **'Employee Photo'**
  String get hrmEmployeePhoto;

  /// No description provided for @hrmAddPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get hrmAddPhoto;

  /// No description provided for @hrmImageFormatsHint.
  ///
  /// In en, this message translates to:
  /// **'PNG, JPG, JPEG, GIF'**
  String get hrmImageFormatsHint;

  /// No description provided for @hrmFullNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Full Name *'**
  String get hrmFullNameRequired;

  /// No description provided for @hrmEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'Email *'**
  String get hrmEmailRequired;

  /// No description provided for @hrmPhoneRequired.
  ///
  /// In en, this message translates to:
  /// **'Phone Number *'**
  String get hrmPhoneRequired;

  /// No description provided for @hrmDepartmentRequired.
  ///
  /// In en, this message translates to:
  /// **'Department *'**
  String get hrmDepartmentRequired;

  /// No description provided for @hrmAddUser.
  ///
  /// In en, this message translates to:
  /// **'Add User'**
  String get hrmAddUser;

  /// No description provided for @hrmUsernameRequired.
  ///
  /// In en, this message translates to:
  /// **'Username *'**
  String get hrmUsernameRequired;

  /// No description provided for @hrmPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Password *'**
  String get hrmPasswordRequired;

  /// No description provided for @hrmRoleRequired.
  ///
  /// In en, this message translates to:
  /// **'Role *'**
  String get hrmRoleRequired;

  /// No description provided for @hrmSubmitting.
  ///
  /// In en, this message translates to:
  /// **'Submitting...'**
  String get hrmSubmitting;

  /// No description provided for @hrmChooseDate.
  ///
  /// In en, this message translates to:
  /// **'Choose Date'**
  String get hrmChooseDate;

  /// No description provided for @hrmEmployeeRequired.
  ///
  /// In en, this message translates to:
  /// **'Employee *'**
  String get hrmEmployeeRequired;

  /// No description provided for @hrmAccountRequired.
  ///
  /// In en, this message translates to:
  /// **'Account *'**
  String get hrmAccountRequired;

  /// No description provided for @hrmAmountRequired.
  ///
  /// In en, this message translates to:
  /// **'Amount *'**
  String get hrmAmountRequired;

  /// No description provided for @hrmMethodRequired.
  ///
  /// In en, this message translates to:
  /// **'Method *'**
  String get hrmMethodRequired;

  /// No description provided for @hrmPleaseSelectEmployee.
  ///
  /// In en, this message translates to:
  /// **'Please select an employee'**
  String get hrmPleaseSelectEmployee;

  /// No description provided for @hrmPleaseSelectAccount.
  ///
  /// In en, this message translates to:
  /// **'Please select an account'**
  String get hrmPleaseSelectAccount;

  /// No description provided for @hrmPleaseSelectPayingMethod.
  ///
  /// In en, this message translates to:
  /// **'Please select a paying method'**
  String get hrmPleaseSelectPayingMethod;

  /// No description provided for @hrmPayrollAddedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Payroll added successfully'**
  String get hrmPayrollAddedSuccess;

  /// No description provided for @hrmFailedToAddPayroll.
  ///
  /// In en, this message translates to:
  /// **'Failed to add payroll'**
  String get hrmFailedToAddPayroll;

  /// No description provided for @hrmFailedToAddPayrollWithStatus.
  ///
  /// In en, this message translates to:
  /// **'Failed to add payroll ({status})'**
  String hrmFailedToAddPayrollWithStatus(String status);

  /// No description provided for @hrmPayMethodCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get hrmPayMethodCash;

  /// No description provided for @hrmPayMethodCheque.
  ///
  /// In en, this message translates to:
  /// **'Cheque'**
  String get hrmPayMethodCheque;

  /// No description provided for @hrmPayMethodCreditCard.
  ///
  /// In en, this message translates to:
  /// **'Credit Card'**
  String get hrmPayMethodCreditCard;

  /// No description provided for @hrmFetchLabelDepartments.
  ///
  /// In en, this message translates to:
  /// **'Departments'**
  String get hrmFetchLabelDepartments;

  /// No description provided for @hrmFetchLabelRoles.
  ///
  /// In en, this message translates to:
  /// **'Roles'**
  String get hrmFetchLabelRoles;

  /// No description provided for @hrmFetchLabelWarehouses.
  ///
  /// In en, this message translates to:
  /// **'Warehouses'**
  String get hrmFetchLabelWarehouses;

  /// No description provided for @hrmFetchLabelBillers.
  ///
  /// In en, this message translates to:
  /// **'Billers'**
  String get hrmFetchLabelBillers;

  /// No description provided for @hrmFetchLabelEmployees.
  ///
  /// In en, this message translates to:
  /// **'Employees'**
  String get hrmFetchLabelEmployees;

  /// No description provided for @hrmFetchLabelAccounts.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get hrmFetchLabelAccounts;

  /// No description provided for @hrmEditEmployee.
  ///
  /// In en, this message translates to:
  /// **'Edit Employee'**
  String get hrmEditEmployee;

  /// No description provided for @hrmEmployeeUpdatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Employee updated successfully'**
  String get hrmEmployeeUpdatedSuccess;

  /// No description provided for @hrmFailedToUpdateEmployee.
  ///
  /// In en, this message translates to:
  /// **'Failed to update employee'**
  String get hrmFailedToUpdateEmployee;

  /// No description provided for @hrmValidationFailed.
  ///
  /// In en, this message translates to:
  /// **'Validation failed'**
  String get hrmValidationFailed;

  /// No description provided for @hrmNoPermissionEditEmployees.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to edit employees'**
  String get hrmNoPermissionEditEmployees;

  /// No description provided for @hrmFailedToUpdateEmployeeStatus.
  ///
  /// In en, this message translates to:
  /// **'Failed to update employee. Status: {status}'**
  String hrmFailedToUpdateEmployeeStatus(String status);

  /// No description provided for @hrmSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get hrmSaveChanges;

  /// No description provided for @hrmFailedToLoadEmployeeData.
  ///
  /// In en, this message translates to:
  /// **'Failed to load employee data'**
  String get hrmFailedToLoadEmployeeData;

  /// No description provided for @hrmFailedToLoadEmployeeDataRetry.
  ///
  /// In en, this message translates to:
  /// **'Failed to load employee data. Please try again.'**
  String get hrmFailedToLoadEmployeeDataRetry;

  /// No description provided for @hrmErrorUpdatingEmployee.
  ///
  /// In en, this message translates to:
  /// **'Error updating employee: {error}'**
  String hrmErrorUpdatingEmployee(String error);

  /// No description provided for @hrmErrorLoadingEmployeeData.
  ///
  /// In en, this message translates to:
  /// **'Error loading employee data: {error}'**
  String hrmErrorLoadingEmployeeData(String error);

  /// No description provided for @hrmEmployeeIdLine.
  ///
  /// In en, this message translates to:
  /// **'ID: {id}'**
  String hrmEmployeeIdLine(String id);

  /// No description provided for @hrmStaffIdLine.
  ///
  /// In en, this message translates to:
  /// **'Staff ID: {id}'**
  String hrmStaffIdLine(String id);

  /// No description provided for @hrmEmployeeNumber.
  ///
  /// In en, this message translates to:
  /// **'Employee #{id}'**
  String hrmEmployeeNumber(String id);

  /// No description provided for @catalogSearchByNameOrId.
  ///
  /// In en, this message translates to:
  /// **'Search by name or ID'**
  String get catalogSearchByNameOrId;

  /// No description provided for @catalogNoProductsFound.
  ///
  /// In en, this message translates to:
  /// **'No products found'**
  String get catalogNoProductsFound;

  /// No description provided for @catalogNoDataFound.
  ///
  /// In en, this message translates to:
  /// **'No data found'**
  String get catalogNoDataFound;

  /// No description provided for @catalogParentLine.
  ///
  /// In en, this message translates to:
  /// **'Parent: {name}'**
  String catalogParentLine(String name);

  /// No description provided for @catalogCategoryProductCount.
  ///
  /// In en, this message translates to:
  /// **'{count} products'**
  String catalogCategoryProductCount(String count);

  /// No description provided for @catalogPleaseSelectCustomerGroup.
  ///
  /// In en, this message translates to:
  /// **'Please select a customer group'**
  String get catalogPleaseSelectCustomerGroup;

  /// No description provided for @catalogCustomerAddedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Customer added successfully'**
  String get catalogCustomerAddedSuccess;

  /// No description provided for @catalogFailedAddCustomer.
  ///
  /// In en, this message translates to:
  /// **'Failed to add customer'**
  String get catalogFailedAddCustomer;

  /// No description provided for @catalogRequestFailedWithStatus.
  ///
  /// In en, this message translates to:
  /// **'Request failed ({status})'**
  String catalogRequestFailedWithStatus(String status);

  /// No description provided for @catalogCustomerGroupRequired.
  ///
  /// In en, this message translates to:
  /// **'Customer Group *'**
  String get catalogCustomerGroupRequired;

  /// No description provided for @catalogNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name *'**
  String get catalogNameRequired;

  /// No description provided for @catalogTaxNumber.
  ///
  /// In en, this message translates to:
  /// **'Tax Number'**
  String get catalogTaxNumber;

  /// No description provided for @catalogSupplierPhotoTitle.
  ///
  /// In en, this message translates to:
  /// **'Supplier / Company Photo'**
  String get catalogSupplierPhotoTitle;

  /// No description provided for @catalogCompanyNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Company Name *'**
  String get catalogCompanyNameRequired;

  /// No description provided for @catalogVatNumber.
  ///
  /// In en, this message translates to:
  /// **'VAT Number'**
  String get catalogVatNumber;

  /// No description provided for @catalogAddressRequired.
  ///
  /// In en, this message translates to:
  /// **'Address *'**
  String get catalogAddressRequired;

  /// No description provided for @catalogCityRequired.
  ///
  /// In en, this message translates to:
  /// **'City *'**
  String get catalogCityRequired;

  /// No description provided for @catalogSupplierAddedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Supplier added successfully'**
  String get catalogSupplierAddedSuccess;

  /// No description provided for @catalogFailedAddSupplier.
  ///
  /// In en, this message translates to:
  /// **'Failed to add supplier'**
  String get catalogFailedAddSupplier;

  /// No description provided for @catalogCategoryNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Category Name *'**
  String get catalogCategoryNameRequired;

  /// No description provided for @catalogParentCategoryHint.
  ///
  /// In en, this message translates to:
  /// **'Parent Category'**
  String get catalogParentCategoryHint;

  /// No description provided for @catalogCategoryAddedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Category added successfully'**
  String get catalogCategoryAddedSuccess;

  /// No description provided for @catalogFailedAddCategory.
  ///
  /// In en, this message translates to:
  /// **'Failed to add category'**
  String get catalogFailedAddCategory;

  /// No description provided for @listOpsSearchSales.
  ///
  /// In en, this message translates to:
  /// **'Search sales...'**
  String get listOpsSearchSales;

  /// No description provided for @listOpsSearchCoupons.
  ///
  /// In en, this message translates to:
  /// **'Search coupons...'**
  String get listOpsSearchCoupons;

  /// No description provided for @listOpsSearchRefunds.
  ///
  /// In en, this message translates to:
  /// **'Search refunds...'**
  String get listOpsSearchRefunds;

  /// No description provided for @listOpsFilter.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get listOpsFilter;

  /// No description provided for @listOpsExport.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get listOpsExport;

  /// No description provided for @listOpsImport.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get listOpsImport;

  /// No description provided for @listOpsFilterSalesTitle.
  ///
  /// In en, this message translates to:
  /// **'Filter Sales'**
  String get listOpsFilterSalesTitle;

  /// No description provided for @listOpsFilterRefundsTitle.
  ///
  /// In en, this message translates to:
  /// **'Filter Refunds'**
  String get listOpsFilterRefundsTitle;

  /// No description provided for @listOpsDateRange.
  ///
  /// In en, this message translates to:
  /// **'Date Range'**
  String get listOpsDateRange;

  /// No description provided for @listOpsLocationWarehouse.
  ///
  /// In en, this message translates to:
  /// **'Location (Warehouse)'**
  String get listOpsLocationWarehouse;

  /// No description provided for @listOpsSaleStatus.
  ///
  /// In en, this message translates to:
  /// **'Sale Status'**
  String get listOpsSaleStatus;

  /// No description provided for @listOpsPaymentStatus.
  ///
  /// In en, this message translates to:
  /// **'Payment Status'**
  String get listOpsPaymentStatus;

  /// No description provided for @listOpsPaymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Payment Method'**
  String get listOpsPaymentMethod;

  /// No description provided for @listOpsSaleType.
  ///
  /// In en, this message translates to:
  /// **'Sale Type'**
  String get listOpsSaleType;

  /// No description provided for @listOpsApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get listOpsApply;

  /// No description provided for @listOpsAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get listOpsAll;

  /// No description provided for @listOpsAllWarehouses.
  ///
  /// In en, this message translates to:
  /// **'All Warehouses'**
  String get listOpsAllWarehouses;

  /// No description provided for @listOpsReturned.
  ///
  /// In en, this message translates to:
  /// **'Returned'**
  String get listOpsReturned;

  /// No description provided for @listOpsProcessing.
  ///
  /// In en, this message translates to:
  /// **'Processing'**
  String get listOpsProcessing;

  /// No description provided for @listOpsCooked.
  ///
  /// In en, this message translates to:
  /// **'Cooked'**
  String get listOpsCooked;

  /// No description provided for @listOpsDue.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get listOpsDue;

  /// No description provided for @listOpsPartial.
  ///
  /// In en, this message translates to:
  /// **'Partial'**
  String get listOpsPartial;

  /// No description provided for @listOpsPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get listOpsPaid;

  /// No description provided for @listOpsPos.
  ///
  /// In en, this message translates to:
  /// **'POS'**
  String get listOpsPos;

  /// No description provided for @listOpsECommerce.
  ///
  /// In en, this message translates to:
  /// **'eCommerce'**
  String get listOpsECommerce;

  /// No description provided for @listOpsPesapal.
  ///
  /// In en, this message translates to:
  /// **'Pesapal'**
  String get listOpsPesapal;

  /// No description provided for @listOpsExportPdf.
  ///
  /// In en, this message translates to:
  /// **'PDF'**
  String get listOpsExportPdf;

  /// No description provided for @listOpsExportCsv.
  ///
  /// In en, this message translates to:
  /// **'CSV'**
  String get listOpsExportCsv;

  /// No description provided for @listOpsExportExcelXlsx.
  ///
  /// In en, this message translates to:
  /// **'Excel (XLSX)'**
  String get listOpsExportExcelXlsx;

  /// No description provided for @listOpsExportPdfMenu.
  ///
  /// In en, this message translates to:
  /// **'Export PDF'**
  String get listOpsExportPdfMenu;

  /// No description provided for @listOpsExportCsvMenu.
  ///
  /// In en, this message translates to:
  /// **'Export CSV'**
  String get listOpsExportCsvMenu;

  /// No description provided for @listOpsExportExcelCsvMenu.
  ///
  /// In en, this message translates to:
  /// **'Export Excel (CSV)'**
  String get listOpsExportExcelCsvMenu;

  /// No description provided for @listOpsSalesExport.
  ///
  /// In en, this message translates to:
  /// **'Sales Export'**
  String get listOpsSalesExport;

  /// No description provided for @listOpsCouponsExport.
  ///
  /// In en, this message translates to:
  /// **'Coupons Export'**
  String get listOpsCouponsExport;

  /// No description provided for @listOpsSaleRefundsExport.
  ///
  /// In en, this message translates to:
  /// **'Sale Refunds Export'**
  String get listOpsSaleRefundsExport;

  /// No description provided for @listOpsCouponsSubtitleAll.
  ///
  /// In en, this message translates to:
  /// **'All coupons'**
  String get listOpsCouponsSubtitleAll;

  /// No description provided for @listOpsRefundsSubtitleAll.
  ///
  /// In en, this message translates to:
  /// **'All refunds'**
  String get listOpsRefundsSubtitleAll;

  /// No description provided for @listOpsSearchPrefix.
  ///
  /// In en, this message translates to:
  /// **'Search: {query}'**
  String listOpsSearchPrefix(String query);

  /// No description provided for @listOpsNoCouponsToExport.
  ///
  /// In en, this message translates to:
  /// **'No coupons to export'**
  String get listOpsNoCouponsToExport;

  /// No description provided for @listOpsExportFailedStatus.
  ///
  /// In en, this message translates to:
  /// **'Export failed ({status})'**
  String listOpsExportFailedStatus(String status);

  /// No description provided for @listOpsExportFailed.
  ///
  /// In en, this message translates to:
  /// **'Export failed: {error}'**
  String listOpsExportFailed(String error);

  /// No description provided for @listOpsPdfExportFailed.
  ///
  /// In en, this message translates to:
  /// **'PDF export failed: {error}'**
  String listOpsPdfExportFailed(String error);

  /// No description provided for @listOpsAddRefund.
  ///
  /// In en, this message translates to:
  /// **'Add Refund'**
  String get listOpsAddRefund;

  /// No description provided for @listOpsAddRefundDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Refund'**
  String get listOpsAddRefundDialogTitle;

  /// No description provided for @listOpsSaleReference.
  ///
  /// In en, this message translates to:
  /// **'Sale Reference'**
  String get listOpsSaleReference;

  /// No description provided for @listOpsSaleReferenceHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. sr-20260101-123456'**
  String get listOpsSaleReferenceHint;

  /// No description provided for @listOpsContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get listOpsContinue;

  /// No description provided for @listOpsFailedResolveSaleReference.
  ///
  /// In en, this message translates to:
  /// **'Failed to resolve sale reference'**
  String get listOpsFailedResolveSaleReference;

  /// No description provided for @listOpsMissingSaleId.
  ///
  /// In en, this message translates to:
  /// **'Could not open refund form (missing sale id)'**
  String get listOpsMissingSaleId;

  /// No description provided for @listOpsAddRefundFailed.
  ///
  /// In en, this message translates to:
  /// **'Add refund failed: {error}'**
  String listOpsAddRefundFailed(String error);

  /// No description provided for @listOpsExportSalesSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Export Sales'**
  String get listOpsExportSalesSheetTitle;

  /// No description provided for @listOpsExportRowAsPdf.
  ///
  /// In en, this message translates to:
  /// **'Export as PDF'**
  String get listOpsExportRowAsPdf;

  /// No description provided for @listOpsExportRowAsCsv.
  ///
  /// In en, this message translates to:
  /// **'Export as CSV'**
  String get listOpsExportRowAsCsv;

  /// No description provided for @listOpsExportRowAsExcelXlsx.
  ///
  /// In en, this message translates to:
  /// **'Export as Excel (XLSX)'**
  String get listOpsExportRowAsExcelXlsx;

  /// No description provided for @listOpsNoRefundsToExport.
  ///
  /// In en, this message translates to:
  /// **'No refunds to export'**
  String get listOpsNoRefundsToExport;

  /// No description provided for @listOpsSelectCustomerTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Customer'**
  String get listOpsSelectCustomerTitle;

  /// No description provided for @listOpsSearchCustomersHint.
  ///
  /// In en, this message translates to:
  /// **'Search name, phone, email...'**
  String get listOpsSearchCustomersHint;

  /// No description provided for @listOpsTypeToSearchCustomers.
  ///
  /// In en, this message translates to:
  /// **'Type to search customers'**
  String get listOpsTypeToSearchCustomers;

  /// No description provided for @listOpsSelectCustomerPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Select customer...'**
  String get listOpsSelectCustomerPlaceholder;

  /// No description provided for @listOpsPleaseSelectCustomer.
  ///
  /// In en, this message translates to:
  /// **'Please select a customer'**
  String get listOpsPleaseSelectCustomer;

  /// No description provided for @listOpsPleaseSelectCsvFile.
  ///
  /// In en, this message translates to:
  /// **'Please select a CSV file'**
  String get listOpsPleaseSelectCsvFile;

  /// No description provided for @listOpsPleaseSelectWarehouseAndBiller.
  ///
  /// In en, this message translates to:
  /// **'Please select warehouse and biller'**
  String get listOpsPleaseSelectWarehouseAndBiller;

  /// No description provided for @listOpsUploadCsvRequired.
  ///
  /// In en, this message translates to:
  /// **'Upload CSV file *'**
  String get listOpsUploadCsvRequired;

  /// No description provided for @listOpsUploadCsvButtonHint.
  ///
  /// In en, this message translates to:
  /// **'Upload CSV file'**
  String get listOpsUploadCsvButtonHint;

  /// No description provided for @listOpsAttachDocumentOptional.
  ///
  /// In en, this message translates to:
  /// **'Attach Document (optional)'**
  String get listOpsAttachDocumentOptional;

  /// No description provided for @listOpsAttachDocumentHint.
  ///
  /// In en, this message translates to:
  /// **'Attach document'**
  String get listOpsAttachDocumentHint;

  /// No description provided for @listOpsNoTax.
  ///
  /// In en, this message translates to:
  /// **'No Tax'**
  String get listOpsNoTax;

  /// No description provided for @listOpsDownloadSampleCsv.
  ///
  /// In en, this message translates to:
  /// **'Download Sample CSV'**
  String get listOpsDownloadSampleCsv;

  /// No description provided for @listOpsImportSuccessDefault.
  ///
  /// In en, this message translates to:
  /// **'Imported'**
  String get listOpsImportSuccessDefault;

  /// No description provided for @listOpsImportFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Import failed'**
  String get listOpsImportFailedMessage;

  /// No description provided for @listOpsImportFailed.
  ///
  /// In en, this message translates to:
  /// **'Import failed: {error}'**
  String listOpsImportFailed(String error);

  /// No description provided for @listOpsUpload.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get listOpsUpload;

  /// No description provided for @listOpsFilterPurchasesTitle.
  ///
  /// In en, this message translates to:
  /// **'Filter Purchases'**
  String get listOpsFilterPurchasesTitle;

  /// No description provided for @listOpsFilterIncomesTitle.
  ///
  /// In en, this message translates to:
  /// **'Filter Incomes'**
  String get listOpsFilterIncomesTitle;

  /// No description provided for @listOpsFilterExpensesTitle.
  ///
  /// In en, this message translates to:
  /// **'Filter Expenses'**
  String get listOpsFilterExpensesTitle;

  /// No description provided for @listOpsSearchPurchasesHint.
  ///
  /// In en, this message translates to:
  /// **'Search purchases...'**
  String get listOpsSearchPurchasesHint;

  /// No description provided for @listOpsSearchIncomesHint.
  ///
  /// In en, this message translates to:
  /// **'Search incomes...'**
  String get listOpsSearchIncomesHint;

  /// No description provided for @listOpsSearchExpensesHint.
  ///
  /// In en, this message translates to:
  /// **'Search expenses...'**
  String get listOpsSearchExpensesHint;

  /// No description provided for @listOpsPurchasesExport.
  ///
  /// In en, this message translates to:
  /// **'Purchases Export'**
  String get listOpsPurchasesExport;

  /// No description provided for @listOpsIncomesExport.
  ///
  /// In en, this message translates to:
  /// **'Incomes Export'**
  String get listOpsIncomesExport;

  /// No description provided for @listOpsExpensesExport.
  ///
  /// In en, this message translates to:
  /// **'Expenses Export'**
  String get listOpsExpensesExport;

  /// No description provided for @listOpsReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get listOpsReset;

  /// No description provided for @listOpsAddPurchaseUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Add purchase is not available'**
  String get listOpsAddPurchaseUnavailable;

  /// No description provided for @listOpsPleaseSelectWarehouse.
  ///
  /// In en, this message translates to:
  /// **'Please select a warehouse'**
  String get listOpsPleaseSelectWarehouse;

  /// No description provided for @listOpsNoSupplier.
  ///
  /// In en, this message translates to:
  /// **'No supplier'**
  String get listOpsNoSupplier;

  /// No description provided for @listOpsPurchaseImportCsvColumnsHelp.
  ///
  /// In en, this message translates to:
  /// **'Column order: (product_code, quantity, purchase_unit_code, cost, discount_per_unit, tax_name). All columns are required.'**
  String get listOpsPurchaseImportCsvColumnsHelp;

  /// No description provided for @summaryReportCouldNotLoad.
  ///
  /// In en, this message translates to:
  /// **'Could not load summary. Pull to refresh.'**
  String get summaryReportCouldNotLoad;

  /// No description provided for @summaryReportNetProfitLoss.
  ///
  /// In en, this message translates to:
  /// **'Net / Profit Loss'**
  String get summaryReportNetProfitLoss;

  /// No description provided for @summaryReportPurchases.
  ///
  /// In en, this message translates to:
  /// **'Purchases'**
  String get summaryReportPurchases;

  /// No description provided for @summaryReportSales.
  ///
  /// In en, this message translates to:
  /// **'Sales'**
  String get summaryReportSales;

  /// No description provided for @summaryReportReturnedSales.
  ///
  /// In en, this message translates to:
  /// **'Returned Sales'**
  String get summaryReportReturnedSales;

  /// No description provided for @summaryReportReturnedStock.
  ///
  /// In en, this message translates to:
  /// **'Returned Stock'**
  String get summaryReportReturnedStock;

  /// No description provided for @summaryReportReturns.
  ///
  /// In en, this message translates to:
  /// **'Returns'**
  String get summaryReportReturns;

  /// No description provided for @businessSettings.
  ///
  /// In en, this message translates to:
  /// **'Business Settings'**
  String get businessSettings;

  /// No description provided for @businessSettingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage your store locations, branches, and finances'**
  String get businessSettingsSubtitle;

  /// No description provided for @businessSettingsFailedToLoad.
  ///
  /// In en, this message translates to:
  /// **'Failed to load business settings'**
  String get businessSettingsFailedToLoad;

  /// No description provided for @storeInformations.
  ///
  /// In en, this message translates to:
  /// **'Store Informations'**
  String get storeInformations;

  /// No description provided for @financialSettings.
  ///
  /// In en, this message translates to:
  /// **'Financial Settings'**
  String get financialSettings;

  /// No description provided for @storeLocations.
  ///
  /// In en, this message translates to:
  /// **'Store Locations'**
  String get storeLocations;

  /// No description provided for @storeLocationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'List of store locations and contacts.'**
  String get storeLocationsSubtitle;

  /// No description provided for @noStoreLocations.
  ///
  /// In en, this message translates to:
  /// **'No store locations yet.'**
  String get noStoreLocations;

  /// No description provided for @defaultLabel.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get defaultLabel;

  /// No description provided for @numberOfStock.
  ///
  /// In en, this message translates to:
  /// **'# of Stock'**
  String get numberOfStock;

  /// No description provided for @numberOfProductsShort.
  ///
  /// In en, this message translates to:
  /// **'# of Products'**
  String get numberOfProductsShort;

  /// No description provided for @currenciesUsed.
  ///
  /// In en, this message translates to:
  /// **'Currencies Used'**
  String get currenciesUsed;

  /// No description provided for @currenciesUsedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'List of currency options that you can use'**
  String get currenciesUsedSubtitle;

  /// No description provided for @taxConfiguration.
  ///
  /// In en, this message translates to:
  /// **'Tax Configuration'**
  String get taxConfiguration;

  /// No description provided for @taxConfigurationSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage tax rates available across invoices and POS'**
  String get taxConfigurationSubtitle;

  /// No description provided for @exchangeRateLabel.
  ///
  /// In en, this message translates to:
  /// **'Exchange Rate 1:{rate}'**
  String exchangeRateLabel(String rate);

  /// No description provided for @taxRateLabel.
  ///
  /// In en, this message translates to:
  /// **'Rate: {rate}%'**
  String taxRateLabel(String rate);

  /// No description provided for @mailSettings.
  ///
  /// In en, this message translates to:
  /// **'Mail Settings'**
  String get mailSettings;

  /// No description provided for @mailSettingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Configure SMTP details for transactional and notification emails.'**
  String get mailSettingsSubtitle;

  /// No description provided for @mailSettingsRequiredNote.
  ///
  /// In en, this message translates to:
  /// **'The field labels marked with * are required input fields.'**
  String get mailSettingsRequiredNote;

  /// No description provided for @mailSettingsConfigureBelow.
  ///
  /// In en, this message translates to:
  /// **'Configure your mail settings below.'**
  String get mailSettingsConfigureBelow;

  /// No description provided for @mailSettingsFailedToLoad.
  ///
  /// In en, this message translates to:
  /// **'Failed to load mail settings'**
  String get mailSettingsFailedToLoad;

  /// No description provided for @mailSettingsFillRequired.
  ///
  /// In en, this message translates to:
  /// **'Please fill all required fields.'**
  String get mailSettingsFillRequired;

  /// No description provided for @mailSettingsPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Password is required when creating new mail settings.'**
  String get mailSettingsPasswordRequired;

  /// No description provided for @mailDriverField.
  ///
  /// In en, this message translates to:
  /// **'Mail Driver *'**
  String get mailDriverField;

  /// No description provided for @mailHostField.
  ///
  /// In en, this message translates to:
  /// **'Mail Host *'**
  String get mailHostField;

  /// No description provided for @mailPortField.
  ///
  /// In en, this message translates to:
  /// **'Mail Port *'**
  String get mailPortField;

  /// No description provided for @mailAddressField.
  ///
  /// In en, this message translates to:
  /// **'Mail Address *'**
  String get mailAddressField;

  /// No description provided for @mailFromNameField.
  ///
  /// In en, this message translates to:
  /// **'Mail From Name *'**
  String get mailFromNameField;

  /// No description provided for @usernameField.
  ///
  /// In en, this message translates to:
  /// **'Username *'**
  String get usernameField;

  /// No description provided for @passwordField.
  ///
  /// In en, this message translates to:
  /// **'Password *'**
  String get passwordField;

  /// No description provided for @passwordLeaveBlank.
  ///
  /// In en, this message translates to:
  /// **'Password (leave blank to keep)'**
  String get passwordLeaveBlank;

  /// No description provided for @encryptionField.
  ///
  /// In en, this message translates to:
  /// **'Encryption *'**
  String get encryptionField;

  /// No description provided for @encryptionHint.
  ///
  /// In en, this message translates to:
  /// **'tls, ssl or empty'**
  String get encryptionHint;

  /// No description provided for @rolePermissions.
  ///
  /// In en, this message translates to:
  /// **'Role Permissions'**
  String get rolePermissions;

  /// No description provided for @roles.
  ///
  /// In en, this message translates to:
  /// **'Roles'**
  String get roles;

  /// No description provided for @rolesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'View roles and their permissions.'**
  String get rolesSubtitle;

  /// No description provided for @noRolesFound.
  ///
  /// In en, this message translates to:
  /// **'No roles found.'**
  String get noRolesFound;

  /// No description provided for @roleAccessDenied.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have access to role permissions. Only admins can view this page.'**
  String get roleAccessDenied;

  /// No description provided for @failedToLoadRoles.
  ///
  /// In en, this message translates to:
  /// **'Failed to load roles'**
  String get failedToLoadRoles;

  /// No description provided for @addRoleTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Role'**
  String get addRoleTitle;

  /// No description provided for @editRoleTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit role'**
  String get editRoleTitle;

  /// No description provided for @deleteRoleTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete role'**
  String get deleteRoleTitle;

  /// No description provided for @roleNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Role name'**
  String get roleNameLabel;

  /// No description provided for @roleNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter role name'**
  String get roleNameHint;

  /// No description provided for @roleNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get roleNameRequired;

  /// No description provided for @descriptionOptional.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get descriptionOptional;

  /// No description provided for @enterDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter description'**
  String get enterDescription;

  /// No description provided for @roleCreatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Role created successfully'**
  String get roleCreatedSuccess;

  /// No description provided for @roleUpdatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Role updated successfully'**
  String get roleUpdatedSuccess;

  /// No description provided for @roleDeletedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Role deleted successfully'**
  String get roleDeletedSuccess;

  /// No description provided for @failedToCreateRole.
  ///
  /// In en, this message translates to:
  /// **'Failed to create role'**
  String get failedToCreateRole;

  /// No description provided for @failedToUpdateRole.
  ///
  /// In en, this message translates to:
  /// **'Failed to update role'**
  String get failedToUpdateRole;

  /// No description provided for @noPermissionCreateRole.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have permission to create roles.'**
  String get noPermissionCreateRole;

  /// No description provided for @noPermissionEditRole.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have permission to edit roles.'**
  String get noPermissionEditRole;

  /// No description provided for @deleteRoleConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete the role \"{name}\"? Users assigned to this role may lose access.'**
  String deleteRoleConfirm(String name);

  /// No description provided for @editPermissions.
  ///
  /// In en, this message translates to:
  /// **'Edit permissions'**
  String get editPermissions;

  /// No description provided for @permissionsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} permission'**
  String permissionsCount(int count);

  /// No description provided for @permissionsCountPlural.
  ///
  /// In en, this message translates to:
  /// **'{count} permissions'**
  String permissionsCountPlural(int count);

  /// No description provided for @permissionsMore.
  ///
  /// In en, this message translates to:
  /// **'+ {count} more'**
  String permissionsMore(int count);

  /// No description provided for @productReportSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search products...'**
  String get productReportSearchHint;

  /// No description provided for @productReportNoProducts.
  ///
  /// In en, this message translates to:
  /// **'No products found'**
  String get productReportNoProducts;

  /// No description provided for @productReportUnnamed.
  ///
  /// In en, this message translates to:
  /// **'Unnamed product'**
  String get productReportUnnamed;

  /// No description provided for @reportGetReport.
  ///
  /// In en, this message translates to:
  /// **'Get Report'**
  String get reportGetReport;

  /// No description provided for @reportSelectDatePrompt.
  ///
  /// In en, this message translates to:
  /// **'Select a date range and tap \"Get Report\"'**
  String get reportSelectDatePrompt;

  /// No description provided for @reportCouldNotLoadDailySales.
  ///
  /// In en, this message translates to:
  /// **'Could not load daily sales.'**
  String get reportCouldNotLoadDailySales;

  /// No description provided for @reportCouldNotLoadMonthlySales.
  ///
  /// In en, this message translates to:
  /// **'Could not load monthly sales.'**
  String get reportCouldNotLoadMonthlySales;

  /// No description provided for @reportNoProductsFound.
  ///
  /// In en, this message translates to:
  /// **'No products found for the selected range.'**
  String get reportNoProductsFound;

  /// No description provided for @reportNoProductsFoundShort.
  ///
  /// In en, this message translates to:
  /// **'No products found.'**
  String get reportNoProductsFoundShort;

  /// No description provided for @reportNoDataFound.
  ///
  /// In en, this message translates to:
  /// **'No data found for the selected range.'**
  String get reportNoDataFound;

  /// No description provided for @reportPeriodLabel.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get reportPeriodLabel;

  /// No description provided for @reportProductCodesHint.
  ///
  /// In en, this message translates to:
  /// **'Product codes (comma-separated, optional)'**
  String get reportProductCodesHint;

  /// No description provided for @reportSoldQtyOverTime.
  ///
  /// In en, this message translates to:
  /// **'Sold Qty over Time'**
  String get reportSoldQtyOverTime;

  /// No description provided for @reportQty.
  ///
  /// In en, this message translates to:
  /// **'Qty'**
  String get reportQty;

  /// No description provided for @reportTotalSold.
  ///
  /// In en, this message translates to:
  /// **'Total Sold:'**
  String get reportTotalSold;

  /// No description provided for @reportProductsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} products'**
  String reportProductsCount(int count);

  /// No description provided for @reportSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search report...'**
  String get reportSearchHint;

  /// No description provided for @reportExportPrint.
  ///
  /// In en, this message translates to:
  /// **'Export/Print'**
  String get reportExportPrint;

  /// No description provided for @reportRecordsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} records'**
  String reportRecordsCount(int count);

  /// No description provided for @reportRecordsOf.
  ///
  /// In en, this message translates to:
  /// **'{filtered} of {total} records'**
  String reportRecordsOf(int filtered, int total);

  /// No description provided for @reportNoResults.
  ///
  /// In en, this message translates to:
  /// **'No results for \"{query}\"'**
  String reportNoResults(String query);

  /// No description provided for @reportNoPaymentsFound.
  ///
  /// In en, this message translates to:
  /// **'No payments found'**
  String get reportNoPaymentsFound;

  /// No description provided for @reportExportFailed.
  ///
  /// In en, this message translates to:
  /// **'Export failed'**
  String get reportExportFailed;

  /// No description provided for @reportTotalRecords.
  ///
  /// In en, this message translates to:
  /// **'Total records: {count}'**
  String reportTotalRecords(int count);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
