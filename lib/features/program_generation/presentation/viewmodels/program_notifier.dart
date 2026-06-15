import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../exercise_library/data/repositories/exercise_repository_impl.dart';
import '../../../exercise_library/domain/repositories/exercise_repository.dart';
import '../../../onboarding/data/repositories/user_profile_repository_impl.dart';
import '../../data/repositories/program_repository_impl.dart';
import '../../data/services/program_generation_service_impl.dart';
import '../../domain/models/program.dart';
import '../../domain/repositories/program_repository.dart';
import '../../domain/services/program_generation_service.dart';

final userProfileExistsProvider = FutureProvider<bool>((ref) async {
  try {
    final repo = UserProfileRepositoryImpl();
    final profile = await repo.getUserProfile();
    return profile != null;
  } catch (_) {
    return false;
  }
});

final activeProgramProvider = FutureProvider<Program?>((ref) async {
  try {
    final repository = ProgramRepositoryImpl(
      exerciseRepository: ExerciseRepositoryImpl(),
    );
    return await repository.getActiveProgram();
  } catch (_) {
    return null;
  }
});

final programNotifierProvider =
    StateNotifierProvider<ProgramNotifier, AsyncValue<void>>((ref) {
  return ProgramNotifier(
    generationService: ProgramGenerationServiceImpl(),
    exerciseRepository: ExerciseRepositoryImpl(),
    programRepository: ProgramRepositoryImpl(
      exerciseRepository: ExerciseRepositoryImpl(),
    ),
  );
});

class ProgramNotifier extends StateNotifier<AsyncValue<void>> {
  final ProgramGenerationService _generationService;
  final ExerciseRepository _exerciseRepository;
  final ProgramRepository _programRepository;

  ProgramNotifier({
    required ProgramGenerationService generationService,
    required ExerciseRepository exerciseRepository,
    required ProgramRepository programRepository,
  })  : _generationService = generationService,
        _exerciseRepository = exerciseRepository,
        _programRepository = programRepository,
        super(const AsyncValue.data(null));

  Future<void> generateProgram() async {
    state = const AsyncValue.loading();
    try {
      final profileRepo = UserProfileRepositoryImpl();
      final profile = await profileRepo.getUserProfile();
      if (profile == null) {
        throw Exception('Profil bulunamadi. Lutfen once onboarding tamamlayin.');
      }

      final allExercises = await _exerciseRepository.getAllExercises();
      final program =
          await _generationService.generate(profile, allExercises);
      await _programRepository.saveProgram(program);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<Map<String, dynamic>> generateProgramJson() async {
    final profileRepo = UserProfileRepositoryImpl();
    final profile = await profileRepo.getUserProfile();
    if (profile == null) {
      throw Exception('Profil bulunamadi.');
    }
    final allExercises = await _exerciseRepository.getAllExercises();
    return _generationService.generateAsJson(profile, allExercises);
  }
}
