import '../data/absence.dart';

bool isSameDay(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

bool isDateInRange(DateTime day, DateTime start, DateTime end) {
  final target = DateTime(day.year, day.month, day.day);
  final from = DateTime(start.year, start.month, start.day);
  final to = DateTime(end.year, end.month, end.day);

  return !target.isBefore(from) && !target.isAfter(to);
}

bool isEmployeeAbsentOnDay({
  required String employeeId,
  required DateTime day,
  required List<Absence> absences,
}) {
  for (final absence in absences) {
    if (!absence.isApproved) continue;
    if (absence.employeeId != employeeId) continue;

    if (isDateInRange(day, absence.startDate, absence.endDate)) {
      return true;
    }
  }

  return false;
}
