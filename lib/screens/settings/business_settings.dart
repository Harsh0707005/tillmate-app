/*
  Business Settings Screen - Matches web (business_setting.blade.php)
  https://freshvalu.usetillmate.com/setting/business_setting
*/

import 'package:flutter/material.dart';
import 'package:salepro/api/business_settings.dart';
import 'package:salepro/models/warehouse.dart';
import 'package:salepro/widgets/drawer.dart';

// Design tokens to match web
const Color _kPrimaryBlue = Color(0xFF2D71F8);
const Color _kBorderLight = Color(0xFFE5E7EB);
const Color _kTextPrimary = Color(0xFF030712);
const Color _kTextSecondary = Color(0xFF6A7282);
const Color _kTextMuted = Color(0xFF707070);
const Color _kTabBg = Color(0xFFF3F4F6);
const double _kRadiusCard = 8;

class BusinessSettingsScreen extends StatefulWidget {
  const BusinessSettingsScreen({super.key});

  @override
  State<BusinessSettingsScreen> createState() => _BusinessSettingsScreenState();
}

class _BusinessSettingsScreenState extends State<BusinessSettingsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  BusinessSettingsResponse? _data;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (mounted) setState(() {});
    });
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await BusinessSettingsAPI.getBusinessSettings();
      if (mounted) {
        setState(() {
          _data = res;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _loading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Business Settings'),
        elevation: 0,
      ),
      drawer: const AppDrawer(),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header (matches web)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Business Settings',
                  style: TextStyle(
                    color: _kTextPrimary,
                    fontSize: 28,
                    fontWeight: FontWeight.w500,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Manage your store locations, branches, and finances',
                  style: TextStyle(
                    color: _kTextMuted,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          // Pill-style tab bar (matches web: Store Informations, Financial Settings)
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
                  _buildTabChip(0, 'Store Informations'),
                  _buildTabChip(1, 'Financial Settings'),
                ],
              ),
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Failed to load business settings',
                                style: TextStyle(color: _kTextSecondary),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 12),
                              TextButton(
                                onPressed: _load,
                                child: const Text('Retry'),
                              ),
                            ],
                          ),
                        ),
                      )
                    : TabBarView(
                        controller: _tabController,
                        children: [
                          _StoreInformationsTab(data: _data),
                          _FinancialSettingsTab(data: _data),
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
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 2,
                      offset: const Offset(0, 1),
                    ),
                  ]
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

// Store Informations tab - Store Locations list (read-only; add/edit on web)
class _StoreInformationsTab extends StatelessWidget {
  const _StoreInformationsTab({this.data});

  final BusinessSettingsResponse? data;

  @override
  Widget build(BuildContext context) {
    final warehouses = data?.warehouses ?? [];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section header (matches web)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Store Locations',
                  style: TextStyle(
                    color: _kTextPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'List of store locations and contacts. Add or edit locations on the web.',
                  style: TextStyle(
                    color: _kTextMuted,
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          if (warehouses.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(_kRadiusCard),
                border: Border.all(color: _kBorderLight),
              ),
              child: Text(
                'No store locations yet. Add locations in Business Settings on the web.',
                style: TextStyle(color: _kTextSecondary, fontSize: 14),
              ),
            )
          else
            ...warehouses.asMap().entries.map((e) {
              final isDefault = e.key == 0;
              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: _LocationCard(warehouse: e.value, isDefault: isDefault),
              );
            }),
        ],
      ),
    );
  }
}

class _LocationCard extends StatelessWidget {
  const _LocationCard({required this.warehouse, this.isDefault = false});

  final Warehouse warehouse;
  final bool isDefault;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(_kRadiusCard),
        border: Border.all(color: _kBorderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              warehouse.name,
                              style: TextStyle(
                                color: _kTextPrimary,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                height: 1.2,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (isDefault) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFDBE8FE),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(color: _kPrimaryBlue),
                              ),
                              child: Text(
                                'Default',
                                style: TextStyle(
                                  color: _kPrimaryBlue,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        warehouse.address,
                        style: TextStyle(
                          color: _kTextMuted,
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: const Color(0xFFEFEFEF)),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _LabelValue(label: 'Phone Number', value: warehouse.phone ?? '—'),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _LabelValue(
                        label: '# of Products',
                        value: warehouse.numberOfProducts.toString(),
                      ),
                    ),
                    Expanded(
                      child: _LabelValue(
                        label: '# of Stock',
                        value: warehouse.stockQuantity.toString(),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LabelValue extends StatelessWidget {
  const _LabelValue({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: _kTextMuted,
            fontSize: 14,
            fontWeight: FontWeight.w400,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: _kPrimaryBlue,
            fontSize: 16,
            fontWeight: FontWeight.w600,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}

// Financial Settings tab - Currencies Used + Tax Configuration
class _FinancialSettingsTab extends StatelessWidget {
  const _FinancialSettingsTab({this.data});

  final BusinessSettingsResponse? data;

  @override
  Widget build(BuildContext context) {
    final currencies = data?.currencies ?? [];
    final taxes = data?.taxes ?? [];
    final defaultId = data?.defaultCurrencyId;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Currencies Used
          _SectionHeader(
            title: 'Currencies Used',
            subtitle: 'List of currency options that you can use',
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              ...currencies.map(
                (c) => _CurrencyCard(
                  currency: c,
                  isDefault: c.id == defaultId,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          // Tax Configuration
          _SectionHeader(
            title: 'Tax Configuration',
            subtitle: 'Manage tax rates available across invoices and POS',
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: taxes.map((t) => _TaxCard(tax: t)).toList(),
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(_kRadiusCard),
              border: Border.all(color: _kBorderLight),
            ),
            child: Text(
              'To add or edit currencies and taxes, use Business Settings on the web.',
              style: TextStyle(color: _kTextSecondary, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: _kTextPrimary,
            fontSize: 20,
            fontWeight: FontWeight.w500,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: TextStyle(
            color: _kTextSecondary,
            fontSize: 14,
            fontWeight: FontWeight.w400,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}

class _CurrencyCard extends StatelessWidget {
  const _CurrencyCard({required this.currency, this.isDefault = false});

  final BusinessCurrency currency;
  final bool isDefault;

  @override
  Widget build(BuildContext context) {
    final rateStr = currency.exchangeRate == 0
        ? '0'
        : currency.exchangeRate.toStringAsFixed(4).replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minWidth: 200, maxWidth: 400),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _kBorderLight),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 1,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${currency.name} / ${currency.code}',
                  style: TextStyle(
                    color: _kTextPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                  ),
                ),
              ),
              if (isDefault)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDBE8FE),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: _kPrimaryBlue),
                  ),
                  child: Text(
                    'Default',
                    style: TextStyle(
                      color: _kPrimaryBlue,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Exchange Rate 1:$rateStr',
            style: TextStyle(
              color: _kTextSecondary,
              fontSize: 14,
              fontWeight: FontWeight.w500,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _TaxCard extends StatelessWidget {
  const _TaxCard({required this.tax});

  final BusinessTax tax;

  @override
  Widget build(BuildContext context) {
    final rateStr = tax.rate.toStringAsFixed(2).replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minWidth: 200, maxWidth: 400),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _kBorderLight),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 1,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            tax.name,
            style: TextStyle(
              color: _kTextPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w600,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Rate: ${rateStr}%',
            style: TextStyle(
              color: _kTextSecondary,
              fontSize: 14,
              fontWeight: FontWeight.w500,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
