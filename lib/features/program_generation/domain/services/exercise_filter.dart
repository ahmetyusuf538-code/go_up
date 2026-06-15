import '../../../core/domain/enums.dart';
import '../../../exercise_library/domain/models/exercise.dart';
import '../../../onboarding/domain/models/user_profile.dart';
import 'rules/location_rules.dart';
import 'rules/safety_rules.dart';

class ExerciseFilter {
  ExerciseFilter._();

  static List<Exercise> filter(
      List<Exercise> exercises, UserProfile profile) {
    final allowedEquipment =
        LocationRules.getAllowedEquipment(profile.location);
    final contraindicatedIds =
        SafetyRules.getContraindicatedExerciseIds(profile.painRegions);
    final allowedDifficulty =
        SafetyRules.getAllowedDifficulties(profile.experienceLevel);

    return exercises
        .where((e) =>
            allowedEquipment.contains(e.equipment) &&
            !contraindicatedIds.contains(e.id) &&
            allowedDifficulty.contains(e.difficulty))
        .toList();
  }
}
