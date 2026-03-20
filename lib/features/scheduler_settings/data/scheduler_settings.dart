import 'package:isar_community/isar.dart';

part 'scheduler_settings.g.dart';

@collection
class SchedulerSettings {
  Id isarId = 1;

  late bool fairnessEnabled;
  late bool weeklyLimitEnabled;
  late bool restDaysEnabled;
  late bool workstationPriorityEnabled;

  SchedulerSettings();

  SchedulerSettings.create({
    this.isarId = 1,
    required this.fairnessEnabled,
    required this.weeklyLimitEnabled,
    required this.restDaysEnabled,
    required this.workstationPriorityEnabled,
  });

  SchedulerSettings copyWith({
    bool? fairnessEnabled,
    bool? weeklyLimitEnabled,
    bool? restDaysEnabled,
    bool? workstationPriorityEnabled,
  }) {
    return SchedulerSettings.create(
      isarId: isarId,
      fairnessEnabled: fairnessEnabled ?? this.fairnessEnabled,
      weeklyLimitEnabled: weeklyLimitEnabled ?? this.weeklyLimitEnabled,
      restDaysEnabled: restDaysEnabled ?? this.restDaysEnabled,
      workstationPriorityEnabled:
          workstationPriorityEnabled ?? this.workstationPriorityEnabled,
    );
  }
}
