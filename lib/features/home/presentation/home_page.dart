import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../employees/data/employee.dart';
import '../../employees/logic/employees_notifier.dart';
import '../../schedule/data/generated_schedule.dart';
import '../../schedule/logic/generated_schedule_helpers.dart';
import '../../schedule/logic/schedule_generation_config.dart';
import '../../schedule/logic/schedule_history_notifier.dart';
import '../../scheduler_settings/data/scheduler_settings.dart';
import '../../scheduler_settings/logic/scheduler_settings_notifier.dart';
import '../../team_management/data/absence.dart';
import '../../team_management/logic/absences_notifier.dart';
import '../../workstations/data/workstation.dart';
import '../../workstations/logic/workstations_notifier.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  List<GeneratedScheduleBlock> _generatedBlocks = [];
  List<String> _warnings = [];
  DateTime _selectedDate = DateTime.now();
  bool _showDevTools = true;
  bool _showTableView = true;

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

  String _formatTime(DateTime date) {
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  String _formatTimeRange(DateTime start, DateTime end) {
    return '${_formatTime(start)} - ${_formatTime(end)}';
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
    return employee.allowedStations.isEmpty ||
        employee.allowedStations.contains(workstation.id);
  }

  Iterable<GeneratedAssignment> _historyAssignments(
    List<GeneratedSchedule> history,
  ) {
    return history.expand((schedule) {
      return schedule.blocks.expand((block) => block.assignments);
    });
  }

  int _workstationAssignmentCount(
    String employeeId,
    String workstationId,
    List<GeneratedSchedule> history,
  ) {
    return _historyAssignments(history)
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
      final workedInThisSchedule = schedule.blocks.any(
        (block) => block.assignments.any(
          (assignment) => assignment.employeeId == employeeId,
        ),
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
      final workedAtThisStation = schedule.blocks.any(
        (block) => block.assignments.any(
          (assignment) =>
              assignment.employeeId == employeeId &&
              assignment.workstationId == workstationId,
        ),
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

      count += schedule.blocks.fold<int>(
        0,
        (sum, block) =>
            sum +
            block.assignments
                .where((assignment) => assignment.employeeId == employeeId)
                .length,
      );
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

      count += schedule.blocks.fold<int>(
        0,
        (sum, block) =>
            sum +
            block.assignments
                .where(
                  (assignment) =>
                      assignment.employeeId == employeeId &&
                      assignment.workstationId == workstationId,
                )
                .length,
      );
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

    final stationPreference = employee.stationPreferenceFor(workstation.id);

    switch (stationPreference) {
      case -2:
        score -= 80;
        break;
      case -1:
        score -= 25;
        break;
      case 0:
        break;
      case 1:
        score += 25;
        break;
      case 2:
        score += 60;
        break;
    }

    return score;
  }

  ScheduleGenerationConfig _buildGenerationConfig(DateTime date) {
    return ScheduleGenerationConfig(
      date: _normalizeDate(date),
      shiftStartHour: 8,
      shiftStartMinute: 0,
      shiftEndHour: 16,
      shiftEndMinute: 0,
      blockCount: 4,
    );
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
        _generatedBlocks = [];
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
        _generatedBlocks = [];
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
        _generatedBlocks = [];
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
        employeeCode: 'D001',
        isActive: true,
        allowedStations: workstationIds,
        maxAssignmentsPerWeek: 5,
        minimumRestDays: 0,
        stationPreferenceStationIds: [
          firstId,
          secondId,
          thirdId,
          fourthId,
        ].where((e) => e.isNotEmpty).toList(),
        stationPreferenceValues: [2, -1, 1, 0]
            .take(
              [
                firstId,
                secondId,
                thirdId,
                fourthId,
              ].where((e) => e.isNotEmpty).length,
            )
            .toList(),
      ),
      Employee.create(
        id: const Uuid().v4(),
        name: 'Nagy Béla',
        employeeCode: 'D002',
        isActive: true,
        allowedStations: [
          firstId,
          secondId,
        ].where((e) => e.isNotEmpty).toList(),
        maxAssignmentsPerWeek: 5,
        minimumRestDays: 0,
        stationPreferenceStationIds: [
          firstId,
          secondId,
        ].where((e) => e.isNotEmpty).toList(),
        stationPreferenceValues: [
          1,
          -1,
        ].take([firstId, secondId].where((e) => e.isNotEmpty).length).toList(),
      ),
      Employee.create(
        id: const Uuid().v4(),
        name: 'Tóth Csilla',
        employeeCode: 'D003',
        isActive: true,
        allowedStations: [
          thirdId,
          fourthId,
        ].where((e) => e.isNotEmpty).toList(),
        maxAssignmentsPerWeek: 5,
        minimumRestDays: 0,
        stationPreferenceStationIds: [
          thirdId,
          fourthId,
        ].where((e) => e.isNotEmpty).toList(),
        stationPreferenceValues: [
          2,
          0,
        ].take([thirdId, fourthId].where((e) => e.isNotEmpty).length).toList(),
      ),
      Employee.create(
        id: const Uuid().v4(),
        name: 'Fekete Dávid',
        employeeCode: 'D004',
        isActive: true,
        allowedStations: workstationIds,
        maxAssignmentsPerWeek: 5,
        minimumRestDays: 0,
        stationPreferenceStationIds: [
          firstId,
          secondId,
          thirdId,
          fourthId,
        ].where((e) => e.isNotEmpty).toList(),
        stationPreferenceValues: [0, -2, 1, 0]
            .take(
              [
                firstId,
                secondId,
                thirdId,
                fourthId,
              ].where((e) => e.isNotEmpty).length,
            )
            .toList(),
      ),
      Employee.create(
        id: const Uuid().v4(),
        name: 'Szabó Erika',
        employeeCode: 'D005',
        isActive: true,
        allowedStations: [
          firstId,
          thirdId,
          fourthId,
        ].where((e) => e.isNotEmpty).toList(),
        maxAssignmentsPerWeek: 5,
        minimumRestDays: 0,
        stationPreferenceStationIds: [
          firstId,
          thirdId,
          fourthId,
        ].where((e) => e.isNotEmpty).toList(),
        stationPreferenceValues: [1, 0, 2]
            .take(
              [firstId, thirdId, fourthId].where((e) => e.isNotEmpty).length,
            )
            .toList(),
      ),
      Employee.create(
        id: const Uuid().v4(),
        name: 'Varga Ferenc',
        employeeCode: 'D006',
        isActive: true,
        allowedStations: workstationIds,
        maxAssignmentsPerWeek: 5,
        minimumRestDays: 0,
        stationPreferenceStationIds: [
          firstId,
          secondId,
          thirdId,
          fourthId,
        ].where((e) => e.isNotEmpty).toList(),
        stationPreferenceValues: [0, 0, 1, -1]
            .take(
              [
                firstId,
                secondId,
                thirdId,
                fourthId,
              ].where((e) => e.isNotEmpty).length,
            )
            .toList(),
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
      _generatedBlocks = [];
      _warnings = [];
    });

    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Minden teszt adat törölve.')));
  }

  GeneratedScheduleBlock _generateSingleBlock({
    required GeneratedScheduleBlock blockTemplate,
    required List<Employee> activeEmployees,
    required List<Workstation> activeWorkstations,
    required List<GeneratedSchedule> history,
    required SchedulerSettings? schedulerSettings,
    required DateTime targetDate,
    required List<String> warnings,
  }) {
    final availableEmployees = List<Employee>.from(activeEmployees);
    final generatedAssignments = <GeneratedAssignment>[];

    final sortedWorkstations = [...activeWorkstations]
      ..sort((a, b) {
        final fairnessEnabled = schedulerSettings?.fairnessEnabled ?? true;
        final priorityEnabled =
            schedulerSettings?.workstationPriorityEnabled ?? true;

        if (fairnessEnabled && priorityEnabled && a.priority != b.priority) {
          return b.priority.compareTo(a.priority);
        }

        final aMatches = activeEmployees
            .where((employee) => _canWorkAt(employee, a))
            .length;
        final bMatches = activeEmployees
            .where((employee) => _canWorkAt(employee, b))
            .length;

        return aMatches.compareTo(bMatches);
      });

    for (final workstation in sortedWorkstations) {
      for (int i = 0; i < workstation.requiredPeople; i++) {
        final candidates = availableEmployees.where((employee) {
          final fairnessEnabled = schedulerSettings?.fairnessEnabled ?? true;
          final weeklyLimitEnabled =
              schedulerSettings?.weeklyLimitEnabled ?? true;
          final restDaysEnabled = schedulerSettings?.restDaysEnabled ?? true;

          if (!_canWorkAt(employee, workstation)) return false;

          if (fairnessEnabled &&
              weeklyLimitEnabled &&
              !_isWithinWeeklyLimit(employee, targetDate, history)) {
            return false;
          }

          if (fairnessEnabled &&
              restDaysEnabled &&
              !_hasEnoughRestDays(employee, targetDate, history)) {
            return false;
          }

          return true;
        }).toList();

        if (candidates.isEmpty) {
          generatedAssignments.add(
            GeneratedAssignment.create(
              workstationId: workstation.id,
              workstationName: workstation.name,
              employeeId: '',
              employeeName: '',
            ),
          );

          warnings.add(
            '${_formatTimeRange(blockTemplate.startTime, blockTemplate.endTime)} • '
            '${workstation.name}: nincs megfelelő dolgozó ehhez az állomáshoz '
            '(jogosultság, heti limit vagy pihenőnap miatt).',
          );
          continue;
        }

        candidates.sort((a, b) {
          final scoreA = _calculateEmployeeScore(
            a,
            workstation,
            targetDate,
            history,
          );

          final scoreB = _calculateEmployeeScore(
            b,
            workstation,
            targetDate,
            history,
          );

          return scoreB.compareTo(scoreA);
        });

        final selectedEmployee = candidates.first;
        final preference = selectedEmployee.stationPreferenceFor(
          workstation.id,
        );
        final canStayAvailableForSecondAssignment = preference >= 2;

        if (!canStayAvailableForSecondAssignment) {
          availableEmployees.remove(selectedEmployee);
        }

        generatedAssignments.add(
          GeneratedAssignment.create(
            workstationId: workstation.id,
            workstationName: workstation.name,
            employeeId: selectedEmployee.id,
            employeeName: selectedEmployee.name,
          ),
        );
      }
    }

    return GeneratedScheduleBlock.create(
      id: blockTemplate.id,
      order: blockTemplate.order,
      startTime: blockTemplate.startTime,
      endTime: blockTemplate.endTime,
      assignments: generatedAssignments,
      status: calculateBlockStatus(generatedAssignments),
    );
  }

  Future<void> _generateSchedule(
    List<Employee> employees,
    List<Workstation> workstations,
    List<GeneratedSchedule> history,
    List<Absence> absences,
    SchedulerSettings? schedulerSettings,
  ) async {
    final config = _buildGenerationConfig(_selectedDate);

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

    final List<String> warnings = [];

    if (absentEmployeeIds.isNotEmpty) {
      warnings.add(
        '${absentEmployeeIds.length} dolgozó hiányzás miatt nem beosztható ezen a napon.',
      );
    }

    if (activeEmployees.isEmpty) {
      setState(() {
        _generatedBlocks = [];
        _warnings = ['Nincs egyetlen aktív dolgozó sem.'];
      });
      return;
    }

    if (availableActiveEmployees.isEmpty) {
      setState(() {
        _generatedBlocks = [];
        _warnings = ['Az adott napon nincs beosztható aktív dolgozó.'];
      });
      return;
    }

    if (activeWorkstations.isEmpty) {
      setState(() {
        _generatedBlocks = [];
        _warnings = ['Nincs egyetlen aktív munkaállomás sem.'];
      });
      return;
    }

    final blockTemplates = createEmptyBlocks(config);
    final generatedBlocks = <GeneratedScheduleBlock>[];
    var generationHistory = List<GeneratedSchedule>.from(history);

    for (final blockTemplate in blockTemplates) {
      final block = _generateSingleBlock(
        blockTemplate: blockTemplate,
        activeEmployees: availableActiveEmployees,
        activeWorkstations: activeWorkstations,
        history: generationHistory,
        schedulerSettings: schedulerSettings,
        targetDate: _selectedDate,
        warnings: warnings,
      );

      generatedBlocks.add(block);

      generationHistory = [
        ...generationHistory,
        GeneratedSchedule.create(
          id: const Uuid().v4(),
          date: _selectedDate,
          createdAt: DateTime.now(),
          blocks: [block],
          status: block.status,
        ),
      ];
    }

    final totalRequiredPeople =
        activeWorkstations.fold<int>(0, (sum, w) => sum + w.requiredPeople) *
        config.blockCount;

    final assignedPeopleCount = generatedBlocks.fold<int>(
      0,
      (sum, block) =>
          sum +
          block.assignments
              .where((assignment) => assignment.employeeId.isNotEmpty)
              .length,
    );

    if (assignedPeopleCount < totalRequiredPeople) {
      warnings.add(
        '${totalRequiredPeople - assignedPeopleCount} hely maradt betöltetlen a nap során.',
      );
    }

    final generatedSchedule = GeneratedSchedule.create(
      id: const Uuid().v4(),
      date: _selectedDate,
      createdAt: DateTime.now(),
      blocks: generatedBlocks,
      status: calculateScheduleStatus(generatedBlocks),
    );

    await ref
        .read(scheduleHistoryProvider.notifier)
        .addSchedule(generatedSchedule);

    setState(() {
      _generatedBlocks = generatedBlocks;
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
    final config = _buildGenerationConfig(_selectedDate);
    final dayStatus = _generatedBlocks.isEmpty
        ? null
        : calculateScheduleStatus(_generatedBlocks);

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
                  _buildInfoRow(
                    icon: Icons.calendar_today,
                    label: 'Dátum',
                    value: _formatDate(_selectedDate),
                  ),
                  _buildInfoRow(
                    icon: Icons.people,
                    label: 'Aktív dolgozók',
                    value: '$activeEmployeesCount',
                  ),
                  _buildInfoRow(
                    icon: Icons.workspaces_outline,
                    label: 'Aktív munkaállomások',
                    value: '$activeWorkstationsCount',
                  ),
                  _buildInfoRow(
                    icon: Icons.history,
                    label: 'Korábbi generálások',
                    value: '${history.length}',
                  ),
                  _buildInfoRow(
                    icon: Icons.event_busy,
                    label: 'Rögzített hiányzások',
                    value: '${absences.length}',
                  ),
                  _buildInfoRow(
                    icon: Icons.schedule,
                    label: 'Műszak',
                    value:
                        '${_formatTime(DateTime(0, 1, 1, config.shiftStartHour, config.shiftStartMinute))}'
                        ' - '
                        '${_formatTime(DateTime(0, 1, 1, config.shiftEndHour, config.shiftEndMinute))}',
                  ),
                  _buildInfoRow(
                    icon: Icons.view_agenda,
                    label: 'Blokkok száma',
                    value: '${config.blockCount}',
                  ),
                  _buildInfoRow(
                    icon: Icons.timelapse,
                    label: 'Blokk hossza',
                    value: '${config.blockDurationMinutes} perc',
                  ),
                  if (dayStatus != null) ...[
                    const SizedBox(height: 6),
                    _buildStatusChip(dayStatus),
                  ],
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
                          await ref
                              .read(scheduleHistoryProvider.notifier)
                              .deleteSchedulesForDay(_selectedDate);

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
                  const SizedBox(height: 16),
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment<bool>(
                        value: true,
                        icon: Icon(Icons.table_chart),
                        label: Text('Tábla'),
                      ),
                      ButtonSegment<bool>(
                        value: false,
                        icon: Icon(Icons.view_agenda),
                        label: Text('Kártyák'),
                      ),
                    ],
                    selected: {_showTableView},
                    onSelectionChanged: (selection) {
                      setState(() {
                        _showTableView = selection.first;
                      });
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (_warnings.isNotEmpty) ...[
            _buildWarningsCard(),
            const SizedBox(height: 16),
          ],
          if (_generatedBlocks.isNotEmpty) ...[
            _buildDaySummaryCard(_generatedBlocks),
            const SizedBox(height: 16),
          ],
          if (_generatedBlocks.isNotEmpty && _showTableView) ...[
            _buildRotationTable(_generatedBlocks),
            const SizedBox(height: 16),
          ],
          if (_generatedBlocks.isEmpty)
            _buildEmptyStateCard()
          else if (_showTableView)
            const SizedBox.shrink()
          else
            ..._generatedBlocks.map(
              (block) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              'Blokk ${block.order + 1}',
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              _formatTimeRange(block.startTime, block.endTime),
                              style: TextStyle(
                                fontSize: 15,
                                color: Theme.of(context).colorScheme.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            _buildStatusChip(block.status),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Betöltve: ${_blockFilledCount(block)} • Üres helyek: ${_blockMissingCount(block)}',
                        ),
                        const SizedBox(height: 12),
                        ...block.assignments.map(_buildAssignmentRow),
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

  Color _statusColor(BuildContext context, ScheduleStatus status) {
    switch (status) {
      case ScheduleStatus.full:
        return Colors.green;
      case ScheduleStatus.partial:
        return Colors.orange;
      case ScheduleStatus.empty:
        return Colors.red;
    }
  }

  int _blockFilledCount(GeneratedScheduleBlock block) {
    return block.assignments
        .where((assignment) => assignment.employeeId.trim().isNotEmpty)
        .length;
  }

  int _blockMissingCount(GeneratedScheduleBlock block) {
    return block.assignments
        .where((assignment) => assignment.employeeId.trim().isEmpty)
        .length;
  }

  int _dayFilledCount(List<GeneratedScheduleBlock> blocks) {
    return blocks.fold(0, (sum, block) => sum + _blockFilledCount(block));
  }

  int _dayMissingCount(List<GeneratedScheduleBlock> blocks) {
    return blocks.fold(0, (sum, block) => sum + _blockMissingCount(block));
  }

  Widget _buildStatusChip(ScheduleStatus status) {
    IconData icon;
    switch (status) {
      case ScheduleStatus.full:
        icon = Icons.check_circle;
        break;
      case ScheduleStatus.partial:
        icon = Icons.warning_amber_rounded;
        break;
      case ScheduleStatus.empty:
        icon = Icons.cancel;
        break;
    }

    return Builder(
      builder: (context) {
        final color = _statusColor(context, status);

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: color.withValues(alpha: 0.35)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 6),
              Text(
                _statusLabel(status),
                style: TextStyle(color: color, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDaySummaryCard(List<GeneratedScheduleBlock> blocks) {
    final totalBlocks = blocks.length;
    final totalAssignments = blocks.fold<int>(
      0,
      (sum, block) => sum + block.assignments.length,
    );
    final filled = _dayFilledCount(blocks);
    final missing = _dayMissingCount(blocks);

    final dayStatus = blocks.isEmpty
        ? ScheduleStatus.empty
        : calculateScheduleStatus(blocks);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Napi összesítő',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _buildStatusChip(dayStatus),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _buildSummaryStat(
                  label: 'Blokkok',
                  value: '$totalBlocks',
                  icon: Icons.view_agenda,
                ),
                _buildSummaryStat(
                  label: 'Összes hely',
                  value: '$totalAssignments',
                  icon: Icons.grid_view_rounded,
                ),
                _buildSummaryStat(
                  label: 'Betöltve',
                  value: '$filled',
                  icon: Icons.person,
                ),
                _buildSummaryStat(
                  label: 'Üres hely',
                  value: '$missing',
                  icon: Icons.warning_amber_rounded,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryStat({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Container(
      constraints: const BoxConstraints(minWidth: 120),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.black.withValues(alpha: 0.03),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              Text(label),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAssignmentRow(GeneratedAssignment assignment) {
    final hasEmployee = assignment.employeeId.trim().isNotEmpty;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: hasEmployee
            ? Colors.black.withValues(alpha: 0.03)
            : Colors.orange.withValues(alpha: 0.10),
        border: Border.all(
          color: hasEmployee
              ? Colors.black.withValues(alpha: 0.06)
              : Colors.orange.withValues(alpha: 0.28),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            hasEmployee ? Icons.person : Icons.warning_amber_rounded,
            size: 18,
            color: hasEmployee ? null : Colors.orange,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  assignment.workstationName,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(
                  hasEmployee
                      ? assignment.employeeName
                      : 'Nincs kiosztott dolgozó',
                  style: TextStyle(
                    color: hasEmployee ? null : Colors.orange.shade800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '$label: ',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  TextSpan(text: value),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyStateCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(
              Icons.auto_awesome_outlined,
              size: 44,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 12),
            const Text(
              'Még nincs generált beosztás',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Válassz dátumot, majd indítsd el a generálást. Az elkészült blokkok itt fognak megjelenni.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWarningsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  color: Colors.orange.shade700,
                ),
                const SizedBox(width: 8),
                const Text(
                  'Figyelmeztetések',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ..._warnings.map(
              (warning) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.orange.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.orange.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Text(warning),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<String> _workstationNamesFromBlocks(
    List<GeneratedScheduleBlock> blocks,
  ) {
    final names = <String>{};

    for (final block in blocks) {
      for (final assignment in block.assignments) {
        names.add(assignment.workstationName);
      }
    }

    final result = names.toList()..sort();
    return result;
  }

  List<GeneratedAssignment> _assignmentsForWorkstationInBlock({
    required GeneratedScheduleBlock block,
    required String workstationName,
  }) {
    return block.assignments
        .where((assignment) => assignment.workstationName == workstationName)
        .toList();
  }

  String _assignmentCellText(List<GeneratedAssignment> assignments) {
    if (assignments.isEmpty) {
      return '—';
    }

    final names = assignments
        .map(
          (assignment) => assignment.employeeName.trim().isEmpty
              ? 'Nincs kiosztás'
              : _employeeDisplayName(assignment.employeeName),
        )
        .toList();

    return names.join('\n');
  }

  Widget _buildTableCell({
    required String text,
    bool isHeader = false,
    bool highlight = false,
  }) {
    return Container(
      constraints: const BoxConstraints(minWidth: 120),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      alignment: Alignment.centerLeft,
      decoration: BoxDecoration(
        color: isHeader
            ? Colors.black.withValues(alpha: 0.05)
            : highlight
            ? Colors.orange.withValues(alpha: 0.10)
            : null,
        border: Border.all(color: Colors.black.withValues(alpha: 0.08)),
      ),
      child: Text(
        text,
        style: TextStyle(
          height: 1.35,
          fontWeight: isHeader ? FontWeight.bold : FontWeight.normal,
          color: highlight ? Colors.orange.shade900 : null,
        ),
      ),
    );
  }

  Widget _buildRotationTable(List<GeneratedScheduleBlock> blocks) {
    final workstationNames = _workstationNamesFromBlocks(blocks);

    if (blocks.isEmpty || workstationNames.isEmpty) {
      return const SizedBox.shrink();
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Napi rotációs tábla',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _buildTableLegend(),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Table(
                defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                defaultColumnWidth: const IntrinsicColumnWidth(),
                border: TableBorder.all(
                  color: Colors.black.withValues(alpha: 0.08),
                ),
                children: [
                  TableRow(
                    children: [
                      _buildTableCell(text: 'Állomás', isHeader: true),
                      ...blocks.map(_buildBlockHeaderCell),
                    ],
                  ),
                  ...workstationNames.map((workstationName) {
                    return TableRow(
                      children: [
                        _buildTableCell(text: workstationName, isHeader: true),
                        ...blocks.map((block) {
                          final assignments = _assignmentsForWorkstationInBlock(
                            block: block,
                            workstationName: workstationName,
                          );

                          final hasMissing = assignments.any(
                            (assignment) =>
                                assignment.employeeName.trim().isEmpty,
                          );

                          return _buildTableCell(
                            text: _assignmentCellText(assignments),
                            highlight: hasMissing,
                          );
                        }),
                      ],
                    );
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _employeeDisplayName(String fullName) {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || fullName.trim().isEmpty) return '';

    if (parts.length == 1) return parts.first;

    final lastName = parts.first;
    final firstName = parts.sublist(1).join(' ');
    return '$firstName ${lastName[0]}.';
  }

  Widget _buildLegendItem({
    required Color color,
    required IconData icon,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.22)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(color: color, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _buildTableLegend() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _buildLegendItem(
          color: Colors.green,
          icon: Icons.check_circle,
          label: 'Teljes blokk',
        ),
        _buildLegendItem(
          color: Colors.orange,
          icon: Icons.warning_amber_rounded,
          label: 'Hiányos blokk',
        ),
        _buildLegendItem(
          color: Colors.red,
          icon: Icons.cancel,
          label: 'Üres blokk',
        ),
      ],
    );
  }

  Widget _buildBlockHeaderCell(GeneratedScheduleBlock block) {
    final color = _statusColor(context, block.status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        border: Border.all(color: Colors.black.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'B${block.order + 1}',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            _formatTimeRange(block.startTime, block.endTime),
            style: TextStyle(color: color, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                block.status == ScheduleStatus.full
                    ? Icons.check_circle
                    : block.status == ScheduleStatus.partial
                    ? Icons.warning_amber_rounded
                    : Icons.cancel,
                size: 14,
                color: color,
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  _statusLabel(block.status),
                  style: TextStyle(
                    color: color,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _statusLabel(ScheduleStatus status) {
    switch (status) {
      case ScheduleStatus.full:
        return 'Teljes';
      case ScheduleStatus.partial:
        return 'Részleges';
      case ScheduleStatus.empty:
        return 'Üres';
    }
  }
}
