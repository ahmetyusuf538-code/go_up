import '../../../adaptation/data/repositories/adaptation_repository_io.dart';
import '../../../exercise_library/domain/models/exercise.dart';
import '../../../onboarding/domain/models/user_profile.dart';
import '../../domain/models/program.dart';
import '../../domain/services/exercise_filter.dart';
import '../../domain/services/program_builder.dart';
import '../../domain/services/program_generation_service.dart';
import '../../domain/services/program_json_converter.dart';

class ProgramGenerationServiceImpl implements ProgramGenerationService {
  @override
  Future<Program> generate(
      UserProfile profile, List<Exercise> allExercises) async {
    final filtered = ExerciseFilter.filter(allExercises, profile);
    if (filtered.isEmpty) {
      throw Exception(
          'Uygun egzersiz bulunamadi. Profil ayarlarinizi kontrol edin.');
    }

    final adaptRepo = AdaptationRepositoryImpl();
    final adaptations = await adaptRepo.getAllAdaptations();

    final builder = ProgramBuilder();
    return builder.build(profile, filtered, adaptations: adaptations);
  }

  @override
  Future<Map<String, dynamic>> generateAsJson(
      UserProfile profile, List<Exercise> allExercises) async {
    final program = await generate(profile, allExercises);
    return ProgramJsonConverter.toJson(program);
  }
}
