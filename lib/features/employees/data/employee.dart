import 'package:isar_community/isar.dart';

part 'employee.g.dart';

@collection
class Employee {
  Id isarId = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  late String id;

  late String name;
  late String shortName;
  late String employeeCode;
  late bool isActive;

  late List<String> allowedStations;
  late List<String> blockedStations;

  late List<String> preferredStations;
  late List<String> nonPreferredStations;

  late int maxAssignmentsPerWeek;
  late int minimumRestDays;

  Employee();

  Employee.create({
    required this.id,
    required this.name,
    required this.shortName,
    required this.employeeCode,
    required this.isActive,
    required this.allowedStations,
    required this.blockedStations,
    required this.preferredStations,
    required this.nonPreferredStations,
    required this.maxAssignmentsPerWeek,
    required this.minimumRestDays,
  });

  Employee copyWith({
    String? id,
    String? name,
    String? shortName,
    String? employeeCode,
    bool? isActive,
    List<String>? allowedStations,
    List<String>? blockedStations,
    List<String>? preferredStations,
    List<String>? nonPreferredStations,
    int? maxAssignmentsPerWeek,
    int? minimumRestDays,
  }) {
    return Employee.create(
      id: id ?? this.id,
      name: name ?? this.name,
      shortName: shortName ?? this.shortName,
      employeeCode: employeeCode ?? this.employeeCode,
      isActive: isActive ?? this.isActive,
      allowedStations:
          allowedStations ?? List<String>.from(this.allowedStations),
      blockedStations:
          blockedStations ?? List<String>.from(this.blockedStations),
      preferredStations:
          preferredStations ?? List<String>.from(this.preferredStations),
      nonPreferredStations:
          nonPreferredStations ?? List<String>.from(this.nonPreferredStations),
      maxAssignmentsPerWeek:
          maxAssignmentsPerWeek ?? this.maxAssignmentsPerWeek,
      minimumRestDays: minimumRestDays ?? this.minimumRestDays,
    )..isarId = isarId;
  }
}
