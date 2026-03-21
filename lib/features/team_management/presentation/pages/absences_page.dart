import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../employees/logic/employees_notifier.dart';
import '../../data/absence.dart';
import '../../logic/absences_notifier.dart';
import 'absence_form_page.dart';

class AbsencesPage extends ConsumerWidget {
  const AbsencesPage({super.key});

  String _typeLabel(AbsenceType type) {
    switch (type) {
      case AbsenceType.vacation:
        return 'Szabadság';
      case AbsenceType.sickLeave:
        return 'Táppénz';
      case AbsenceType.unpaidLeave:
        return 'Fizetés nélküli';
      case AbsenceType.other:
        return 'Egyéb';
    }
  }

  String _formatDate(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year.$month.$day';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final absences = ref.watch(absencesProvider);
    final employees = ref.watch(employeesProvider);

    return Scaffold(
      body: absences.isEmpty
          ? const Center(child: Text('Még nincsenek rögzített hiányzások.'))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: absences.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final absence = absences[index];

                final matchingEmployees = employees
                    .where((employee) => employee.id == absence.employeeId)
                    .toList();

                final employee = matchingEmployees.isNotEmpty
                    ? matchingEmployees.first
                    : null;

                final employeeName = employee?.name ?? 'Ismeretlen dolgozó';

                return Card(
                  child: ListTile(
                    leading: const CircleAvatar(child: Icon(Icons.event_busy)),
                    title: Text(employeeName),
                    subtitle: Text(
                      'Típus: ${_typeLabel(absence.type)}\n'
                      'Időszak: ${_formatDate(absence.startDate)} - ${_formatDate(absence.endDate)}\n'
                      'Státusz: ${absence.isApproved ? "Jóváhagyva" : "Függőben"}'
                      '${absence.note.trim().isEmpty ? "" : "\nMegjegyzés: ${absence.note.trim()}"}',
                    ),
                    isThreeLine: true,
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () async {
                        final confirmed = await showDialog<bool>(
                          context: context,
                          builder: (context) {
                            return AlertDialog(
                              title: const Text('Hiányzás törlése'),
                              content: Text(
                                'Biztosan törölni szeretnéd ezt a hiányzást?\n\n$employeeName',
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
                              .read(absencesProvider.notifier)
                              .deleteAbsence(absence.id);

                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Hiányzás törölve')),
                            );
                          }
                        }
                      },
                    ),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => AbsenceFormPage(absence: absence),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: employees.isEmpty
            ? null
            : () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const AbsenceFormPage()),
                );
              },
        icon: const Icon(Icons.add),
        label: const Text('Új hiányzás'),
      ),
    );
  }
}
