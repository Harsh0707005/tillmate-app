/*
  Edit permissions for a role - includes Settings group like web.
*/

import 'package:flutter/material.dart';
import 'package:tillmate/api/role_permissions.dart';
import 'package:tillmate/l10n/app_localizations.dart';
import 'package:tillmate/widgets/toast_overlay.dart';

const Color _kPrimaryBlue = Color(0xFF2D71F8);
const Color _kBorderLight = Color(0xFFE5E7EB);
const Color _kTextPrimary = Color(0xFF030712);
const Color _kTextSecondary = Color(0xFF6A7282);
const Color _kTextMuted = Color(0xFF707070);
const double _kRadiusCard = 8;

class RolePermissionEditScreen extends StatefulWidget {
  const RolePermissionEditScreen({
    super.key,
    required this.roleId,
    required this.roleName,
  });

  final int roleId;
  final String roleName;

  @override
  State<RolePermissionEditScreen> createState() => _RolePermissionEditScreenState();
}

class _RolePermissionEditScreenState extends State<RolePermissionEditScreen> {
  RolePermissionFormResponse? _form;
  bool _loading = true;
  String? _error;
  bool _saving = false;
  final Map<String, bool> _checked = {};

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
    final response = await RolePermissionsAPI.getRolePermissionForm(widget.roleId);
    if (!mounted) return;
    if (response == null) {
      setState(() {
        _loading = false;
        _error = 'Failed to load permissions';
      });
      return;
    }
    final Map<String, bool> checked = {};
    for (final g in response.groups) {
      for (final p in g.permissions) {
        checked[p.key] = p.checked;
      }
    }
    setState(() {
      _form = response;
      _checked.clear();
      _checked.addAll(checked);
      _loading = false;
    });
  }

  List<String> get _selectedPermissions =>
      _checked.entries.where((e) => e.value).map((e) => e.key).toList();

  Future<void> _save() async {
    setState(() => _saving = true);
    final err = await RolePermissionsAPI.setRolePermissions(widget.roleId, _selectedPermissions);
    if (!mounted) return;
    setState(() => _saving = false);
    if (err != null) {
      showErrorToast(context, err);
      return;
    }
    showSuccessToast(context, 'Permissions updated successfully');
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.permissionsForRole(widget.roleName)),
        elevation: 0,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(_error!, style: TextStyle(color: _kTextSecondary), textAlign: TextAlign.center),
                        const SizedBox(height: 12),
                        TextButton(onPressed: _load, child: const Text('Retry')),
                      ],
                    ),
                  ),
                )
              : _form == null
                  ? const SizedBox.shrink()
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: FilledButton(
                              onPressed: _saving ? null : _save,
                              style: FilledButton.styleFrom(
                                backgroundColor: _kPrimaryBlue,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: _saving
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                    )
                                  : const Text('Save', style: TextStyle(fontWeight: FontWeight.bold)),
                            ),
                          ),
                        ),
                        Expanded(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: _form!.groups.map((group) {
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 16),
                                  child: _GroupSection(
                                    groupName: group.name,
                                    permissions: group.permissions,
                                    checked: _checked,
                                    onChanged: (key, value) {
                                      setState(() => _checked[key] = value);
                                    },
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ),
                      ],
                    ),
    );
  }
}

class _GroupSection extends StatelessWidget {
  const _GroupSection({
    required this.groupName,
    required this.permissions,
    required this.checked,
    required this.onChanged,
  });

  final String groupName;
  final List<PermissionItem> permissions;
  final Map<String, bool> checked;
  final void Function(String key, bool value) onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(_kRadiusCard),
        border: Border.all(color: _kBorderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Text(
              groupName,
              style: TextStyle(
                color: _kTextPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            child: Wrap(
              spacing: 12,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: permissions.map((p) {
                final value = checked[p.key] ?? false;
                return InkWell(
                  onTap: () => onChanged(p.key, !value),
                  borderRadius: BorderRadius.circular(6),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 22,
                          height: 22,
                          child: Checkbox(
                            value: value,
                            onChanged: (v) => onChanged(p.key, v ?? false),
                            activeColor: _kPrimaryBlue,
                            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          p.label,
                          style: TextStyle(
                            color: _kTextPrimary,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
