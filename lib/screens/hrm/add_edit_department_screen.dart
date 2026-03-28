import 'package:flutter/material.dart';
import 'package:tillmate/l10n/app_localizations.dart';
import 'package:tillmate/api/departments.dart';
import 'package:tillmate/utils/show_success_snack_bar.dart';

class AddEditDepartmentScreen extends StatefulWidget {
  final int? departmentId;
  final String initialName;

  const AddEditDepartmentScreen({
    super.key,
    this.departmentId,
    this.initialName = '',
  });

  @override
  State<AddEditDepartmentScreen> createState() => _AddEditDepartmentScreenState();
}

class _AddEditDepartmentScreenState extends State<AddEditDepartmentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  bool _saving = false;

  bool get isEdit => widget.departmentId != null;

  @override
  void initState() {
    super.initState();
    _nameController.text = widget.initialName;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final name = _nameController.text.trim();
    if (name.isEmpty) return;
    setState(() => _saving = true);
    Map<String, dynamic> result;
    if (isEdit) {
      result = await DepartmentsAPI.update(widget.departmentId!, name);
    } else {
      result = await DepartmentsAPI.create(name);
    }
    if (!mounted) return;
    setState(() => _saving = false);
    if (result['success'] == true) {
      showSnackBar(result['message']?.toString(), context, type: 'success');
      Navigator.pop(context, true);
    } else {
      showSnackBar(result['message']?.toString(), context, type: 'error');
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? loc.hrmEditDepartment : loc.addDepartment),
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: loc.name,
                hintText: loc.hrmDepartmentNameHint,
                border: const OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.words,
              validator: (v) {
                if (v == null || v.trim().isEmpty) return loc.hrmNameRequired;
                return null;
              },
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(isEdit ? loc.update : loc.create),
            ),
          ],
        ),
      ),
    );
  }
}
