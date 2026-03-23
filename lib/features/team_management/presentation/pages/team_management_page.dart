import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../employees/logic/employees_notifier.dart';
import '../../../employees/presentation/employees_page.dart';
import '../../../workstations/logic/workstations_notifier.dart';
import '../../../workstations/presentation/workstations_page.dart';
import '../../data/absence.dart';
import '../../logic/absences_notifier.dart';
import 'absences_page.dart';

class TeamManagementPage extends ConsumerWidget {
  const TeamManagementPage({super.key});

  bool _isDateInRange(DateTime day, DateTime start, DateTime end) {
    final target = DateTime(day.year, day.month, day.day);
    final from = DateTime(start.year, start.month, start.day);
    final to = DateTime(end.year, end.month, end.day);

    return !target.isBefore(from) && !target.isAfter(to);
  }

  int _todayAbsentCount(List<Absence> absences) {
    final today = DateTime.now();

    return absences
        .where((absence) => absence.isApproved)
        .where(
          (absence) =>
              _isDateInRange(today, absence.startDate, absence.endDate),
        )
        .length;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final employees = ref.watch(employeesProvider);
    final workstations = ref.watch(workstationsProvider);
    final absences = ref.watch(absencesProvider);

    final activeEmployeesCount = employees.where((e) => e.isActive).length;
    final activeWorkstationsCount = workstations
        .where((w) => w.isActive)
        .length;
    final todayAbsentCount = _todayAbsentCount(absences);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Team Management'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Dolgozók'),
              Tab(text: 'Állomások'),
              Tab(text: 'Hiányzások'),
            ],
          ),
        ),
        body: Column(
          children: [
            SizedBox(
              height: 86,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
                scrollDirection: Axis.horizontal,
                children: [
                  _MiniSummaryCard(
                    title: 'Aktív dolgozók',
                    value: '$activeEmployeesCount',
                  ),
                  _MiniSummaryCard(
                    title: 'Aktív állomások',
                    value: '$activeWorkstationsCount',
                  ),
                  _MiniSummaryCard(
                    title: 'Összes hiányzás',
                    value: '${absences.length}',
                  ),
                  _MiniSummaryCard(
                    title: 'Mai hiányzók',
                    value: '$todayAbsentCount',
                  ),
                ],
              ),
            ),
            const Expanded(
              child: TabBarView(
                children: [EmployeesView(), WorkstationsView(), AbsencesPage()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniSummaryCard extends StatelessWidget {
  final String title;
  final String value;

  const _MiniSummaryCard({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 130,
      child: Card(
        margin: const EdgeInsets.only(right: 8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
