import '../data/generated_schedule.dart';

extension GeneratedScheduleFlattenedAssignmentsX on GeneratedSchedule {
  Iterable<GeneratedAssignment> get allAssignments =>
      blocks.expand((block) => block.assignments);

  int get totalAssignmentsCount =>
      blocks.fold(0, (sum, block) => sum + block.assignments.length);

  int get filledAssignmentsCount => blocks.fold(
    0,
    (sum, block) =>
        sum +
        block.assignments
            .where((assignment) => assignment.employeeId.trim().isNotEmpty)
            .length,
  );

  int get emptyAssignmentsCount =>
      totalAssignmentsCount - filledAssignmentsCount;
}
