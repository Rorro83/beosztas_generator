import '../data/generated_schedule.dart';
import 'schedule_generation_config.dart';

ScheduleStatus calculateBlockStatus(List<GeneratedAssignment> assignments) {
  if (assignments.isEmpty) return ScheduleStatus.empty;

  final assignedCount = assignments
      .where((a) => a.employeeId.trim().isNotEmpty)
      .length;

  if (assignedCount == 0) return ScheduleStatus.empty;
  if (assignedCount == assignments.length) return ScheduleStatus.full;
  return ScheduleStatus.partial;
}

ScheduleStatus calculateScheduleStatus(List<GeneratedScheduleBlock> blocks) {
  if (blocks.isEmpty) return ScheduleStatus.empty;

  final fullCount = blocks.where((b) => b.status == ScheduleStatus.full).length;
  final emptyCount = blocks
      .where((b) => b.status == ScheduleStatus.empty)
      .length;

  if (fullCount == blocks.length) return ScheduleStatus.full;
  if (emptyCount == blocks.length) return ScheduleStatus.empty;
  return ScheduleStatus.partial;
}

List<GeneratedScheduleBlock> createEmptyBlocks(
  ScheduleGenerationConfig config,
) {
  final blocks = <GeneratedScheduleBlock>[];
  final blockDuration = config.blockDurationMinutes;

  final dayStart = DateTime(
    config.date.year,
    config.date.month,
    config.date.day,
    config.shiftStartHour,
    config.shiftStartMinute,
  );

  for (int i = 0; i < config.blockCount; i++) {
    final start = dayStart.add(Duration(minutes: i * blockDuration));
    final end = start.add(Duration(minutes: blockDuration));

    blocks.add(
      GeneratedScheduleBlock.create(
        id: '${config.date.toIso8601String()}_$i',
        order: i,
        startTime: start,
        endTime: end,
        assignments: [],
        status: ScheduleStatus.empty,
      ),
    );
  }

  return blocks;
}

extension GeneratedScheduleX on GeneratedSchedule {
  int get blockCount => blocks.length;

  int get totalAssignments =>
      blocks.fold(0, (sum, block) => sum + block.assignments.length);

  int get assignedEmployeesCount => blocks.fold(
    0,
    (sum, block) =>
        sum +
        block.assignments.where((a) => a.employeeId.trim().isNotEmpty).length,
  );

  int get missingAssignmentsCount => totalAssignments - assignedEmployeesCount;
}
