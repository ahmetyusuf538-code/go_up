import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../exercise_library/data/repositories/exercise_repository_impl.dart';
import '../../../onboarding/data/repositories/user_profile_repository_impl.dart';
import '../../data/repositories/program_repository_impl.dart';
import '../../domain/models/program.dart';
import '../../domain/usecases/generate_program.dart';
import '../../domain/repositories/program_repository.dart';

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
    generateProgramUseCase: GenerateProgramUseCase(
      exerciseRepository: ExerciseRepositoryImpl(),
      userProfileRepository: UserProfileRepositoryImpl(),
    ),
    programRepository: ProgramRepositoryImpl(
      exerciseRepository: ExerciseRepositoryImpl(),
    ),
  );
});

class ProgramNotifier extends StateNotifier<AsyncValue<void>> {
  final GenerateProgramUseCase _generateProgramUseCase;
  final ProgramRepository _programRepository;

  ProgramNotifier({
    required GenerateProgramUseCase generateProgramUseCase,
    required ProgramRepository programRepository,
  })  : _generateProgramUseCase = generateProgramUseCase,
        _programRepository = programRepository,
        super(const AsyncValue.data(null));

  Future<void> generateProgram() async {
    state = const AsyncValue.loading();
    try {
      final program = await _generateProgramUseCase.execute();
      await _programRepository.saveProgram(program);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}
