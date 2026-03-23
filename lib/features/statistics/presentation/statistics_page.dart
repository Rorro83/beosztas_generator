import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../employees/logic/employees_notifier.dart';
import '../../schedule/logic/generated_schedule_extensions.dart';
import '../../schedule/logic/schedule_history_notifier.dart';
import '../../team_management/logic/absences_notifier.dart';

class StatisticsPage extends ConsumerStatefulWidget {
  const StatisticsPage({super.key});

  @override
  ConsumerState<StatisticsPage> createState() => _StatisticsPageState();
}

class _StatisticsPageState extends ConsumerState<StatisticsPage> {
  String _formatDate(DateTime date) {
    final year = date.year.toString();
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  String _normalizeAbsenceType(dynamic rawType) {
    final value = rawType.toString().toLowerCase();

    if (value.contains('vacation') ||
        value.contains('holiday') ||
        value.contains('szabads')) {
      return 'Szabadság';
    }

    if (value.contains('sick') ||
        value.contains('beteg') ||
        value.contains('tappenz') ||
        value.contains('táppénz')) {
      return 'Beteg';
    }

    return 'Egyéb';
  }

  Widget _buildAbsenceTable(Map<String, Map<String, int>> data) {
    if (data.isEmpty) {
      return const Text('Nincs hiányzási adat.');
    }

    final sortedEntries = data.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columns: const [
          DataColumn(label: Text('Dolgozó')),
          DataColumn(label: Text('Szabadság')),
          DataColumn(label: Text('Beteg')),
          DataColumn(label: Text('Egyéb')),
          DataColumn(label: Text('Összes')),
        ],
        rows: sortedEntries.map((entry) {
          final name = entry.key;
          final stats = entry.value;

          final vacation = stats['Szabadság'] ?? 0;
          final sick = stats['Beteg'] ?? 0;
          final other = stats['Egyéb'] ?? 0;
          final total = vacation + sick + other;

          return DataRow(
            cells: [
              DataCell(Text(name)),
              DataCell(Text('$vacation')),
              DataCell(Text('$sick')),
              DataCell(Text('$other')),
              DataCell(Text('$total')),
            ],
          );
        }).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final history = ref.watch(scheduleHistoryProvider);
    final absences = ref.watch(absencesProvider);
    final employees = ref.watch(employeesProvider);

    final Map<String, String> employeeNamesById = {
      for (final employee in employees) employee.id: employee.name,
    };

    final Map<String, int> employeeTotalCounts = {};
    final Map<String, DateTime> employeeLastWorked = {};
    final Map<String, Map<String, int>> workstationEmployeeCounts = {};
    final Map<String, Map<String, int>> absenceStats = {};

    for (final absence in absences) {
      final employeeId = absence.employeeId;
      final employeeName =
          employeeNamesById[employeeId] ?? 'Ismeretlen dolgozó';
      final normalizedType = _normalizeAbsenceType(absence.type);

      absenceStats.putIfAbsent(employeeName, () {
        return {'Szabadság': 0, 'Beteg': 0, 'Egyéb': 0};
      });

      absenceStats[employeeName]![normalizedType] =
          (absenceStats[employeeName]![normalizedType] ?? 0) + 1;
    }

    for (final schedule in history) {
      for (final assignment in schedule.allAssignments) {
        employeeTotalCounts[assignment.employeeName] =
            (employeeTotalCounts[assignment.employeeName] ?? 0) + 1;

        final currentLastWorked = employeeLastWorked[assignment.employeeName];
        if (currentLastWorked == null ||
            schedule.date.isAfter(currentLastWorked)) {
          employeeLastWorked[assignment.employeeName] = schedule.date;
        }

        workstationEmployeeCounts.putIfAbsent(
          assignment.workstationName,
          () => {},
        );

        final stationMap =
            workstationEmployeeCounts[assignment.workstationName]!;
        stationMap[assignment.employeeName] =
            (stationMap[assignment.employeeName] ?? 0) + 1;
      }
    }

    final employeeStats = employeeTotalCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final workstationStats = workstationEmployeeCounts.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));

    return Scaffold(
      appBar: AppBar(title: const Text('Statisztika')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            elevation: 1,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Hiányzások',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  _buildAbsenceTable(absenceStats),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            elevation: 1,
            child: ExpansionTile(
              initiallyExpanded: true,
              tilePadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 4,
              ),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              title: Text(
                'Dolgozói statisztikák (${employeeStats.length})',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              children: [
                if (employeeStats.isEmpty)
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: EdgeInsets.only(bottom: 8),
                      child: Text('Nincs még dolgozói adat.'),
                    ),
                  )
                else
                  ...employeeStats.map((entry) {
                    final employeeName = entry.key;
                    final totalCount = entry.value;
                    final lastWorked = employeeLastWorked[employeeName];

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: Theme.of(context).dividerColor,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              employeeName,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text('Összes beosztás: $totalCount'),
                            const SizedBox(height: 4),
                            Text(
                              'Utoljára dolgozott: '
                              '${lastWorked == null ? "-" : _formatDate(lastWorked)}',
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            elevation: 1,
            child: ExpansionTile(
              initiallyExpanded: false,
              tilePadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 4,
              ),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              title: Text(
                'Munkaállomás statisztikák (${workstationStats.length})',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              children: [
                if (workstationStats.isEmpty)
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: EdgeInsets.only(bottom: 8),
                      child: Text('Nincs még munkaállomás adat.'),
                    ),
                  )
                else
                  ...workstationStats.map((stationEntry) {
                    final stationName = stationEntry.key;
                    final employeeMap = stationEntry.value.entries.toList()
                      ..sort((a, b) => b.value.compareTo(a.value));

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: Theme.of(context).dividerColor,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              stationName,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 10),
                            if (employeeMap.isEmpty)
                              const Text('Még senki nem dolgozott itt.')
                            else
                              ...employeeMap.map(
                                (employeeEntry) => Padding(
                                  padding: const EdgeInsets.only(bottom: 6),
                                  child: Row(
                                    children: [
                                      Expanded(child: Text(employeeEntry.key)),
                                      Text('${employeeEntry.value} alkalom'),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  }),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
