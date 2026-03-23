import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../employees/data/employee.dart';
import '../../employees/logic/employees_notifier.dart';
import '../../schedule/data/generated_schedule.dart';
import '../../schedule/logic/schedule_history_notifier.dart';
import '../../team_management/data/absence.dart';
import '../../team_management/logic/absences_notifier.dart';
import '../../schedule/logic/generated_schedule_extensions.dart';

enum CalendarViewMode { year, month }

class CalendarPage extends ConsumerStatefulWidget {
  const CalendarPage({super.key});

  @override
  ConsumerState<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends ConsumerState<CalendarPage> {
  CalendarViewMode _viewMode = CalendarViewMode.year;
  late DateTime _visibleMonth;
  late int _visibleYear;
  DateTime _selectedDay = DateTime.now();

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _visibleYear = now.year;
    _visibleMonth = DateTime(now.year, now.month);
    _selectedDay = DateTime(now.year, now.month, now.day);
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

  bool _isSameDay(DateTime a, DateTime b) {
    return _normalizeDate(a) == _normalizeDate(b);
  }

  bool _isDateInRange(DateTime day, DateTime start, DateTime end) {
    final target = _normalizeDate(day);
    final from = _normalizeDate(start);
    final to = _normalizeDate(end);

    return !target.isBefore(from) && !target.isAfter(to);
  }

  String _monthLabel(DateTime date) {
    const months = [
      'Január',
      'Február',
      'Március',
      'Április',
      'Május',
      'Június',
      'Július',
      'Augusztus',
      'Szeptember',
      'Október',
      'November',
      'December',
    ];
    return months[date.month - 1];
  }

  String _fullMonthLabel(DateTime date) {
    return '${date.year}. ${_monthLabel(date)}';
  }

  List<DateTime?> _calendarDaysForMonth(DateTime month) {
    final firstDayOfMonth = DateTime(month.year, month.month, 1);
    final lastDayOfMonth = DateTime(month.year, month.month + 1, 0);

    final firstWeekday = firstDayOfMonth.weekday;
    final leadingEmpty = firstWeekday - 1;
    final daysInMonth = lastDayOfMonth.day;

    final totalCells = ((leadingEmpty + daysInMonth) / 7).ceil() * 7;
    final result = <DateTime?>[];

    for (int i = 0; i < leadingEmpty; i++) {
      result.add(null);
    }

    for (int day = 1; day <= daysInMonth; day++) {
      result.add(DateTime(month.year, month.month, day));
    }

    while (result.length < totalCells) {
      result.add(null);
    }

    return result;
  }

  int _absenceCountForDay(DateTime day, List<Absence> absences) {
    return absences
        .where((absence) => absence.isApproved)
        .where(
          (absence) => _isDateInRange(day, absence.startDate, absence.endDate),
        )
        .length;
  }

  GeneratedSchedule? _scheduleForDay(
    DateTime day,
    List<GeneratedSchedule> schedules,
  ) {
    final normalized = _normalizeDate(day);

    for (final schedule in schedules) {
      if (_normalizeDate(schedule.date) == normalized) {
        return schedule;
      }
    }

    return null;
  }

  List<Absence> _absencesForDay(DateTime day, List<Absence> absences) {
    return absences
        .where((absence) => absence.isApproved)
        .where(
          (absence) => _isDateInRange(day, absence.startDate, absence.endDate),
        )
        .toList();
  }

  List<GeneratedSchedule> _schedulesForDay(
    DateTime day,
    List<GeneratedSchedule> schedules,
  ) {
    final normalized = _normalizeDate(day);

    return schedules.where((schedule) {
      return _normalizeDate(schedule.date) == normalized;
    }).toList();
  }

  Color _statusColor(ScheduleStatus status) {
    switch (status) {
      case ScheduleStatus.full:
        return Colors.green;
      case ScheduleStatus.partial:
        return Colors.orange;
      case ScheduleStatus.empty:
        return Colors.red;
    }
  }

  String _statusLabel(ScheduleStatus status) {
    switch (status) {
      case ScheduleStatus.full:
        return 'Teljes';
      case ScheduleStatus.partial:
        return 'Részleges';
      case ScheduleStatus.empty:
        return 'Sikertelen';
    }
  }

  Color _dayColor(
    BuildContext context,
    DateTime day,
    List<Absence> absences,
    List<GeneratedSchedule> schedules,
  ) {
    final isSelected = _isSameDay(day, _selectedDay);
    final isToday = _isSameDay(day, DateTime.now());
    final absenceCount = _absenceCountForDay(day, absences);
    final schedule = _scheduleForDay(day, schedules);

    if (isSelected) {
      return Theme.of(context).colorScheme.primaryContainer;
    }

    if (schedule != null) {
      switch (schedule.status) {
        case ScheduleStatus.full:
          return Colors.green.withValues(alpha: 0.18);
        case ScheduleStatus.partial:
          return Colors.orange.withValues(alpha: 0.22);
        case ScheduleStatus.empty:
          return Colors.red.withValues(alpha: 0.16);
      }
    }

    if (absenceCount > 0) {
      return Theme.of(context).colorScheme.surfaceContainerHigh;
    }

    if (isToday) {
      return Theme.of(context).colorScheme.surfaceContainerHighest;
    }

    return Theme.of(context).colorScheme.surface;
  }

  Border _dayBorder(BuildContext context, DateTime day) {
    final isSelected = _isSameDay(day, _selectedDay);
    final isToday = _isSameDay(day, DateTime.now());

    if (isSelected) {
      return Border.all(
        color: Theme.of(context).colorScheme.primary,
        width: 1.5,
      );
    }

    if (isToday) {
      return Border.all(color: Theme.of(context).colorScheme.outline, width: 1);
    }

    return Border.all(
      color: Theme.of(context).dividerColor.withValues(alpha: 0.2),
      width: 1,
    );
  }

  void _openMonth(DateTime month) {
    setState(() {
      _visibleMonth = DateTime(month.year, month.month);
      _viewMode = CalendarViewMode.month;
    });
  }

  void _goBackToYear() {
    setState(() {
      _viewMode = CalendarViewMode.year;
    });
  }

  void _previousYear() {
    setState(() {
      _visibleYear--;
    });
  }

  void _nextYear() {
    setState(() {
      _visibleYear++;
    });
  }

  void _previousMonth() {
    setState(() {
      _visibleMonth = DateTime(_visibleMonth.year, _visibleMonth.month - 1);
    });
  }

  void _nextMonth() {
    setState(() {
      _visibleMonth = DateTime(_visibleMonth.year, _visibleMonth.month + 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final employees = ref.watch(employeesProvider);
    final absences = ref.watch(absencesProvider);
    final schedules = ref.watch(scheduleHistoryProvider);

    return Scaffold(
      appBar: AppBar(
        leading: _viewMode == CalendarViewMode.month
            ? IconButton(
                onPressed: _goBackToYear,
                icon: const Icon(Icons.arrow_back),
              )
            : null,
        title: Text(
          _viewMode == CalendarViewMode.year
              ? 'Naptár - $_visibleYear'
              : _fullMonthLabel(_visibleMonth),
        ),
        actions: [
          if (_viewMode == CalendarViewMode.year) ...[
            IconButton(
              onPressed: _previousYear,
              icon: const Icon(Icons.chevron_left),
            ),
            IconButton(
              onPressed: _nextYear,
              icon: const Icon(Icons.chevron_right),
            ),
          ] else ...[
            IconButton(
              onPressed: _previousMonth,
              icon: const Icon(Icons.chevron_left),
            ),
            IconButton(
              onPressed: _nextMonth,
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ],
      ),
      body: _viewMode == CalendarViewMode.year
          ? _YearView(
              year: _visibleYear,
              absences: absences,
              schedules: schedules,
              calendarDaysForMonth: _calendarDaysForMonth,
              absenceCountForDay: _absenceCountForDay,
              scheduleForDay: _scheduleForDay,
              onMonthTap: _openMonth,
            )
          : _MonthView(
              month: _visibleMonth,
              selectedDay: _selectedDay,
              employees: employees,
              absences: absences,
              schedules: schedules,
              calendarDaysForMonth: _calendarDaysForMonth,
              absenceCountForDay: _absenceCountForDay,
              scheduleForDay: _scheduleForDay,
              absencesForDay: _absencesForDay,
              schedulesForDay: _schedulesForDay,
              dayColor: (day) => _dayColor(context, day, absences, schedules),
              dayBorder: (day) => _dayBorder(context, day),
              formatDate: _formatDate,
              statusColor: _statusColor,
              statusLabel: _statusLabel,
              onDayTap: (day) {
                setState(() {
                  _selectedDay = day;
                });
              },
            ),
    );
  }
}

class _YearView extends StatelessWidget {
  final int year;
  final List<Absence> absences;
  final List<GeneratedSchedule> schedules;
  final List<DateTime?> Function(DateTime month) calendarDaysForMonth;
  final int Function(DateTime day, List<Absence> absences) absenceCountForDay;
  final GeneratedSchedule? Function(
    DateTime day,
    List<GeneratedSchedule> schedules,
  )
  scheduleForDay;
  final void Function(DateTime month) onMonthTap;

  const _YearView({
    required this.year,
    required this.absences,
    required this.schedules,
    required this.calendarDaysForMonth,
    required this.absenceCountForDay,
    required this.scheduleForDay,
    required this.onMonthTap,
  });

  String _monthLabel(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Már',
      'Ápr',
      'Máj',
      'Jún',
      'Júl',
      'Aug',
      'Szep',
      'Okt',
      'Nov',
      'Dec',
    ];
    return months[date.month - 1];
  }

  Color _miniDayColor(BuildContext context, DateTime day) {
    final absenceCount = absenceCountForDay(day, absences);
    final schedule = scheduleForDay(day, schedules);

    if (schedule != null) {
      switch (schedule.status) {
        case ScheduleStatus.full:
          return Colors.green.withValues(alpha: 0.8);
        case ScheduleStatus.partial:
          return Colors.orange.withValues(alpha: 0.85);
        case ScheduleStatus.empty:
          return Colors.red.withValues(alpha: 0.8);
      }
    }

    if (absenceCount > 0) {
      return Theme.of(context).colorScheme.primary.withValues(alpha: 0.55);
    }

    return Theme.of(context).dividerColor.withValues(alpha: 0.2);
  }

  @override
  Widget build(BuildContext context) {
    final months = List.generate(12, (index) => DateTime(year, index + 1));

    return GridView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: months.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.95,
      ),
      itemBuilder: (context, index) {
        final month = months[index];
        final days = calendarDaysForMonth(month);

        return InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => onMonthTap(month),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                children: [
                  Text(
                    _monthLabel(month),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: GridView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: days.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 7,
                            mainAxisSpacing: 2,
                            crossAxisSpacing: 2,
                            childAspectRatio: 1,
                          ),
                      itemBuilder: (context, dayIndex) {
                        final day = days[dayIndex];

                        if (day == null) {
                          return const SizedBox.shrink();
                        }

                        final backgroundColor = _miniDayColor(context, day);
                        final brightness = ThemeData.estimateBrightnessForColor(
                          backgroundColor,
                        );
                        final textColor = brightness == Brightness.dark
                            ? Colors.white
                            : Colors.black87;

                        return Container(
                          decoration: BoxDecoration(
                            color: backgroundColor,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            '${day.day}',
                            style: TextStyle(
                              fontSize: 8,
                              fontWeight: FontWeight.w600,
                              color: textColor,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _MonthView extends StatelessWidget {
  final DateTime month;
  final DateTime selectedDay;
  final List<Employee> employees;
  final List<Absence> absences;
  final List<GeneratedSchedule> schedules;
  final List<DateTime?> Function(DateTime month) calendarDaysForMonth;
  final int Function(DateTime day, List<Absence> absences) absenceCountForDay;
  final GeneratedSchedule? Function(
    DateTime day,
    List<GeneratedSchedule> schedules,
  )
  scheduleForDay;
  final List<Absence> Function(DateTime day, List<Absence> absences)
  absencesForDay;
  final List<GeneratedSchedule> Function(
    DateTime day,
    List<GeneratedSchedule> schedules,
  )
  schedulesForDay;
  final Color Function(DateTime day) dayColor;
  final Border Function(DateTime day) dayBorder;
  final String Function(DateTime date) formatDate;
  final Color Function(ScheduleStatus status) statusColor;
  final String Function(ScheduleStatus status) statusLabel;
  final void Function(DateTime day) onDayTap;

  const _MonthView({
    required this.month,
    required this.selectedDay,
    required this.employees,
    required this.absences,
    required this.schedules,
    required this.calendarDaysForMonth,
    required this.absenceCountForDay,
    required this.scheduleForDay,
    required this.absencesForDay,
    required this.schedulesForDay,
    required this.dayColor,
    required this.dayBorder,
    required this.formatDate,
    required this.statusColor,
    required this.statusLabel,
    required this.onDayTap,
  });

  @override
  Widget build(BuildContext context) {
    final days = calendarDaysForMonth(month);
    final dayAbsences = absencesForDay(selectedDay, absences);
    final daySchedules = schedulesForDay(selectedDay, schedules);

    String employeeNameFor(String employeeId) {
      for (final employee in employees) {
        if (employee.id == employeeId) {
          return employee.name;
        }
      }
      return 'Ismeretlen dolgozó';
    }

    String absenceTypeLabel(AbsenceType type) {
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

    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(12, 12, 12, 8),
          child: Row(
            children: [
              Expanded(child: Center(child: Text('H'))),
              Expanded(child: Center(child: Text('K'))),
              Expanded(child: Center(child: Text('Sze'))),
              Expanded(child: Center(child: Text('Cs'))),
              Expanded(child: Center(child: Text('P'))),
              Expanded(child: Center(child: Text('Szo'))),
              Expanded(child: Center(child: Text('V'))),
            ],
          ),
        ),
        Expanded(
          flex: 5,
          child: GridView.builder(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            itemCount: days.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 6,
              crossAxisSpacing: 6,
              childAspectRatio: 0.82,
            ),
            itemBuilder: (context, index) {
              final day = days[index];

              if (day == null) {
                return const SizedBox.shrink();
              }

              final absenceCount = absenceCountForDay(day, absences);
              final schedule = scheduleForDay(day, schedules);

              return InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => onDayTap(day),
                child: Container(
                  decoration: BoxDecoration(
                    color: dayColor(day),
                    borderRadius: BorderRadius.circular(12),
                    border: dayBorder(day),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 6,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${day.day}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      if (absenceCount > 0)
                        Text(
                          '$absenceCount fő',
                          textAlign: TextAlign.center,
                          style: Theme.of(
                            context,
                          ).textTheme.bodySmall?.copyWith(fontSize: 10),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        )
                      else if (schedule != null)
                        Text(
                          switch (schedule.status) {
                            ScheduleStatus.full => 'Teljes',
                            ScheduleStatus.partial => 'Rész',
                            ScheduleStatus.empty => 'Üres',
                          },
                          textAlign: TextAlign.center,
                          style: Theme.of(
                            context,
                          ).textTheme.bodySmall?.copyWith(fontSize: 10),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        )
                      else
                        Text('-', style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        Expanded(
          flex: 4,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: Card(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Nap részletei: ${formatDate(selectedDay)}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Hiányzások: ${dayAbsences.length}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    if (dayAbsences.isEmpty)
                      const Text('Nincs jóváhagyott hiányzás ezen a napon.')
                    else
                      ...dayAbsences.map((absence) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.event_busy, size: 18),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  '${employeeNameFor(absence.employeeId)} — '
                                  '${absenceTypeLabel(absence.type)}',
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    const SizedBox(height: 12),
                    Text(
                      'Mentett generálások: ${daySchedules.length}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    if (daySchedules.isEmpty)
                      const Text('Nincs mentett generálás ezen a napon.')
                    else
                      ...daySchedules.asMap().entries.map((entry) {
                        final index = entry.key;
                        final schedule = entry.value;

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${index + 1}. generálás • ${schedule.allAssignments.length} kiosztás',
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: statusColor(
                                    schedule.status,
                                  ).withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: statusColor(schedule.status),
                                  ),
                                ),
                                child: Text(
                                  statusLabel(schedule.status),
                                  style: TextStyle(
                                    color: statusColor(schedule.status),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
