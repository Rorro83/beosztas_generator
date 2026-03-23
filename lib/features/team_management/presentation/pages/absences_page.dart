import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../employees/data/employee.dart';
import '../../../employees/logic/employees_notifier.dart';
import '../../data/absence.dart';
import '../../logic/absences_notifier.dart';
import 'absence_form_page.dart';

enum AbsenceFilterType { all, today, upcoming }

class AbsencesPage extends ConsumerStatefulWidget {
  const AbsencesPage({super.key});

  @override
  ConsumerState<AbsencesPage> createState() => _AbsencesPageState();
}

class _AbsencesPageState extends ConsumerState<AbsencesPage> {
  AbsenceFilterType _filter = AbsenceFilterType.all;
  String? _selectedEmployeeId;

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

  String _filterLabel(AbsenceFilterType filter) {
    switch (filter) {
      case AbsenceFilterType.all:
        return 'Összes';
      case AbsenceFilterType.today:
        return 'Mai';
      case AbsenceFilterType.upcoming:
        return 'Közelgő';
    }
  }

  String _formatDate(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year.$month.$day';
  }

  DateTime _normalizeDate(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  bool _isDateInRange(DateTime day, DateTime start, DateTime end) {
    final target = _normalizeDate(day);
    final from = _normalizeDate(start);
    final to = _normalizeDate(end);

    return !target.isBefore(from) && !target.isAfter(to);
  }

  List<Absence> _filteredAbsences(List<Absence> absences) {
    final today = _normalizeDate(DateTime.now());

    final filtered = absences.where((absence) {
      final matchesEmployee =
          _selectedEmployeeId == null ||
          absence.employeeId == _selectedEmployeeId;

      if (!matchesEmployee) return false;

      switch (_filter) {
        case AbsenceFilterType.all:
          return true;
        case AbsenceFilterType.today:
          return _isDateInRange(today, absence.startDate, absence.endDate);
        case AbsenceFilterType.upcoming:
          return _normalizeDate(absence.startDate).isAfter(today);
      }
    }).toList();

    filtered.sort((a, b) {
      final startCompare = a.startDate.compareTo(b.startDate);
      if (startCompare != 0) return startCompare;
      return a.endDate.compareTo(b.endDate);
    });

    return filtered;
  }

  List<Absence> _todayAbsences(List<Absence> absences) {
    final today = _normalizeDate(DateTime.now());

    final filtered = absences.where((absence) {
      final matchesEmployee =
          _selectedEmployeeId == null ||
          absence.employeeId == _selectedEmployeeId;

      return _isDateInRange(today, absence.startDate, absence.endDate) &&
          matchesEmployee;
    }).toList();

    filtered.sort((a, b) => a.startDate.compareTo(b.startDate));
    return filtered;
  }

  Employee? _findEmployee(List<Employee> employees, String employeeId) {
    final matches = employees
        .where((employee) => employee.id == employeeId)
        .toList();
    if (matches.isEmpty) return null;
    return matches.first;
  }

  Color? _absenceCardColor(BuildContext context, Absence absence) {
    if (absence.isApproved) {
      return Theme.of(context).colorScheme.surfaceContainerHigh;
    }
    return Theme.of(context).colorScheme.surfaceContainerHighest;
  }

  @override
  Widget build(BuildContext context) {
    final absences = ref.watch(absencesProvider);
    final employees = ref.watch(employeesProvider);

    final filteredAbsences = _filteredAbsences(absences);
    final todayAbsences = _todayAbsences(absences);

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (todayAbsences.isNotEmpty) ...[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          const Icon(Icons.today),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Mai hiányzók: ${todayAbsences.length} fő',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: AbsenceFilterType.values.map((filter) {
                    return ChoiceChip(
                      label: Text(_filterLabel(filter)),
                      selected: _filter == filter,
                      onSelected: (_) {
                        setState(() {
                          _filter = filter;
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String?>(
                  initialValue: _selectedEmployeeId,
                  decoration: const InputDecoration(
                    labelText: 'Dolgozó szűrés',
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('Minden dolgozó'),
                    ),
                    ...employees.map(
                      (employee) => DropdownMenuItem<String?>(
                        value: employee.id,
                        child: Text(employee.name),
                      ),
                    ),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _selectedEmployeeId = value;
                    });
                  },
                ),
                const SizedBox(height: 8),
                Text(
                  'Találatok: ${filteredAbsences.length}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: absences.isEmpty
                ? const Center(
                    child: Text('Még nincsenek rögzített hiányzások.'),
                  )
                : filteredAbsences.isEmpty
                ? const Center(
                    child: Text('Nincs találat a kiválasztott szűrőre.'),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredAbsences.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final absence = filteredAbsences[index];
                      final employee = _findEmployee(
                        employees,
                        absence.employeeId,
                      );
                      final employeeName =
                          employee?.name ?? 'Ismeretlen dolgozó';

                      return Card(
                        color: _absenceCardColor(context, absence),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Theme.of(
                              context,
                            ).colorScheme.surface,
                            child: Icon(
                              absence.isApproved
                                  ? Icons.event_available
                                  : Icons.event_busy,
                            ),
                          ),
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
                                    const SnackBar(
                                      content: Text('Hiányzás törölve'),
                                    ),
                                  );
                                }
                              }
                            },
                          ),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    AbsenceFormPage(absence: absence),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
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
