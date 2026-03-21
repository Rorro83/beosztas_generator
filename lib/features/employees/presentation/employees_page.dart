import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../logic/employees_notifier.dart';
import 'employee_form_page.dart';

class EmployeesPage extends StatelessWidget {
  const EmployeesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: EmployeesView());
  }
}

class EmployeesView extends ConsumerWidget {
  const EmployeesView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final employees = ref.watch(employeesProvider);

    return Scaffold(
      body: employees.isEmpty
          ? const Center(child: Text('Még nincsenek dolgozók felvéve.'))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: employees.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final employee = employees[index];

                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      child: Text(
                        employee.shortName.isNotEmpty
                            ? employee.shortName.characters.first.toUpperCase()
                            : employee.name.characters.first.toUpperCase(),
                      ),
                    ),
                    title: Text(employee.name),
                    subtitle: Text(
                      'Rövid név: ${employee.shortName.isEmpty ? "-" : employee.shortName}\n'
                      'Kód: ${employee.employeeCode.isEmpty ? "-" : employee.employeeCode}\n'
                      'Állapot: ${employee.isActive ? "Aktív" : "Inaktív"}',
                    ),
                    isThreeLine: true,
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () async {
                        final confirmed = await showDialog<bool>(
                          context: context,
                          builder: (context) {
                            return AlertDialog(
                              title: const Text('Dolgozó törlése'),
                              content: Text(
                                'Biztosan törölni szeretnéd ezt a dolgozót?\n\n${employee.name}',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () {
                                    Navigator.of(context).pop(false);
                                  },
                                  child: const Text('Mégse'),
                                ),
                                FilledButton(
                                  onPressed: () {
                                    Navigator.of(context).pop(true);
                                  },
                                  child: const Text('Törlés'),
                                ),
                              ],
                            );
                          },
                        );

                        if (confirmed == true) {
                          await ref
                              .read(employeesProvider.notifier)
                              .deleteEmployee(employee.id);

                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('${employee.name} törölve'),
                              ),
                            );
                          }
                        }
                      },
                    ),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => EmployeeFormPage(employee: employee),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => const EmployeeFormPage()));
        },
        icon: const Icon(Icons.add),
        label: const Text('Új dolgozó'),
      ),
    );
  }
}
