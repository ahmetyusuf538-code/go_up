import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../adaptation/data/repositories/adaptation_repository_io.dart';
import '../../../exercise_library/data/repositories/exercise_repository_impl.dart';
import '../../../exercise_library/domain/repositories/exercise_repository.dart';
import '../../../onboarding/data/repositories/user_profile_repository_impl.dart';
import '../../../workout/data/repositories/workout_repository_impl.dart';
import '../../data/repositories/program_repository_impl.dart';
import '../../data/repositories/program_memory_repository_io.dart';
import '../../data/repositories/recency_repository.dart';
import '../../data/services/program_generation_service_impl.dart';
import '../../domain/models/program.dart';
import '../../domain/repositories/program_repository.dart';
import '../../domain/services/coaching/coaching_recommendation.dart';
import '../../domain/services/coaching/engine/coaching_engine.dart';
import '../../domain/services/coaching/engine/evaluators/behavioral/inactivity_evaluator.dart';
import '../../domain/services/coaching/engine/evaluators/behavioral/consistency_evaluator.dart';
import '../../domain/services/coaching/engine/evaluators/performance/progression_evaluator.dart';
import '../../domain/services/coaching/engine/evaluators/performance/recovery_evaluator.dart';
import '../../domain/services/coaching/engine/evaluators/performance/replacement_evaluator.dart';
import '../../domain/services/coaching/engine/evaluators/performance/plateau_evaluator.dart';
import '../../domain/services/coaching/engine/evaluators/performance/variety_evaluator.dart';
import '../../domain/services/coaching/engine/recommendation_aggregator.dart';
import '../../domain/services/coaching/engine/exercise_catalog.dart';
import '../../domain/services/coaching/models/coaching_context.dart';
import '../../../exercise_library/domain/models/exercise.dart';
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

final programVariantsProvider =
    StateNotifierProvider<ProgramVariantNotifier, AsyncValue<List<Program>?>>((ref) {
  return ProgramVariantNotifier(
    generationService: ProgramGenerationServiceImpl(),
    exerciseRepository: ExerciseRepositoryImpl(),
    programRepository: ProgramRepositoryImpl(
      exerciseRepository: ExerciseRepositoryImpl(),
    ),
  );
});

class ProgramVariantNotifier extends StateNotifier<AsyncValue<List<Program>?>> {
  final ProgramGenerationService _generationService;
  final ExerciseRepository _exerciseRepository;
  final ProgramRepository _programRepository;

  ProgramVariantNotifier({
    required ProgramGenerationService generationService,
    required ExerciseRepository exerciseRepository,
    required ProgramRepository programRepository,
  })  : _generationService = generationService,
        _exerciseRepository = exerciseRepository,
        _programRepository = programRepository,
        super(const AsyncValue.data(null));

  Future<void> generateVariants() async {
    state = const AsyncValue.loading();
    try {
      final profileRepo = UserProfileRepositoryImpl();
      final profile = await profileRepo.getUserProfile();
      if (profile == null) throw Exception('Profil bulunamadi');

      final allExercises = await _exerciseRepository.getAllExercises();
      final variants = <Program>[];
      for (var seed = 0; seed < 3; seed++) {
        final p = await _generationService.generate(profile, allExercises, seed: seed);
        variants.add(p);
      }
      state = AsyncValue.data(variants);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> selectVariant(int index) async {
    final variants = state.value;
    if (variants == null || index >= variants.length) return;
    final selected = variants[index];

    await _programRepository.saveProgram(selected);

    final tracker = await RecencyRepository.load();
    final exerciseIds = <String>[];
    for (final day in selected.days.where((d) => !d.isRestDay)) {
      for (final pe in day.exercises.where((e) => e.phase == 'main')) {
        exerciseIds.add(pe.exercise.id);
      }
    }
    tracker.recordSession(exerciseIds);
    await RecencyRepository.save(tracker);

    state = const AsyncValue.data(null);
  }
}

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
  final hardExercises = <String>[
    for (final a in adaptations.values)
      if (a.weightedDifficulty > 0.5) a.exerciseId
  ];
  final easyExercises = <String>[
    for (final a in adaptations.values)
      if (a.weightedDifficulty < -0.5) a.exerciseId
  ];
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

final coachingRecommendationsProvider =
    FutureProvider<List<CoachingRecommendation>>((ref) async {
  final memoryRepo = ProgramMemoryRepository();
  final memory = await memoryRepo.getMemory();

  final progRepo = ProgramRepositoryImpl();
  final allPrograms = await progRepo.getAllPrograms();

  final completedPrograms = allPrograms
      .where((p) =>
          p.status == ProgramStatus.completed ||
          p.status == ProgramStatus.archived)
      .length;

  final profileRepo = UserProfileRepositoryImpl();
  final profile = await profileRepo.getUserProfile();
  if (profile == null) return [];

  final completed = allPrograms
      .where((p) =>
          p.status == ProgramStatus.completed ||
          p.status == ProgramStatus.archived)
      .toList()
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  double lastRate = 0;
  double secondLastRate = 0;
  if (completed.isNotEmpty) {
    final workRepo = WorkoutRepositoryImpl();
    final p1Id = completed[0].id;
    final s1 = await workRepo.getSessionsByProgramId(p1Id);
    final planned1 =
        completed[0].days.where((d) => !d.isRestDay).length;
    lastRate = planned1 > 0
        ? s1.where((s) => s.isCompleted).length / planned1
        : 0;

    if (completed.length > 1) {
      final p2Id = completed[1].id;
      final s2 = await workRepo.getSessionsByProgramId(p2Id);
      final planned2 =
          completed[1].days.where((d) => !d.isRestDay).length;
      secondLastRate = planned2 > 0
          ? s2.where((s) => s.isCompleted).length / planned2
          : 0;
    }
  }

  final adaptRepo = AdaptationRepositoryImpl();
  final adaptations = await adaptRepo.getAllAdaptations();

  final exerciseRepo = ExerciseRepositoryImpl();
  await exerciseRepo.seedExercisesIfNeeded();
  final availableExercises = await exerciseRepo.getAllExercises();

  final recentIds = <String>{};
  if (completed.isNotEmpty) {
    for (final day in completed.first.days.where((d) => !d.isRestDay)) {
      for (final pe in day.exercises) {
        recentIds.add(pe.exercise.id);
      }
    }
  }

  final catalog = _AvailableExerciseCatalog(availableExercises);
  final replacementEvaluator = ReplacementSignalEvaluator(exerciseCatalog: catalog);

  final engine = CoachingEngine(
    evaluators: [
      InactivitySignalEvaluator(),
      ConsistencySignalEvaluator(),
      ProgressionSignalEvaluator(),
      RecoverySignalEvaluator(),
      replacementEvaluator,
      PlateauSignalEvaluator(),
      VarietySignalEvaluator(),
    ],
    aggregator: RecommendationAggregator(memory: memory),
  );

  final context = CoachingContext.compute(
    profile: profile,
    activeProgram: null,
    sessions: const [],
    memory: memory,
    adaptations: adaptations,
    completedPrograms: completedPrograms,
    lastCompletionRate: lastRate,
    secondLastCompletionRate: secondLastRate,
    recentExerciseIds: recentIds,
  );

  return engine.evaluate(context).recommendations;
});

class _AvailableExerciseCatalog extends ExerciseCatalog {
  final List<Exercise> _exercises;
  _AvailableExerciseCatalog(this._exercises);

  @override
  List<Exercise> get availableExercises => _exercises;

  @override
  Exercise? getById(String id) {
    try {
      return _exercises.firstWhere((e) => e.id == id);
    } catch (_) {
      return null;
    }
  }
}
