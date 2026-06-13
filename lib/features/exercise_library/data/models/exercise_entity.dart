import 'package:isar/isar.dart';

part 'exercise_entity.g.dart';

@Collection()
class ExerciseEntity {
  Id id = Isar.autoIncrement;
  @Index(unique: true)
  late String exerciseId;
  late String name;
  late String description;
  late List<String> instructions;
  late String category;
  late String movementPattern;
  late bool isCompound;
  late int priority;
  late List<String> primaryMuscles;
  late List<String> secondaryMuscles;
  late String equipment;
  late String difficulty;
  late List<String> contraindications;
  late List<String> replacementExercises;
  late String imageStart;
  late String imageMiddle;
  late String imageEnd;
  late double caloriePerMinute;
}
