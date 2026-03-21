import 'package:isar_community/isar.dart';

part 'absence.g.dart';

enum AbsenceType { vacation, sickLeave, unpaidLeave, other }

@collection
class Absence {
  Id isarId = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  late String id;

  @Index()
  late String employeeId;

  late DateTime startDate;
  late DateTime endDate;

  @enumerated
  late AbsenceType type;

  late String note;
  late bool isApproved;

  Absence();

  Absence.create({
    required this.id,
    required this.employeeId,
    required this.startDate,
    required this.endDate,
    required this.type,
    required this.note,
    required this.isApproved,
  });

  Absence copyWith({
    String? id,
    String? employeeId,
    DateTime? startDate,
    DateTime? endDate,
    AbsenceType? type,
    String? note,
    bool? isApproved,
  }) {
    return Absence.create(
      id: id ?? this.id,
      employeeId: employeeId ?? this.employeeId,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      type: type ?? this.type,
      note: note ?? this.note,
      isApproved: isApproved ?? this.isApproved,
    )..isarId = isarId;
  }
}
