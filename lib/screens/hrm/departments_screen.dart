import 'package:flutter/material.dart';
import 'package:tillmate/l10n/app_localizations.dart';
import 'package:tillmate/api/departments.dart';
import 'package:tillmate/constants/colors.dart';
import 'package:tillmate/utils/get_theme_color.dart';
import 'package:tillmate/utils/is_dark.dart';
import 'package:tillmate/utils/show_success_snack_bar.dart';
import 'package:tillmate/widgets/drawer.dart';
import 'package:tillmate/widgets/app_bar_actions.dart';

const Color _kTextPrimary = Color(0xFF030712);
const Color _kTextMuted = Color(0xFF6A7282);

class DepartmentsScreen extends StatefulWidget {
  const DepartmentsScreen({super.key});

  @override
  State<DepartmentsScreen> createState() => _DepartmentsScreenState();
}

class _DepartmentsScreenState extends State<DepartmentsScreen> {
  List<Map<String, dynamic>> _list = [];
  List<Map<String, dynamic>> _filteredList = [];
  bool _loading = true;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
    _searchController.addListener(_filterList);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterList() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      if (query.isEmpty) {
        _filteredList = List.from(_list);
      } else {
        _filteredList = _list.where((dept) {
          final name = dept['name']?.toString().toLowerCase() ?? '';
          return name.contains(query);
        }).toList();
      }
    });
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final list = await DepartmentsAPI.getList();
    if (mounted) {
      setState(() {
        _list = list;
        _filteredList = List.from(list);
        _loading = false;
      });
    }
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
            color: useThemeMode(context,
                light: AppColors.white, dark: AppColors.slateSwatch),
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
    final loc = AppLocalizations.of(context)!;
    final raw = department['name']?.toString().trim();
    final name = (raw != null && raw.isNotEmpty) ? raw : loc.hrmThisDepartment;
    final confirmed = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black54,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 400),
          decoration: BoxDecoration(
            color: useThemeMode(context,
                light: AppColors.white, dark: AppColors.slateSwatch),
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
      showSnackBar(result['message']?.toString() ?? loc.hrmDepartmentDeletedSuccess, context, type: 'success');
      _load();
    } else {
      showSnackBar(result['message']?.toString() ?? loc.hrmDepartmentDeleteFailed, context, type: 'error');
    }
  }

  Widget _buildDepartmentCard(Map<String, dynamic> dept) {
    final name = dept['name']?.toString() ?? '';
    final id = dept['id'];

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _showAddEditModal(
          departmentId: id is int ? id : int.tryParse(id.toString()),
          initialName: name,
        ),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  // Department icon
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: useThemeMode(context,
                          light: getThemeColor(context)?.shade100,
                          dark: getThemeColor(context)?.shade900),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.business,
                      color: useThemeMode(context,
                          light: getThemeColor(context)?.shade700,
                          dark: getThemeColor(context)?.shade300),
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  // Department name
                  Expanded(
                    child: Text(
                      name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            // Action menu
            Positioned(
              top: 4,
              right: 4,
              child: PopupMenuButton<String>(
                icon: Icon(
                  Icons.more_vert,
                  color: useThemeMode(
                    context,
                    light: Colors.black87,
                    dark: Colors.white70,
                  ),
                ),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 40),
                onSelected: (value) {
                  switch (value) {
                    case 'edit':
                      _showAddEditModal(
                        departmentId: id is int ? id : int.tryParse(id.toString()),
                        initialName: name,
                      );
                      break;
                    case 'delete':
                      _showDeleteConfirmModal(dept);
                      break;
                  }
                },
                itemBuilder: (ctx) {
                  final loc = AppLocalizations.of(ctx)!;
                  return [
                    PopupMenuItem(
                      value: 'edit',
                      child: ListTile(
                        leading: const Icon(Icons.edit, size: 20, color: Colors.blue),
                        title: Text(loc.edit),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: ListTile(
                        leading: const Icon(Icons.delete, size: 20, color: Colors.red),
                        title: Text(loc.delete),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ];
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCardsView() {
    final loc = AppLocalizations.of(context)!;
    if (_filteredList.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.business, size: 64, color: _kTextMuted),
            const SizedBox(height: 16),
            Text(
              _searchController.text.isEmpty
                  ? loc.hrmNoDepartmentsYet
                  : loc.hrmNoDepartmentsFound,
              style: const TextStyle(
                color: _kTextPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _searchController.text.isEmpty
                  ? loc.hrmTapPlusAddDepartment
                  : loc.hrmTryDifferentSearchTerm,
              style: const TextStyle(color: _kTextMuted),
            ),
          ],
        ),
      );
    }

    final width = MediaQuery.of(context).size.width;
    final crossAxisCount = width > 1200 ? 4 : (width > 800 ? 3 : 2);

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        childAspectRatio: 2.8,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: _filteredList.length,
      itemBuilder: (context, index) {
        return _buildDepartmentCard(_filteredList[index]);
      },
    );
  }

  Widget _buildListView() {
    final loc = AppLocalizations.of(context)!;
    if (_filteredList.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.business, size: 64, color: _kTextMuted),
            const SizedBox(height: 16),
            Text(
              _searchController.text.isEmpty
                  ? loc.hrmNoDepartmentsYet
                  : loc.hrmNoDepartmentsFound,
              style: const TextStyle(
                color: _kTextPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _searchController.text.isEmpty
                  ? loc.hrmTapPlusAddDepartment
                  : loc.hrmTryDifferentSearchTerm,
              style: const TextStyle(color: _kTextMuted),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      itemCount: _filteredList.length,
      itemBuilder: (context, index) {
        final d = _filteredList[index];
        final name = d['name']?.toString() ?? '';
        final id = d['id'];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: const Icon(Icons.business),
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
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.departments),
        elevation: 0,
        actions: kAppBarTrailingWithProfile,
      ),
      drawer: const AppDrawer(),
      body: Column(
        children: [
          // Search bar and Add button
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: useThemeMode(context,
                  light: Colors.white, dark: Colors.grey.shade900),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: loc.hrmSearchDepartmentsHint,
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                              },
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed: () => _showAddEditModal(),
                  icon: const Icon(Icons.add),
                  label: Text(loc.add),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: useThemeMode(context,
                        light: getThemeColor(context)?.shade900,
                        dark: getThemeColor(context)?.shade300),
                    foregroundColor: useThemeMode(context,
                        light: Colors.white, dark: Colors.black),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Content area
          Expanded(
            child: RefreshIndicator(
              onRefresh: _load,
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : isLandscape
                      ? _buildCardsView()
                      : _buildListView(),
            ),
          ),
        ],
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
    final loc = AppLocalizations.of(context)!;
    if (result['success'] == true) {
      showSnackBar(
        result['message']?.toString() ?? (isEdit ? loc.hrmDepartmentUpdatedSuccess : loc.hrmDepartmentCreatedSuccess),
        context,
        type: 'success',
      );
      Navigator.pop(context, true);
    } else {
      showSnackBar(result['message']?.toString() ?? loc.hrmDepartmentSaveFailed, context, type: 'error');
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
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
              isEdit ? loc.hrmEditDepartment : loc.addDepartment,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 20),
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
              autofocus: true,
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _saving ? null : () => Navigator.pop(context),
                    child: Text(loc.cancel),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _saving ? null : _save,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: useThemeMode(context,
                          light: getThemeColor(context)?.shade900,
                          dark: getThemeColor(context)?.shade300),
                      foregroundColor: useThemeMode(context,
                          light: Colors.white, dark: Colors.black),
                    ),
                    child: _saving
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : Text(isEdit ? loc.update : loc.create),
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
    final loc = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            loc.hrmDeleteDepartmentTitle,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 16),
          Text(
            loc.hrmDeleteDepartmentConfirm(departmentName),
            style: const TextStyle(color: _kTextMuted),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: Text(loc.cancel),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context, true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                  child: Text(loc.delete),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
