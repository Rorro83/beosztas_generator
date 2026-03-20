import 'package:isar_community/isar.dart';

part 'workstation.g.dart';

@collection
class Workstation {
  Id isarId = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  late String id;

  late String name;
  late String shortName;
  late int requiredPeople;
  late bool isActive;
  late int priority;

  Workstation();

  Workstation.create({
    required this.id,
    required this.name,
    required this.shortName,
    required this.requiredPeople,
    required this.isActive,
    required this.priority,
  });

  Workstation copyWith({
    String? id,
    String? name,
    String? shortName,
    int? requiredPeople,
    bool? isActive,
    int? priority,
  }) {
    return Workstation.create(
      id: id ?? this.id,
      name: name ?? this.name,
      shortName: shortName ?? this.shortName,
      requiredPeople: requiredPeople ?? this.requiredPeople,
      isActive: isActive ?? this.isActive,
      priority: priority ?? this.priority,
    )..isarId = isarId;
  }
}
