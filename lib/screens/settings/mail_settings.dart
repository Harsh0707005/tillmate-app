/*
  Mail Settings Screen - Matches web (setting/mail_setting)
  https://freshvalu.usetillmate.com/setting/mail_setting
*/

import 'package:flutter/material.dart';
import 'package:salepro/api/mail_settings.dart';
import 'package:salepro/widgets/drawer.dart';

const Color _kPrimaryBlue = Color(0xFF2D71F8);
const Color _kBorderLight = Color(0xFFE5E7EB);
const Color _kTextPrimary = Color(0xFF030712);
const Color _kTextSecondary = Color(0xFF6A7282);
const Color _kTextMuted = Color(0xFF707070);
const double _kRadiusCard = 8;
const double _kInputHeight = 48;

class MailSettingsScreen extends StatefulWidget {
  const MailSettingsScreen({super.key});

  @override
  State<MailSettingsScreen> createState() => _MailSettingsScreenState();
}

class _MailSettingsScreenState extends State<MailSettingsScreen> {
  MailSettingSummary? _data;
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
      final res = await MailSettingsAPI.getMailSettings();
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
        title: const Text('Mail Settings'),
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
                          'Failed to load mail settings',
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
                      Text(
                        'Mail Settings',
                        style: TextStyle(
                          color: _kTextPrimary,
                          fontSize: 28,
                          fontWeight: FontWeight.w500,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Configure SMTP details for transactional and notification emails.',
                        style: TextStyle(
                          color: _kTextMuted,
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'The field labels marked with * are required input fields.',
                        style: TextStyle(
                          color: _kTextSecondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 24),
                      if (_data == null)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(_kRadiusCard),
                            border: Border.all(color: _kBorderLight),
                          ),
                          child: Text(
                            'Mail is not configured yet. Set up SMTP in Mail Settings on the web.',
                            style: TextStyle(color: _kTextSecondary, fontSize: 14),
                          ),
                        )
                      else
                        Container(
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
                              _ReadOnlyField(label: 'Mail Driver *', value: _data!.driver),
                              const SizedBox(height: 16),
                              _ReadOnlyField(label: 'Mail Host *', value: _data!.host),
                              const SizedBox(height: 16),
                              _ReadOnlyField(label: 'Mail Port *', value: _data!.port),
                              const SizedBox(height: 16),
                              _ReadOnlyField(label: 'Mail Address *', value: _data!.fromAddress),
                              const SizedBox(height: 16),
                              _ReadOnlyField(label: 'Mail From Name *', value: _data!.fromName),
                              const SizedBox(height: 16),
                              _ReadOnlyField(label: 'Username *', value: _data!.username),
                              const SizedBox(height: 16),
                              _ReadOnlyField(
                                label: 'Password *',
                                value: _data!.passwordSet ? '••••••••' : '—',
                              ),
                              const SizedBox(height: 16),
                              _ReadOnlyField(label: 'Encryption *', value: _data!.encryption),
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
                          border: Border.all(color: _kBorderLight),
                        ),
                        child: Text(
                          'To change mail settings, use Mail Settings on the web.',
                          style: TextStyle(color: _kTextSecondary, fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}

class _ReadOnlyField extends StatelessWidget {
  const _ReadOnlyField({required this.label, required this.value});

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
            color: _kTextPrimary,
            fontSize: 14,
            fontWeight: FontWeight.w500,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          height: _kInputHeight,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFFF9FAFB),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: _kBorderLight),
          ),
          alignment: Alignment.centerLeft,
          child: Text(
            value.isEmpty ? '—' : value,
            style: TextStyle(
              color: value.isEmpty ? _kTextMuted : _kTextPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
      ],
    );
  }
}
