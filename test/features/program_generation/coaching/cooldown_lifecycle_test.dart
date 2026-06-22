import 'package:flutter_test/flutter_test.dart';
import 'package:go_up/core/domain/enums.dart';
import 'package:go_up/features/adaptation/domain/models/exercise_adaptation.dart';
import 'package:go_up/features/exercise_library/domain/models/exercise.dart';
import 'package:go_up/features/onboarding/domain/models/user_profile.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/engine/coaching_engine.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/engine/evaluators/behavioral/consistency_evaluator.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/engine/evaluators/behavioral/inactivity_evaluator.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/engine/evaluators/performance/plateau_evaluator.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/engine/evaluators/performance/progression_evaluator.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/engine/evaluators/performance/recovery_evaluator.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/engine/evaluators/performance/replacement_evaluator.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/engine/evaluators/performance/variety_evaluator.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/engine/exercise_catalog.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/engine/recommendation_aggregator.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/models/coaching_context.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/models/recommendation_cooldown.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/models/recommendation_type.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/program_memory.dart';

UserProfile _defaultProfile() => UserProfile(
      age: 30,
      gender: Gender.male,
      experienceLevel: ExperienceLevel.beginner,
      location: WorkoutLocation.gym,
      goal: Goal.buildMuscle,
      sessionDuration: 45,
      daysPerWeek: 3,
      activityLevel: ActivityLevel.moderatelyActive,
      painRegions: [],
    );

Exercise _dummyExercise() => Exercise(
      id: 'dummy_ex',
      name: 'Dummy',
      description: 'desc',
      instructions: ['step'],
      category: ExerciseCategory.chest,
      movementPattern: MovementPattern.push,
      isCompound: true,
      priority: 1,
      primaryMuscles: [MuscleGroup.chest],
      secondaryMuscles: [],
      equipment: EquipmentType.dumbbell,
      difficulty: DifficultyLevel.intermediate,
      contraindications: [],
      replacementExercises: [],
      images: const ExerciseImages(
        startPositionUrl: '',
        midPositionUrl: '',
        endPositionUrl: '',
      ),
    );

Exercise _exercise({
  required String id,
  required String name,
  required ExerciseCategory category,
  required MovementPattern movementPattern,
  required bool isCompound,
  required int priority,
  required List<MuscleGroup> primaryMuscles,
  required EquipmentType equipment,
  List<String> replacementExercises = const [],
}) {
  return Exercise(
    id: id,
    name: name,
    description: '$name description',
    instructions: ['step 1'],
    category: category,
    movementPattern: movementPattern,
    isCompound: isCompound,
    priority: priority,
    primaryMuscles: primaryMuscles,
    secondaryMuscles: [],
    equipment: equipment,
    difficulty: DifficultyLevel.intermediate,
    contraindications: [],
    replacementExercises: replacementExercises,
    images: const ExerciseImages(
      startPositionUrl: '',
      midPositionUrl: '',
      endPositionUrl: '',
    ),
  );
}

class _FakeCatalog extends ExerciseCatalog {
  final List<Exercise> exercises;
  _FakeCatalog(this.exercises);

  @override
  List<Exercise> get availableExercises => exercises;

  @override
  Exercise? getById(String id) {
    try {
      return exercises.firstWhere((e) => e.id == id);
    } catch (_) {
      return null;
    }
  }
}

CoachingEngine _buildEngine(
    {ProgramMemory? memory, List<Exercise>? exercises}) {
  final catalog = _FakeCatalog(exercises ?? [_dummyExercise()]);
  return CoachingEngine(
    evaluators: [
      InactivitySignalEvaluator(),
      ConsistencySignalEvaluator(),
      ProgressionSignalEvaluator(),
      RecoverySignalEvaluator(),
      ReplacementSignalEvaluator(exerciseCatalog: catalog),
      PlateauSignalEvaluator(),
      VarietySignalEvaluator(),
    ],
    aggregator: RecommendationAggregator(
        memory: memory ?? const ProgramMemory()),
  );
}

void main() {
  group('Cooldown lifecycle', () {
    test('inactivity cooldown blocks recommendation', () {
      final engine = _buildEngine();
      final context = CoachingContext(
        profile: _defaultProfile(),
        inactivityDays: 14,
      );
      final result = engine.evaluate(context);
      final hasInactivity = result.recommendations
          .any((r) => r.type == RecommendationType.inactivity);
      expect(hasInactivity, isTrue);

      final cooldownMemory = ProgramMemory(
        cooldowns: [
          RecommendationCooldown(
            type: RecommendationType.inactivity,
            expiresAt: DateTime.now().add(const Duration(days: 7)),
          ),
        ],
      );
      final engineWithCooldown = _buildEngine(memory: cooldownMemory);
      final blockedResult = engineWithCooldown.evaluate(context);
      final hasInactivityBlocked = blockedResult.recommendations
          .any((r) => r.type == RecommendationType.inactivity);
      expect(hasInactivityBlocked, isFalse);
    });

    test('consistency cooldown blocks recommendation', () {
      final engine = _buildEngine();
      final context = CoachingContext(
        profile: _defaultProfile(),
        completionRate: 0.5,
        totalPlannedWorkouts: 6,
        inactivityDays: 5,
      );
      final result = engine.evaluate(context);
      final hasConsistency = result.recommendations
          .any((r) => r.type == RecommendationType.consistency);
      expect(hasConsistency, isTrue);

      final cooldownMemory = ProgramMemory(
        cooldowns: [
          RecommendationCooldown(
            type: RecommendationType.consistency,
            expiresAt: DateTime.now().add(const Duration(days: 7)),
          ),
        ],
      );
      final engineWithCooldown = _buildEngine(memory: cooldownMemory);
      final blockedResult = engineWithCooldown.evaluate(context);
      final hasConsistencyBlocked = blockedResult.recommendations
          .any((r) => r.type == RecommendationType.consistency);
      expect(hasConsistencyBlocked, isFalse);
    });

    test('recovery cooldown blocks recommendation', () {
      final engine = _buildEngine();
      final context = CoachingContext(
        profile: _defaultProfile(),
        completionRate: 0.5,
        hardRatio: 0.5,
        adaptations: {
          'ex1': const ExerciseAdaptation(
            exerciseId: 'ex1',
            recentDifficulties: ['hard', 'hard'],
            totalUseCount: 4,
          ),
          'ex2': const ExerciseAdaptation(
            exerciseId: 'ex2',
            recentDifficulties: ['hard', 'hard'],
            totalUseCount: 4,
          ),
          'ex3': const ExerciseAdaptation(
            exerciseId: 'ex3',
            recentDifficulties: ['easy'],
            totalUseCount: 2,
          ),
          'ex4': const ExerciseAdaptation(
            exerciseId: 'ex4',
            recentDifficulties: ['easy'],
            totalUseCount: 1,
          ),
        },
      );
      final result = engine.evaluate(context);
      final hasRecovery = result.recommendations
          .any((r) => r.type == RecommendationType.recovery);
      expect(hasRecovery, isTrue);

      final cooldownMemory = ProgramMemory(
        cooldowns: [
          RecommendationCooldown(
            type: RecommendationType.recovery,
            expiresAt: DateTime.now().add(const Duration(days: 7)),
          ),
        ],
      );
      final engineWithCooldown = _buildEngine(memory: cooldownMemory);
      final blockedResult = engineWithCooldown.evaluate(context);
      final hasRecoveryBlocked = blockedResult.recommendations
          .any((r) => r.type == RecommendationType.recovery);
      expect(hasRecoveryBlocked, isFalse);
    });

    test('plateau cooldown blocks recommendation', () {
      final engine = _buildEngine();
      final context = CoachingContext(
        profile: _defaultProfile(),
        completionRate: 0.85,
        completedPrograms: 2,
        totalAdaptationEvents: 6,
        hardRatio: 0.35,
        levelUpEligible: false,
      );
      final result = engine.evaluate(context);
      final hasPlateau = result.recommendations
          .any((r) => r.type == RecommendationType.plateau);
      expect(hasPlateau, isTrue);

      final cooldownMemory = ProgramMemory(
        cooldowns: [
          RecommendationCooldown(
            type: RecommendationType.plateau,
            expiresAt: DateTime.now().add(const Duration(days: 7)),
          ),
        ],
      );
      final engineWithCooldown = _buildEngine(memory: cooldownMemory);
      final blockedResult = engineWithCooldown.evaluate(context);
      final hasPlateauBlocked = blockedResult.recommendations
          .any((r) => r.type == RecommendationType.plateau);
      expect(hasPlateauBlocked, isFalse);
    });

    test('progression cooldown blocks recommendation', () {
      final engine = _buildEngine();
      final context = CoachingContext(
        profile: _defaultProfile(),
        completedPrograms: 3,
        lastCompletionRate: 0.8,
        secondLastCompletionRate: 0.8,
      );
      final result = engine.evaluate(context);
      final hasProgression = result.recommendations
          .any((r) => r.type == RecommendationType.progression);
      expect(hasProgression, isTrue);

      final cooldownMemory = ProgramMemory(
        cooldowns: [
          RecommendationCooldown(
            type: RecommendationType.progression,
            expiresAt: DateTime.now().add(const Duration(days: 7)),
          ),
        ],
      );
      final engineWithCooldown = _buildEngine(memory: cooldownMemory);
      final blockedResult = engineWithCooldown.evaluate(context);
      final hasProgressionBlocked = blockedResult.recommendations
          .any((r) => r.type == RecommendationType.progression);
      expect(hasProgressionBlocked, isFalse);
    });

    test('variety cooldown blocks recommendation', () {
      final engine = _buildEngine();
      final context = CoachingContext(
        profile: _defaultProfile(),
        completedPrograms: 3,
        adaptations: {
          'ex_chest_1': const ExerciseAdaptation(
            exerciseId: 'ex_chest_1',
            totalUseCount: 4,
          ),
          'ex_chest_2': const ExerciseAdaptation(
            exerciseId: 'ex_chest_2',
            totalUseCount: 3,
          ),
          'ex_chest_3': const ExerciseAdaptation(
            exerciseId: 'ex_chest_3',
            totalUseCount: 5,
          ),
        },
      );
      final result = engine.evaluate(context);
      final hasVariety = result.recommendations
          .any((r) => r.type == RecommendationType.variety);
      expect(hasVariety, isTrue);

      final cooldownMemory = ProgramMemory(
        cooldowns: [
          RecommendationCooldown(
            type: RecommendationType.variety,
            expiresAt: DateTime.now().add(const Duration(days: 7)),
          ),
        ],
      );
      final engineWithCooldown = _buildEngine(memory: cooldownMemory);
      final blockedResult = engineWithCooldown.evaluate(context);
      final hasVarietyBlocked = blockedResult.recommendations
          .any((r) => r.type == RecommendationType.variety);
      expect(hasVarietyBlocked, isFalse);
    });

    test('replacement cooldown blocks recommendation', () {
      final exercises = [
        _exercise(
          id: 'ex_chest_001',
          name: 'Bench Press',
          category: ExerciseCategory.chest,
          movementPattern: MovementPattern.push,
          isCompound: true,
          priority: 5,
          primaryMuscles: [MuscleGroup.chest],
          equipment: EquipmentType.dumbbell,
          replacementExercises: ['ex_chest_002'],
        ),
        _exercise(
          id: 'ex_chest_002',
          name: 'DB Flye',
          category: ExerciseCategory.chest,
          movementPattern: MovementPattern.push,
          isCompound: false,
          priority: 3,
          primaryMuscles: [MuscleGroup.chest],
          equipment: EquipmentType.dumbbell,
        ),
      ];

      final engine = _buildEngine(exercises: exercises);
      final context = CoachingContext(
        profile: _defaultProfile(),
        adaptations: {
          'ex_chest_001': const ExerciseAdaptation(
            exerciseId: 'ex_chest_001',
            recentDifficulties: ['hard', 'hard', 'hard'],
            totalUseCount: 4,
          ),
        },
      );
      final result = engine.evaluate(context);
      final hasReplacement = result.recommendations
          .any((r) => r.type == RecommendationType.replacement);
      expect(hasReplacement, isTrue);

      final cooldownMemory = ProgramMemory(
        cooldowns: [
          RecommendationCooldown(
            type: RecommendationType.replacement,
            targetId: 'ex_chest_001',
            expiresAt: DateTime.now().add(const Duration(days: 7)),
          ),
        ],
      );
      final engineWithCooldown = _buildEngine(
          memory: cooldownMemory, exercises: exercises);
      final blockedResult = engineWithCooldown.evaluate(context);
      final hasReplacementBlocked = blockedResult.recommendations
          .any((r) => r.type == RecommendationType.replacement);
      expect(hasReplacementBlocked, isFalse);
    });

    test('expired cooldown does not block recommendation', () {
      final engine = _buildEngine();
      final context = CoachingContext(
        profile: _defaultProfile(),
        inactivityDays: 14,
      );

      final cooldownMemory = ProgramMemory(
        cooldowns: [
          RecommendationCooldown(
            type: RecommendationType.inactivity,
            expiresAt: DateTime.now().subtract(const Duration(days: 1)),
          ),
        ],
      );
      final engineWithExpired = _buildEngine(memory: cooldownMemory);
      final result = engineWithExpired.evaluate(context);
      final hasInactivity = result.recommendations
          .any((r) => r.type == RecommendationType.inactivity);
      expect(hasInactivity, isTrue);
    });
  });
}
