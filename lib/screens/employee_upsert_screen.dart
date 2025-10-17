import 'package:flutter/material.dart';
import '../models/employee.dart';
import '../repositories/employee_repository.dart';
import 'employee_list_screen.dart';

class EmployeeUpsertScreen extends StatefulWidget {
  const EmployeeUpsertScreen({super.key, this.existing});
  final Employee? existing;

  @override
  State<EmployeeUpsertScreen> createState() => _EmployeeUpsertScreenState();
}

class _EmployeeUpsertScreenState extends State<EmployeeUpsertScreen> {
  final _formKey = GlobalKey<FormState>();
  final _repo = EmployeeRepository();

  late TextEditingController _nameCtrl;
  late TextEditingController _roleCtrl;
  late TextEditingController _deptCtrl;
  DateTime? _doj;
  bool _isActive = true;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.existing?.name ?? '');
    _roleCtrl = TextEditingController(text: widget.existing?.role ?? '');
    _deptCtrl = TextEditingController(text: widget.existing?.department ?? '');
    _doj = widget.existing?.dateOfJoining ?? DateTime.now();
    _isActive = widget.existing?.isActive ?? true;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _roleCtrl.dispose();
    _deptCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Employee' : 'Add Employee'),
        actions: [
          if (isEdit)
            IconButton(
              tooltip: 'Delete',
              icon: const Icon(Icons.delete_outline),
              onPressed: _confirmAndDelete,
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: 'Name'),
                validator:
                    (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Date of Joining',
                      ),
                      child: TextButton(
                        onPressed: () async {
                          final now = DateTime.now();
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: _doj ?? now,
                            firstDate: DateTime(1970),
                            lastDate: DateTime(now.year + 1),
                          );
                          if (picked != null) {
                            setState(() => _doj = picked);
                          }
                        },
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            _doj == null
                                ? 'Pick date'
                                : '${_doj!.year}-${_two(_doj!.month)}-${_two(_doj!.day)}',
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SwitchListTile(
                title: const Text('Active'),
                value: _isActive,
                onChanged: (v) => setState(() => _isActive = v),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _roleCtrl,
                decoration: const InputDecoration(labelText: 'Role (optional)'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _deptCtrl,
                decoration: const InputDecoration(
                  labelText: 'Department (optional)',
                ),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _submit,
                child: Text(isEdit ? 'Update' : 'Add'),
              ),
              if (isEdit) ...[
                const SizedBox(height: 12),
                TextButton.icon(
                  onPressed: _confirmAndDelete,
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Delete Employee'),
                  style: TextButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.error,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _two(int v) => v.toString().padLeft(2, '0');

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _doj == null) return;
    final existing = widget.existing;
    final employee = Employee(
      id: existing?.id ?? '',
      name: _nameCtrl.text.trim(),
      dateOfJoining: DateTime(_doj!.year, _doj!.month, _doj!.day),
      isActive: _isActive,
      role: _roleCtrl.text.trim().isEmpty ? null : _roleCtrl.text.trim(),
      department: _deptCtrl.text.trim().isEmpty ? null : _deptCtrl.text.trim(),
    );
    try {
      if (existing == null) {
        await _repo.addEmployee(employee);
      } else {
        await _repo.updateEmployee(employee);
      }
      if (!mounted) return;

      // Navigate to list screen and remove all previous routes
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => EmployeeListScreen()),
        (route) => true,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  Future<void> _confirmAndDelete() async {
    final existing = widget.existing;
    if (existing == null) return;
    final confirmed =
        await showDialog<bool>(
          context: context,
          builder:
              (context) => AlertDialog(
                title: const Text('Delete employee?'),
                content: Text(
                  'Are you sure you want to delete ${existing.name}?',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('Cancel'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text('Delete'),
                  ),
                ],
              ),
        ) ??
        false;
    if (!confirmed) return;
    try {
      await _repo.deleteEmployee(existing.id);
      if (!mounted) return;
      Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }
}
