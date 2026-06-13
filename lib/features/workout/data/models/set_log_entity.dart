import 'package:isar/isar.dart';

part 'set_log_entity.g.dart';

@Collection()
class SetLogEntity {
  Id id = Isar.autoIncrement;
  late int sessionId;
  late String exerciseId;
  late int setNumber;
  late int reps;
  double? weight;
  late bool completed;
  late DateTime completedAt;
}
