/*
  Mail Settings Screen - Matches web (setting/mail_setting)
  https://freshvalu.usetillmate.com/setting/mail_setting
*/

import 'package:flutter/material.dart';
import 'package:tillmate/api/mail_settings.dart';
import 'package:tillmate/widgets/drawer.dart';
import 'package:tillmate/widgets/pos_menu_button.dart';
import 'package:tillmate/widgets/profile_menu_button.dart';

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
  bool _saving = false;
  String? _error;

  final _driverController = TextEditingController();
  final _hostController = TextEditingController();
  final _portController = TextEditingController();
  final _fromAddressController = TextEditingController();
  final _fromNameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _encryptionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _driverController.dispose();
    _hostController.dispose();
    _portController.dispose();
    _fromAddressController.dispose();
    _fromNameController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _encryptionController.dispose();
    super.dispose();
  }

  void _fillFromData(MailSettingSummary? d) {
    _driverController.text = d?.driver ?? '';
    _hostController.text = d?.host ?? '';
    _portController.text = d?.port ?? '';
    _fromAddressController.text = d?.fromAddress ?? '';
    _fromNameController.text = d?.fromName ?? '';
    _usernameController.text = d?.username ?? '';
    _passwordController.clear();
    _encryptionController.text = d?.encryption ?? '';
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
        _fillFromData(res);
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

  Future<void> _save() async {
    final driver = _driverController.text.trim();
    final host = _hostController.text.trim();
    final port = _portController.text.trim();
    final fromAddress = _fromAddressController.text.trim();
    final fromName = _fromNameController.text.trim();
    final username = _usernameController.text.trim();
    final password = _passwordController.text;
    final encryption = _encryptionController.text.trim();

    if (driver.isEmpty || host.isEmpty || port.isEmpty ||
        fromAddress.isEmpty || fromName.isEmpty || username.isEmpty ||
        encryption.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please fill all required fields.')),
        );
      }
      return;
    }

    if (_data == null && password.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Password is required when creating new mail settings.')),
        );
      }
      return;
    }

    setState(() => _saving = true);
    try {
      final result = await MailSettingsAPI.saveMailSettings(
        driver: driver,
        host: host,
        port: port,
        fromAddress: fromAddress,
        fromName: fromName,
        username: username,
        encryption: encryption,
        password: password.isEmpty ? null : password,
      );
      if (!mounted) return;
      setState(() => _saving = false);
      if (result['success'] == true) {
        _load();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['message']?.toString() ?? 'Saved')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['message']?.toString() ?? 'Failed')),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mail Settings'),
        elevation: 0,
        actions: const [PosMenuButton(), ProfileMenuButton()],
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
                            if (_data == null)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 16),
                                child: Text(
                                  'Configure your mail settings below.',
                                  style: TextStyle(color: _kTextSecondary, fontSize: 14),
                                ),
                              ),
                            _EditableField(label: 'Mail Driver *', controller: _driverController, hint: 'smtp'),
                            const SizedBox(height: 16),
                            _EditableField(label: 'Mail Host *', controller: _hostController, hint: 'smtp.example.com'),
                            const SizedBox(height: 16),
                            _EditableField(label: 'Mail Port *', controller: _portController, hint: '587'),
                            const SizedBox(height: 16),
                            _EditableField(label: 'Mail Address *', controller: _fromAddressController, hint: 'noreply@example.com', keyboardType: TextInputType.emailAddress),
                            const SizedBox(height: 16),
                            _EditableField(label: 'Mail From Name *', controller: _fromNameController, hint: 'Your Business'),
                            const SizedBox(height: 16),
                            _EditableField(label: 'Username *', controller: _usernameController, hint: 'SMTP username'),
                            const SizedBox(height: 16),
                            _EditableField(
                              label: _data == null ? 'Password *' : 'Password (leave blank to keep)',
                              controller: _passwordController,
                              hint: _data?.passwordSet == true ? '••••••••' : 'SMTP password',
                              obscureText: true,
                            ),
                            const SizedBox(height: 16),
                            _EditableField(label: 'Encryption *', controller: _encryptionController, hint: 'tls, ssl or empty'),
                            const SizedBox(height: 24),
                            SizedBox(
                              width: double.infinity,
                              height: 48,
                              child: ElevatedButton(
                                onPressed: _saving ? null : _save,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: _kPrimaryBlue,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                ),
                                child: _saving
                                    ? const SizedBox(
                                        height: 24,
                                        width: 24,
                                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                      )
                                    : const Text('Save'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}

class _EditableField extends StatelessWidget {
  const _EditableField({
    required this.label,
    required this.controller,
    this.hint,
    this.obscureText = false,
    this.keyboardType,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final bool obscureText;
  final TextInputType? keyboardType;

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
        TextField(
          controller: controller,
          obscureText: obscureText,
          keyboardType: keyboardType,
          style: TextStyle(color: _kTextPrimary, fontSize: 16),
          decoration: InputDecoration(
            hintText: hint ?? '—',
            hintStyle: TextStyle(color: _kTextMuted, fontSize: 16),
            filled: true,
            fillColor: const Color(0xFFF9FAFB),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: _kBorderLight),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: _kBorderLight),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: _kPrimaryBlue, width: 1.5),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          ),
        ),
      ],
    );
  }
}
