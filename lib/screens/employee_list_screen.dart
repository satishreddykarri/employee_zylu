import 'package:flutter/material.dart';
import '../models/employee.dart';
import '../repositories/employee_repository.dart';
import 'employee_upsert_screen.dart';

class EmployeeListScreen extends StatelessWidget {
  EmployeeListScreen({super.key});

  final EmployeeRepository _repository = EmployeeRepository();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Employees')),
      body: StreamBuilder<List<Employee>>(
        stream: _repository.streamEmployees(),
        builder: (context, snapshot) {
          final employees = snapshot.data ?? [];
          if (employees.isEmpty) {
            return const Center(child: Text('No employees'));
          }
          return ListView.separated(
            itemCount: employees.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final e = employees[index];
              final tileColor =
                  e.isFiveYearsPlusActive ? Colors.green.withOpacity(0.15) : null;

              return Dismissible(
                key: ValueKey(e.id),
                background: Container(color: Colors.red),
                direction: DismissDirection.endToStart,
                confirmDismiss: (_) async {
                  return await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Delete employee?'),
                          content: Text('Are you sure you want to delete ${e.name}?'),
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
                },
                onDismissed: (_) => _repository.deleteEmployee(e.id),
                child: ListTile(
                  tileColor: tileColor,
                  title: Text(e.name),
                  subtitle: Text(
                    'Joined: ${_date(e.dateOfJoining)} • Active: ${e.isActive ? 'Yes' : 'No'}' +
                        (e.role != null ? ' • ${e.role}' : ''),
                  ),
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EmployeeUpsertScreen(existing: e),
                      ),
                    );
                  },
                  trailing: const Icon(Icons.chevron_right),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => EmployeeUpsertScreen(),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  String _date(DateTime dt) =>
      '${dt.year}-${_two(dt.month)}-${_two(dt.day)}';

  String _two(int v) => v.toString().padLeft(2, '0');
}
