import 'package:isar_community/isar.dart';

part 'generated_schedule.g.dart';

enum ScheduleStatus { full, partial, empty }

@collection
class GeneratedSchedule {
  Id isarId = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  late String id;

  late DateTime date;
  late DateTime createdAt;
  late List<GeneratedAssignment> assignments;

  @enumerated
  late ScheduleStatus status;

  GeneratedSchedule();

  GeneratedSchedule.create({
    required this.id,
    required this.date,
    required this.createdAt,
    required this.assignments,
    required this.status,
  });
}

@embedded
class GeneratedAssignment {
  late String workstationId;
  late String workstationName;
  late String employeeId;
  late String employeeName;

  GeneratedAssignment();

  GeneratedAssignment.create({
    required this.workstationId,
    required this.workstationName,
    required this.employeeId,
    required this.employeeName,
  });
}
