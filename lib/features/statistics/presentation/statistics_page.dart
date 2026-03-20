import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:printing/printing.dart';

import '../../schedule/data/generated_schedule.dart';
import '../../schedule/logic/schedule_history_notifier.dart';
import '../../schedule/logic/pdf_export_service.dart';
import '../../schedule/logic/excel_export_service.dart';

import 'exports_page.dart';

enum ExportOption {
  dailyPdf,
  weeklyPdf,
  dailyExcelReport,
  dailyExcelPrintable,
  weeklyExcelReport,
  weeklyExcelPrintable,
}

class StatisticsPage extends ConsumerStatefulWidget {
  const StatisticsPage({super.key});

  @override
  ConsumerState<StatisticsPage> createState() => _StatisticsPageState();
}

class _StatisticsPageState extends ConsumerState<StatisticsPage> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  String _formatDate(DateTime date) {
    final year = date.year.toString();
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  DateTime _startOfWeek(DateTime date) {
    final normalized = DateTime(date.year, date.month, date.day);
    return normalized.subtract(Duration(days: normalized.weekday - 1));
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

  ScheduleStatus _combinedStatusForDay(List<GeneratedSchedule> schedules) {
    if (schedules.isEmpty) return ScheduleStatus.empty;

    final hasPartial = schedules.any((s) => s.status == ScheduleStatus.partial);
    final hasEmpty = schedules.any((s) => s.status == ScheduleStatus.empty);

    if (hasEmpty) return ScheduleStatus.empty;
    if (hasPartial) return ScheduleStatus.partial;
    return ScheduleStatus.full;
  }

  Color _statusColorForDay(List<GeneratedSchedule> schedules) {
    if (schedules.isEmpty) {
      return Colors.transparent;
    }

    final hasFull = schedules.any((s) => s.status == ScheduleStatus.full);
    final hasPartial = schedules.any((s) => s.status == ScheduleStatus.partial);

    if (hasFull) return Colors.green;
    if (hasPartial) return Colors.orange;
    return Colors.red;
  }

  Future<void> _exportSelectedDayPdf(BuildContext context) async {
    if (_selectedDay == null) return;

    final normalizedDay = DateTime(
      _selectedDay!.year,
      _selectedDay!.month,
      _selectedDay!.day,
    );

    final history = ref.read(scheduleHistoryProvider);

    final schedulesForDay = history.where((schedule) {
      final scheduleDay = DateTime(
        schedule.date.year,
        schedule.date.month,
        schedule.date.day,
      );
      return scheduleDay == normalizedDay;
    }).toList();

    if (schedulesForDay.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ehhez a naphoz nincs exportálható beosztás.'),
        ),
      );
      return;
    }

    final pdf = await PdfExportService.buildDailySchedulePdf(
      selectedDay: normalizedDay,
      schedules: schedulesForDay,
    );

    await Printing.layoutPdf(
      onLayout: (format) async => pdf.save(),
      name:
          'beosztas_${normalizedDay.year}-${normalizedDay.month.toString().padLeft(2, '0')}-${normalizedDay.day.toString().padLeft(2, '0')}.pdf',
    );
  }

  Future<void> _exportSelectedWeekPdf(BuildContext context) async {
    if (_selectedDay == null) return;

    final normalizedDay = DateTime(
      _selectedDay!.year,
      _selectedDay!.month,
      _selectedDay!.day,
    );

    final weekStart = _startOfWeek(normalizedDay);
    final weekEnd = weekStart.add(const Duration(days: 6));

    final history = ref.read(scheduleHistoryProvider);

    final schedulesForWeek = history.where((schedule) {
      final scheduleDay = DateTime(
        schedule.date.year,
        schedule.date.month,
        schedule.date.day,
      );

      return !scheduleDay.isBefore(weekStart) && !scheduleDay.isAfter(weekEnd);
    }).toList();

    if (schedulesForWeek.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ehhez a héthez nincs exportálható beosztás.'),
        ),
      );
      return;
    }

    final pdf = await PdfExportService.buildWeeklySchedulePdf(
      weekStart: weekStart,
      schedules: schedulesForWeek,
    );

    await Printing.layoutPdf(
      onLayout: (format) async => pdf.save(),
      name:
          'heti_beosztas_${weekStart.year}-${weekStart.month.toString().padLeft(2, '0')}-${weekStart.day.toString().padLeft(2, '0')}.pdf',
    );
  }

  Future<void> _exportSelectedDayExcel(
    BuildContext context, {
    required ExcelExportStyle style,
  }) async {
    if (_selectedDay == null) return;

    final normalizedDay = DateTime(
      _selectedDay!.year,
      _selectedDay!.month,
      _selectedDay!.day,
    );

    final history = ref.read(scheduleHistoryProvider);

    final schedulesForDay = history.where((schedule) {
      final scheduleDay = DateTime(
        schedule.date.year,
        schedule.date.month,
        schedule.date.day,
      );
      return scheduleDay == normalizedDay;
    }).toList();

    if (schedulesForDay.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ehhez a naphoz nincs exportálható beosztás.'),
        ),
      );
      return;
    }

    final file = await ExcelExportService.exportDailyScheduleExcel(
      selectedDay: normalizedDay,
      schedules: schedulesForDay,
      style: style,
    );

    if (!mounted || file == null) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('Excel elkészült')));
  }

  Future<void> _exportSelectedWeekExcel(
    BuildContext context, {
    required ExcelExportStyle style,
  }) async {
    if (_selectedDay == null) return;

    final normalizedDay = DateTime(
      _selectedDay!.year,
      _selectedDay!.month,
      _selectedDay!.day,
    );

    final weekStart = _startOfWeek(normalizedDay);
    final weekEnd = weekStart.add(const Duration(days: 6));

    final history = ref.read(scheduleHistoryProvider);

    final schedulesForWeek = history.where((schedule) {
      final scheduleDay = DateTime(
        schedule.date.year,
        schedule.date.month,
        schedule.date.day,
      );

      return !scheduleDay.isBefore(weekStart) && !scheduleDay.isAfter(weekEnd);
    }).toList();

    if (schedulesForWeek.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ehhez a héthez nincs exportálható beosztás.'),
        ),
      );
      return;
    }

    final file = await ExcelExportService.exportWeeklyScheduleExcel(
      weekStart: weekStart,
      schedules: schedulesForWeek,
      style: style,
    );

    if (!mounted || file == null) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('Excel elkészült')));
  }

  Future<void> _deleteSchedule(BuildContext context, String scheduleId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Generálás törlése'),
          content: const Text(
            'Biztosan törölni szeretnéd ezt a mentett generálást?',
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

    if (confirmed != true) return;

    await ref.read(scheduleHistoryProvider.notifier).deleteSchedule(scheduleId);

    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('A generálás törölve lett.')));

    if (_selectedDay != null) {
      setState(() {});
    }
  }

  Future<void> _deleteSchedulesForSelectedDay(BuildContext context) async {
    if (_selectedDay == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Napi generálások törlése'),
          content: Text(
            'Biztosan törölni szeretnéd a kiválasztott nap összes mentett generálását?\n\n${_formatDate(_selectedDay!)}',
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

    if (confirmed != true) return;

    final deletedDay = _selectedDay!;
    await ref
        .read(scheduleHistoryProvider.notifier)
        .deleteSchedulesForDay(deletedDay);

    if (!mounted) return;

    setState(() {
      _selectedDay = null;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'A ${_formatDate(deletedDay)} napi generálások törölve lettek.',
        ),
      ),
    );
  }

  Future<void> _deleteSingleScheduleFromDay(
    BuildContext context,
    String scheduleId,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Beosztás törlése'),
          content: const Text('Biztosan törölni szeretnéd ezt a beosztást?'),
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

    if (confirmed != true) return;

    await ref.read(scheduleHistoryProvider.notifier).deleteSchedule(scheduleId);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('A kiválasztott beosztás törölve lett.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final history = ref.watch(scheduleHistoryProvider);
    final Map<DateTime, List<GeneratedSchedule>> scheduleByDay = {};

    for (final schedule in history) {
      final day = DateTime(
        schedule.date.year,
        schedule.date.month,
        schedule.date.day,
      );

      scheduleByDay.putIfAbsent(day, () => []);
      scheduleByDay[day]!.add(schedule);
    }

    final Map<String, int> employeeTotalCounts = {};
    final Map<String, DateTime> employeeLastWorked = {};
    final Map<String, Map<String, int>> workstationEmployeeCounts = {};

    for (final schedule in history) {
      for (final assignment in schedule.assignments) {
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

    final sortedHistory = [...history]
      ..sort((a, b) => b.date.compareTo(a.date));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Statisztika'),
        actions: [
          IconButton(
            tooltip: 'Exportok',
            onPressed: () async {
              await Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const ExportsPage()));
            },
            icon: const Icon(Icons.folder_open_outlined),
          ),
        ],
      ),
      body: history.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Még nincs mentett generálási előzmény.\n\nGenerálj beosztást a Home oldalon, és itt megjelennek a statisztikák.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: TableCalendar(
                      firstDay: DateTime(2020),
                      lastDay: DateTime(2100),
                      focusedDay: _focusedDay,
                      selectedDayPredicate: (day) =>
                          isSameDay(_selectedDay, day),
                      onDaySelected: (selectedDay, focusedDay) {
                        setState(() {
                          _selectedDay = selectedDay;
                          _focusedDay = focusedDay;
                        });
                      },
                      eventLoader: (day) {
                        final normalized = DateTime(
                          day.year,
                          day.month,
                          day.day,
                        );
                        return scheduleByDay[normalized] ??
                            <GeneratedSchedule>[];
                      },
                      calendarStyle: const CalendarStyle(markersMaxCount: 1),
                      calendarBuilders: CalendarBuilders(
                        defaultBuilder: (context, day, focusedDay) {
                          final normalized = DateTime(
                            day.year,
                            day.month,
                            day.day,
                          );
                          final schedules =
                              scheduleByDay[normalized] ??
                              <GeneratedSchedule>[];

                          if (schedules.isEmpty) return null;

                          final color = _statusColorForDay(schedules);

                          return Container(
                            margin: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: 0.18),
                              shape: BoxShape.circle,
                              border: Border.all(color: color, width: 1.5),
                            ),
                            child: Center(
                              child: Text(
                                '${day.day}',
                                style: TextStyle(
                                  color: color,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          );
                        },
                        todayBuilder: (context, day, focusedDay) {
                          final normalized = DateTime(
                            day.year,
                            day.month,
                            day.day,
                          );
                          final schedules =
                              scheduleByDay[normalized] ??
                              <GeneratedSchedule>[];

                          if (schedules.isEmpty) return null;

                          final color = _statusColorForDay(schedules);

                          return Container(
                            margin: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: 0.22),
                              shape: BoxShape.circle,
                              border: Border.all(color: color, width: 2),
                            ),
                            child: Center(
                              child: Text(
                                '${day.day}',
                                style: TextStyle(
                                  color: color,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          );
                        },
                        selectedBuilder: (context, day, focusedDay) {
                          final normalized = DateTime(
                            day.year,
                            day.month,
                            day.day,
                          );
                          final schedules =
                              scheduleByDay[normalized] ??
                              <GeneratedSchedule>[];

                          final color = schedules.isEmpty
                              ? Theme.of(context).colorScheme.primary
                              : _statusColorForDay(schedules);

                          return Container(
                            margin: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                '${day.day}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                      onDayLongPressed: (selectedDay, focusedDay) {
                        setState(() {
                          _selectedDay = selectedDay;
                          _focusedDay = focusedDay;
                        });

                        _deleteSchedulesForSelectedDay(context);
                      },
                    ),
                  ),
                ),

                if (_selectedDay != null) ...[
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Builder(
                        builder: (context) {
                          final selectedDaySchedules =
                              scheduleByDay[DateTime(
                                _selectedDay!.year,
                                _selectedDay!.month,
                                _selectedDay!.day,
                              )] ??
                              <GeneratedSchedule>[];
                          final combinedStatus = _combinedStatusForDay(
                            selectedDaySchedules,
                          );

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                "Beosztások: ${_formatDate(_selectedDay!)}",
                                                style: const TextStyle(
                                                  fontSize: 18,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                    vertical: 4,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: _statusColor(
                                                  combinedStatus,
                                                ).withValues(alpha: 0.15),
                                                borderRadius:
                                                    BorderRadius.circular(999),
                                                border: Border.all(
                                                  color: _statusColor(
                                                    combinedStatus,
                                                  ),
                                                ),
                                              ),
                                              child: Text(
                                                _statusLabel(combinedStatus),
                                                style: TextStyle(
                                                  color: _statusColor(
                                                    combinedStatus,
                                                  ),
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      PopupMenuButton<ExportOption>(
                                        tooltip: 'Exportálás',
                                        onSelected: (option) async {
                                          switch (option) {
                                            case ExportOption.dailyPdf:
                                              await _exportSelectedDayPdf(
                                                context,
                                              );
                                              break;
                                            case ExportOption.weeklyPdf:
                                              await _exportSelectedWeekPdf(
                                                context,
                                              );
                                              break;
                                            case ExportOption.dailyExcelReport:
                                              await _exportSelectedDayExcel(
                                                context,
                                                style: ExcelExportStyle.report,
                                              );
                                              break;
                                            case ExportOption
                                                .dailyExcelPrintable:
                                              await _exportSelectedDayExcel(
                                                context,
                                                style:
                                                    ExcelExportStyle.printable,
                                              );
                                              break;
                                            case ExportOption.weeklyExcelReport:
                                              await _exportSelectedWeekExcel(
                                                context,
                                                style: ExcelExportStyle.report,
                                              );
                                              break;
                                            case ExportOption
                                                .weeklyExcelPrintable:
                                              await _exportSelectedWeekExcel(
                                                context,
                                                style:
                                                    ExcelExportStyle.printable,
                                              );
                                              break;
                                          }
                                        },
                                        itemBuilder: (context) => const [
                                          PopupMenuItem(
                                            value: ExportOption.dailyPdf,
                                            child: Text('Napi PDF'),
                                          ),
                                          PopupMenuItem(
                                            value: ExportOption.weeklyPdf,
                                            child: Text('Heti PDF'),
                                          ),
                                          PopupMenuItem(
                                            value:
                                                ExportOption.dailyExcelReport,
                                            child: Text('Napi Excel (riport)'),
                                          ),
                                          PopupMenuItem(
                                            value: ExportOption
                                                .dailyExcelPrintable,
                                            child: Text(
                                              'Napi Excel (nyomtatható)',
                                            ),
                                          ),
                                          PopupMenuItem(
                                            value:
                                                ExportOption.weeklyExcelReport,
                                            child: Text('Heti Excel (riport)'),
                                          ),
                                          PopupMenuItem(
                                            value: ExportOption
                                                .weeklyExcelPrintable,
                                            child: Text(
                                              'Heti Excel (nyomtatható)',
                                            ),
                                          ),
                                        ],
                                        icon: const Icon(
                                          Icons.file_download_outlined,
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: 'A napi generálások törlése',
                                        onPressed: () =>
                                            _deleteSchedulesForSelectedDay(
                                              context,
                                            ),
                                        icon: const Icon(Icons.delete_outline),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'A napi mentett beosztások státusza külön jelölve van.',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              if (selectedDaySchedules.isEmpty)
                                const Text(
                                  'Ehhez a naphoz nincs mentett beosztás.',
                                )
                              else
                                ...selectedDaySchedules.asMap().entries.map((
                                  entry,
                                ) {
                                  final index = entry.key;
                                  final schedule = entry.value;

                                  return Container(
                                    margin: const EdgeInsets.only(bottom: 12),
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color: Theme.of(context).dividerColor,
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Row(
                                                children: [
                                                  Text(
                                                    '${index + 1}. beosztás',
                                                    style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 8),
                                                  Container(
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                          horizontal: 8,
                                                          vertical: 4,
                                                        ),
                                                    decoration: BoxDecoration(
                                                      color: _statusColor(
                                                        schedule.status,
                                                      ).withValues(alpha: 0.15),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            999,
                                                          ),
                                                      border: Border.all(
                                                        color: _statusColor(
                                                          schedule.status,
                                                        ),
                                                      ),
                                                    ),
                                                    child: Text(
                                                      _statusLabel(
                                                        schedule.status,
                                                      ),
                                                      style: TextStyle(
                                                        color: _statusColor(
                                                          schedule.status,
                                                        ),
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        fontSize: 12,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            IconButton(
                                              tooltip:
                                                  'Csak ez a beosztás törlése',
                                              onPressed: () =>
                                                  _deleteSingleScheduleFromDay(
                                                    context,
                                                    schedule.id,
                                                  ),
                                              icon: const Icon(
                                                Icons.delete_outline,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        if (schedule.assignments.isEmpty)
                                          const Text(
                                            'Nincs kiosztás ebben a beosztásban.',
                                          )
                                        else
                                          ...schedule.assignments.map<Widget>(
                                            (assignment) => Padding(
                                              padding: const EdgeInsets.only(
                                                bottom: 8,
                                              ),
                                              child: Row(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  const Icon(
                                                    Icons.work_outline,
                                                    size: 18,
                                                  ),
                                                  const SizedBox(width: 8),
                                                  Expanded(
                                                    child: Text(
                                                      '${assignment.workstationName}: ${assignment.employeeName}',
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  );
                                }),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 16),

                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Összegzés',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text('Korábbi generálások száma: ${history.length}'),
                        const SizedBox(height: 8),
                        Text(
                          'Összes kiosztott beosztás: '
                          '${history.fold<int>(0, (sum, schedule) => sum + schedule.assignments.length)}',
                        ),
                      ],
                    ),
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
                          'Dolgozói statisztikák',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (employeeStats.isEmpty)
                          const Text('Nincs még dolgozói adat.')
                        else
                          ...employeeStats.map((entry) {
                            final employeeName = entry.key;
                            final totalCount = entry.value;
                            final lastWorked = employeeLastWorked[employeeName];

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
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
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Munkaállomás statisztikák',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (workstationStats.isEmpty)
                          const Text('Nincs még munkaállomás adat.')
                        else
                          ...workstationStats.map((stationEntry) {
                            final stationName = stationEntry.key;
                            final employeeMap =
                                stationEntry.value.entries.toList()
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
                                          padding: const EdgeInsets.only(
                                            bottom: 6,
                                          ),
                                          child: Row(
                                            children: [
                                              Expanded(
                                                child: Text(employeeEntry.key),
                                              ),
                                              Text(
                                                '${employeeEntry.value} alkalom',
                                              ),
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
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Korábbi generálások',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ...sortedHistory.map(
                          (schedule) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Container(
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: Theme.of(context).dividerColor,
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: ExpansionTile(
                                title: Row(
                                  children: [
                                    Expanded(
                                      child: Text(_formatDate(schedule.date)),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: _statusColor(
                                          schedule.status,
                                        ).withValues(alpha: 0.15),
                                        borderRadius: BorderRadius.circular(
                                          999,
                                        ),
                                        border: Border.all(
                                          color: _statusColor(schedule.status),
                                        ),
                                      ),
                                      child: Text(
                                        _statusLabel(schedule.status),
                                        style: TextStyle(
                                          color: _statusColor(schedule.status),
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                subtitle: Text(
                                  '${schedule.assignments.length} kiosztás',
                                ),
                                trailing: IconButton(
                                  icon: const Icon(Icons.delete_outline),
                                  onPressed: () =>
                                      _deleteSchedule(context, schedule.id),
                                ),
                                childrenPadding: const EdgeInsets.fromLTRB(
                                  16,
                                  0,
                                  16,
                                  16,
                                ),
                                children: [
                                  const SizedBox(height: 8),
                                  if (schedule.assignments.isEmpty)
                                    const Align(
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        'Ehhez a naphoz nincs mentett kiosztás.',
                                      ),
                                    )
                                  else
                                    ...schedule.assignments.map(
                                      (assignment) => Padding(
                                        padding: const EdgeInsets.only(
                                          bottom: 8,
                                        ),
                                        child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            const Icon(
                                              Icons.event_note,
                                              size: 18,
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                '${assignment.workstationName}: ${assignment.employeeName}',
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
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
