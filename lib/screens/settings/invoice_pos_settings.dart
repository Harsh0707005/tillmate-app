/*
  Invoice & POS Settings Screen - Matches web (setting/invoice)
  https://freshvalu.usetillmate.com/setting/invoice
*/

import 'package:flutter/material.dart';
import 'package:salepro/api/invoice_pos_settings.dart';
import 'package:salepro/widgets/drawer.dart';

const Color _kPrimaryBlue = Color(0xFF2D71F8);
const Color _kBorderLight = Color(0xFFE5E7EB);
const Color _kTextPrimary = Color(0xFF030712);
const Color _kTextSecondary = Color(0xFF6A7282);
const Color _kTextMuted = Color(0xFF707070);
const double _kRadiusCard = 8;

class InvoicePosSettingsScreen extends StatefulWidget {
  const InvoicePosSettingsScreen({super.key});

  @override
  State<InvoicePosSettingsScreen> createState() => _InvoicePosSettingsScreenState();
}

class _InvoicePosSettingsScreenState extends State<InvoicePosSettingsScreen> {
  InvoicePosSettingsResponse? _data;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await InvoicePosSettingsAPI.getInvoicePosSettings();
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
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Invoice & POS Settings'),
        elevation: 0,
      ),
      drawer: const AppDrawer(),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Failed to load settings',
                          style: TextStyle(color: _kTextSecondary),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        TextButton(onPressed: _load, child: const Text('Retry')),
                      ],
                    ),
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header (matches web)
                      Text(
                        'Invoice & POS Settings',
                        style: TextStyle(
                          color: _kTextPrimary,
                          fontSize: 28,
                          fontWeight: FontWeight.w500,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Configure invoice templates and POS defaults. Add or edit on the web.',
                        style: TextStyle(
                          color: _kTextMuted,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Invoice Templates section
                      _SectionHeader(
                        title: 'Invoice Templates',
                        subtitle: 'Templates used for printing invoices',
                      ),
                      const SizedBox(height: 12),
                      _data == null || _data!.invoiceSettings.isEmpty
                          ? _EmptyCard(
                              message:
                                  'No invoice templates yet. Create and manage templates in Invoice & POS Settings on the web.',
                            )
                          : Wrap(
                              spacing: 12,
                              runSpacing: 12,
                              children: _data!.invoiceSettings
                                  .map((inv) => _InvoiceTemplateCard(inv: inv))
                                  .toList(),
                            ),
                      const SizedBox(height: 24),
                      // POS Settings section
                      _SectionHeader(
                        title: 'POS Settings',
                        subtitle: 'Default customer, warehouse, biller and payment options',
                      ),
                      const SizedBox(height: 12),
                      _data != null ? _PosSettingCard(pos: _data!.posSetting) : const SizedBox(),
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
                          'To change default customer, warehouse, biller, payment options or invoice size, use Invoice & POS Settings on the web.',
                          style: TextStyle(color: _kTextSecondary, fontSize: 14),
                        ),
                      ),
                    ],
                  ),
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
            color: _kTextMuted,
            fontSize: 14,
            fontWeight: FontWeight.w400,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(_kRadiusCard),
        border: Border.all(color: _kBorderLight),
      ),
      child: Text(message, style: TextStyle(color: _kTextSecondary, fontSize: 14)),
    );
  }
}

class _InvoiceTemplateCard extends StatelessWidget {
  const _InvoiceTemplateCard({required this.inv});

  final InvoiceTemplateSummary inv;

  @override
  Widget build(BuildContext context) {
    final sizeLabel = inv.size == 'a4' ? 'A4' : (inv.size == '58mm' ? '58mm' : inv.size == '80mm' ? '80mm' : inv.size);
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minWidth: 160, maxWidth: 400),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(_kRadiusCard),
        border: Border.all(color: _kBorderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  inv.templateName.isNotEmpty ? inv.templateName : inv.invoiceName,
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
              if (inv.isDefault == 1)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDBE8FE),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: _kPrimaryBlue),
                  ),
                  child: Text(
                    'Default',
                    style: TextStyle(color: _kPrimaryBlue, fontSize: 10, fontWeight: FontWeight.w600),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Size: $sizeLabel',
            style: TextStyle(color: _kTextMuted, fontSize: 14, fontWeight: FontWeight.w400),
          ),
          if (inv.prefix.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              'Prefix: ${inv.prefix}',
              style: TextStyle(color: _kTextSecondary, fontSize: 13),
            ),
          ],
        ],
      ),
    );
  }
}

class _PosSettingCard extends StatelessWidget {
  const _PosSettingCard({required this.pos});

  final PosSettingSummary pos;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(_kRadiusCard),
        border: Border.all(color: _kBorderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _RowLabelValue(
            label: 'Default Customer',
            value: pos.defaultCustomerName ?? '—',
          ),
          const SizedBox(height: 12),
          _RowLabelValue(
            label: 'Default Warehouse',
            value: pos.defaultWarehouseName ?? '—',
          ),
          const SizedBox(height: 12),
          _RowLabelValue(
            label: 'Default Biller',
            value: pos.defaultBillerName ?? '—',
          ),
          const SizedBox(height: 12),
          _RowLabelValue(
            label: 'Displayed number of product rows',
            value: '${pos.productNumber}',
          ),
          const SizedBox(height: 12),
          _RowLabelValue(
            label: 'Invoice size',
            value: pos.invoiceOption == 'thermal' && pos.thermalInvoiceSize != null
                ? 'Thermal ${pos.thermalInvoiceSize}mm'
                : pos.invoiceOption,
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 140,
                child: Text(
                  'Payment options',
                  style: TextStyle(color: _kTextMuted, fontSize: 14),
                ),
              ),
              Expanded(
                child: Text(
                  pos.paymentOptions.isEmpty ? '—' : pos.paymentOptions.join(', '),
                  style: TextStyle(color: _kTextPrimary, fontSize: 14, fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              _Chip(label: 'Touchscreen keyboard', on: pos.keybordActive),
              _Chip(label: 'Table management', on: pos.isTable),
            ],
          ),
        ],
      ),
    );
  }
}

class _RowLabelValue extends StatelessWidget {
  const _RowLabelValue({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 140,
          child: Text(
            label,
            style: TextStyle(color: _kTextMuted, fontSize: 14),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(color: _kTextPrimary, fontSize: 14, fontWeight: FontWeight.w500),
          ),
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.on});

  final String label;
  final bool on;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: on ? const Color(0xFFDBE8FE) : const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(8),
        border: on ? Border.all(color: _kPrimaryBlue) : null,
      ),
      child: Text(
        '$label: ${on ? 'On' : 'Off'}',
        style: TextStyle(
          color: on ? _kPrimaryBlue : _kTextSecondary,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
