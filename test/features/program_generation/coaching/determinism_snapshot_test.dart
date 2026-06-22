import 'package:flutter_test/flutter_test.dart';
import 'package:go_up/core/domain/enums.dart';
import 'package:go_up/features/adaptation/domain/models/exercise_adaptation.dart';
import 'package:go_up/features/exercise_library/domain/models/exercise.dart';
import 'package:go_up/features/onboarding/domain/models/user_profile.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/coaching_recommendation.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/models/coaching_context.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/models/recommendation_cooldown.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/models/recommendation_type.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/program_memory.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/engine/coaching_engine.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/engine/recommendation_aggregator.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/engine/exercise_catalog.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/engine/evaluators/behavioral/consistency_evaluator.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/engine/evaluators/behavioral/inactivity_evaluator.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/engine/evaluators/performance/plateau_evaluator.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/engine/evaluators/performance/progression_evaluator.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/engine/evaluators/performance/recovery_evaluator.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/engine/evaluators/performance/replacement_evaluator.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/engine/evaluators/performance/variety_evaluator.dart';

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

Exercise _fakeExercise({
  required String id,
  required String name,
  required ExerciseCategory category,
  required MovementPattern movementPattern,
  required EquipmentType equipment,
  List<String> replacementExercises = const [],
}) {
  return Exercise(
    id: id,
    name: name,
    description: 'Test exercise',
    instructions: const [],
    category: category,
    movementPattern: movementPattern,
    isCompound: false,
    priority: 3,
    primaryMuscles: const [],
    secondaryMuscles: const [],
    equipment: equipment,
    difficulty: DifficultyLevel.beginner,
    contraindications: const [],
    replacementExercises: replacementExercises,
    images: ExerciseImages(
      startPositionUrl: '',
      midPositionUrl: '',
      endPositionUrl: '',
    ),
  );
}

final _dummyCatalog = _FakeCatalog([
  _fakeExercise(
    id: 'dummy',
    name: 'Dummy',
    category: ExerciseCategory.core,
    movementPattern: MovementPattern.core,
    equipment: EquipmentType.bodyweight,
  ),
]);

CoachingEngine _createEngine({
  ProgramMemory memory = const ProgramMemory(),
  ExerciseCatalog? catalog,
}) {
  return CoachingEngine(
    evaluators: [
      InactivitySignalEvaluator(),
      ConsistencySignalEvaluator(),
      ProgressionSignalEvaluator(),
      RecoverySignalEvaluator(),
      PlateauSignalEvaluator(),
      VarietySignalEvaluator(),
      ReplacementSignalEvaluator(
          exerciseCatalog: catalog ?? _dummyCatalog),
    ],
    aggregator: RecommendationAggregator(memory: memory),
  );
}

ProgramMemory _suppressReplacementMemory() => const ProgramMemory(
      replacementPreferences: {'_none_': '_none_'},
    );

void main() {
  group('CoachingEngine determinism snapshots', () {
    test('empty context produces empty result consistently', () {
      final engine = _createEngine();

      final context = CoachingContext(
        profile: _defaultProfile(),
      );

      final result1 = engine.evaluate(context);
      final result2 = engine.evaluate(context);

      expect(result1.recommendations, isEmpty);
      expect(result2.recommendations, isEmpty);
      expect(result1.suppressed, isEmpty);
      expect(result2.suppressed, isEmpty);
      expect(result1.traces, isEmpty);
      expect(result2.traces, isEmpty);
    });

    test('single-trigger inactivity (14d) produces identical recommendation', () {
      final engine = _createEngine();

      final context = CoachingContext(
        profile: _defaultProfile(),
        inactivityDays: 14,
      );

      final result1 = engine.evaluate(context);
      final result2 = engine.evaluate(context);

      expect(result1.recommendations.length, 1);
      expect(result1.recommendations.first.id, 'inactivity_strong');
      expect(result1.recommendations.first.type, RecommendationType.inactivity);

      expect(result2.recommendations.length, result1.recommendations.length);
      expect(result2.recommendations.first.id, result1.recommendations.first.id);
      expect(result2.recommendations.first.type, result1.recommendations.first.type);
      expect(result1.recommendations.length, lessThanOrEqualTo(3));

      expect(result1.suppressed, isEmpty);
      expect(result2.suppressed, isEmpty);
    });

    test('multi-trigger context produces deterministic ordering', () {
      final engine = _createEngine(
        memory: _suppressReplacementMemory(),
      );

      final adaptations = {
        'ex_1': const ExerciseAdaptation(
          exerciseId: 'ex_1',
          recentDifficulties: ['hard', 'hard', 'hard'],
          totalUseCount: 3,
        ),
        'ex_2': const ExerciseAdaptation(
          exerciseId: 'ex_2',
          recentDifficulties: ['hard', 'hard', 'normal'],
          totalUseCount: 3,
        ),
        'ex_3': const ExerciseAdaptation(
          exerciseId: 'ex_3',
          recentDifficulties: ['normal', 'normal', 'normal'],
          totalUseCount: 0,
        ),
        'ex_4': const ExerciseAdaptation(
          exerciseId: 'ex_4',
          recentDifficulties: ['easy', 'normal', 'normal'],
          totalUseCount: 0,
        ),
      };

      final context = CoachingContext(
        profile: _defaultProfile(),
        inactivityDays: 14,
        completionRate: 0.5,
        adaptations: adaptations,
      );

      final result1 = engine.evaluate(context);
      final result2 = engine.evaluate(context);

      expect(result1.recommendations.length, 2);
      expect(result1.recommendations[0].id, 'inactivity_strong');
      expect(result1.recommendations[1].id, 'deload_recommended');

      expect(result2.recommendations.length, result1.recommendations.length);
      for (var i = 0; i < result1.recommendations.length; i++) {
        expect(result2.recommendations[i].id, result1.recommendations[i].id);
        expect(result2.recommendations[i].type, result1.recommendations[i].type);
      }
      expect(result1.recommendations.length, lessThanOrEqualTo(3));
      expect(result1.suppressed, isEmpty);
    });

    test('cooldown suppresses recommendations deterministically', () {
      final cooldown = RecommendationCooldown(
        type: RecommendationType.inactivity,
        expiresAt: DateTime.now().add(const Duration(hours: 24)),
      );

      final engine = CoachingEngine(
        evaluators: [
          InactivitySignalEvaluator(),
          ConsistencySignalEvaluator(),
          ProgressionSignalEvaluator(),
          RecoverySignalEvaluator(),
          PlateauSignalEvaluator(),
          VarietySignalEvaluator(),
          ReplacementSignalEvaluator(exerciseCatalog: _dummyCatalog),
        ],
        aggregator: RecommendationAggregator(
          memory: ProgramMemory(cooldowns: [cooldown]),
        ),
      );

      final context = CoachingContext(
        profile: _defaultProfile(),
        inactivityDays: 14,
      );

      final result1 = engine.evaluate(context);
      final result2 = engine.evaluate(context);

      expect(result1.recommendations, isEmpty,
          reason: 'inactivity should be suppressed by cooldown');
      expect(result2.recommendations, isEmpty);

      expect(result1.suppressed.length, 1);
      expect(result1.suppressed.first.reason, 'cooldown');
      expect(result1.suppressed.first.type, RecommendationType.inactivity);
      expect(result2.suppressed.length, result1.suppressed.length);
      expect(result2.suppressed.first.reason, result1.suppressed.first.reason);
    });

    test('dedup consistency: aggregator deterministically picks same winner', () {
      final aggregator = RecommendationAggregator(
        memory: const ProgramMemory(),
      );

      final recommendations = [
        const CoachingRecommendation(
          id: 'dup_a',
          type: RecommendationType.inactivity,
          title: 'A',
          message: 'M',
          priority: 3,
        ),
        const CoachingRecommendation(
          id: 'dup_b',
          type: RecommendationType.inactivity,
          title: 'B',
          message: 'M',
          priority: 1,
        ),
      ];

      final internals1 = aggregator.aggregateWithDiagnostics(recommendations);
      final internals2 = aggregator.aggregateWithDiagnostics(recommendations);

      expect(internals1.recommendations.length, 1);
      expect(internals1.recommendations.first.id, 'dup_b');
      expect(internals1.suppressed.length, 1);
      expect(internals1.suppressed.first.reason, 'duplicate');

      expect(internals2.recommendations.length, internals1.recommendations.length);
      expect(internals2.recommendations.first.id, internals1.recommendations.first.id);
      expect(internals2.suppressed.length, internals1.suppressed.length);
    });

    test('max-cap truncation: same 3 survive, same items suppressed', () {
      final engine = _createEngine(
        memory: _suppressReplacementMemory(),
      );

      final adaptations = {
        'ex_1': const ExerciseAdaptation(
          exerciseId: 'ex_1',
          recentDifficulties: ['hard', 'hard', 'hard'],
          totalUseCount: 3,
        ),
        'ex_2': const ExerciseAdaptation(
          exerciseId: 'ex_2',
          recentDifficulties: ['hard', 'hard', 'normal'],
          totalUseCount: 3,
        ),
        'ex_3': const ExerciseAdaptation(
          exerciseId: 'ex_3',
          recentDifficulties: ['normal', 'normal', 'normal'],
          totalUseCount: 3,
        ),
        'ex_4': const ExerciseAdaptation(
          exerciseId: 'ex_4',
          recentDifficulties: ['easy', 'normal', 'normal'],
          totalUseCount: 3,
        ),
      };

      final context = CoachingContext(
        profile: _defaultProfile(),
        inactivityDays: 7,
        completionRate: 0.5,
        totalPlannedWorkouts: 10,
        completedPrograms: 3,
        lastCompletionRate: 0.9,
        secondLastCompletionRate: 0.9,
        adaptations: adaptations,
      );

      final result1 = engine.evaluate(context);
      final result2 = engine.evaluate(context);

      expect(result1.recommendations.length, 3,
          reason: 'should cap at max 3');
      expect(result2.recommendations.length, 3);

      for (var i = 0; i < result1.recommendations.length; i++) {
        expect(result2.recommendations[i].id, result1.recommendations[i].id);
      }

      expect(result1.suppressed.isNotEmpty, isTrue,
          reason: 'items beyond cap should be suppressed');
      expect(result1.suppressed.any((s) => s.reason == 'cap'), isTrue);
      expect(result2.suppressed.length, result1.suppressed.length);
      for (var i = 0; i < result1.suppressed.length; i++) {
        expect(result2.suppressed[i].id, result1.suppressed[i].id);
        expect(result2.suppressed[i].reason, result1.suppressed[i].reason);
      }
    });

    test('plateau + recovery collision deterministic priority ordering', () {
      final engine = _createEngine(
        memory: _suppressReplacementMemory(),
      );

      final adaptations = {
        'ex_1': const ExerciseAdaptation(
          exerciseId: 'ex_1',
          recentDifficulties: ['hard', 'hard', 'hard'],
          totalUseCount: 3,
        ),
        'ex_2': const ExerciseAdaptation(
          exerciseId: 'ex_2',
          recentDifficulties: ['hard', 'hard', 'normal'],
          totalUseCount: 3,
        ),
        'ex_3': const ExerciseAdaptation(
          exerciseId: 'ex_3',
          recentDifficulties: ['normal', 'normal', 'normal'],
          totalUseCount: 0,
        ),
        'ex_4': const ExerciseAdaptation(
          exerciseId: 'ex_4',
          recentDifficulties: ['easy', 'normal', 'normal'],
          totalUseCount: 0,
        ),
      };

      final profile = _defaultProfile().copyWith(
        experienceLevel: ExperienceLevel.intermediate,
      );

      final context = CoachingContext(
        profile: profile,
        completionRate: 0.8,
        completedPrograms: 2,
        totalAdaptationEvents: 6,
        hardRatio: 0.5,
        levelUpEligible: false,
        adaptations: adaptations,
      );

      final result1 = engine.evaluate(context);
      final result2 = engine.evaluate(context);

      expect(result1.recommendations.length, 2);
      expect(result1.recommendations.any((r) => r.type == RecommendationType.plateau), isTrue);
      expect(result1.recommendations.any((r) => r.type == RecommendationType.recovery), isTrue);

      for (var i = 0; i < result1.recommendations.length; i++) {
        expect(result2.recommendations[i].id, result1.recommendations[i].id);
        expect(result2.recommendations[i].type, result1.recommendations[i].type);
      }
      expect(result1.recommendations.length, lessThanOrEqualTo(3));
    });

    test('replacement pending preferences suppresses replacement consistently', () {
      final exercises = [
        _fakeExercise(
          id: 'ex_chest_001',
          name: 'Bench Press',
          category: ExerciseCategory.chest,
          movementPattern: MovementPattern.push,
          equipment: EquipmentType.barbell,
          replacementExercises: const ['ex_chest_002'],
        ),
        _fakeExercise(
          id: 'ex_chest_002',
          name: 'Dumbbell Press',
          category: ExerciseCategory.chest,
          movementPattern: MovementPattern.push,
          equipment: EquipmentType.dumbbell,
        ),
      ];

      final engine = CoachingEngine(
        evaluators: [
          InactivitySignalEvaluator(),
          ConsistencySignalEvaluator(),
          ProgressionSignalEvaluator(),
          RecoverySignalEvaluator(),
          PlateauSignalEvaluator(),
          VarietySignalEvaluator(),
          ReplacementSignalEvaluator(exerciseCatalog: _FakeCatalog(exercises)),
        ],
        aggregator: RecommendationAggregator(
          memory: const ProgramMemory(
            replacementPreferences: {'ex_chest_001': 'ex_chest_002'},
          ),
        ),
      );

      final adaptations = {
        'ex_chest_001': const ExerciseAdaptation(
          exerciseId: 'ex_chest_001',
          recentDifficulties: ['hard', 'hard', 'hard'],
          totalUseCount: 3,
        ),
      };

      final context = CoachingContext(
        profile: _defaultProfile(),
        adaptations: adaptations,
      );

      final result1 = engine.evaluate(context);
      final result2 = engine.evaluate(context);

      expect(
        result1.recommendations.where((r) => r.type == RecommendationType.replacement),
        isEmpty,
        reason: 'replacement should be suppressed when preferences are pending',
      );
      expect(result2.recommendations.length, result1.recommendations.length);
    });
  });
}
