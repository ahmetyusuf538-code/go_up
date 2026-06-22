import '../../../../../exercise_library/domain/models/exercise.dart';

abstract class ExerciseCatalog {
  List<Exercise> get availableExercises;
  Exercise? getById(String id);
}
