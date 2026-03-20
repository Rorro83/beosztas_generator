import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/isar_db.dart';
import '../data/scheduler_settings.dart';

class SchedulerSettingsNotifier extends StateNotifier<SchedulerSettings?> {
  SchedulerSettingsNotifier() : super(null) {
    loadSettings();
  }

  Future<void> loadSettings() async {
    final existing = await IsarDb.isar.schedulerSettings.get(1);

    if (existing != null) {
      state = existing;
      return;
    }

    final defaults = SchedulerSettings.create(
      fairnessEnabled: true,
      weeklyLimitEnabled: true,
      restDaysEnabled: true,
      workstationPriorityEnabled: true,
    );

    await IsarDb.isar.writeTxn(() async {
      await IsarDb.isar.schedulerSettings.put(defaults);
    });

    state = defaults;
  }

  Future<void> _save(SchedulerSettings settings) async {
    await IsarDb.isar.writeTxn(() async {
      await IsarDb.isar.schedulerSettings.put(settings);
    });

    state = settings;
  }

  Future<void> setFairnessEnabled(bool value) async {
    final current = state;
    if (current == null) return;
    await _save(current.copyWith(fairnessEnabled: value));
  }

  Future<void> setWeeklyLimitEnabled(bool value) async {
    final current = state;
    if (current == null) return;
    await _save(current.copyWith(weeklyLimitEnabled: value));
  }

  Future<void> setRestDaysEnabled(bool value) async {
    final current = state;
    if (current == null) return;
    await _save(current.copyWith(restDaysEnabled: value));
  }

  Future<void> setWorkstationPriorityEnabled(bool value) async {
    final current = state;
    if (current == null) return;
    await _save(current.copyWith(workstationPriorityEnabled: value));
  }
}

final schedulerSettingsProvider =
    StateNotifierProvider<SchedulerSettingsNotifier, SchedulerSettings?>(
      (ref) => SchedulerSettingsNotifier(),
    );
