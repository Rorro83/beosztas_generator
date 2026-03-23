class ScheduleGenerationConfig {
  final DateTime date;
  final int shiftStartHour;
  final int shiftStartMinute;
  final int shiftEndHour;
  final int shiftEndMinute;
  final int blockCount;

  const ScheduleGenerationConfig({
    required this.date,
    required this.shiftStartHour,
    required this.shiftStartMinute,
    required this.shiftEndHour,
    required this.shiftEndMinute,
    required this.blockCount,
  });

  int get totalShiftMinutes {
    final start = shiftStartHour * 60 + shiftStartMinute;
    final end = shiftEndHour * 60 + shiftEndMinute;
    return end - start;
  }

  int get blockDurationMinutes => totalShiftMinutes ~/ blockCount;
}
