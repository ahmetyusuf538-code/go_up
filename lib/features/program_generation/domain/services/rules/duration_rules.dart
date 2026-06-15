import '../program_config.dart';

class DurationRules {
  DurationRules._();

  static int getMaxExercises(int sessionDuration) =>
      ProgramConfig.maxExercisesByDuration[sessionDuration] ?? 7;

  static int getMaxSetsPerExercise(int sessionDuration) =>
      ProgramConfig.maxSetsByDuration[sessionDuration] ?? 4;
}
