import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../employees/data/employee.dart';
import '../../employees/logic/employees_notifier.dart';
import '../../schedule/data/generated_schedule.dart';
import '../../schedule/logic/schedule_history_notifier.dart';
import '../../workstations/data/workstation.dart';
import '../../workstations/logic/workstations_notifier.dart';
import '../../scheduler_settings/logic/scheduler_settings_notifier.dart';
import '../../scheduler_settings/data/scheduler_settings.dart';
import '../../team_management/data/absence.dart';
import '../../team_management/logic/absences_notifier.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  List<_GeneratedStationAssignment> _generatedAssignments = [];
  List<String> _warnings = [];
  DateTime _selectedDate = DateTime.now();
  bool _showDevTools = true;

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2024),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  String _formatDate(DateTime date) {
    final year = date.year.toString();
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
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

  bool _isEmployeeAbsentOnDay({
    required String employeeId,
    required DateTime day,
    required List<Absence> absences,
  }) {
    for (final absence in absences) {
      if (!absence.isApproved) continue;
      if (absence.employeeId != employeeId) continue;

      if (_isDateInRange(day, absence.startDate, absence.endDate)) {
        return true;
      }
    }

    return false;
  }

  bool _canWorkAt(Employee employee, Workstation workstation) {
    final blocked = employee.blockedStations.contains(workstation.id);
    final allowed =
        employee.allowedStations.isEmpty ||
        employee.allowedStations.contains(workstation.id);

    return !blocked && allowed;
  }

  int _workstationAssignmentCount(
    String employeeId,
    String workstationId,
    List<GeneratedSchedule> history,
  ) {
    return history
        .expand((schedule) => schedule.assignments)
        .where(
          (assignment) =>
              assignment.employeeId == employeeId &&
              assignment.workstationId == workstationId,
        )
        .length;
  }

  DateTime? _lastWorkedAt(String employeeId, List<GeneratedSchedule> history) {
    DateTime? latest;

    for (final schedule in history) {
      final workedInThisSchedule = schedule.assignments.any(
        (assignment) => assignment.employeeId == employeeId,
      );

      if (!workedInThisSchedule) continue;

      if (latest == null || schedule.date.isAfter(latest)) {
        latest = schedule.date;
      }
    }

    return latest;
  }

  DateTime? _lastWorkedAtWorkstation(
    String employeeId,
    String workstationId,
    List<GeneratedSchedule> history,
  ) {
    DateTime? latest;

    for (final schedule in history) {
      final workedAtThisStation = schedule.assignments.any(
        (assignment) =>
            assignment.employeeId == employeeId &&
            assignment.workstationId == workstationId,
      );

      if (!workedAtThisStation) continue;

      if (latest == null || schedule.date.isAfter(latest)) {
        latest = schedule.date;
      }
    }

    return latest;
  }

  int _weeklyAssignmentCount(
    String employeeId,
    DateTime targetDate,
    List<GeneratedSchedule> history,
  ) {
    final weekStart = DateTime(
      targetDate.year,
      targetDate.month,
      targetDate.day,
    ).subtract(Duration(days: targetDate.weekday - 1));

    final weekEnd = weekStart.add(const Duration(days: 6));

    int count = 0;

    for (final schedule in history) {
      final scheduleDate = DateTime(
        schedule.date.year,
        schedule.date.month,
        schedule.date.day,
      );

      final isInWeek =
          !scheduleDate.isBefore(weekStart) && !scheduleDate.isAfter(weekEnd);

      if (!isInWeek) continue;

      count += schedule.assignments
          .where((assignment) => assignment.employeeId == employeeId)
          .length;
    }

    return count;
  }

  int _recentWorkstationAssignmentCount(
    String employeeId,
    String workstationId,
    DateTime targetDate,
    List<GeneratedSchedule> history, {
    int daysBack = 14,
  }) {
    final fromDate = DateTime(
      targetDate.year,
      targetDate.month,
      targetDate.day,
    ).subtract(Duration(days: daysBack));

    int count = 0;

    for (final schedule in history) {
      final scheduleDate = DateTime(
        schedule.date.year,
        schedule.date.month,
        schedule.date.day,
      );

      if (scheduleDate.isBefore(fromDate) || scheduleDate.isAfter(targetDate)) {
        continue;
      }

      count += schedule.assignments
          .where(
            (assignment) =>
                assignment.employeeId == employeeId &&
                assignment.workstationId == workstationId,
          )
          .length;
    }

    return count;
  }

  bool _hasEnoughRestDays(
    Employee employee,
    DateTime targetDate,
    List<GeneratedSchedule> history,
  ) {
    if (employee.minimumRestDays <= 0) return true;

    final lastWorked = _lastWorkedAt(employee.id, history);
    if (lastWorked == null) return true;

    final normalizedTarget = DateTime(
      targetDate.year,
      targetDate.month,
      targetDate.day,
    );

    final normalizedLastWorked = DateTime(
      lastWorked.year,
      lastWorked.month,
      lastWorked.day,
    );

    final difference = normalizedTarget.difference(normalizedLastWorked).inDays;

    return difference > employee.minimumRestDays;
  }

  bool _isWithinWeeklyLimit(
    Employee employee,
    DateTime targetDate,
    List<GeneratedSchedule> history,
  ) {
    final weeklyCount = _weeklyAssignmentCount(
      employee.id,
      targetDate,
      history,
    );
    return weeklyCount < employee.maxAssignmentsPerWeek;
  }

  int _calculateEmployeeScore(
    Employee employee,
    Workstation workstation,
    DateTime targetDate,
    List<GeneratedSchedule> history,
  ) {
    int score = 0;

    final weeklyCount = _weeklyAssignmentCount(
      employee.id,
      targetDate,
      history,
    );
    score += (10 - weeklyCount) * 5;

    final lastWorked = _lastWorkedAt(employee.id, history);
    if (lastWorked != null) {
      final diff = targetDate.difference(lastWorked).inDays;
      score += diff * 4;
    }

    final workstationCount = _workstationAssignmentCount(
      employee.id,
      workstation.id,
      history,
    );
    score += (10 - workstationCount) * 3;

    final recentSameStationCount = _recentWorkstationAssignmentCount(
      employee.id,
      workstation.id,
      targetDate,
      history,
    );
    score -= recentSameStationCount * 12;

    final lastWorkedAtThisStation = _lastWorkedAtWorkstation(
      employee.id,
      workstation.id,
      history,
    );

    if (lastWorkedAtThisStation != null) {
      final diff = targetDate.difference(lastWorkedAtThisStation).inDays;
      score += diff * 2;
    }

    if (employee.preferredStations.contains(workstation.id)) {
      score += 25;
    }

    if (employee.nonPreferredStations.contains(workstation.id)) {
      score -= 25;
    }

    return score;
  }

  Future<void> _confirmResetHistory() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Előzmények törlése'),
          content: const Text(
            'Biztosan törölni szeretnéd az összes generálási előzményt és statisztikát?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Mégse'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Törlés'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await ref.read(scheduleHistoryProvider.notifier).clearAll();

      setState(() {
        _generatedAssignments = [];
        _warnings = [];
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Az összes előzmény és statisztika törölve.'),
        ),
      );
    }
  }

  Future<void> _confirmResetEmployees() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Dolgozók törlése'),
          content: const Text('Biztosan törölni szeretnéd az összes dolgozót?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Mégse'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Törlés'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await ref.read(employeesProvider.notifier).clearAll();

      setState(() {
        _generatedAssignments = [];
        _warnings = [];
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Az összes dolgozó törölve.')),
      );
    }
  }

  Future<void> _confirmResetWorkstations() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Munkaállomások törlése'),
          content: const Text(
            'Biztosan törölni szeretnéd az összes munkaállomást?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Mégse'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Törlés'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await ref.read(workstationsProvider.notifier).clearAll();

      setState(() {
        _generatedAssignments = [];
        _warnings = [];
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Az összes munkaállomás törölve.')),
      );
    }
  }

  Future<void> _createTestWorkstations() async {
    final workstationNotifier = ref.read(workstationsProvider.notifier);

    await workstationNotifier.clearAll();

    final stations = [
      Workstation.create(
        id: const Uuid().v4(),
        name: 'Pénztár',
        shortName: 'P1',
        requiredPeople: 1,
        isActive: true,
        priority: 1,
      ),
      Workstation.create(
        id: const Uuid().v4(),
        name: 'Raktár',
        shortName: 'R1',
        requiredPeople: 1,
        isActive: true,
        priority: 2,
      ),
      Workstation.create(
        id: const Uuid().v4(),
        name: 'Eladótér',
        shortName: 'E1',
        requiredPeople: 2,
        isActive: true,
        priority: 3,
      ),
      Workstation.create(
        id: const Uuid().v4(),
        name: 'Információ',
        shortName: 'I1',
        requiredPeople: 1,
        isActive: true,
        priority: 4,
      ),
    ];

    for (final station in stations) {
      await workstationNotifier.addWorkstation(station);
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Teszt munkaállomások létrehozva.')),
    );
  }

  Future<void> _createTestEmployees() async {
    final employeeNotifier = ref.read(employeesProvider.notifier);
    final workstations = ref.read(workstationsProvider);

    if (workstations.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Előbb hozz létre teszt munkaállomásokat.'),
        ),
      );
      return;
    }

    await employeeNotifier.clearAll();

    final workstationIds = workstations.map((w) => w.id).toList();
    final firstId = workstationIds.isNotEmpty ? workstationIds[0] : '';
    final secondId = workstationIds.length > 1 ? workstationIds[1] : '';
    final thirdId = workstationIds.length > 2 ? workstationIds[2] : '';
    final fourthId = workstationIds.length > 3 ? workstationIds[3] : '';

    final employees = [
      Employee.create(
        id: const Uuid().v4(),
        name: 'Kiss Anna',
        shortName: 'KA',
        employeeCode: 'D001',
        isActive: true,
        allowedStations: workstationIds,
        blockedStations: const [],
        preferredStations: [firstId].where((e) => e.isNotEmpty).toList(),
        nonPreferredStations: [secondId].where((e) => e.isNotEmpty).toList(),
        maxAssignmentsPerWeek: 5,
        minimumRestDays: 0,
      ),
      Employee.create(
        id: const Uuid().v4(),
        name: 'Nagy Béla',
        shortName: 'NB',
        employeeCode: 'D002',
        isActive: true,
        allowedStations: [
          firstId,
          secondId,
        ].where((e) => e.isNotEmpty).toList(),
        blockedStations: [thirdId].where((e) => e.isNotEmpty).toList(),
        preferredStations: [firstId].where((e) => e.isNotEmpty).toList(),
        nonPreferredStations: [secondId].where((e) => e.isNotEmpty).toList(),
        maxAssignmentsPerWeek: 5,
        minimumRestDays: 0,
      ),
      Employee.create(
        id: const Uuid().v4(),
        name: 'Tóth Csilla',
        shortName: 'TC',
        employeeCode: 'D003',
        isActive: true,
        allowedStations: [
          thirdId,
          fourthId,
        ].where((e) => e.isNotEmpty).toList(),
        blockedStations: const [],
        preferredStations: [firstId].where((e) => e.isNotEmpty).toList(),
        nonPreferredStations: [secondId].where((e) => e.isNotEmpty).toList(),
        maxAssignmentsPerWeek: 5,
        minimumRestDays: 0,
      ),
      Employee.create(
        id: const Uuid().v4(),
        name: 'Fekete Dávid',
        shortName: 'FD',
        employeeCode: 'D004',
        isActive: true,
        allowedStations: const [],
        blockedStations: [secondId].where((e) => e.isNotEmpty).toList(),
        preferredStations: [firstId].where((e) => e.isNotEmpty).toList(),
        nonPreferredStations: [secondId].where((e) => e.isNotEmpty).toList(),
        maxAssignmentsPerWeek: 5,
        minimumRestDays: 0,
      ),
      Employee.create(
        id: const Uuid().v4(),
        name: 'Szabó Erika',
        shortName: 'SZE',
        employeeCode: 'D005',
        isActive: true,
        allowedStations: [
          firstId,
          thirdId,
          fourthId,
        ].where((e) => e.isNotEmpty).toList(),
        blockedStations: const [],
        preferredStations: [firstId].where((e) => e.isNotEmpty).toList(),
        nonPreferredStations: [secondId].where((e) => e.isNotEmpty).toList(),
        maxAssignmentsPerWeek: 5,
        minimumRestDays: 0,
      ),
      Employee.create(
        id: const Uuid().v4(),
        name: 'Varga Ferenc',
        shortName: 'VF',
        employeeCode: 'D006',
        isActive: true,
        allowedStations: const [],
        blockedStations: const [],
        preferredStations: [firstId].where((e) => e.isNotEmpty).toList(),
        nonPreferredStations: [secondId].where((e) => e.isNotEmpty).toList(),
        maxAssignmentsPerWeek: 5,
        minimumRestDays: 0,
      ),
    ];

    for (final employee in employees) {
      await employeeNotifier.addEmployee(employee);
    }

    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Teszt dolgozók létrehozva.')));
  }

  Future<void> _clearEverything() async {
    await ref.read(scheduleHistoryProvider.notifier).clearAll();
    await ref.read(employeesProvider.notifier).clearAll();
    await ref.read(workstationsProvider.notifier).clearAll();

    setState(() {
      _generatedAssignments = [];
      _warnings = [];
    });

    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Minden teszt adat törölve.')));
  }

  Future<void> _generateSchedule(
    List<Employee> employees,
    List<Workstation> workstations,
    List<GeneratedSchedule> history,
    List<Absence> absences,
    SchedulerSettings? schedulerSettings,
  ) async {
    final activeEmployees = employees.where((e) => e.isActive).toList();
    final activeWorkstations = workstations.where((w) => w.isActive).toList();

    final absentEmployeeIds = activeEmployees
        .where(
          (employee) => _isEmployeeAbsentOnDay(
            employeeId: employee.id,
            day: _selectedDate,
            absences: absences,
          ),
        )
        .map((employee) => employee.id)
        .toSet();

    final availableActiveEmployees = activeEmployees
        .where((employee) => !absentEmployeeIds.contains(employee.id))
        .toList();

    final availableEmployees = List<Employee>.from(availableActiveEmployees);
    final List<_GeneratedStationAssignment> result = [];
    final List<String> warnings = [];

    if (absentEmployeeIds.isNotEmpty) {
      warnings.add(
        '${absentEmployeeIds.length} dolgozó hiányzás miatt nem beosztható ezen a napon.',
      );
    }

    if (activeEmployees.isEmpty) {
      setState(() {
        _generatedAssignments = [];
        _warnings = ['Nincs egyetlen aktív dolgozó sem.'];
      });
      return;
    }

    if (availableActiveEmployees.isEmpty) {
      setState(() {
        _generatedAssignments = [];
        _warnings = ['Az adott napon nincs beosztható aktív dolgozó.'];
      });
      return;
    }

    if (activeWorkstations.isEmpty) {
      setState(() {
        _generatedAssignments = [];
        _warnings = ['Nincs egyetlen aktív munkaállomás sem.'];
      });
      return;
    }

    final sortedWorkstations = [...activeWorkstations]
      ..sort((a, b) {
        final fairnessEnabled = schedulerSettings?.fairnessEnabled ?? true;
        final priorityEnabled =
            schedulerSettings?.workstationPriorityEnabled ?? true;

        if (fairnessEnabled && priorityEnabled && a.priority != b.priority) {
          return b.priority.compareTo(a.priority);
        }

        final aMatches = availableActiveEmployees
            .where((employee) => _canWorkAt(employee, a))
            .length;
        final bMatches = availableActiveEmployees
            .where((employee) => _canWorkAt(employee, b))
            .length;

        return aMatches.compareTo(bMatches);
      });

    for (final workstation in sortedWorkstations) {
      final assignedHere = <Employee>[];

      for (int i = 0; i < workstation.requiredPeople; i++) {
        final candidates = availableEmployees.where((employee) {
          final fairnessEnabled = schedulerSettings?.fairnessEnabled ?? true;
          final weeklyLimitEnabled =
              schedulerSettings?.weeklyLimitEnabled ?? true;
          final restDaysEnabled = schedulerSettings?.restDaysEnabled ?? true;

          if (!_canWorkAt(employee, workstation)) return false;

          if (fairnessEnabled &&
              weeklyLimitEnabled &&
              !_isWithinWeeklyLimit(employee, _selectedDate, history)) {
            return false;
          }

          if (fairnessEnabled &&
              restDaysEnabled &&
              !_hasEnoughRestDays(employee, _selectedDate, history)) {
            return false;
          }

          return true;
        }).toList();

        if (candidates.isEmpty) {
          warnings.add(
            '${workstation.name}: nincs megfelelő dolgozó ehhez az állomáshoz '
            '(jogosultság, heti limit vagy pihenőnap miatt).',
          );
          break;
        }

        candidates.sort((a, b) {
          final scoreA = _calculateEmployeeScore(
            a,
            workstation,
            _selectedDate,
            history,
          );

          final scoreB = _calculateEmployeeScore(
            b,
            workstation,
            _selectedDate,
            history,
          );

          return scoreB.compareTo(scoreA);
        });

        final selectedEmployee = candidates.first;

        availableEmployees.remove(selectedEmployee);
        assignedHere.add(selectedEmployee);
      }

      result.add(
        _GeneratedStationAssignment(
          workstation: workstation,
          employees: assignedHere,
        ),
      );
    }

    if (availableEmployees.isNotEmpty) {
      warnings.add(
        '${availableEmployees.length} aktív dolgozó most nem kapott beosztást.',
      );
    }

    final generatedAssignments = result
        .expand(
          (stationAssignment) => stationAssignment.employees.map(
            (employee) => GeneratedAssignment.create(
              workstationId: stationAssignment.workstation.id,
              workstationName: stationAssignment.workstation.name,
              employeeId: employee.id,
              employeeName: employee.name,
            ),
          ),
        )
        .toList();

    final totalRequiredPeople = activeWorkstations.fold<int>(
      0,
      (sum, workstation) => sum + workstation.requiredPeople,
    );

    final assignedPeopleCount = generatedAssignments.length;

    ScheduleStatus status;
    if (assignedPeopleCount == 0) {
      status = ScheduleStatus.empty;
    } else if (assignedPeopleCount < totalRequiredPeople) {
      status = ScheduleStatus.partial;
    } else {
      status = ScheduleStatus.full;
    }

    final generatedSchedule = GeneratedSchedule.create(
      id: const Uuid().v4(),
      date: _selectedDate,
      createdAt: DateTime.now(),
      assignments: generatedAssignments,
      status: status,
    );

    if (generatedAssignments.isNotEmpty) {
      await ref
          .read(scheduleHistoryProvider.notifier)
          .addSchedule(generatedSchedule);
    }

    final resultByWorkstationId = {
      for (final item in result) item.workstation.id: item,
    };

    final orderedResult = activeWorkstations
        .map(
          (workstation) =>
              resultByWorkstationId[workstation.id] ??
              _GeneratedStationAssignment(
                workstation: workstation,
                employees: const [],
              ),
        )
        .toList();

    setState(() {
      _generatedAssignments = orderedResult;
      _warnings = warnings;
    });
  }

  Future<void> _generateForDays(int dayCount) async {
    final schedulerSettings = ref.read(schedulerSettingsProvider);
    final employees = ref.read(employeesProvider);
    final workstations = ref.read(workstationsProvider);
    final absences = ref.read(absencesProvider);

    if (employees.isEmpty || workstations.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ehhez előbb legyenek dolgozók és munkaállomások.'),
        ),
      );
      return;
    }

    final originalDate = _selectedDate;

    for (int i = 0; i < dayCount; i++) {
      final date = originalDate.add(Duration(days: i));

      await ref
          .read(scheduleHistoryProvider.notifier)
          .deleteSchedulesForDay(date);

      setState(() {
        _selectedDate = date;
      });

      await _generateSchedule(
        ref.read(employeesProvider),
        ref.read(workstationsProvider),
        ref.read(scheduleHistoryProvider),
        absences,
        schedulerSettings,
      );
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$dayCount napi teszt generálás elkészült.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final employees = ref.watch(employeesProvider);
    final workstations = ref.watch(workstationsProvider);
    final history = ref.watch(scheduleHistoryProvider);
    final schedulerSettings = ref.watch(schedulerSettingsProvider);
    final absences = ref.watch(absencesProvider);

    final activeEmployeesCount = employees.where((e) => e.isActive).length;
    final activeWorkstationsCount = workstations
        .where((w) => w.isActive)
        .length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Beosztás Generátor'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) async {
              switch (value) {
                case 'history':
                  await _confirmResetHistory();
                  break;
                case 'employees':
                  await _confirmResetEmployees();
                  break;
                case 'workstations':
                  await _confirmResetWorkstations();
                  break;
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'history',
                child: Text('Előzmények törlése'),
              ),
              PopupMenuItem(
                value: 'employees',
                child: Text('Összes dolgozó törlése'),
              ),
              PopupMenuItem(
                value: 'workstations',
                child: Text('Összes állomás törlése'),
              ),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Column(
              children: [
                ListTile(
                  title: const Text(
                    'Fejlesztői teszt sáv',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: const Text(
                    'Gyors tesztadatok és automatikus mintagenerálás',
                  ),
                  trailing: IconButton(
                    onPressed: () {
                      setState(() {
                        _showDevTools = !_showDevTools;
                      });
                    },
                    icon: Icon(
                      _showDevTools ? Icons.expand_less : Icons.expand_more,
                    ),
                  ),
                ),
                if (_showDevTools)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        OutlinedButton.icon(
                          onPressed: _createTestWorkstations,
                          icon: const Icon(Icons.work),
                          label: const Text('Teszt állomások'),
                        ),
                        OutlinedButton.icon(
                          onPressed: _createTestEmployees,
                          icon: const Icon(Icons.people),
                          label: const Text('Teszt dolgozók'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => _generateForDays(1),
                          icon: const Icon(Icons.play_arrow),
                          label: const Text('1 napi generálás'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => _generateForDays(7),
                          icon: const Icon(Icons.date_range),
                          label: const Text('7 napi generálás'),
                        ),
                        FilledButton.icon(
                          onPressed: _clearEverything,
                          icon: const Icon(Icons.delete_sweep),
                          label: const Text('Minden törlése'),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Generálási adatok',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Text('Dátum: ${_formatDate(_selectedDate)}'),
                  const SizedBox(height: 8),
                  Text('Aktív dolgozók: $activeEmployeesCount'),
                  const SizedBox(height: 8),
                  Text('Aktív munkaállomások: $activeWorkstationsCount'),
                  const SizedBox(height: 8),
                  Text('Korábbi generálások száma: ${history.length}'),
                  const SizedBox(height: 8),
                  Text('Rögzített hiányzások: ${absences.length}'),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      OutlinedButton.icon(
                        onPressed: _pickDate,
                        icon: const Icon(Icons.calendar_month),
                        label: const Text('Dátum kiválasztása'),
                      ),
                      FilledButton.icon(
                        onPressed: () async {
                          await _generateSchedule(
                            employees,
                            workstations,
                            history,
                            absences,
                            schedulerSettings,
                          );
                        },
                        icon: const Icon(Icons.auto_awesome),
                        label: const Text('Beosztás generálása'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (_warnings.isNotEmpty) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Figyelmeztetések',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ..._warnings.map(
                      (warning) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text('• $warning'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
          if (_generatedAssignments.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Még nincs generált beosztás. Nyomd meg a „Beosztás generálása” gombot.',
                ),
              ),
            )
          else
            ..._generatedAssignments.map(
              (assignment) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          assignment.workstation.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Szükséges létszám: ${assignment.workstation.requiredPeople}',
                        ),
                        const SizedBox(height: 12),
                        if (assignment.employees.isEmpty)
                          const Text('Nincs kiosztott dolgozó.')
                        else
                          ...assignment.employees.map(
                            (employee) => Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Row(
                                children: [
                                  const Icon(Icons.person, size: 18),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      '${employee.name}'
                                      '${employee.shortName.isNotEmpty ? ' (${employee.shortName})' : ''}',
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _GeneratedStationAssignment {
  final Workstation workstation;
  final List<Employee> employees;

  const _GeneratedStationAssignment({
    required this.workstation,
    required this.employees,
  });
}
