import 'package:isar/isar.dart';

part 'program_exercise_entity.g.dart';

@Collection()
class ProgramExerciseEntity {
  Id id = Isar.autoIncrement;
  late int dayId;
  late String exerciseId;
  late int order;
  late int sets;
  late String reps;
  late int restSeconds;
  String? notes;
}
