import 'package:isar_community/isar.dart';
import 'package:path_provider/path_provider.dart';

import '../../features/employees/data/employee.dart';
import '../../features/workstations/data/workstation.dart';
import '../../features/schedule/data/generated_schedule.dart';
import '../../features/scheduler_settings/data/scheduler_settings.dart';

class IsarDb {
  static late Isar isar;

  static Future<void> init() async {
    final dir = await getApplicationDocumentsDirectory();

    isar = await Isar.open(
      [
        EmployeeSchema,
        WorkstationSchema,
        GeneratedScheduleSchema,
        SchedulerSettingsSchema,
      ],
      directory: dir.path,
      inspector: true,
    );
  }
}
