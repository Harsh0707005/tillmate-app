/*
  Role Permissions Screen - Matches web (role index)
  https://freshvalu.usetillmate.com/role
*/

import 'package:flutter/material.dart';
import 'package:salepro/api/role_permissions.dart';
import 'package:salepro/widgets/drawer.dart';

const Color _kPrimaryBlue = Color(0xFF2D71F8);
const Color _kBorderLight = Color(0xFFE5E7EB);
const Color _kTextPrimary = Color(0xFF030712);
const Color _kTextSecondary = Color(0xFF6A7282);
const Color _kTextMuted = Color(0xFF707070);
const double _kRadiusCard = 8;

class RolePermissionsScreen extends StatefulWidget {
  const RolePermissionsScreen({super.key});

  @override
  State<RolePermissionsScreen> createState() => _RolePermissionsScreenState();
}

class _RolePermissionsScreenState extends State<RolePermissionsScreen> {
  RolePermissionsResponse? _data;
  bool _loading = true;
  String? _error;
  bool _accessDenied = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
      _accessDenied = false;
    });
    final result = await RolePermissionsAPI.getRolePermissions();
    if (!mounted) return;
    setState(() {
      _loading = false;
      _data = result.data;
      _accessDenied = result.accessDenied;
      _error = result.errorMessage;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Role Permissions'),
        elevation: 0,
      ),
      drawer: const AppDrawer(),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _accessDenied
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.lock_outline, size: 48, color: _kTextMuted),
                        const SizedBox(height: 16),
                        Text(
                          'You don’t have access to role permissions. Only admins can view this page.',
                          style: TextStyle(color: _kTextSecondary, fontSize: 14),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                )
              : _error != null
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Failed to load roles',
                              style: TextStyle(color: _kTextSecondary),
                              textAlign: TextAlign.center,
                            ),
                            if (_error != null && _error!.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(
                                  _error!,
                                  style: TextStyle(color: _kTextMuted, fontSize: 12),
                                  textAlign: TextAlign.center,
                                ),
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
                            'Roles',
                            style: TextStyle(
                              color: _kTextPrimary,
                              fontSize: 28,
                              fontWeight: FontWeight.w500,
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'View roles and their permissions. Add, edit or set permissions on the web.',
                            style: TextStyle(
                              color: _kTextMuted,
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 24),
                          if (_data == null || _data!.roles.isEmpty)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(_kRadiusCard),
                                border: Border.all(color: _kBorderLight),
                              ),
                              child: Text(
                                'No roles found. Create roles and set permissions on the web.',
                                style: TextStyle(color: _kTextSecondary, fontSize: 14),
                              ),
                            )
                          else
                            ..._data!.roles.map((r) => Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: _RoleCard(role: r),
                                )),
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
                              'To add roles, edit names or set permissions, use Role Permissions on the web.',
                              style: TextStyle(color: _kTextSecondary, fontSize: 14),
                            ),
                          ),
                        ],
                      ),
                    ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({required this.role});

  final RoleWithPermissions role;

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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  role.name,
                  style: TextStyle(
                    color: _kTextPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    height: 1.2,
                  ),
                ),
                if (role.description.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    role.description,
                    style: TextStyle(
                      color: _kTextMuted,
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      height: 1.4,
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFDBE8FE),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: _kPrimaryBlue),
                      ),
                      child: Text(
                        '${role.permissions.length} permission${role.permissions.length == 1 ? '' : 's'}',
                        style: TextStyle(
                          color: _kPrimaryBlue,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (role.permissions.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: const Color(0xFFEFEFEF)),
                ),
              ),
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: role.permissions.take(20).map((p) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3F4F6),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      p,
                      style: TextStyle(
                        color: _kTextSecondary,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            if (role.permissions.length > 20)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: Text(
                  '+ ${role.permissions.length - 20} more',
                  style: TextStyle(color: _kTextMuted, fontSize: 12),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
