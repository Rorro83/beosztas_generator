import 'package:isar_community/isar.dart';

part 'employee.g.dart';

@collection
class Employee {
  Id isarId = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  late String id;

  late String name;
  late String employeeCode;
  late bool isActive;

  /// Ha üres, akkor az összes aktív állomás engedélyezett.
  late List<String> allowedStations;

  late int maxAssignmentsPerWeek;
  late int minimumRestDays;

  /// Állomás alapú súlyozás:
  /// -2, -1, 0, 1, 2
  late List<String> stationPreferenceStationIds;
  late List<int> stationPreferenceValues;

  Employee();

  Employee.create({
    required this.id,
    required this.name,
    required this.employeeCode,
    required this.isActive,
    required this.allowedStations,
    required this.maxAssignmentsPerWeek,
    required this.minimumRestDays,
    required this.stationPreferenceStationIds,
    required this.stationPreferenceValues,
  });

  Employee copyWith({
    String? id,
    String? name,
    String? employeeCode,
    bool? isActive,
    List<String>? allowedStations,
    int? maxAssignmentsPerWeek,
    int? minimumRestDays,
    List<String>? stationPreferenceStationIds,
    List<int>? stationPreferenceValues,
  }) {
    return Employee.create(
      id: id ?? this.id,
      name: name ?? this.name,
      employeeCode: employeeCode ?? this.employeeCode,
      isActive: isActive ?? this.isActive,
      allowedStations:
          allowedStations ?? List<String>.from(this.allowedStations),
      maxAssignmentsPerWeek:
          maxAssignmentsPerWeek ?? this.maxAssignmentsPerWeek,
      minimumRestDays: minimumRestDays ?? this.minimumRestDays,
      stationPreferenceStationIds:
          stationPreferenceStationIds ??
          List<String>.from(this.stationPreferenceStationIds),
      stationPreferenceValues:
          stationPreferenceValues ??
          List<int>.from(this.stationPreferenceValues),
    )..isarId = isarId;
  }

  int stationPreferenceFor(String stationId) {
    final index = stationPreferenceStationIds.indexOf(stationId);
    if (index == -1) return 0;
    if (index >= stationPreferenceValues.length) return 0;

    final value = stationPreferenceValues[index];
    if (value < -2) return -2;
    if (value > 2) return 2;
    return value;
  }
}
