/*
  Author Name: Harsh Master
  File Name: add_customer_bottom_sheet
  Description: Bottom sheet for quickly adding a customer from POS screen.
*/

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:salepro/constants/colors.dart';
import 'package:salepro/utils/is_dark.dart';

class AddCustomerBottomSheet extends StatefulWidget {
  final String? serverUrl;
  final String? token;
  final String? setupToken;

  const AddCustomerBottomSheet({
    Key? key,
    this.serverUrl,
    this.token,
    this.setupToken,
  }) : super(key: key);

  @override
  State<AddCustomerBottomSheet> createState() => _AddCustomerBottomSheetState();
}

class _AddCustomerBottomSheetState extends State<AddCustomerBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  bool _isLoadingGroups = true;

  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();

  String? _selectedGroupId;
  List<Map<String, dynamic>> _customerGroups = [];
  Map<String, String> _fieldErrors = {};

  @override
  void initState() {
    super.initState();
    _fetchCustomerGroups();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _fetchCustomerGroups() async {
    try {
      final uri = Uri.parse('${widget.serverUrl}/customer-groups-list').replace(
        queryParameters: {'token': widget.setupToken ?? ''},
      );
      final response = await http.get(uri, headers: {
        'Authorization': 'Bearer ${widget.token}',
        'Accept': 'application/json',
      });

      if (response.statusCode == 200 && mounted) {
        final data = jsonDecode(response.body);
        setState(() {
          _customerGroups = List<Map<String, dynamic>>.from(data['data'] ?? []);
          _isLoadingGroups = false;
        });
      } else if (mounted) {
        setState(() => _isLoadingGroups = false);
      }
    } catch (e) {
      debugPrint('Error loading customer groups: $e');
      if (mounted) setState(() => _isLoadingGroups = false);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedGroupId == null) {
      setState(() => _fieldErrors = {'customer_group_id': 'Please select a customer group'});
      return;
    }

    setState(() {
      _isLoading = true;
      _fieldErrors = {};
    });

    try {
      final uri = Uri.parse('${widget.serverUrl}/customers').replace(
        queryParameters: {'token': widget.setupToken ?? ''},
      );

      final response = await http.post(
        uri,
        headers: {
          'Authorization': 'Bearer ${widget.token}',
          'Accept': 'application/json',
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: {
          'customer_name': _nameController.text.trim(),
          'customer_group_id': _selectedGroupId!,
          'phone_number': _phoneController.text.trim(),
          'email': _emailController.text.trim(),
        },
      );

      if (mounted) {
        if (response.statusCode == 200 || response.statusCode == 201) {
          final data = jsonDecode(response.body);
          final customer = data['data'];
          Navigator.pop(context, {
            'id': customer?['id'],
            'name': customer?['name'] ?? _nameController.text.trim(),
            'phone_number': customer?['phone_number'] ?? _phoneController.text.trim(),
          });
        } else {
          setState(() => _isLoading = false);
          try {
            final error = jsonDecode(response.body);
            if (error['errors'] != null && error['errors'] is Map) {
              final errs = Map<String, dynamic>.from(error['errors']);
              setState(() {
                _fieldErrors = errs.map((key, value) =>
                    MapEntry(key, value is List ? value.first.toString() : value.toString()));
              });
            } else {
              _showError(error['message'] ?? 'Failed to add customer');
            }
          } catch (_) {
            _showError('Failed with status: ${response.statusCode}');
          }
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        _showError('Error: $e');
      }
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.red[600]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = useThemeMode(context, light: false, dark: true);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return SafeArea(
      top: false,
      child: Container(
        padding: EdgeInsets.fromLTRB(20, 8, 20, 20 + bottomInset),
        decoration: BoxDecoration(
          color: isDark ? AppColors.greyscaleColor[800] : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
          // Drag handle
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: AppColors.greyscaleColor[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header
          Row(
            children: [
              Text(
                'Add Customer',
                style: TextStyle(
                  fontFamily: 'Geist',
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : AppColors.greyscaleColor[900],
                ),
              ),
              const Spacer(),
              IconButton(
                icon: Icon(Icons.close, color: AppColors.greyscaleColor[400]),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Form
          Form(
            key: _formKey,
            child: Column(
              children: [
                // Customer Group Dropdown
                _buildDropdown(isDark),
                if (_fieldErrors.containsKey('customer_group_id'))
                  _errorText(_fieldErrors['customer_group_id']!),
                const SizedBox(height: 12),

                // Name
                _buildTextField(
                  controller: _nameController,
                  hint: 'Customer Name *',
                  icon: Icons.person_outline,
                  isDark: isDark,
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Name is required' : null,
                  error: _fieldErrors['customer_name'],
                ),
                const SizedBox(height: 12),

                // Phone
                _buildTextField(
                  controller: _phoneController,
                  hint: 'Phone Number *',
                  icon: Icons.phone_outlined,
                  isDark: isDark,
                  keyboardType: TextInputType.phone,
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Phone is required' : null,
                  error: _fieldErrors['phone_number'],
                ),
                const SizedBox(height: 12),

                // Email
                _buildTextField(
                  controller: _emailController,
                  hint: 'Email (optional)',
                  icon: Icons.email_outlined,
                  isDark: isDark,
                  keyboardType: TextInputType.emailAddress,
                  error: _fieldErrors['email'],
                ),
                const SizedBox(height: 20),

                // Submit Button
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2D71F8),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Add Customer',
                            style: TextStyle(
                              fontFamily: 'Geist',
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDropdown(bool isDark) {
    if (_isLoadingGroups) {
      return Container(
        height: 48,
        decoration: BoxDecoration(
          color: isDark ? AppColors.greyscaleColor[700] : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isDark ? AppColors.greyscaleColor[600]! : AppColors.greyscaleColor[200]!,
          ),
        ),
        child: const Center(child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))),
      );
    }

    return DropdownButtonFormField<String>(
      value: _selectedGroupId,
      isExpanded: false,
      hint: Text(
        'Customer Group *',
        style: TextStyle(
          fontFamily: 'Geist',
          fontSize: 14,
          color: AppColors.greyscaleColor[400],
        ),
      ),
      items: _customerGroups.map((g) {
        return DropdownMenuItem<String>(
          value: g['id']?.toString(),
          child: Text(
            g['name']?.toString() ?? '',
            style: TextStyle(
              fontFamily: 'Geist',
              fontSize: 14,
              color: isDark ? Colors.white : AppColors.greyscaleColor[900],
            ),
          ),
        );
      }).toList(),
      onChanged: (val) => setState(() {
        _selectedGroupId = val;
        _fieldErrors.remove('customer_group_id');
      }),
      dropdownColor: isDark ? AppColors.greyscaleColor[700] : Colors.white,
      decoration: InputDecoration(
        prefixIcon: Icon(Icons.group_outlined, size: 20, color: AppColors.greyscaleColor[400]),
        filled: true,
        fillColor: isDark ? AppColors.greyscaleColor[700] : Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(
            color: isDark ? AppColors.greyscaleColor[600]! : AppColors.greyscaleColor[200]!,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(
            color: isDark ? AppColors.greyscaleColor[600]! : AppColors.greyscaleColor[200]!,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF2D71F8), width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required bool isDark,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    String? error,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          validator: validator,
          style: TextStyle(
            fontFamily: 'Geist',
            fontSize: 14,
            color: isDark ? Colors.white : AppColors.greyscaleColor[900],
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              fontFamily: 'Geist',
              fontSize: 14,
              color: AppColors.greyscaleColor[400],
            ),
            prefixIcon: Icon(icon, size: 20, color: AppColors.greyscaleColor[400]),
            filled: true,
            fillColor: isDark ? AppColors.greyscaleColor[700] : Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: isDark ? AppColors.greyscaleColor[600]! : AppColors.greyscaleColor[200]!,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: error != null
                    ? Colors.red[400]!
                    : (isDark ? AppColors.greyscaleColor[600]! : AppColors.greyscaleColor[200]!),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFF2D71F8), width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          ),
        ),
        if (error != null) _errorText(error),
      ],
    );
  }

  Widget _errorText(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 4, left: 12),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: 'Geist',
          fontSize: 12,
          color: Colors.red[400],
        ),
      ),
    );
  }
}
