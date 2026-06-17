import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../adaptation/data/repositories/adaptation_repository_io.dart';
import '../../../exercise_library/data/repositories/exercise_repository_impl.dart';
import '../../../exercise_library/domain/repositories/exercise_repository.dart';
import '../../../onboarding/data/repositories/user_profile_repository_impl.dart';
import '../../../workout/data/repositories/workout_repository_impl.dart';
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

final programCompletionProvider =
    FutureProvider.family<({
  int completed,
  int planned,
  double ratio,
  bool isComplete,
  bool isExpired,
}), int>((ref, programId) async {
  final progRepo = ProgramRepositoryImpl();
  final workRepo = WorkoutRepositoryImpl();

  final program = await progRepo.getProgramById(programId);
  if (program == null) {
    return (completed: 0, planned: 0, ratio: 0.0, isComplete: false, isExpired: false);
  }

  final planned = program.days.where((d) => !d.isRestDay).length;
  final sessions = await workRepo.getSessionsByProgramId(programId);
  final completed = sessions.where((s) => s.isCompleted).length;
  final ratio = planned > 0 ? completed / planned : 0.0;
  final isComplete = completed >= planned;
  final daysSince = DateTime.now().difference(program.createdAt).inDays;
  final isExpired = daysSince >= 28 && !isComplete;

  return (
    completed: completed,
    planned: planned,
    ratio: ratio,
    isComplete: isComplete,
    isExpired: isExpired,
  );
});

final renewalPreviewProvider =
    FutureProvider.family<({
  int completedWorkouts,
  int plannedWorkouts,
  List<String> hardExercises,
  List<String> easyExercises,
  int adaptedCount,
}), int>((ref, programId) async {
  final adaptRepo = AdaptationRepositoryImpl();
  final progRepo = ProgramRepositoryImpl();
  final workRepo = WorkoutRepositoryImpl();

  final program = await progRepo.getProgramById(programId);
  if (program == null) {
    return (completedWorkouts: 0, plannedWorkouts: 0, hardExercises: <String>[], easyExercises: <String>[], adaptedCount: 0);
  }

  final planned = program.days.where((d) => !d.isRestDay).length;
  final sessions = await workRepo.getSessionsByProgramId(programId);
  final completed = sessions.where((s) => s.isCompleted).length;

  final adaptations = await adaptRepo.getAllAdaptations();
  final hardExercises = adaptations.values
      .where((a) => a.weightedDifficulty > 0.5)
      .map((a) => a.exerciseId)
      .toList();
  final easyExercises = adaptations.values
      .where((a) => a.weightedDifficulty < -0.5)
      .map((a) => a.exerciseId)
      .toList();
  final adaptedCount =
      adaptations.values.where((a) => a.adjustment != 0).length;

  return (
    completedWorkouts: completed,
    plannedWorkouts: planned,
    hardExercises: hardExercises,
    easyExercises: easyExercises,
    adaptedCount: adaptedCount,
  );
});
