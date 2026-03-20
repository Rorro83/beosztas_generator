import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar_community/isar.dart';

import '../../../core/database/isar_db.dart';
import '../data/generated_schedule.dart';

class ScheduleHistoryNotifier extends StateNotifier<List<GeneratedSchedule>> {
  ScheduleHistoryNotifier() : super([]) {
    loadSchedules();
  }

  Future<void> loadSchedules() async {
    final schedules = await IsarDb.isar.generatedSchedules.where().findAll();
    schedules.sort((a, b) => b.date.compareTo(a.date));
    state = schedules;
  }

  Future<void> addSchedule(GeneratedSchedule schedule) async {
    await IsarDb.isar.writeTxn(() async {
      await IsarDb.isar.generatedSchedules.put(schedule);
    });

    await loadSchedules();
  }

  Future<void> deleteSchedule(String id) async {
    final schedules = await IsarDb.isar.generatedSchedules.where().findAll();

    GeneratedSchedule? scheduleToDelete;
    for (final schedule in schedules) {
      if (schedule.id == id) {
        scheduleToDelete = schedule;
        break;
      }
    }

    if (scheduleToDelete == null) return;

    await IsarDb.isar.writeTxn(() async {
      await IsarDb.isar.generatedSchedules.delete(scheduleToDelete!.isarId);
    });

    await loadSchedules();
  }

  Future<void> deleteSchedulesForDay(DateTime day) async {
    final schedules = await IsarDb.isar.generatedSchedules.where().findAll();

    final targetDay = DateTime(day.year, day.month, day.day);
    final schedulesToDelete = <GeneratedSchedule>[];

    for (final schedule in schedules) {
      final scheduleDay = DateTime(
        schedule.date.year,
        schedule.date.month,
        schedule.date.day,
      );

      if (scheduleDay == targetDay) {
        schedulesToDelete.add(schedule);
      }
    }

    if (schedulesToDelete.isEmpty) return;

    await IsarDb.isar.writeTxn(() async {
      for (final schedule in schedulesToDelete) {
        await IsarDb.isar.generatedSchedules.delete(schedule.isarId);
      }
    });

    await loadSchedules();
  }

  Future<void> replaceSchedulesForDay(
    DateTime day,
    List<GeneratedSchedule> newSchedules,
  ) async {
    final schedules = await IsarDb.isar.generatedSchedules.where().findAll();
    final targetDay = DateTime(day.year, day.month, day.day);

    await IsarDb.isar.writeTxn(() async {
      for (final schedule in schedules) {
        final scheduleDay = DateTime(
          schedule.date.year,
          schedule.date.month,
          schedule.date.day,
        );

        if (scheduleDay == targetDay) {
          await IsarDb.isar.generatedSchedules.delete(schedule.isarId);
        }
      }

      for (final schedule in newSchedules) {
        await IsarDb.isar.generatedSchedules.put(schedule);
      }
    });

    await loadSchedules();
  }

  Future<void> clearAll() async {
    await IsarDb.isar.writeTxn(() async {
      await IsarDb.isar.generatedSchedules.clear();
    });

    state = [];
  }
}

final scheduleHistoryProvider =
    StateNotifierProvider<ScheduleHistoryNotifier, List<GeneratedSchedule>>(
      (ref) => ScheduleHistoryNotifier(),
    );
