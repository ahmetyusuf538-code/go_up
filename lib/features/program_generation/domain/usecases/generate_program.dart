import '../../../../core/domain/enums.dart';
import '../../../exercise_library/domain/models/exercise.dart';
import '../../../exercise_library/domain/repositories/exercise_repository.dart';
import '../../../onboarding/domain/models/user_profile.dart';
import '../../../onboarding/domain/repositories/user_profile_repository.dart';
import '../../data/services/program_generation_service_impl.dart';
import '../models/program.dart';

class GenerateProgramUseCase {
  final ExerciseRepository _exerciseRepository;
  final UserProfileRepository _userProfileRepository;

  GenerateProgramUseCase({
    required ExerciseRepository exerciseRepository,
    required UserProfileRepository userProfileRepository,
  })  : _exerciseRepository = exerciseRepository,
        _userProfileRepository = userProfileRepository;

  Future<Program> execute() async {
    final profile = await _userProfileRepository.getUserProfile();
    if (profile == null) throw Exception('Profil bulunamadi');

    final allExercises = await _exerciseRepository.getAllExercises();

    final service = ProgramGenerationServiceImpl();
    return service.generate(profile, allExercises);
  }
}
