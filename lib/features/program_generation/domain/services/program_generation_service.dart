import '../../../exercise_library/domain/models/exercise.dart';
import '../../../onboarding/domain/models/user_profile.dart';
import '../models/program.dart';

abstract class ProgramGenerationService {
  Future<Program> generate(UserProfile profile, List<Exercise> allExercises, {int? seed});
  Future<Map<String, dynamic>> generateAsJson(
      UserProfile profile, List<Exercise> allExercises);
}
