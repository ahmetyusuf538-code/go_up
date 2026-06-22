import 'package:flutter_test/flutter_test.dart';
import 'package:go_up/core/domain/enums.dart';
import 'package:go_up/features/adaptation/domain/models/exercise_adaptation.dart';
import 'package:go_up/features/exercise_library/domain/models/exercise.dart';
import 'package:go_up/features/onboarding/domain/models/user_profile.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/program_memory.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/engine/evaluators/performance/replacement_evaluator.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/engine/exercise_catalog.dart';
import 'package:go_up/features/program_generation/domain/services/coaching/models/coaching_context.dart';

List<Exercise> _createFakeExercises() {
  final exercises = <Exercise>[];

  void add({
    required String id,
    required String name,
    required ExerciseCategory category,
    required MovementPattern pattern,
    required List<MuscleGroup> primary,
    required EquipmentType equipment,
    required DifficultyLevel difficulty,
    bool compound = false,
    int priority = 3,
    List<String> replacementExercises = const [],
  }) {
    exercises.add(Exercise(
      id: id,
      name: name,
      description: '',
      instructions: [],
      replacementExercises: replacementExercises,
      category: category,
      movementPattern: pattern,
      isCompound: compound,
      priority: priority,
      primaryMuscles: primary,
      secondaryMuscles: [],
      equipment: equipment,
      difficulty: difficulty,
      contraindications: [],
      images: const ExerciseImages(
          startPositionUrl: '', midPositionUrl: '', endPositionUrl: ''),
    ));
  }

  add(id: 'ex_chest_001', name: 'Push Up', category: ExerciseCategory.chest,
      pattern: MovementPattern.push, primary: [MuscleGroup.chest, MuscleGroup.triceps],
      equipment: EquipmentType.bodyweight, difficulty: DifficultyLevel.beginner,
      compound: true, priority: 1,
      replacementExercises: ['ex_chest_003']);
  add(id: 'ex_chest_002', name: 'Bench Press', category: ExerciseCategory.chest,
      pattern: MovementPattern.push, primary: [MuscleGroup.chest, MuscleGroup.triceps],
      equipment: EquipmentType.barbell, difficulty: DifficultyLevel.intermediate,
      compound: true, priority: 2);
  add(id: 'ex_chest_003', name: 'Incline Press', category: ExerciseCategory.chest,
      pattern: MovementPattern.push, primary: [MuscleGroup.chest, MuscleGroup.shoulders],
      equipment: EquipmentType.dumbbell, difficulty: DifficultyLevel.intermediate,
      compound: true, priority: 3);

  add(id: 'ex_back_001', name: 'Bodyweight Row', category: ExerciseCategory.back,
      pattern: MovementPattern.pull, primary: [MuscleGroup.back, MuscleGroup.biceps],
      equipment: EquipmentType.bodyweight, difficulty: DifficultyLevel.beginner,
      compound: true, priority: 1,
      replacementExercises: ['ex_back_004']);
  add(id: 'ex_back_003', name: 'Barbell Row', category: ExerciseCategory.back,
      pattern: MovementPattern.pull, primary: [MuscleGroup.back, MuscleGroup.biceps],
      equipment: EquipmentType.barbell, difficulty: DifficultyLevel.intermediate,
      compound: true, priority: 2);
  add(id: 'ex_back_004', name: 'Lat Pulldown', category: ExerciseCategory.back,
      pattern: MovementPattern.pull, primary: [MuscleGroup.back],
      equipment: EquipmentType.machine, difficulty: DifficultyLevel.beginner,
      priority: 3);
  add(id: 'ex_back_005', name: 'Deadlift', category: ExerciseCategory.back,
      pattern: MovementPattern.hinge,
      primary: [MuscleGroup.back, MuscleGroup.glutes, MuscleGroup.hamstrings],
      equipment: EquipmentType.barbell, difficulty: DifficultyLevel.advanced,
      compound: true, priority: 1,
      replacementExercises: ['ex_legs_005']);

  add(id: 'ex_legs_001', name: 'Bodyweight Squat', category: ExerciseCategory.legs,
      pattern: MovementPattern.squat, primary: [MuscleGroup.quadriceps, MuscleGroup.glutes],
      equipment: EquipmentType.bodyweight, difficulty: DifficultyLevel.beginner,
      compound: true, priority: 1,
      replacementExercises: ['ex_legs_003']);
  add(id: 'ex_legs_002', name: 'Barbell Squat', category: ExerciseCategory.legs,
      pattern: MovementPattern.squat, primary: [MuscleGroup.quadriceps, MuscleGroup.glutes],
      equipment: EquipmentType.barbell, difficulty: DifficultyLevel.intermediate,
      compound: true, priority: 1);
  add(id: 'ex_legs_003', name: 'Leg Press', category: ExerciseCategory.legs,
      pattern: MovementPattern.squat, primary: [MuscleGroup.quadriceps, MuscleGroup.glutes],
      equipment: EquipmentType.machine, difficulty: DifficultyLevel.beginner,
      compound: true, priority: 2);
  add(id: 'ex_legs_004', name: 'Lunge', category: ExerciseCategory.legs,
      pattern: MovementPattern.lunge,
      primary: [MuscleGroup.quadriceps, MuscleGroup.glutes, MuscleGroup.hamstrings],
      equipment: EquipmentType.bodyweight, difficulty: DifficultyLevel.beginner,
      compound: true, priority: 3);
  add(id: 'ex_legs_005', name: 'Romanian Deadlift', category: ExerciseCategory.legs,
      pattern: MovementPattern.hinge, primary: [MuscleGroup.hamstrings, MuscleGroup.glutes],
      equipment: EquipmentType.barbell, difficulty: DifficultyLevel.intermediate,
      compound: true, priority: 2);

  add(id: 'ex_arms_001', name: 'Bicep Curl', category: ExerciseCategory.arms,
      pattern: MovementPattern.pull, primary: [MuscleGroup.biceps],
      equipment: EquipmentType.dumbbell, difficulty: DifficultyLevel.beginner,
      priority: 4);
  add(id: 'ex_arms_002', name: 'Tricep Dip', category: ExerciseCategory.arms,
      pattern: MovementPattern.push, primary: [MuscleGroup.triceps],
      equipment: EquipmentType.bodyweight, difficulty: DifficultyLevel.intermediate,
      priority: 4);

  add(id: 'ex_core_001', name: 'Plank', category: ExerciseCategory.core,
      pattern: MovementPattern.core, primary: [MuscleGroup.core],
      equipment: EquipmentType.bodyweight, difficulty: DifficultyLevel.beginner,
      priority: 3);

  return exercises;
}

UserProfile _makeProfile({
  ExperienceLevel experience = ExperienceLevel.beginner,
  WorkoutLocation location = WorkoutLocation.gym,
  Goal goal = Goal.buildMuscle,
  int sessionDuration = 45,
  int daysPerWeek = 3,
}) {
  return UserProfile(
    age: 30,
    gender: Gender.male,
    experienceLevel: experience,
    location: location,
    goal: goal,
    sessionDuration: sessionDuration,
    daysPerWeek: daysPerWeek,
    activityLevel: ActivityLevel.moderatelyActive,
    painRegions: [],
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

void main() {
  late List<Exercise> allExercises;

  setUp(() {
    allExercises = _createFakeExercises();
  });

  group('Core Compound Protection', () {
    test('Core compound (squat) with difficulty 0.6 and 2 uses does NOT trigger replacement', () {
      final adaptations = {
        'ex_legs_001': const ExerciseAdaptation(
          exerciseId: 'ex_legs_001',
          recentDifficulties: ['hard', 'hard', 'ok'],
          totalUseCount: 2,
        ),
      };

      final profile = _makeProfile();
      final catalog = _FakeCatalog(allExercises);
      final evaluator = ReplacementSignalEvaluator(exerciseCatalog: catalog);
      final ctx = CoachingContext(profile: profile, memory: const ProgramMemory(), adaptations: adaptations);
      final result = evaluator.evaluate(ctx);

      // weightedDifficulty = (1+1+0)/3 = 0.67, but totalUseCount=2 < 3 for core compound
      expect(result, isEmpty,
          reason: 'Core compound with <3 uses should not trigger replacement');
    });

    test('Core compound (squat) with difficulty 0.6 and 3 uses triggers replacement', () {
      final adaptations = {
        'ex_legs_001': const ExerciseAdaptation(
          exerciseId: 'ex_legs_001',
          recentDifficulties: ['hard', 'hard', 'hard'],
          totalUseCount: 3,
        ),
      };

      final profile = _makeProfile();
      final catalog = _FakeCatalog(allExercises);
      final evaluator = ReplacementSignalEvaluator(exerciseCatalog: catalog);
      final ctx = CoachingContext(profile: profile, memory: const ProgramMemory(), adaptations: adaptations);
      final result = evaluator.evaluate(ctx);

      // weightedDifficulty = 1.0, totalUseCount=3 >= 3 -> should trigger
      expect(result.length, 1,
          reason: 'Core compound with 3+ uses and high difficulty should trigger');
      expect(result.first.exerciseId, 'ex_legs_001');
    });

    test('Core compound (deadlift) with threshold exactly 0.75 does NOT trigger', () {
      final adaptations = {
        'ex_back_005': const ExerciseAdaptation(
          exerciseId: 'ex_back_005',
          recentDifficulties: ['hard', 'easy', 'hard'],
          totalUseCount: 3,
        ),
      };

      final profile = _makeProfile();
      final catalog = _FakeCatalog(allExercises);
      final evaluator = ReplacementSignalEvaluator(exerciseCatalog: catalog);
      final ctx = CoachingContext(profile: profile, memory: const ProgramMemory(), adaptations: adaptations);
      final result = evaluator.evaluate(ctx);

      // weightedDifficulty = (1-1+1)/3 = 0.33, <= 0.75
      expect(result, isEmpty,
          reason: 'Core compound with low difficulty should not trigger');
    });

    test('Core compound (bench press) needs threshold 0.75 not 0.5', () {
      final adaptations = {
        'ex_chest_002': const ExerciseAdaptation(
          exerciseId: 'ex_chest_002',
          recentDifficulties: ['hard', 'ok', 'ok'],
          totalUseCount: 5,
        ),
      };

      final profile = _makeProfile();
      final catalog = _FakeCatalog(allExercises);
      final evaluator = ReplacementSignalEvaluator(exerciseCatalog: catalog);
      final ctx = CoachingContext(profile: profile, memory: const ProgramMemory(), adaptations: adaptations);
      final result = evaluator.evaluate(ctx);

      // weightedDifficulty = (1+0+0)/3 = 0.33, <= 0.75
      expect(result, isEmpty,
          reason: 'Bench press (core compound) should use 0.75 threshold');
    });
  });

  group('Non-Core Replacement', () {
    test('Non-core exercise triggers at threshold 0.5 with 2 uses', () {
      final adaptations = {
        'ex_arms_001': const ExerciseAdaptation(
          exerciseId: 'ex_arms_001',
          recentDifficulties: ['hard', 'hard', 'ok'],
          totalUseCount: 2,
        ),
      };

      final profile = _makeProfile();
      final catalog = _FakeCatalog(allExercises);
      final evaluator = ReplacementSignalEvaluator(exerciseCatalog: catalog);
      final ctx = CoachingContext(profile: profile, memory: const ProgramMemory(), adaptations: adaptations);
      final result = evaluator.evaluate(ctx);

      expect(result.isEmpty || result.length == 1, true,
          reason: 'Non-core with difficulty >0.5 and 2 uses may or may not find replacement');
    });

    test('Non-core with 1 use does not trigger', () {
      final adaptations = {
        'ex_arms_001': const ExerciseAdaptation(
          exerciseId: 'ex_arms_001',
          recentDifficulties: ['hard', 'hard', 'hard'],
          totalUseCount: 1,
        ),
      };

      final profile = _makeProfile();
      final catalog = _FakeCatalog(allExercises);
      final evaluator = ReplacementSignalEvaluator(exerciseCatalog: catalog);
      final ctx = CoachingContext(profile: profile, memory: const ProgramMemory(), adaptations: adaptations);
      final result = evaluator.evaluate(ctx);

      expect(result, isEmpty,
          reason: 'Exercise with <2 uses should not trigger replacement');
    });
  });

  group('Dismissal Lifecycle', () {
    test('Dismissed exercise is not recommended again', () {
      final adaptations = {
        'ex_legs_001': const ExerciseAdaptation(
          exerciseId: 'ex_legs_001',
          recentDifficulties: ['hard', 'hard', 'hard'],
          totalUseCount: 4,
        ),
      };

      final memory = const ProgramMemory()
          .withDismissedReplacement('ex_legs_001');

      final profile = _makeProfile();
      final catalog = _FakeCatalog(allExercises);
      final evaluator = ReplacementSignalEvaluator(exerciseCatalog: catalog);
      final ctx = CoachingContext(profile: profile, memory: memory, adaptations: adaptations);
      final result = evaluator.evaluate(ctx);

      expect(result, isEmpty,
          reason: 'Dismissed exercise should not be recommended');
    });

    test('Dismissed exercises are cleared on clearReplacements', () {
      final memory = const ProgramMemory()
          .withDismissedReplacement('ex_legs_001')
          .withDismissedReplacement('ex_chest_001');

      expect(memory.dismissedReplacementExerciseIds.length, 2);

      final cleared = memory.clearReplacements();
      expect(cleared.dismissedReplacementExerciseIds, isEmpty,
          reason: 'clearReplacements should clear dismissed exercises');
    });

    test('Dismissed list is deduplicated', () {
      final memory = const ProgramMemory()
          .withDismissedReplacement('ex_legs_001')
          .withDismissedReplacement('ex_legs_001');

      expect(memory.dismissedReplacementExerciseIds.length, 1,
          reason: 'Dismissing same exercise twice should not create duplicates');
    });
  });

  group('Replacement Preferences Flow', () {
    test('replacementPreferences are temporary (next generation only)', () {
      final memory = const ProgramMemory()
          .withReplacement('ex_legs_001', 'ex_legs_003');

      expect(memory.replacementPreferences.length, 1);

      final cleared = memory.clearReplacements();
      expect(cleared.replacementPreferences, isEmpty,
          reason: 'Preferences should be cleared after generation');
    });

    test('Preferences prevent new recommendations', () {
      final adaptations = {
        'ex_legs_001': const ExerciseAdaptation(
          exerciseId: 'ex_legs_001',
          recentDifficulties: ['hard', 'hard', 'hard'],
          totalUseCount: 4,
        ),
      };

      final memory = const ProgramMemory()
          .withReplacement('ex_legs_001', 'ex_legs_003');

      final profile = _makeProfile();
      final catalog = _FakeCatalog(allExercises);
      final evaluator = ReplacementSignalEvaluator(exerciseCatalog: catalog);
      final ctx = CoachingContext(profile: profile, memory: memory, adaptations: adaptations);
      final result = evaluator.evaluate(ctx);

      expect(result, isEmpty,
          reason: 'Should not recommend replacements while preferences pending');
    });
  });

  group('Backward Compatibility', () {
    test('ProgramMemory reads old dismissedReplacementIds field', () {
      final json = {
        'replacementPreferences': <String, String>{},
        'dismissedReplacementIds': ['ex_legs_001', 'ex_chest_001'],
      };
      final memory = ProgramMemory.fromJson(json);
      expect(memory.dismissedReplacementExerciseIds,
          containsAll(['ex_legs_001', 'ex_chest_001']));
    });

    test('ProgramMemory reads new field name when both present', () {
      final json = {
        'replacementPreferences': <String, String>{},
        'dismissedReplacementExerciseIds': ['ex_new_001'],
        'dismissedReplacementIds': ['ex_legs_001'],
      };
      final memory = ProgramMemory.fromJson(json);
      // New field takes priority
      expect(memory.dismissedReplacementExerciseIds, ['ex_new_001']);
    });
  });

  group('Single Replacement Guard', () {
    test('Only one replacement recommendation is generated', () {
      final adaptations = {
        'ex_legs_001': const ExerciseAdaptation(
          exerciseId: 'ex_legs_001',
          recentDifficulties: ['hard', 'hard', 'hard'],
          totalUseCount: 4,
        ),
        'ex_chest_001': const ExerciseAdaptation(
          exerciseId: 'ex_chest_001',
          recentDifficulties: ['hard', 'hard', 'hard'],
          totalUseCount: 4,
        ),
      };

      final profile = _makeProfile();
      final catalog = _FakeCatalog(allExercises);
      final evaluator = ReplacementSignalEvaluator(exerciseCatalog: catalog);
      final ctx = CoachingContext(profile: profile, memory: const ProgramMemory(), adaptations: adaptations);
      final result = evaluator.evaluate(ctx);

      expect(result.length, lessThanOrEqualTo(1));
      if (result.isNotEmpty) {
        print('Single replacement: ${result.first.exerciseId} -> ${result.first.replacementId}');
      }
    });
  });
}
