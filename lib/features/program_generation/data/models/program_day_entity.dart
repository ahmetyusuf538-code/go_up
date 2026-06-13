import 'package:isar/isar.dart';

part 'program_day_entity.g.dart';

@Collection()
class ProgramDayEntity {
  Id id = Isar.autoIncrement;
  late int programId;
  late int dayNumber;
  late String focus;
  late bool isRestDay;
}
