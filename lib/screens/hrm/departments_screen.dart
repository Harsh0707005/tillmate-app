import 'package:flutter/material.dart';
import 'package:salepro/api/departments.dart';
import 'package:salepro/utils/show_success_snack_bar.dart';
import 'package:salepro/widgets/drawer.dart';
import 'package:salepro/widgets/pos_menu_button.dart';
import 'package:salepro/widgets/profile_menu_button.dart';

const Color _kTextPrimary = Color(0xFF030712);
const Color _kTextMuted = Color(0xFF6A7282);

class DepartmentsScreen extends StatefulWidget {
  const DepartmentsScreen({super.key});

  @override
  State<DepartmentsScreen> createState() => _DepartmentsScreenState();
}

class _DepartmentsScreenState extends State<DepartmentsScreen> {
  List<Map<String, dynamic>> _list = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final list = await DepartmentsAPI.getList();
    if (mounted) setState(() {
      _list = list;
      _loading = false;
    });
  }

  Future<void> _showAddEditModal({int? departmentId, String initialName = ''}) async {
    final result = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black54,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 420),
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: _DepartmentFormModal(
            departmentId: departmentId,
            initialName: initialName,
          ),
        ),
      ),
    );
    if (result == true && mounted) _load();
  }

  Future<void> _showDeleteConfirmModal(Map<String, dynamic> department) async {
    final name = department['name']?.toString() ?? 'this department';
    final confirmed = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black54,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 400),
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: _DeleteConfirmModal(departmentName: name),
        ),
      ),
    );
    if (confirmed != true || !mounted) return;
    final id = department['id'];
    if (id == null) return;
    final idInt = id is int ? id : int.tryParse(id.toString());
    if (idInt == null) return;
    final result = await DepartmentsAPI.delete(idInt);
    if (!mounted) return;
    if (result['success'] == true) {
      showSnackBar(result['message']?.toString(), context, type: 'success');
      _load();
    } else {
      showSnackBar(result['message']?.toString(), context, type: 'error');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Departments'),
        elevation: 0,
        actions: const [PosMenuButton(), ProfileMenuButton()],
      ),
      drawer: const AppDrawer(),
      body: RefreshIndicator(
        onRefresh: _load,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _list.isEmpty
                ? SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: SizedBox(
                      height: MediaQuery.of(context).size.height * 0.5,
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.business, size: 64, color: _kTextMuted),
                            const SizedBox(height: 16),
                            Text(
                              'No departments yet',
                              style: TextStyle(
                                color: _kTextPrimary,
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Tap + to add a department.',
                              style: TextStyle(color: _kTextMuted),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                    itemCount: _list.length,
                    itemBuilder: (context, index) {
                      final d = _list[index];
                      final name = d['name']?.toString() ?? '';
                      final id = d['id'];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          title: Text(name, style: const TextStyle(fontWeight: FontWeight.w500)),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit_outlined),
                                onPressed: () => _showAddEditModal(
                                  departmentId: id is int ? id : int.tryParse(id.toString()),
                                  initialName: name,
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline),
                                onPressed: () => _showDeleteConfirmModal(d),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddEditModal(),
        child: const Icon(Icons.add),
      ),
    );
  }
}

/// Bottom sheet modal for Add / Edit department
class _DepartmentFormModal extends StatefulWidget {
  final int? departmentId;
  final String initialName;

  const _DepartmentFormModal({
    this.departmentId,
    this.initialName = '',
  });

  @override
  State<_DepartmentFormModal> createState() => _DepartmentFormModalState();
}

class _DepartmentFormModalState extends State<_DepartmentFormModal> {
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
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              isEdit ? 'Edit Department' : 'Add Department',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Name',
                hintText: 'Department name',
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.words,
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Name is required';
                return null;
              },
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _saving ? null : () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: _saving ? null : _save,
                    child: _saving
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(isEdit ? 'Update' : 'Create'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Bottom sheet modal for delete confirmation
class _DeleteConfirmModal extends StatelessWidget {
  final String departmentName;

  const _DeleteConfirmModal({required this.departmentName});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Delete Department',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 16),
          Text(
            'Are you sure you want to delete "$departmentName"?',
            style: TextStyle(color: _kTextMuted),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Cancel'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: () => Navigator.pop(context, true),
                  style: FilledButton.styleFrom(backgroundColor: Colors.red),
                  child: const Text('Delete'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
