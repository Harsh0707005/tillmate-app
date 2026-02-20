/*
  Account Settings Screen - Matches redesigned web (account_setting.blade.php)
  https://freshvalu.usetillmate.com/setting/account_setting
*/

import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:tillmate/api/account_settings.dart';
import 'package:tillmate/constants/colors.dart';
import 'package:tillmate/constants/spacing.dart';
import 'package:tillmate/providers/account_settings_provider.dart';
import 'package:tillmate/providers/common_data_provider.dart';
import 'package:tillmate/widgets/drawer.dart';
import 'package:tillmate/widgets/pos_menu_button.dart';
import 'package:tillmate/widgets/profile_menu_button.dart';

// Design tokens to match web account settings (Geist, #2D71F8, etc.)
const Color _kPrimaryBlue = Color(0xFF2D71F8);
const Color _kBorderLight = Color(0xFFE5E7EB);
const Color _kCardBorder = Color(0xFFEFEFEF);
const Color _kTextPrimary = Color(0xFF030712);
const Color _kTextSecondary = Color(0xFF6A7282);
const Color _kTextMuted = Color(0xFF707070);
const Color _kRequiredRed = Color(0xFFF14437);
const Color _kTabBg = Color(0xFFF3F4F6);
const double _kInputHeight = 48;
const double _kRadiusInput = 10;
const double _kRadiusCard = 8;
const double _kRadiusButton = 12;

class AccountSettingsScreen extends StatelessWidget {
  const AccountSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AccountSettingsProvider(),
      child: const _AccountSettingsScaffold(),
    );
  }
}

/// Inner stateful widget so [AccountSettingsProvider] is available above it.
class _AccountSettingsScaffold extends StatefulWidget {
  const _AccountSettingsScaffold();

  @override
  State<_AccountSettingsScaffold> createState() => _AccountSettingsScaffoldState();
}

class _AccountSettingsScaffoldState extends State<_AccountSettingsScaffold>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(_onTabChanged);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadSettings();
    });
  }

  void _onTabChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _loadSettings() async {
    final provider = context.read<AccountSettingsProvider>();
    await provider.loadSettings();
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Account Settings"),
        elevation: 0,
        actions: const [PosMenuButton(), ProfileMenuButton()],
      ),
      drawer: const AppDrawer(),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header (matches web: title + subtitle)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Account Settings",
                  style: TextStyle(
                    color: _kTextPrimary,
                    fontSize: 28,
                    fontWeight: FontWeight.w500,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "Manage your store details, billing, and subscription",
                  style: TextStyle(
                    color: _kTextMuted,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          // Pill-style tab bar (matches web)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: _kTabBg,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  _buildTabChip(0, "General Settings"),
                  _buildTabChip(1, "Subscriptions Settings"),
                  _buildTabChip(2, "Integrations"),
                ],
              ),
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: const [
                GeneralSettingsTab(),
                SubscriptionsTab(),
                IntegrationsTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabChip(int index, String label) {
    final isSelected = _tabController.index == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => _tabController.animateTo(index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(6),
            border: isSelected ? Border.all(color: const Color(0xFFF5F5F5)) : null,
            boxShadow: isSelected
                ? [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 2, offset: const Offset(0, 1))]
                : null,
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? _kTextPrimary : const Color(0xFF303030),
              fontSize: 14,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }
}

// General Settings Tab
class GeneralSettingsTab extends StatefulWidget {
  const GeneralSettingsTab({super.key});

  @override
  State<GeneralSettingsTab> createState() => _GeneralSettingsTabState();
}

class _GeneralSettingsTabState extends State<GeneralSettingsTab> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();

  // Form controllers
  final TextEditingController _storeNameController = TextEditingController();
  final TextEditingController _companyNameController = TextEditingController();
  final TextEditingController _taxNumberController = TextEditingController();
  final TextEditingController _decimalDigitsController = TextEditingController();
  final TextEditingController _defaultTaxRateController = TextEditingController();
  final TextEditingController _expiryValueController = TextEditingController();
  final TextEditingController _defaultDiscountController = TextEditingController();

  bool _isInitialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInitialized) {
      _loadSettingsToForm();
      _isInitialized = true;
    }
  }

  void _loadSettingsToForm() {
    final provider = context.watch<AccountSettingsProvider>();
    final settings = provider.settings;

    if (settings != null) {
      _storeNameController.text = settings.siteTitle ?? '';
      _companyNameController.text = settings.companyName ?? '';
      _taxNumberController.text = settings.vatRegistrationNumber ?? '';
      _decimalDigitsController.text = settings.decimal?.toString() ?? '2';
      _defaultTaxRateController.text = settings.defaultTaxRate?.toString() ?? '0';
      _expiryValueController.text = settings.expiryValue ?? '30';
      _defaultDiscountController.text = settings.defaultDiscountValue?.toString() ?? '0';
    }
  }

  @override
  void dispose() {
    _storeNameController.dispose();
    _companyNameController.dispose();
    _taxNumberController.dispose();
    _decimalDigitsController.dispose();
    _defaultTaxRateController.dispose();
    _expiryValueController.dispose();
    _defaultDiscountController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        context.read<AccountSettingsProvider>().setLogoPath(image.path);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error picking image: $e')),
      );
    }
  }

  Future<void> _saveSettings() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final provider = context.read<AccountSettingsProvider>();
    final settings = provider.settings;

    if (settings == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No settings to save')),
      );
      return;
    }

    // Update settings with form values
    provider.updateField('siteTitle', _storeNameController.text);
    provider.updateField('companyName', _companyNameController.text);
    provider.updateField('vatRegistrationNumber', _taxNumberController.text);
    provider.updateField('decimal', int.tryParse(_decimalDigitsController.text));
    provider.updateField('defaultTaxRate', double.tryParse(_defaultTaxRateController.text));
    provider.updateField('expiryValue', _expiryValueController.text);
    provider.updateField('defaultDiscountValue', double.tryParse(_defaultDiscountController.text));

    // Save to backend
    final result = await provider.saveSettings();

    if (!mounted) return;

    if (result.success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Settings saved successfully'),
          backgroundColor: Colors.green,
        ),
      );

      // Refresh common data to update general settings globally
      context.read<CommonDataProvider>().getData();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.message),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AccountSettingsProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (provider.errorMessage != null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 64, color: Colors.red),
                const SizedBox(height: 16),
                Text(
                  provider.errorMessage!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => provider.loadSettings(),
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        if (provider.settings == null) {
          return const Center(
            child: Text('No settings available'),
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // System Configuration (matches web card)
                _buildSectionCard(
                  title: "System Configuration",
                  subtitle: "Basic system settings and branding",
                  children: [
                    _buildLogoRow(provider),
                    const SizedBox(height: 16),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        if (constraints.maxWidth < 500) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _buildTextField(controller: _storeNameController, label: "Store Name", hint: "Enter your Store Name", required: true),
                              const SizedBox(height: 12),
                              _buildTextField(controller: _companyNameController, label: "Company Name", hint: "Enter your company name"),
                              const SizedBox(height: 12),
                              _buildTextField(controller: _taxNumberController, label: "Tax Number", hint: "Enter your tax number"),
                            ],
                          );
                        }
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: _buildTextField(controller: _storeNameController, label: "Store Name", hint: "Enter your Store Name", required: true)),
                            const SizedBox(width: 12),
                            Expanded(child: _buildTextField(controller: _companyNameController, label: "Company Name", hint: "Enter your company name")),
                            const SizedBox(width: 12),
                            Expanded(child: _buildTextField(controller: _taxNumberController, label: "Tax Number", hint: "Enter your tax number")),
                          ],
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Regional Settings
                _buildSectionCard(
                  title: "Regional Settings",
                  subtitle: "Localization and formatting preferences",
                  children: [
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        SizedBox(width: 280, child: _buildDropdown(label: "Time Zone", value: provider.settings!.timezone ?? 'UTC', items: AccountSettingsAPI.getTimezones().map((tz) => tz['value']!).toList(), displayNames: Map.fromEntries(AccountSettingsAPI.getTimezones().map((tz) => MapEntry(tz['value']!, tz['label']!))), onChanged: (v) => provider.updateField('timezone', v), required: true)),
                        SizedBox(width: 200, child: _buildDropdown(label: "Date Format", value: provider.settings!.dateFormat ?? 'yyyy-mm-dd', items: AccountSettingsAPI.getDateFormats(), onChanged: (v) => provider.updateField('dateFormat', v), required: true)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildCurrencyPositionRow(provider),
                  ],
                ),
                const SizedBox(height: 20),

                // Transaction Defaults
                _buildSectionCard(
                  title: "Transaction Defaults",
                  subtitle: "Default values for transactions and calculations",
                  children: [
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        SizedBox(width: 200, child: _buildTextField(controller: _decimalDigitsController, label: "Digits after decimal point", hint: "0-6", keyboardType: TextInputType.number, required: true)),
                        SizedBox(
                          width: 200,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildTextField(controller: _defaultTaxRateController, label: "Default Tax Rate (%)", hint: "Enter your default tax", keyboardType: const TextInputType.numberWithOptions(decimal: true)),
                              const SizedBox(height: 8),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(Icons.info_outline, size: 16, color: _kTextSecondary),
                                  const SizedBox(width: 6),
                                  Expanded(child: Text("This tax will be applied to all POS transactions", style: TextStyle(color: _kTextSecondary, fontSize: 14, height: 1.5))),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        SizedBox(width: 200, child: _buildDropdown(label: "Expiry Duration Type", value: provider.settings!.expiryType ?? 'days', items: const ['days', 'months', 'years'], displayNames: const {'days': 'Days', 'months': 'Months', 'years': 'Years'}, onChanged: (v) => provider.updateField('expiryType', v))),
                        SizedBox(width: 200, child: _buildTextField(controller: _expiryValueController, label: "Expiry Value", hint: "Enter expiry value", keyboardType: TextInputType.number)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        SizedBox(width: 200, child: _buildDropdown(label: "Default Discount Type", value: provider.settings!.defaultDiscountType ?? 'Flat', items: const ['Flat', 'Percentage'], onChanged: (v) => provider.updateField('defaultDiscountType', v))),
                        SizedBox(width: 200, child: _buildTextField(controller: _defaultDiscountController, label: "Default Discount (%)", hint: "Enter your default discount", keyboardType: const TextInputType.numberWithOptions(decimal: true))),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Staff Access
                _buildSectionCard(
                  title: "Staff Access",
                  subtitle: "Control staff permissions and data access",
                  children: [
                    _buildDropdown(label: "Staff Access", value: provider.settings!.staffAccess ?? '1', items: const ['1', '2', '3'], displayNames: const {'1': 'All Records', '2': 'Own Records', '3': 'Warehouse Wise'}, onChanged: (v) => provider.updateField('staffAccess', v), required: true, helperText: "Determines what data staff members can view and modify"),
                  ],
                ),
                const SizedBox(height: 20),

                // Save (matches web: blue button, icon)
                Container(
                  padding: const EdgeInsets.only(top: 20),
                  decoration: BoxDecoration(border: Border(top: BorderSide(color: _kBorderLight))),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Material(
                        color: provider.isSaving ? _kPrimaryBlue.withValues(alpha: 0.7) : _kPrimaryBlue,
                        borderRadius: BorderRadius.circular(_kRadiusButton),
                        child: InkWell(
                          onTap: provider.isSaving ? null : _saveSettings,
                          borderRadius: BorderRadius.circular(_kRadiusButton),
                          child: Container(
                            height: 48,
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            alignment: Alignment.center,
                            child: provider.isSaving
                                ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Colors.white)))
                                : Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.save_outlined, color: Colors.white, size: 20),
                                      const SizedBox(width: 8),
                                      Text("Save", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500)),
                                    ],
                                  ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSectionCard({
    required String title,
    required String subtitle,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(_kRadiusCard),
        border: Border.all(color: _kCardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(color: _kTextPrimary, fontSize: 20, fontWeight: FontWeight.w500, height: 1.2)),
          const SizedBox(height: 8),
          Text(subtitle, style: TextStyle(color: _kTextPrimary, fontSize: 14, fontWeight: FontWeight.w400, height: 1.5)),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  Widget _buildLogoRow(AccountSettingsProvider provider) {
    final logoPath = provider.logoPath;
    final existingLogo = provider.settings?.siteLogo;
    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 400;
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _kBorderLight),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 1.5, offset: const Offset(0, 1))],
          ),
          child: isNarrow
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildLogoCircle(logoPath, existingLogo),
                    const SizedBox(height: 12),
                    _buildLogoLabelAndHint(),
                    const SizedBox(height: 12),
                    Row(children: [_buildUploadButton(provider, logoPath, existingLogo)]),
                  ],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    _buildLogoCircle(logoPath, existingLogo),
                    const SizedBox(width: 16),
                    Expanded(child: _buildLogoLabelAndHint()),
                    _buildUploadButton(provider, logoPath, existingLogo),
                  ],
                ),
        );
      },
    );
  }

  Widget _buildLogoCircle(String? logoPath, String? existingLogo) {
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(color: _kTabBg, borderRadius: BorderRadius.circular(100)),
      clipBehavior: Clip.antiAlias,
      child: logoPath != null
          ? Image.file(File(logoPath), fit: BoxFit.cover)
          : existingLogo != null && existingLogo.isNotEmpty
              ? Image.network(existingLogo, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Icon(Icons.store, size: 26, color: _kTextSecondary))
              : Icon(Icons.store, size: 26, color: _kTextSecondary),
    );
  }

  Widget _buildLogoLabelAndHint() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [Text("Upload Logo Store ", style: TextStyle(color: _kTextPrimary, fontSize: 16, fontWeight: FontWeight.w500)), Text("*", style: TextStyle(color: _kRequiredRed, fontSize: 16, fontWeight: FontWeight.w500))]),
        const SizedBox(height: 4),
        Text("Formats allowed are *png, *jpg. up to 10 MB with a minimum size of 400px by 400px", style: TextStyle(color: _kTextSecondary, fontSize: 12, height: 1.5)),
      ],
    );
  }

  Widget _buildUploadButton(AccountSettingsProvider provider, String? logoPath, String? existingLogo) {
    final hasImage = logoPath != null || (existingLogo != null && existingLogo.isNotEmpty);
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(9),
      child: InkWell(
        onTap: hasImage ? () => provider.setLogoPath(null) : _pickImage,
        borderRadius: BorderRadius.circular(9),
        child: Container(
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          alignment: Alignment.center,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(9), border: Border.all(color: _kBorderLight)),
          child: Text(hasImage ? "Remove" : "Upload", style: TextStyle(color: hasImage ? const Color(0xFFD54033) : _kTextPrimary, fontSize: 12, fontWeight: FontWeight.w500)),
        ),
      ),
    );
  }

  Widget _buildCurrencyPositionRow(AccountSettingsProvider provider) {
    // Web uses "prefix"/"suffix"; support legacy "left"/"right" from API
    final raw = provider.settings!.currencyPosition ?? 'left';
    final value = (raw == 'right' || raw == 'suffix') ? 'suffix' : 'prefix';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Currency Position", style: TextStyle(color: _kTextPrimary, fontSize: 14, fontWeight: FontWeight.w500)),
        const SizedBox(height: 6),
        Row(
          children: [
            _buildRadioOption(provider, "Prefix", "prefix", value),
            const SizedBox(width: 16),
            _buildRadioOption(provider, "Suffix", "suffix", value),
          ],
        ),
      ],
    );
  }

  Widget _buildRadioOption(AccountSettingsProvider provider, String label, String value, String current) {
    final isSelected = current == value;
    return GestureDetector(
      onTap: () => provider.updateField('currencyPosition', value),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: isSelected ? _kPrimaryBlue : Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: _kBorderLight),
            ),
            alignment: Alignment.center,
            child: isSelected ? Container(width: 12, height: 12, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle)) : null,
          ),
          const SizedBox(width: 6),
          Text(label, style: TextStyle(color: _kTextPrimary, fontSize: 14, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    bool required = false,
    TextInputType? keyboardType,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(label, required: required),
        const SizedBox(height: 6),
        SizedBox(
          height: _kInputHeight,
          child: TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            style: TextStyle(color: _kTextPrimary, fontSize: 16, fontWeight: FontWeight.w400),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(color: _kTextSecondary),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(_kRadiusInput), borderSide: BorderSide(color: _kBorderLight)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(_kRadiusInput), borderSide: BorderSide(color: _kBorderLight)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(_kRadiusInput), borderSide: BorderSide(color: _kPrimaryBlue, width: 1.5)),
            ),
            validator: required ? (v) => (v == null || v.isEmpty) ? 'Required' : null : null,
          ),
        ),
      ],
    );
  }

  Widget _buildDropdown({
    required String label,
    required String value,
    required List<String> items,
    Map<String, String>? displayNames,
    required ValueChanged<String?> onChanged,
    bool required = false,
    String? helperText,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(label, required: required),
        const SizedBox(height: 6),
        SizedBox(
          height: _kInputHeight,
          child: DropdownButtonFormField<String>(
            value: items.contains(value) ? value : items.first,
            items: items.map((item) => DropdownMenuItem(value: item, child: Text(displayNames?[item] ?? item, style: TextStyle(color: _kTextPrimary, fontSize: 16))) ).toList(),
            onChanged: onChanged,
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(_kRadiusInput), borderSide: BorderSide(color: _kBorderLight)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(_kRadiusInput), borderSide: BorderSide(color: _kBorderLight)),
            ),
          ),
        ),
        if (helperText != null) ...[const SizedBox(height: 8), Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(Icons.info_outline, size: 16, color: _kTextSecondary), const SizedBox(width: 6), Expanded(child: Text(helperText, style: TextStyle(color: _kTextSecondary, fontSize: 14, height: 1.5)))])],
      ],
    );
  }

  Widget _buildLabel(String text, {bool required = false}) {
    return Row(
      children: [
        Text(text, style: TextStyle(color: _kTextPrimary, fontSize: 14, fontWeight: FontWeight.w500)),
        if (required) Text(' *', style: TextStyle(color: _kRequiredRed, fontSize: 14, fontWeight: FontWeight.w500)),
      ],
    );
  }
}

// Subscriptions Tab - Matches web styling (trial banner, cards)
class SubscriptionsTab extends StatelessWidget {
  const SubscriptionsTab({super.key});

  @override
  Widget build(BuildContext context) {
    const bool isOnTrial = true;
    const int trialDaysRemaining = 14;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isOnTrial)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFFFEF3C7), Color(0xFFFDE68A)], begin: Alignment.centerLeft, end: Alignment.centerRight),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFFCD34D)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline, color: const Color(0xFFD97706), size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "You are on a free trial ($trialDaysRemaining days remaining)",
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF92400E), height: 1.5),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Subscribe to a plan below to continue using the platform after your trial ends.",
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w400, color: const Color(0xFF78350F), height: 1.5),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 20),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(_kRadiusCard),
              border: Border.all(color: _kCardBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Subscription Type", style: TextStyle(color: _kTextSecondary, fontSize: 12, fontWeight: FontWeight.w400)),
                const SizedBox(height: 8),
                Text(isOnTrial ? "Free Trial" : "Active", style: TextStyle(color: isOnTrial ? const Color(0xFFD97706) : _kTextPrimary, fontSize: 18, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Integrations Tab - Matches web (integration cards + Coming soon section)
class IntegrationsTab extends StatelessWidget {
  const IntegrationsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Integrations section (matches web card)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(_kRadiusCard),
              border: Border.all(color: const Color(0xFFF5F5F5)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Integrations", style: TextStyle(color: _kTextPrimary, fontSize: 20, fontWeight: FontWeight.w500, height: 1.2)),
                const SizedBox(height: 8),
                Text("Connect with third-party services and tools", style: TextStyle(color: _kTextPrimary, fontSize: 14, fontWeight: FontWeight.w400, height: 1.5)),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 20,
                  runSpacing: 20,
                  children: [
                    _IntegrationCard(
                      title: "Powertranz",
                      subtitle: "Payment Gateway",
                      onTap: () => _showPowertranzInfo(context),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          // More Available Integrations (Coming soon) - first row only, fully blurred
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFF5F5F5)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("More Available Integrations (Coming soon)", style: TextStyle(color: _kTextPrimary, fontSize: 20, fontWeight: FontWeight.w500, height: 1.2)),
                const SizedBox(height: 8),
                Text("Popular integrations to get you started", style: TextStyle(color: _kTextPrimary, fontSize: 14, fontWeight: FontWeight.w400, height: 1.5)),
                const SizedBox(height: 20),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          _ComingSoonCard(title: "Starbucks", subtitle: "United States"),
                          SizedBox(width: 20),
                          _ComingSoonCard(title: "Burger King", subtitle: "United States"),
                        ],
                      ),
                      Positioned.fill(
                        child: ClipRect(
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                            child: Container(color: Colors.white.withValues(alpha: 0.15)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showPowertranzInfo(BuildContext context) {
    showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 420),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Powertranz (Payment Gateway)", style: TextStyle(color: _kTextPrimary, fontSize: 18, fontWeight: FontWeight.w500)),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                "Powertranz is a payment gateway that enables QR and card payments at the point of sale. Configure your Merchant ID, password, and hosted page settings in Account Settings to enable QR payment in the app.",
                style: TextStyle(color: _kTextSecondary, fontSize: 14, height: 1.5),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _kPrimaryBlue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text("Got it"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IntegrationCard extends StatelessWidget {
  const _IntegrationCard({required this.title, required this.subtitle, required this.onTap});

  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: 169,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _kBorderLight),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                height: 169,
                margin: const EdgeInsets.all(1),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFDFDFDF)),
                ),
                padding: const EdgeInsets.all(16),
                child: Center(
                  child: Icon(Icons.credit_card, size: 64, color: _kTextSecondary),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(0, 16, 0, 16),
                child: Column(
                  children: [
                    Text(title, textAlign: TextAlign.center, style: TextStyle(color: _kTextPrimary, fontSize: 18, fontWeight: FontWeight.w500)),
                    const SizedBox(height: 4),
                    Text(subtitle, textAlign: TextAlign.center, style: TextStyle(color: _kTextSecondary, fontSize: 12, fontWeight: FontWeight.w500)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ComingSoonCard extends StatelessWidget {
  const _ComingSoonCard({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: 0.6,
      child: Container(
        width: 169,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _kBorderLight),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 138,
              margin: const EdgeInsets.all(1),
              decoration: BoxDecoration(
                color: const Color(0xFFDFDFDF),
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 16, 0, 16),
              child: Column(
                children: [
                  Text(title, textAlign: TextAlign.center, style: TextStyle(color: _kTextPrimary, fontSize: 18, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 4),
                  Text(subtitle, textAlign: TextAlign.center, style: TextStyle(color: _kTextSecondary, fontSize: 12, fontWeight: FontWeight.w500)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
