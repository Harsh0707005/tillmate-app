/*
  Role Permissions Screen - Matches web (role index)
  https://freshvalu.usetillmate.com/role
*/

import 'package:flutter/material.dart';
import 'package:tillmate/l10n/app_localizations.dart';
import 'package:tillmate/api/role_permissions.dart';
import 'package:tillmate/screens/settings/role_permission_edit_screen.dart';
import 'package:tillmate/widgets/drawer.dart';
import 'package:tillmate/widgets/app_bar_actions.dart';
import 'package:tillmate/widgets/toast_overlay.dart';

const Color _kPrimaryBlue = Color(0xFF2D71F8);
const Color _kBorderLight = Color(0xFFE5E7EB);
const Color _kTextPrimary = Color(0xFF030712);
const Color _kTextSecondary = Color(0xFF6A7282);
const Color _kTextMuted = Color(0xFF707070);
const double _kRadiusCard = 8;
const double _kModalRadius = 16;
const Color _kMenuBg = Colors.white;
const Color _kMenuText = Color(0xFF030712);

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

  void _showAddRoleDialog() {
    final loc = AppLocalizations.of(context)!;
    final nameController = TextEditingController();
    final descriptionController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    bool submitting = false;
    String? dialogError;

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black54,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              insetPadding: const EdgeInsets.symmetric(horizontal: 24),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(_kModalRadius)),
              title: Text(loc.addRoleTitle),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (dialogError != null && dialogError!.isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Text(
                            dialogError!,
                            style: const TextStyle(color: Color(0xFFE34E4E), fontSize: 13),
                          ),
                        ),
                      ],
                      TextFormField(
                        controller: nameController,
                        decoration: InputDecoration(
                          labelText: loc.roleNameLabel,
                          hintText: loc.roleNameHint,
                          border: const OutlineInputBorder(),
                        ),
                        textCapitalization: TextCapitalization.words,
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) return loc.roleNameRequired;
                          return null;
                        },
                        onChanged: (_) => setDialogState(() => dialogError = null),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: descriptionController,
                        decoration: InputDecoration(
                          labelText: loc.descriptionOptional,
                          hintText: loc.enterDescription,
                          border: const OutlineInputBorder(),
                          alignLabelWithHint: true,
                        ),
                        maxLines: 3,
                        onChanged: (_) => setDialogState(() => dialogError = null),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: submitting ? null : () => Navigator.of(ctx).pop(),
                  child: Text(loc.cancel),
                ),
                FilledButton(
                  onPressed: submitting
                      ? null
                      : () async {
                          if (!formKey.currentState!.validate()) return;
                          setDialogState(() {
                            submitting = true;
                            dialogError = null;
                          });
                          final name = nameController.text;
                          final description = descriptionController.text;
                          final result = await RolePermissionsAPI.createRole(
                            name: name,
                            description: description,
                          );
                          if (!ctx.mounted) return;
                          setDialogState(() => submitting = false);
                          if (result.accessDenied) {
                            setDialogState(() => dialogError = loc.noPermissionCreateRole);
                            return;
                          }
                          if (!result.success) {
                            setDialogState(() => dialogError = result.errorMessage ?? loc.failedToCreateRole);
                            return;
                          }
                          Navigator.of(ctx).pop();
                          _load();
                          if (context.mounted) {
                            showSuccessToast(context, loc.roleCreatedSuccess);
                          }
                        },
                  child: submitting ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : Text(loc.addRoleTitle),
                ),
              ],
            );
          },
        );
      },
    ).then((_) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        nameController.dispose();
        descriptionController.dispose();
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(loc.rolePermissions),
        elevation: 0,
        actions: kAppBarTrailingWithProfile,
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
                          loc.roleAccessDenied,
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
                              loc.failedToLoadRoles,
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
                            TextButton(onPressed: _load, child: Text(loc.posRetry)),
                          ],
                        ),
                      ),
                    )
                  : SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      loc.roles,
                                      style: const TextStyle(
                                        color: _kTextPrimary,
                                        fontSize: 28,
                                        fontWeight: FontWeight.w500,
                                        height: 1.2,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      loc.rolesSubtitle,
                                      style: const TextStyle(
                                        color: _kTextMuted,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w400,
                                        height: 1.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (!_accessDenied && _error == null)
                                Material(
                                  color: _kPrimaryBlue,
                                  borderRadius: BorderRadius.circular(_kRadiusCard),
                                  child: InkWell(
                                    onTap: _showAddRoleDialog,
                                    borderRadius: BorderRadius.circular(_kRadiusCard),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(Icons.add, color: Colors.white, size: 20),
                                          const SizedBox(width: 8),
                                          Text(
                                            loc.addRoleTitle,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                            ],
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
                                loc.noRolesFound,
                                style: TextStyle(color: _kTextSecondary, fontSize: 14),
                              ),
                            )
                          else
                            ..._data!.roles.map((r) => Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: _RoleCard(role: r, onRefresh: _load),
                                )),
                        ],
                      ),
                    ),
    );
  }
}

void _showEditRoleDialog(BuildContext context, RoleWithPermissions role, VoidCallback onRefresh) {
  final nameController = TextEditingController(text: role.name);
  final descriptionController = TextEditingController(text: role.description);
  final formKey = GlobalKey<FormState>();
  bool submitting = false;
  String? dialogError;

  showDialog<void>(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.black54,
    builder: (ctx) {
      return StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            insetPadding: const EdgeInsets.symmetric(horizontal: 24),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(_kModalRadius)),
            title: Text(AppLocalizations.of(context)!.editRoleTitle),
            content: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (dialogError != null && dialogError!.isNotEmpty) ...[
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Text(
                          dialogError!,
                          style: const TextStyle(color: Color(0xFFE34E4E), fontSize: 13),
                        ),
                      ),
                    ],
                    TextFormField(
                      controller: nameController,
                      decoration: InputDecoration(
                        labelText: AppLocalizations.of(context)!.roleNameLabel,
                        hintText: AppLocalizations.of(context)!.roleNameHint,
                        border: const OutlineInputBorder(),
                      ),
                      textCapitalization: TextCapitalization.words,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return AppLocalizations.of(context)!.roleNameRequired;
                        return null;
                      },
                      onChanged: (_) => setDialogState(() => dialogError = null),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: descriptionController,
                      decoration: InputDecoration(
                        labelText: AppLocalizations.of(context)!.descriptionOptional,
                        hintText: AppLocalizations.of(context)!.enterDescription,
                        border: const OutlineInputBorder(),
                        alignLabelWithHint: true,
                      ),
                      maxLines: 3,
                      onChanged: (_) => setDialogState(() => dialogError = null),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: submitting ? null : () => Navigator.of(ctx).pop(),
                child: Text(AppLocalizations.of(context)!.cancel),
              ),
              FilledButton(
                onPressed: submitting
                    ? null
                    : () async {
                        if (!formKey.currentState!.validate()) return;
                        setDialogState(() {
                          submitting = true;
                          dialogError = null;
                        });
                        final name = nameController.text;
                        final description = descriptionController.text;
                        final loc = AppLocalizations.of(context)!;
                        final result = await RolePermissionsAPI.updateRole(
                          id: role.id,
                          name: name,
                          description: description,
                        );
                        if (!ctx.mounted) return;
                        setDialogState(() => submitting = false);
                        if (result.accessDenied) {
                          setDialogState(() => dialogError = loc.noPermissionEditRole);
                          return;
                        }
                        if (!result.success) {
                          setDialogState(() => dialogError = result.errorMessage ?? loc.failedToUpdateRole);
                          return;
                        }
                        Navigator.of(ctx).pop();
                        onRefresh();
                        if (context.mounted) {
                          showSuccessToast(context, loc.roleUpdatedSuccess);
                        }
                      },
                style: FilledButton.styleFrom(backgroundColor: _kPrimaryBlue),
                child: submitting
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : Text(AppLocalizations.of(context)!.save),
              ),
            ],
          );
        },
      );
    },
  ).then((_) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      nameController.dispose();
      descriptionController.dispose();
    });
  });
}

void _showDeleteRoleDialog(BuildContext context, RoleWithPermissions role, VoidCallback onRefresh) {
  showDialog<bool>(
    context: context,
    barrierColor: Colors.black54,
    builder: (ctx) => AlertDialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(_kModalRadius)),
      title: Text(AppLocalizations.of(ctx)!.deleteRoleTitle),
      content: Text(AppLocalizations.of(ctx)!.deleteRoleConfirm(role.name)),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text(AppLocalizations.of(ctx)!.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(ctx).pop(true),
          style: FilledButton.styleFrom(backgroundColor: Colors.red),
          child: Text(AppLocalizations.of(ctx)!.delete),
        ),
      ],
    ),
  ).then((value) async {
    if (value != true) return;
    final err = await RolePermissionsAPI.deleteRole(role.id);
    if (!context.mounted) return;
    if (err != null) {
      if (context.mounted) showErrorToast(context, err);
      return;
    }
    onRefresh();
    if (context.mounted) {
      showSuccessToast(context, AppLocalizations.of(context)!.roleDeletedSuccess);
    }
  });
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({required this.role, required this.onRefresh});

  final RoleWithPermissions role;
  final VoidCallback onRefresh;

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
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        role.name,
                        style: TextStyle(
                          color: _kTextPrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          height: 1.2,
                        ),
                      ),
                    ),
                    Theme(
                      data: Theme.of(context).copyWith(
                        popupMenuTheme: PopupMenuThemeData(
                          color: _kMenuBg,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 8,
                        ),
                      ),
                      child: PopupMenuButton<String>(
                        icon: Icon(Icons.more_vert, color: _kTextSecondary, size: 24),
                        padding: EdgeInsets.zero,
                        onSelected: (value) async {
                          if (value == 'edit_role') {
                            _showEditRoleDialog(context, role, onRefresh);
                          } else if (value == 'edit_permissions') {
                            final updated = await Navigator.of(context).push<bool>(
                              MaterialPageRoute(
                                builder: (ctx) => RolePermissionEditScreen(
                                  roleId: role.id,
                                  roleName: role.name,
                                ),
                              ),
                            );
                            if (updated == true) onRefresh();
                          } else if (value == 'delete_role') {
                            _showDeleteRoleDialog(context, role, onRefresh);
                          }
                        },
                        itemBuilder: (context) {
                          final loc = AppLocalizations.of(context)!;
                          return [
                          PopupMenuItem(
                            value: 'edit_role',
                            child: ListTile(
                              leading: Icon(Icons.edit_outlined, size: 22, color: _kMenuText),
                              title: Text(loc.editRoleTitle, style: TextStyle(color: _kMenuText, fontWeight: FontWeight.w500)),
                              contentPadding: EdgeInsets.zero,
                              visualDensity: VisualDensity.compact,
                            ),
                          ),
                          PopupMenuItem(
                            value: 'edit_permissions',
                            child: ListTile(
                              leading: Icon(Icons.security_outlined, size: 22, color: _kMenuText),
                              title: Text(loc.editPermissions, style: TextStyle(color: _kMenuText, fontWeight: FontWeight.w500)),
                              contentPadding: EdgeInsets.zero,
                              visualDensity: VisualDensity.compact,
                            ),
                          ),
                          PopupMenuItem(
                            value: 'delete_role',
                            child: ListTile(
                              leading: Icon(Icons.delete_outline, size: 22, color: _kMenuText),
                              title: Text(loc.deleteRoleTitle, style: TextStyle(color: _kMenuText, fontWeight: FontWeight.w500)),
                              contentPadding: EdgeInsets.zero,
                              visualDensity: VisualDensity.compact,
                            ),
                          ),
                        ];},
                      ),
                    ),
                  ],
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
                      child: Builder(builder: (context) {
                        final loc = AppLocalizations.of(context)!;
                        final count = role.permissions.length;
                        return Text(
                          count == 1 ? loc.permissionsCount(count) : loc.permissionsCountPlural(count),
                          style: TextStyle(
                            color: _kPrimaryBlue,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        );
                      }),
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
                child: Builder(builder: (context) {
                  return Text(
                    AppLocalizations.of(context)!.permissionsMore(role.permissions.length - 20),
                    style: TextStyle(color: _kTextMuted, fontSize: 12),
                  );
                }),
              ),
          ],
        ],
      ),
    );
  }
}
