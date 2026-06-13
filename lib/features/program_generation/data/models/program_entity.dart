import 'package:isar/isar.dart';

part 'program_entity.g.dart';

@Collection()
class ProgramEntity {
  Id id = Isar.autoIncrement;
  late String name;
  late int weeksDuration;
  late int daysPerWeek;
  late DateTime createdAt;
  late bool isActive;
}
